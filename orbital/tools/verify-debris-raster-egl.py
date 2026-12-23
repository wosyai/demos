"""QA only: feed the WOSY-decoded spans to the actual composed GLSL pair.
The camera and lighting are fixed test uniforms, not game state or a browser.
"""
import base64
import json
import math
import sys
from pathlib import Path

if not __debug__:
    raise RuntimeError("Raster verification needs assertions enabled")
inputs = json.load(sys.stdin)
setup = Path(__file__).with_name("render-rack-material-proof.py").read_text().split("root,atlas=map", 1)[0]
exec(setup.replace("W=H=32", "W=H=128"))
f.cdef("""
void glGenVertexArrays(I,U*);void glBindVertexArray(U);void glGenBuffers(I,U*);
void glBindBuffer(U,U);void glBufferData(U,long,const void*,U);void glEnableVertexAttribArray(U);
void glVertexAttribPointer(U,I,U,unsigned char,I,const void*);void glDrawElements(U,I,U,const void*);
void glUniform2f(I,float,float);void glUniform4f(I,float,float,float,float);
void glUniformMatrix3fv(I,I,unsigned char,const float*);void glClear(U);void glClearColor(float,float,float,float);
""")
program = G.glCreateProgram()
for kind, name in ((0x8b31,"vertex"), (0x8b30,"fragment")):
    G.glAttachShader(program, shader(kind,inputs[name].encode()))
G.glLinkProgram(program)
check("Program",program,0x8b82)
G.glUseProgram(program)
u = {key:G.glGetUniformLocation(program,key.encode()) for key in
     ("center","bodyAxes","radius","depthClip","eye","basis","optics","roll","sun","reachable")}
assert min(u.values()) >= 0, u
G.glUniform3f(u["center"],0,0,-3); G.glUniform1f(u["radius"],1)
G.glUniform2f(u["depthClip"],1.01,.2); G.glUniform3f(u["eye"],0,0,0)
G.glUniform4f(u["basis"],1,0,1,0); G.glUniform2f(u["optics"],2.5,2.5)
G.glUniform2f(u["roll"],1,0); G.glUniform3f(u["sun"],0,.6,.8)
vao = f.new("U*"); buffers = f.new("U[2]")
G.glGenVertexArrays(1,vao); G.glBindVertexArray(vao[0])
G.glGenBuffers(2,buffers); G.glBindBuffer(34962,buffers[0]); G.glBindBuffer(34963,buffers[1])
for lane in range(3):
    G.glEnableVertexAttribArray(lane)
    G.glVertexAttribPointer(lane,3,5126,0,36,f.cast("void*",12*lane))
G.glViewport(0,0,W,H); G.glClearColor(0,0,0,0)

def archive(rows):
    draws = {}
    for id_,vertex64,index64 in rows:
        vertices,indices = (base64.b64decode(x,validate=True) for x in (vertex64,index64))
        assert len(vertices)%36 == len(indices)%6 == 0
        G.glBufferData(34962,len(vertices),f.from_buffer(vertices),35044)
        G.glBufferData(34963,len(indices),f.from_buffer(indices),35044)
        for angle in (0.,.74):
            c,s = math.cos(angle),math.sin(angle)
            G.glUniformMatrix3fv(u["bodyAxes"],1,0,f.new("float[]",[c,0,-s,0,1,0,s,0,c]))
            for reach in (0,1):
                G.glUniform1i(u["reachable"],reach); G.glClear(16384)
                G.glDrawElements(4,len(indices)//2,5123,N)
                pixels = np.empty((H,W,4),np.uint8)
                G.glReadPixels(0,0,W,H,6408,5121,f.from_buffer(pixels))
                assert G.glGetError() == 0
                mask = np.any(pixels[:,:,:3]!=0,axis=2)
                assert 20 < mask.sum() < W*H, (id_,angle,reach)
                draws[id_,angle,reach] = pixels
            dim,lit = draws[id_,angle,0],draws[id_,angle,1]
            assert np.array_equal(np.any(dim[:,:,:3],axis=2),np.any(lit[:,:,:3],axis=2))
            assert np.any(dim!=lit)
    return draws

old,new = map(archive,inputs["archives"])
for key,image in old.items():
    different = np.any(image!=new[key],axis=2).sum()
    assert (different > 0) == (key[0] == 1), (key,different)
    if key[0] == 1:
        silhouette = np.count_nonzero(np.any(image[:,:,:3],axis=2) != np.any(new[key][:,:,:3],axis=2))
        assert silhouette > 20, (key,silhouette)
        print(f"replacement yaw={key[1]} reachable={key[2]}: {different} changed pixels, {silhouette} silhouette")
print("PASS: 56 offscreen indexed draws; six unchanged meshes pixel-identical in four conditions each; replacement changed all four.")
