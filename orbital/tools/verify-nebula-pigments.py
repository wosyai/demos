"""Render atlas-locked dust before and after the filament change with the real GLES shader."""
from pathlib import Path
import importlib.util,json,re,sys,gzip,io,subprocess
import numpy as np
from PIL import Image
root=Path(__file__).resolve().parent.parent
h=(root/'tools/render-rack-material-proof.py').read_text().split('root,atlas=map',1)[0].replace('W=H=32','W,H=512,256')
exec(h)
s=(root/'src/sky_art.w').read_text().split('f64[57] packet=[',1)[1].split('];',1)[0]
packet=[float(x) for x in s.split(',')]
path='web/shaders/exterior-sky-airglow-exteriorSky-1.glsl'
src=(root/path).read_text().split('vec3 orbitalMoon',1)[0]
before=subprocess.check_output(['git','-C',str(root),'show','b23b7434afa7d9449e95f25899c049a9729df0d3:orbital/'+path],text=True).split('vec3 orbitalMoon',1)[0]
def shader_src(snippet):
 src=re.sub(r'\{\{sky:(\d+):(\d+):(\d+)\}\}',lambda m:','.join(f'{x:.{int(m[3])}f}' for x in packet[int(m[1]):int(m[1])+int(m[2])]),snippet)
 return ('''#version 300 es
precision highp float;
out vec4 pix;
'''+src+'''
void main(){
 vec2 uv=gl_FragCoord.xy/vec2(512.,256.);
 float lon=(uv.x-.5)*6.28318530718;
 float lat=(.5-uv.y)*2.3;
 pix=vec4(orbitalStars(vec3(sin(lon)*cos(lat),sin(lat),-cos(lon)*cos(lat))),1.);
}
''').encode()
spec=importlib.util.spec_from_file_location('sky_bake',root/'tools/bake-anchored-stars.py'); m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
nebula,anchor=m.extract((root/'assets/starfield.jpg').read_bytes())
catalog=json.load((root/'tools/browser-assets.json').open())
import hashlib
assert hashlib.sha256(nebula).hexdigest()==catalog['sha256']['nebula.jpg']
assert hashlib.sha256(anchor).hexdigest()==catalog['sha256']['star-anchors.bin']
photo=np.ascontiguousarray(np.asarray(Image.open(io.BytesIO(nebula)).convert('RGBA')))
flat=gzip.decompress(anchor)
bins=np.unpackbits(np.frombuffer(flat[:102400],np.uint8),bitorder='little').astype(bool)
wire=np.zeros((len(bins),4), np.uint8)
wire[bins]=np.frombuffer(flat[102400:],np.uint8).reshape(4,-1).T
tex=f.new('U*')
def upload(slot,internal,fmt,ww,hh,data,linear):
 G.glGenTextures(1,tex);G.glActiveTexture(0x84c0+slot);G.glBindTexture(3553,tex[0])
 G.glTexImage2D(3553,0,internal,ww,hh,0,fmt,0x1401,f.from_buffer(data))
 for arg in [0x2801,0x2800]:G.glTexParameteri(3553,arg,0x2601 if linear else 0x2600)
upload(0,0x8058,0x1908,photo.shape[1],photo.shape[0],photo,1)
upload(1,0x8d7c,0x8d99,1280,640,wire,0)
vert=shader(0x8b31,b'''#version 300 es
void main(){vec2 uv=vec2((gl_VertexID<<1)&2,gl_VertexID&2);gl_Position=vec4(uv*2.-1.,0.,1.);}
''')
def render(src):
 pr=G.glCreateProgram();G.glAttachShader(pr,vert);G.glAttachShader(pr,shader(0x8b30,shader_src(src)));G.glLinkProgram(pr);check('Program',pr,0x8b82)
 G.glUseProgram(pr);G.glViewport(0,0,W,H)
 for name,slot in [(b'starMap',0),(b'anchorMap',1)]:G.glUniform1i(G.glGetUniformLocation(pr,name),slot)
 G.glDrawArrays(4,0,3); rows=np.empty((H,W,4),np.uint8);G.glReadPixels(0,0,W,H,0x1908,0x1401,f.from_buffer(rows))
 assert not G.glGetError()
 return rows[::-1,:,:3].copy()
a,b=render(before),render(src)
luma=np.array([.2126,.7152,.0722])
dl=np.abs((a.astype(float)-b.astype(float))@luma)
d=b.astype(int)-a.astype(int)
print('luma mean absolute',dl.mean(),'p99',np.quantile(dl,.99),'red increased/decreased pixels',int((d[:,:,0]>2).sum()),int((d[:,:,0]<-2).sum()))
assert dl.mean()<1 and np.quantile(dl,.99)<2
assert (d[:,:,0]>2).sum()>400 and (d[:,:,0]<-2).sum()>400
if len(sys.argv)==2:
 Image.fromarray(np.concatenate((a,b),axis=0)).save(sys.argv[1])
