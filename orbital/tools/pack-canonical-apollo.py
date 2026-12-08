"""Prepare verified original Apollo data for the independent WOSY renderer."""
import hashlib
import io
import json
from pathlib import Path
import struct
import sys
import numpy as np
from PIL import Image

source, out = map(Path, sys.argv[1:3])
bytes_ = source.read_bytes()
expected = "eb11bcc9a7c4817035dddc5cb6f85e979e4ea2cce9f283761e03f6a6012c79c1"
assert hashlib.sha256(bytes_).hexdigest() == expected, "Not the canonical Apollo GLB"
magic, version, size, plen, ptag = struct.unpack_from("<4sIII4s", bytes_)
assert (magic, version, size, ptag) == (b"glTF", 2, len(bytes_), b"JSON")
j = json.loads(bytes_[20:20+plen])
blen, btag = struct.unpack_from("<I4s", bytes_, 20+plen)
start = 28+plen
assert btag == b"BIN\x00" and start+blen == len(bytes_)
bins = memoryview(bytes_)[start:]
assert len(j["nodes"]) == 119 and len(j["skins"]) == 1
def read_view(index):
    v = j["bufferViews"][index]
    offset = v.get("byteOffset",0)
    assert v["buffer"] == 0 and offset >= 0 and offset+v["byteLength"] <= len(bins)
    return bins[offset:offset+v["byteLength"]],v

sizes={"SCALAR":1,"VEC2":2,"VEC3":3,"VEC4":4,"MAT4":16}
types={5121:"u1",5123:"<u2",5126:"<f4"}
def read(index):
    a=j["accessors"][index]
    view, desc=read_view(a["bufferView"])
    dt=np.dtype(types[a["componentType"]])
    off=a.get("byteOffset",0)
    width=sizes[a["type"]]
    total=a["count"]*width
    assert off >= 0 and off+total*dt.itemsize <= len(view)
    assert desc.get("byteStride",width*dt.itemsize)==width*dt.itemsize
    return np.frombuffer(view,dt,total,off).reshape(a["count"],width)
def node_matrix(node):
    if "matrix" in node:
        return node["matrix"]
    t=node.get("translation",[0,0,0])
    x,y,z,w=node.get("rotation",[0,0,0,1])
    a,b,c=node.get("scale",[1,1,1])
    return [a*(1-2*(y*y+z*z)),a*2*(x*y+z*w),a*2*(x*z-y*w),0,
            b*2*(x*y-z*w),b*(1-2*(x*x+z*z)),b*2*(y*z+x*w),0,
            c*2*(x*z+y*w),c*2*(y*z-x*w),c*(1-2*(x*x+y*y)),0,*t,1]
nodes=j["nodes"]; skin=j["skins"][0]
joints=skin["joints"]
assert len(joints)==84 and len(set(joints))==84
matrix=read(skin["inverseBindMatrices"]).astype(np.float64)
assert matrix.shape==(84,16)
order=[]; parent=[-2]*119; ranks=[-1]*119; tail=[-1]*119
def visit(i,p):
    assert parent[i]==-2
    parent[i]=p;ranks[i]=len(order);order.append(i)
    for child in nodes[i].get("children",[]):visit(child,i)
    tail[i]=len(order)
for root in j["scenes"][j.get("scene",0)]["nodes"]:visit(root,-1)
assert len(order)==119
names={n["name"]:i for i,n in enumerate(nodes)}
thumb=[None,None]; knuckles=[[],[]]
digits=["ThumbProximal","ThumbDistal"]+[finger+seg for finger in ("Index","Middle","Ring","Little") for seg in ("Proximal","Intermediate","Distal")]
for i,index in enumerate(joints):
    name=nodes[index]["name"]
    for side, key in enumerate(("LeftHand","RightHand")):
        if not name.startswith(key):continue
        suffix=name[len(key):]
        if suffix=="ThumbMetacarpal":
            axis=matrix[i,4:7];thumb[side]=[index,*list(axis/np.linalg.norm(axis))]
        elif suffix in digits:
            b=digits.index(suffix)+1
            kind=1 if b==1 else 2 if b==2 else (b-3)%3+3
            held=b-2 if 3<=b<=11 else 0
            tag=side+1+kind*4+b*32+held*512
            axis=matrix[i,:3];knuckles[side].append([index,tag,*list(axis/np.linalg.norm(axis))])
