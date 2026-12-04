"""Exercise the actual Solar shadow function on a fixed synthetic depth edge in EGL."""
import os,re,sys
from pathlib import Path
import numpy as np
from cffi import FFI
os.environ.setdefault("EGL_PLATFORM","surfaceless")
f=FFI()
f.cdef("""
typedef void* P; typedef unsigned int U; typedef int I;
P eglGetDisplay(P); U eglInitialize(P,I*,I*); U eglBindAPI(U); U eglChooseConfig(P,const I*,P*,I,I*);
P eglCreatePbufferSurface(P,P,const I*); P eglCreateContext(P,P,P,const I*); U eglMakeCurrent(P,P,P,P);
U glCreateShader(U); void glShaderSource(U,I,const char**,const I*); void glCompileShader(U);
void glGetShaderiv(U,U,I*); void glGetShaderInfoLog(U,I,I*,char*);
U glCreateProgram(void); void glAttachShader(U,U); void glLinkProgram(U); void glGetProgramiv(U,U,I*);
void glGetProgramInfoLog(U,I,I*,char*); void glUseProgram(U); I glGetUniformLocation(U,const char*);
void glUniform1i(I,I); void glUniform1f(I,float); void glGenTextures(I,U*); void glBindTexture(U,U);
void glTexParameteri(U,U,I); void glTexImage2D(U,I,I,I,I,I,U,U,const void*);
void glViewport(I,I,I,I); void glDrawArrays(U,I,I); void glReadPixels(I,I,I,I,U,U,void*); U glGetError(void);
""")
E=f.dlopen("libEGL.so.1"); GL=f.dlopen("libGLESv2.so.2"); N=f.NULL
ints=lambda *a:f.new("I[]",a)
W,H=256,64
d=E.eglGetDisplay(N)
assert E.eglInitialize(d,N,N) and E.eglBindAPI(0x30A0)
cfg=f.new("P *");count=f.new("I *")
assert E.eglChooseConfig(d,ints(0x3033,1,0x3040,0x40,0x3024,8,0x3023,8,0x3022,8,0x3038),cfg,1,count) and count[0]
s=E.eglCreatePbufferSurface(d,cfg[0],ints(0x3057,W,0x3056,H,0x3038))
c=E.eglCreateContext(d,cfg[0],N,ints(0x3098,3,0x3038))
assert s!=N and c!=N and E.eglMakeCurrent(d,s,s,c)
def validate(obj,kind,flag):
 ok=f.new("I *");getattr(GL,"glGet"+kind+"iv")(obj,flag,ok)
 if not ok[0]:
  b=f.new("char[]",16384);getattr(GL,"glGet"+kind+"InfoLog")(obj,16384,N,b)
  raise RuntimeError(f.string(b))
def shader(kind,src):
 s=GL.glCreateShader(kind);b=f.new("char[]",src.encode())
 GL.glShaderSource(s,1,f.new("char*[]",[b]),N);GL.glCompileShader(s);validate(s,"Shader",0x8B81);return s
vs=shader(0x8B31,"""#version 300 es
out vec2 uv;void main(){uv=vec2((gl_VertexID<<1)&2,gl_VertexID&2);gl_Position=vec4(uv*2.-1.,0.,1.);}
""")
def program(path):
 source=Path(path).read_text(encoding="utf8")
 code=source if str(path).endswith(".glsl") else re.search(r'const sunCompare=`(.*?)`;',source,re.S)[1]
 frag=shader(0x8B30,"""#version 300 es
precision highp float;
uniform highp sampler2DShadow sunMap;uniform int detailedShadow;uniform float renderFraction;
in vec2 uv;out vec4 color;
vec3 lightClip(vec3 p){return p;}
"""+code+"""
void main(){float shade=shadowAt(vec3((uv.x-.5)*.022,(uv.y-.5)*.10,0.),vec3(0.,0.,1.),.6);
color=vec4(shade,shade,shade,1.);}
""")
 p=GL.glCreateProgram();GL.glAttachShader(p,vs);GL.glAttachShader(p,frag);GL.glLinkProgram(p);validate(p,"Program",0x8B82);return p
def draw(p,detail,fraction):
 GL.glUseProgram(p)
 GL.glUniform1i(GL.glGetUniformLocation(p,b"sunMap"),0)
 GL.glUniform1i(GL.glGetUniformLocation(p,b"detailedShadow"),detail)
 GL.glUniform1f(GL.glGetUniformLocation(p,b"renderFraction"),fraction)
 GL.glViewport(0,0,W,H);GL.glDrawArrays(4,0,3)
 out=np.empty((H,W,4),dtype=np.uint8);GL.glReadPixels(0,0,W,H,0x1908,0x1401,f.from_buffer(out));assert GL.glGetError()==0
 return out
old,new=map(program,sys.argv[1:])
for size in (512,1024,1536):
 # A slanted depth edge makes filter displacement, not light direction, visible.
 xx,yy=np.meshgrid(np.arange(size),np.arange(size),indexing="xy")
 data=np.ascontiguousarray(np.where(xx+0.2*(yy-size/2)<size/2,0x33333333,0xcccccccc).astype(np.uint32))
 tex=f.new("U *");GL.glGenTextures(1,tex);GL.glBindTexture(0x0DE1,tex[0])
 for prop,val in ((0x2801,0x2601),(0x2800,0x2601),(0x2802,0x812F),(0x2803,0x812F),(0x884C,0x884E),(0x884D,0x0203)):
  GL.glTexParameteri(0x0DE1,prop,val)
 GL.glTexImage2D(0x0DE1,0,0x81A6,size,size,0,0x1902,0x1405,f.from_buffer(data))
 assert GL.glGetError()==0
 old_low=draw(old,0,.65);old_high=draw(old,0,1)
 new_low=draw(new,0,.65);new_high=draw(new,0,1)
 changed=int(np.count_nonzero(old_low[:,:,0]!=old_high[:,:,0]))
 assert changed>0
 assert np.array_equal(new_low,new_high)
 assert np.array_equal(old_low,new_low)
 assert np.array_equal(draw(old,1,1),draw(new,1,1))
 assert np.any(new_low[:,:,0]==0) and np.any(new_low[:,:,0]==255)
 print(f"{size}: old pixels changing with render quality={changed}/{W*H}; new=0; old low-quality reference and detailed mode byte-identical")
