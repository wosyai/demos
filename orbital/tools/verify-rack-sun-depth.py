"""Use the real rack triangles and native Sun depth shaders in EGL."""
from pathlib import Path
import subprocess, sys, json, struct, importlib.util, re, hashlib
import numpy as np
root=Path(__file__).resolve().parent.parent
h=(root/'tools/render-rack-material-proof.py').read_text().split('root,atlas=map',1)[0].replace('W=H=32','W=H=64')
exec(h)
f.cdef("""
void glGenFramebuffers(I,U*);void glBindFramebuffer(U,U);void glFramebufferTexture2D(U,U,U,U,I);U glCheckFramebufferStatus(U);void glClear(U);void glClearDepthf(float);void glEnable(U);void glDisable(U);void glDrawBuffers(I,const U*);void glReadBuffer(U);void glUniform4f(I,float,float,float,float);void glPolygonOffset(float,float);
void glGenBuffers(I,U*);void glBindBuffer(U,U);void glBufferData(U,long,const void*,U);void glEnableVertexAttribArray(U);void glVertexAttribPointer(U,I,U,unsigned char,I,const void *);
""")
packet=subprocess.check_output(['node','--input-type=module','-e',"""
import {readFileSync} from 'node:fs';
const binary=new WebAssembly.Module(readFileSync(process.argv[1]));
let engine, sky; const imports={};
for(const {module,name} of WebAssembly.Module.imports(binary)) (imports[module]??={})[name]=()=>0;
imports.orbital.sky_art=(p,n)=>sky=Array.from(new Float64Array(engine.memory.buffer,p,n));
engine=new WebAssembly.Instance(binary,imports).exports;
engine._start();engine.celestial_profile();console.log(JSON.stringify(sky));
""",sys.argv[1]],text=True)
sky=np.array(json.loads(packet))
sdir=sky[:3]; right=sky[3:6]; up=sky[6:9];origin=sky[9:12];radius,dp=sky[12:14]
def src(name):return (root/'web/shaders'/(name+'.glsl')).read_text()
sun=re.sub(r'\{\{sky:(\d+):(\d+):(\d+)\}\}',lambda m:','.join(f'{x:.{int(m[3])}f}' for x in sky[int(m[1]):int(m[1])+int(m[2])]),src('host-sunShader-4'))
def program(vs,fs):
 p=G.glCreateProgram();G.glAttachShader(p,shader(0x8b31,vs.encode()));G.glAttachShader(p,shader(0x8b30,fs.encode()));G.glLinkProgram(p);check('Program',p,0x8b82);return p
depth_prog=program(src('host-depthVS-5').replace('{{orbital:0}}',sun).replace('{{orbital:1}}',src('host-skinVertex-2')),src('host-depthFS-6'))
v=importlib.util.spec_from_file_location('rack','tools/bake-rack-faces.py');b=importlib.util.module_from_spec(v);v.loader.exec_module(b)
mesh=bytes(b.bake((root/'assets/spacecraft-art.mesh').read_bytes()))
catalog=json.loads((root/'tools/browser-assets.json').read_bytes())
assert hashlib.sha256(mesh).hexdigest()==catalog['sha256']['spacecraft-art.mesh']
racks=[]
for r in struct.iter_unpack('<11f',mesh[:b.TABLE]):
 if r[0] not in b.RACKS:continue
 a,n,ai,ni=map(int,r[7:])
 xyz=np.frombuffer(mesh,offset=b.TABLE+a*32,count=n*8,dtype='<f4').reshape(n,8)[:,:3]
 tris=np.frombuffer(mesh,offset=b.TABLE+b.VERTICES+ai*2,count=ni,dtype='<u2')
 faces=np.ascontiguousarray(xyz[tris])
 clip=(faces-origin)@np.array([right/radius,up/radius,-sdir/dp]).T
 assert (np.any((np.min(clip,axis=0)>1)|(np.max(clip,axis=0)<-1)))
 racks.append(faces)
