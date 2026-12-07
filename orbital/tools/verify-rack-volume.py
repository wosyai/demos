#!/usr/bin/env python3
"""Verify asset byte scope and rasterize the actual rack triangles, without a browser."""
import hashlib
import importlib.util
import json
import math
from pathlib import Path
import struct
import sys

import numpy as np
from PIL import Image, ImageDraw

root = Path(__file__).resolve().parent
path = root/'bake-rack-faces.py'
spec = importlib.util.spec_from_file_location('rack',path)
b = importlib.util.module_from_spec(spec)
spec.loader.exec_module(b)
baseline = Path(sys.argv[1]).read_bytes()
out = bytes(b.bake(baseline))
assert out == bytes(b.bake(baseline))
catalog=json.loads((root/'browser-assets.json').read_bytes())
assert hashlib.sha256(out).hexdigest()==catalog['sha256']['spacecraft-art.mesh']
assert hashlib.sha256(path.read_bytes()).hexdigest()==catalog['source_assets']['spacecraft-art.mesh']['recipe_sha256']
assert len(out)==len(baseline) and out[:b.TABLE]==baseline[:b.TABLE] and out[-b.BOUNDS:]==baseline[-b.BOUNDS:]

cables = [(.67,.39,.18),(.25,.55,.43),(.68,.51,.22),(.33,.57,.62)]
size = 230
def unit(v):
    return v/np.linalg.norm(v)
def draw(vertices, direction):
    eye=unit(np.array(direction))
    h=unit(np.cross([0,1,0],eye))
    v=np.cross(eye,h)
    ver=np.column_stack((vertices@h,-vertices@v,vertices@eye))
    ver[:,:2]=size*.5+ver[:,:2]*(size*.39/max(abs(ver[:,:2]).flat))
    return ver
def raster(geometry, faces, direction):
    xyz=geometry[:,:3]
    xy=draw(xyz,direction)
    depth=np.full((size,size),-math.inf)
    frame=np.full((size,size,3),(17,23,34),dtype=np.uint8)
    mask=np.zeros((size,size),dtype=bool)
    for f in faces:
        q=xy[f]
        a=np.maximum(np.floor(q[:,:2].min(axis=0)).astype(int),0)
        z=np.minimum(np.ceil(q[:,:2].max(axis=0)).astype(int)+1,size)
        xx,yy=np.meshgrid(np.arange(a[0],z[0])+.5,np.arange(a[1],z[1])+.5)
        M=(q[1:,:2]-q[0,:2]).T
        det=np.linalg.det(M)
        if abs(det)<1e-8:
            continue
        s,t=np.linalg.inv(M)@np.array([xx.ravel()-q[0,0],yy.ravel()-q[0,1]])
        s,t=s.reshape(xx.shape),t.reshape(xx.shape)
        d=q[0,2]+s*(q[1,2]-q[0,2])+t*(q[2,2]-q[0,2])
        dwin=depth[a[1]:z[1],a[0]:z[0]]
        test=(s>=0)&(t>=0)&(s+t<=1)&(d>dwin)
        dwin[test]=d[test]
        rgb=geometry[f[0],3:6]
        wire=any(np.allclose(rgb,np.array(c)*shade,rtol=0,atol=1e-6) for c in cables for shade in (1,.66))
        mask[a[1]:z[1],a[0]:z[0]][test]=wire
        n=unit(np.cross(xyz[f[1]]-xyz[f[0]],xyz[f[2]]-xyz[f[0]]))
        brightness=.6+.4*abs(n@unit(np.array([.28,.65,.70])))
        frame[a[1]:z[1],a[0]:z[0]][test]=(np.minimum(1,rgb*brightness)*255).astype('uint8')
    return Image.fromarray(frame),int(mask.sum())

views=((.08,.16,1),(.82,.42,1),(-.74,.36,-1))
contact=Image.new('RGB',(len(views)*size,3*(size+25)),(17,23,34))
label=ImageDraw.Draw(contact)
row=0
for rec in struct.iter_unpack('<11f',out[:b.TABLE]):
    ident=int(rec[0]); start,count,index_start,index_count=map(int,rec[7:])
    off=b.TABLE+start*32; end=off+count*32
    ioff=b.TABLE+b.VERTICES+index_start*2; iend=ioff+index_count*2
    if ident not in b.RACKS:
        assert out[off:end]==baseline[off:end] and out[ioff:iend]==baseline[ioff:iend],ident
        continue
    g=np.frombuffer(out[off:end],dtype='<f4').reshape(-1,8).astype(float)
    g[:,:3]-=np.array(rec[1:4])
    tris=np.frombuffer(out[ioff:iend],dtype='<u2').reshape(-1,3)
    areas=np.linalg.norm(np.cross(g[tris[:,1],:3]-g[tris[:,0],:3],g[tris[:,2],:3]-g[tris[:,0],:3]),axis=1)
    assert (areas>1e-8).all(),ident
    if ident == 222:
        # The compact Relay power cords must physically overlap a socket at
        # both ends, not merely pass close in the fixed-camera comparison.
        local=g[:,:3]/np.array(rec[4:7])
        for side in (-1,1):
            row=(ident+(side>0))%3
            y=-.78+(row+.38)*1.56/3
            end=y+(.51 if row<1.5 else -.51)*1.56/3
            for (ax,ay,az),(bx,by,bz),z0 in (
                ((.52,y,.835),(.70,(y+end)/2,.89),.84),
                ((.70,(y+end)/2,.89),(.85,end,.982),.973)):
                t=(z0-az)/(bz-az)
                assert 0<t<1
                x,y0=ax+t*(bx-ax),ay+t*(by-ay)
                socket=any(
                    np.allclose(g[j:j+4,3:6],b.FRAME[:3]) and
                    np.allclose(local[j:j+4,2],side*z0) and
                    (local[j:j+4,0].min()<x<local[j:j+4,0].max()) and
                    (local[j:j+4,1].min()<y0<local[j:j+4,1].max()) for j in range(0,len(g),4))
                assert socket,(ident,side,x,y0)
    counts=[]
    for col,view in enumerate(views):
        image, pixels=raster(g,tris,view)
        counts.append(pixels)
        if ident in (111,218,311):
            contact.paste(image,(col*size,row*(size+25)+25))
            label.text((col*size+8,row*(size+25)+6),f'{b.RACKS[ident][0]} / {("front","oblique","reverse")[col]}',(220,227,236))
    if ident in (111,218,311):
        row+=1
    assert min(counts)>=15,(ident,counts)
    print(ident, len(tris), 'triangles; cable pixels', counts)
contact.save(sys.argv[2])
