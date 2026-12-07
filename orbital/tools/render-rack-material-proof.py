"""Exercise the actual production fragment entry in EGL, not a browser or shader imitation."""
import json, os, sys
from pathlib import Path
from PIL import Image
import numpy as np
from cffi import FFI
os.environ.setdefault('EGL_PLATFORM','surfaceless')
f=FFI();f.cdef("""
typedef void *P;typedef unsigned int U;typedef int I;
P eglGetDisplay(P);U eglInitialize(P,I*,I*);U eglBindAPI(U);U eglChooseConfig(P,const I*,P*,I,I*);P eglCreatePbufferSurface(P,P,const I*);P eglCreateContext(P,P,P,const I*);U eglMakeCurrent(P,P,P,P);
const unsigned char *glGetString(U);U glCreateShader(U);void glShaderSource(U,I,const char**,const I*);void glCompileShader(U);void glGetShaderiv(U,U,I*);void glGetShaderInfoLog(U,I,I*,char*);
U glCreateProgram(void);void glAttachShader(U,U);void glLinkProgram(U);void glGetProgramiv(U,U,I*);void glGetProgramInfoLog(U,I,I*,char*);void glUseProgram(U);void glGenTextures(I,U*);void glBindTexture(U,U);void glTexParameteri(U,U,I);void glTexImage2D(U,I,I,I,I,I,U,U,const void*);void glTexImage3D(U,I,I,I,I,I,I,U,U,const void*);void glViewport(I,I,I,I);void glDrawArrays(U,I,I);void glReadPixels(I,I,I,I,U,U,void*);U glGetError(void);I glGetUniformLocation(U,const char*);void glUniform1i(I,I);void glUniform1f(I,float);void glUniform3f(I,float,float,float);void glActiveTexture(U);
""")
E=f.dlopen('libEGL.so.1');G=f.dlopen('libGLESv2.so.2');N=f.NULL
ints=lambda *x:f.new('I[]',x)
W=H=32
d=E.eglGetDisplay(N)
assert E.eglInitialize(d,N,N) and E.eglBindAPI(0x30a0)
cfg=f.new('P*');n=f.new('I*')
assert E.eglChooseConfig(d,ints(0x3033,1,0x3040,0x40,0x3024,8,0x3023,8,0x3022,8,0x3038),cfg,1,n) and n[0]
surface=E.eglCreatePbufferSurface(d,cfg[0],ints(0x3057,W,0x3056,H,0x3038))
ctx=E.eglCreateContext(d,cfg[0],N,ints(0x3098,3,0x3038))
assert surface!=N and ctx!=N and E.eglMakeCurrent(d,surface,surface,ctx)
print(f.string(G.glGetString(0x1F01)).decode(), f.string(G.glGetString(0x1F02)).decode())
def check(kind,obj,flag):
 ok=f.new('I*');getattr(G,'glGet'+kind+'iv')(obj,flag,ok)
 if not ok[0]:
  msg=f.new('char[]',65536);getattr(G,'glGet'+kind+'InfoLog')(obj,65536,N,msg);raise RuntimeError(f.string(msg))
def shader(kind,txt):
 sh=G.glCreateShader(kind);p=f.new('char[]',txt)
 G.glShaderSource(sh,1,f.new('char*[]',[p]),N);G.glCompileShader(sh);check('Shader',sh,0x8b81);return sh
