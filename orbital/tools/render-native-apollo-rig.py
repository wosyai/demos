"""Exercise the exact production Apollo shaders with WOSY-generated joint palettes."""
from pathlib import Path
import json
import sys

art, motion, output = map(Path, sys.argv[1:4])
driver = Path(__file__).with_name("render-rack-material-proof.py").read_text().split("root,atlas=map", 1)[0]
driver = driver.replace("W=H=32", "W,H=340,420").replace("0x3022,8,0x3038", "0x3022,8,0x3025,24,0x3038")
driver = driver.replace("void glUniform3f", """void glGenBuffers(I,U*);void glBindBuffer(U,U);void glBufferData(U,long,const void*,U);
void glBindBufferBase(U,U,U);U glGetUniformBlockIndex(U,const char*);void glUniformBlockBinding(U,U,U);
void glVertexAttribPointer(U,I,U,unsigned char,I,const void*);void glEnableVertexAttribArray(U);
void glDrawElements(U,I,U,const void*);void glClearColor(float,float,float,float);void glClear(U);void glEnable(U);
void glUniform2f(I,float,float);void glUniform3f""")
exec(driver)
shaders=Path(__file__).resolve().parents[1]/"web/shaders"
program=G.glCreateProgram()
for part, kind in (("vertex",0x8b31),("fragment",0x8b30)):
    G.glAttachShader(program, shader(kind,(shaders/f"apollo-weighted-{part}.glsl").read_bytes()))
G.glLinkProgram(program)
check("Program",program,0x8b82)
G.glUseProgram(program)
loc=lambda name:G.glGetUniformLocation(program,name.encode())
assert min(loc(k) for k in ("eye","cameraRight","cameraUp","cameraForward","optics","depthClip","albedo","sunDirection","firstPerson")) >= 0
buffers=f.new("U[3]"); G.glGenBuffers(3,buffers)
vertices=np.fromfile(art/"apollo-body.vertices",dtype="<f4")
indices=np.fromfile(art/"apollo-body.indices",dtype="<u2")
assert (vertices.size,indices.size)==(19272*21,81636)
for target, buffer, data in ((34962,buffers[0],vertices),(34963,buffers[1],indices)):
    G.glBindBuffer(target,buffer)
    G.glBufferData(target,data.nbytes,f.from_buffer(data),35044)
for loc_id, size, offset in ((0,3,0),(1,3,12),(2,2,24),(3,4,32),(4,4,48),(5,4,64),(6,1,80)):
    G.glEnableVertexAttribArray(loc_id)
    G.glVertexAttribPointer(loc_id,size,5126,0,84,f.cast("void*",offset))
block=G.glGetUniformBlockIndex(program,b"ApolloJoints")
assert block<4294967295
G.glUniformBlockBinding(program,block,3)
G.glBindBufferBase(35345,3,buffers[2])
atlas=np.ascontiguousarray(np.array(Image.open(art/"apollo-body-atlas.webp").convert("RGBA")))
tex=f.new("U*");G.glGenTextures(1,tex)
G.glActiveTexture(33984);G.glBindTexture(3553,tex[0])
G.glTexImage2D(3553,0,6408,atlas.shape[1],atlas.shape[0],0,6408,5121,f.from_buffer(atlas))
G.glTexParameteri(3553,10240,9729);G.glTexParameteri(3553,10241,9729)
G.glUniform1i(loc("albedo"),0);G.glUniform1f(loc("firstPerson"),0.)
G.glUniform2f(loc("optics"),2.9,2.348)
G.glUniform2f(loc("depthClip"),1.00002,.05)
G.glEnable(2929);G.glViewport(0,0,W,H)
sheet=Image.new("RGB",(3*W,H))
tiles=[]
for i,row in enumerate(json.loads((motion/"native-motion.json").read_text())):
    points=np.fromfile(motion/(row["name"]+".f32"),dtype="<f4")
    assert points.size==1424 and np.isfinite(points).all()
    G.glBindBuffer(35345,buffers[2])
    G.glBufferData(35345,points.nbytes,f.from_buffer(points),35048)
    yaw,pitch=row["angles"]; sy,cy=np.sin(yaw),np.cos(yaw);sp,cp=np.sin(pitch),np.cos(pitch)
    body_forward=np.array((sy*cp,sp,-cy*cp))
    body_right=np.array((cy,0,sy));body_up=np.array((-sy*sp,cp,cy*sp))
    head=np.array(row["origin"])
    eye=head-1.70*body_right+.27*body_up+3.8*body_forward
    look=head-.72*body_up+.04*body_forward-eye;look/=np.linalg.norm(look)
    right=np.cross(look,body_up);right/=np.linalg.norm(right)
    up=np.cross(right,look)
    sun=-.45*body_right+.76*body_up+.48*body_forward
    for name,v in (("eye",eye),("cameraRight",right),("cameraUp",up),("cameraForward",look),("sunDirection",sun)):
        G.glUniform3f(loc(name),*v)
    G.glClearColor(.014,.023,.038,1);G.glClear(16640)
    G.glDrawElements(4,indices.size,5123,f.NULL)
    rgba=np.empty((H,W,4),dtype=np.uint8)
    G.glReadPixels(0,0,W,H,6408,5121,f.from_buffer(rgba))
    assert not G.glGetError()
    rgb=rgba[::-1,:,:3].copy()
    assert (rgb.max(axis=-1)>35).mean()>.07,"original suit occupies a visible portion of frame"
    sheet.paste(Image.fromarray(rgb),(i*W,0));tiles.append(rgb)
for a,b in zip(tiles,tiles[1:]):
    assert (np.max(np.abs(a.astype(int)-b.astype(int)),axis=-1)>14).mean()>.009,"pose visibly changes"
sheet.save(output)
driver_origin = "reference palettes, not native WOSY qualification" if "--reference" in sys.argv else "native WOSY palettes"
print(f"PASS exact weighted shaders draw three visibly distinct original-Apollo poses in Linux EGL ({driver_origin})")