assert all(x and len(y)==14 for x,y in zip(thumb,knuckles))
atlas=Image.new("RGB",(1560,1560),"white")
for i,a in enumerate(j["images"]):
    b,_=read_view(a["bufferView"])
    item=Image.open(io.BytesIO(b)).convert("RGB")
    assert item.size==(512,512)
    x,y=(i%3)*520,(i//3)*520
    atlas.paste(item,(x+4,y+4))
    for left,top,right,bottom,pos in (
        (0,0,1,512,(x,y+4)),(511,0,512,512,(x+516,y+4)),
        (0,0,512,1,(x+4,y)),(0,511,512,512,(x+4,y+516)),
    ):
        crop=item.crop((left,top,right,bottom))
        atlas.paste(crop.resize(((4 if crop.width==1 else crop.width),(4 if crop.height==1 else crop.height))),pos)
meshes=[]; indices=[]; first_vertices=0
for group in j["meshes"]:
    for p in group["primitives"]:
        assert p.get("mode",4)==4
        a=p["attributes"]; positions=read(a["POSITION"]); count=len(positions)
        normals=read(a["NORMAL"]); uv=read(a["TEXCOORD_0"])
        ids=read(a["JOINTS_0"]);weights=read(a["WEIGHTS_0"])
        assert np.max(ids)<84 and np.max(np.abs(weights.sum(axis=1)-1))<.00002
        ma=j["materials"][p["material"]]["pbrMetallicRoughness"]
        tint=np.tile(ma.get("baseColorFactor",[1,1,1,1]),(count,1))
        image=j["textures"][ma["baseColorTexture"]["index"]]["source"] if "baseColorTexture" in ma else 8
        uvAtlas=(np.clip(uv,0,1)*511.0+[image%3*520+4.5,image//3*520+4.5])/1560.
        hide=np.full((count,1),float(group["name"].startswith("helmet")))
        meshes.append(np.hstack((positions,normals,uvAtlas,ids,weights,tint,hide)).astype("<f4"))
        idx=read(p["indices"]).reshape(-1).astype(np.int32)
        assert len(idx)%3==0 and max(idx)<count
        indices.append(idx+first_vertices);first_vertices+=count
assert first_vertices<65536
mesh=np.concatenate(meshes)
order_buffer=np.concatenate(indices).astype("<u2")
assert np.isfinite(mesh).all() and mesh.shape[1]==21
out.mkdir(exist_ok=True)
(out/"apollo-body.vertices").write_bytes(mesh.tobytes())
(out/"apollo-body.indices").write_bytes(order_buffer.tobytes())
atlas.save(out/"apollo-body-atlas.webp",lossless=True)
named_groups={group:{name[len(prefix):]:idx for name,idx in names.items() if name.startswith(prefix) and (prefix or not name.startswith(("Left","Right")))} for group,prefix in [("left","Left"),("right","Right"),("center","")]}
rig={"source":expected,"vertices":first_vertices,"indices":len(order_buffer),"names":named_groups,
     "joints":joints,"ranks":ranks,"order":order,"parents":parent,"tail":tail,
     "local":[a for n in nodes for a in node_matrix(n)],"inverse":matrix.reshape(-1).tolist(),
     "thumb":thumb,"knuckles":knuckles}
(out/"apollo-body-rig.json").write_text(json.dumps(rig,separators=(",",":")))
print("PASS exact original Apollo asset packed:",first_vertices,"weighted vertices,",len(order_buffer),"indices")