root,atlas=map(Path,sys.argv[1:])
rows=json.loads((root/'material-cases.json').read_bytes())
img=Image.open(atlas).convert('RGBA');side=img.height//2; assert img.size==(side*3,side*2)
tex=np.ascontiguousarray(np.stack([np.asarray(img.crop((x*side,y*side,(x+1)*side,(y+1)*side))) for y in range(2) for x in range(3)]))
t=f.new('U*');G.glGenTextures(1,t);G.glActiveTexture(0x84c0);G.glBindTexture(0x8c1a,t[0]);G.glTexImage3D(0x8c1a,0,0x8058,side,side,len(tex),0,0x1908,0x1401,f.from_buffer(tex));G.glTexParameteri(0x8c1a,0x2801,0x2601);G.glTexParameteri(0x8c1a,0x2800,0x2601)
depth=np.full((2,2),65535,np.uint16)
G.glGenTextures(1,t);G.glActiveTexture(0x84c1);G.glBindTexture(3553,t[0]);G.glTexImage2D(3553,0,0x81A5,2,2,0,0x1902,0x1403,f.from_buffer(depth));G.glTexParameteri(3553,0x884C,0x884E);G.glTexParameteri(3553,0x2801,0x2600);G.glTexParameteri(3553,0x2800,0x2600)
vert=shader(0x8b31,b'''#version 300 es
uniform vec3 sampleCenter,sampleColor;
uniform float sampleTag;uniform int sampleAxis;
out vec3 world,surface,fittedNormal;
out vec2 material,armUV;
flat out int metalFinish,cargoControlSurface;
void main(){
 vec2 uv=vec2((gl_VertexID<<1)&2,gl_VertexID&2);
 vec2 q=(uv-.5)*.15;world=sampleCenter+(sampleAxis==0?vec3(0.,q.x,q.y):sampleAxis==1?vec3(q.x,0.,q.y):vec3(q,0.));surface=sampleColor;
 material=vec2(.82,sampleTag);fittedNormal=vec3(0.);armUV=vec2(0.);
 metalFinish=0;cargoControlSurface=0;gl_Position=vec4(uv*2.-1.,0.,1.);
}''')
program={}
for label in ('material',):
 p=G.glCreateProgram();G.glAttachShader(p,vert);G.glAttachShader(p,shader(0x8b30,(root/(label+'.frag')).read_bytes()))
 G.glLinkProgram(p);check('Program',p,0x8b82);program[label]=p
def draw(label,cam,item,tag,mask,lens=0):
 p=program[label];G.glUseProgram(p);G.glViewport(0,0,W,H)
 uni=lambda x:G.glGetUniformLocation(p,x.encode())
 for name,v in [('sunMap',1),('surfaceTile',0),('eva',1),('rackLightMask',mask),('routeLens',lens),('sampleAxis',item['axis'])]:
  G.glUniform1i(uni(name),v)
 for name,v in [('eye',cam['eye']),('sampleColor',item['color']),('sampleCenter',item['center'])]:
  G.glUniform3f(uni(name),*v)
 G.glUniform1f(uni('sampleTag'),tag);G.glDrawArrays(4,0,3)
 out=np.empty((H,W,4),np.uint8);G.glReadPixels(0,0,W,H,0x1908,0x1401,f.from_buffer(out))
 assert not G.glGetError()
 return out[:,:,:3].copy()
def y(sample):
 return float(np.mean(sample@np.array([.2126,.7152,.0722])))
for sight,frame in rows.items():
 cam=frame['camera'];p=frame['palette']
 before={k:draw('material',cam,{**v,'color':v['before']},v['tag'],15) for k,v in p.items()}
 after={k:draw('material',cam,{**v,'color':v['after']},v['tag'],15) for k,v in p.items()}
 for k in ('shell','vent','lamp'):
  assert np.array_equal(before[k],after[k]),k
 contrast=lambda a:abs(y(a['tray'])-y(a['shell']))
 delta=contrast(after)-contrast(before)
 print(sight,'distance',round(cam['dist'],2),'Y shell',round(y(before['shell']),2),'Y tray',round(y(before['tray']),2),round(y(after['tray']),2),'gap',round(contrast(before),2),round(contrast(after),2),'vent gap',round(abs(y(before['tray'])-y(before['vent'])),2),round(abs(y(after['tray'])-y(after['vent'])),2))
 if cam['id']==218:
  assert delta>5,'Relay tray/shell contrast did not improve'
  assert np.mean(after['tray']>=255)<=np.mean(before['tray']>=255)
  assert abs(y(after['tray'])-y(after['vent']))>=abs(y(before['tray'])-y(before['vent']))
 else:assert np.array_equal(before['tray'],after['tray'])
 Image.fromarray(np.concatenate([np.concatenate([a[k] for k in p],axis=1) for a in [before,after]],axis=0)).save(root/(sight+'-material.png'))