# Receiver comparison with the same actual Sun basis, near the centre and
# immediately around each detached rack. Redraw native depth from the real mesh
# and a near-station calibration caster each time; only that caster moves.
mini=np.array([[-.7,-.7],[.7,-.7],[.7,.7],[-.7,-.7],[.7,.7],[-.7,.7]])
xyz=np.ascontiguousarray(np.concatenate(racks),dtype=np.float32)
tex=f.new('U*');fbo=f.new('U*');buffer=f.new('U*')
G.glGenTextures(1,tex);G.glBindTexture(3553,tex[0]);G.glTexImage2D(3553,0,0x81a5,512,512,0,0x1902,0x1403,N)
for k,v in [(0x2801,0x2601),(0x2800,0x2601),(0x884c,0x884e),(0x884d,0x0203)]:G.glTexParameteri(3553,k,v)
G.glGenFramebuffers(1,fbo);G.glBindFramebuffer(0x8d40,fbo[0]);G.glFramebufferTexture2D(0x8d40,0x8d00,3553,tex[0],0)
G.glDrawBuffers(1,f.new('U[]',[0]));G.glReadBuffer(0)
assert G.glCheckFramebufferStatus(0x8d40)==0x8cd5
G.glGenBuffers(1,buffer);G.glBindBuffer(0x8892,buffer[0])
G.glEnableVertexAttribArray(0);G.glVertexAttribPointer(0,3,0x1406,0,12,N)
glv='''#version 300 es
out vec2 uv;void main(){uv=vec2((gl_VertexID<<1)&2,gl_VertexID&2);gl_Position=vec4(uv*2.-1.,0.,1.);}
'''
gfs='''#version 300 es
precision highp float;
in vec2 uv;out vec4 color;
uniform highp sampler2DShadow sunMap;
uniform int detailedShadow;
uniform vec3 center,basisR,basisU,faceN;
'''+sun+src('host-sunCompare-7')+'''
void main(){vec3 wp=center+basisR*(uv.x-.5)*4.+basisU*(uv.y-.5)*4.;float sh=shadowAt(wp,faceN,.8);
color=vec4(sh,sh,sh,1.);}
'''
p=program(glv,gfs)
def depth_draw(shift):
 packed=np.ascontiguousarray(np.concatenate([xyz,origin+1.7*sdir+(mini[:,0]+shift)[:,None]*right+mini[:,1,None]*up]),dtype=np.float32)
 G.glBindFramebuffer(0x8d40,fbo[0]);G.glViewport(0,0,512,512);G.glEnable(0xb71);G.glEnable(0x8037);G.glPolygonOffset(1.25,1.8)
 G.glClearDepthf(1);G.glClear(0x0100);G.glUseProgram(depth_prog);G.glUniform4f(G.glGetUniformLocation(depth_prog,b'armPose'),0,0,0,-1)
 G.glBufferData(0x8892,packed.nbytes,f.from_buffer(packed),0x88e4);G.glDrawArrays(4,0,len(packed))
 G.glDisable(0x8037);G.glDisable(0xb71);G.glBindFramebuffer(0x8d40,0)
 assert G.glGetError()==0
def overlay(center,offset):
 G.glUseProgram(p);G.glViewport(offset,0,W,H)
 for n,v in [(b'center',center),(b'basisR',right),(b'basisU',up),(b'faceN',sdir)]:
  G.glUniform3f(G.glGetUniformLocation(p,n),*v)
 G.glUniform1i(G.glGetUniformLocation(p,b'sunMap'),0);G.glUniform1i(G.glGetUniformLocation(p,b'detailedShadow'),0)
 G.glDrawArrays(4,0,3); pixels=np.empty((H,W,4),np.uint8);G.glReadPixels(0,0,W,H,0x1908,0x1401,f.from_buffer(pixels))
 assert G.glGetError()==0
 return pixels[:,16+offset:48+offset,0].copy()
depth_draw(0)
near=overlay(origin,0)
dist=[overlay(r.mean(axis=0),0) for r in racks]
changed=0
for fr in range(120):
 depth_draw(np.sin(fr*.17)*.6)
 delta=(fr%17)-8 if fr<60 else 0
 changed+=int(np.count_nonzero(overlay(origin,delta)!=near))
 for face,ref in zip(racks,dist):
  assert np.array_equal(overlay(face.mean(axis=0),delta),ref)
assert changed>0 and all((v==255).all() for v in dist)
print(f'120 freshly drawn depth frames; calibration shadow changed {changed} pixels, zero distant rack shadow pixels changed; all 6 are outside atlas')
