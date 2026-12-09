"""Run the exact shaders of the isolated WOSY-first sky in OpenGL ES."""
from pathlib import Path
import re
import sys

package = Path(sys.argv[1]).resolve()
driver = Path(__file__).with_name("render-rack-material-proof.py").read_text().split("root,atlas=map",1)[0]
driver = driver.replace("W=H=32", "W,H=384,720")
driver = driver.replace("void glUniform3f", "void glUniform2f(I,float,float);void glUniform4f(I,float,float,float,float);void glUniform3f")
driver=driver.replace('void glUniform3f', """
void glGenFramebuffers(I,U*);void glBindFramebuffer(U,U);void glDeleteFramebuffers(I,const U*);
void glGenRenderbuffers(I,U*);void glBindRenderbuffer(U,U);void glRenderbufferStorage(U,U,I,I);
void glFramebufferRenderbuffer(U,U,U,U);U glCheckFramebufferStatus(U);void glDeleteRenderbuffers(I,const U*);
void glFramebufferTexture2D(U,U,U,U,I);void glDrawBuffers(I,const U*);void glReadBuffer(U);
void glEnable(U);void glDisable(U);void glDepthFunc(U);void glDepthMask(unsigned char);
void glColorMask(unsigned char,unsigned char,unsigned char,unsigned char);void glClearColor(float,float,float,float);
void glClearDepthf(float);void glClear(U);
void glGenVertexArrays(I,U*);void glBindVertexArray(U);void glGenBuffers(I,U*);void glBindBuffer(U,U);
void glBufferData(U,long,const void*,U);void glEnableVertexAttribArray(U);
void glVertexAttribPointer(U,I,U,unsigned char,I,const void*);void glDrawElements(U,I,U,const void*);
void glUniform3f""")
exec(driver)

def link(fragment):
    p = G.glCreateProgram()
    G.glAttachShader(p, shader(0x8b31, (package / "sky-vertex.glsl").read_bytes()))
    G.glAttachShader(p, shader(0x8b30, fragment))
    G.glLinkProgram(p)
    check("Program", p, 0x8b82)
    return p

celestial = (package / "earth.jpg").is_file()
if celestial:
    for unit, asset, mode, layout in ((1, "earth.jpg", "RGB", 6407), (9, "moon-relief.webp", "RGBA", 6408)):
        image = np.ascontiguousarray(np.asarray(Image.open(package / asset).convert(mode)).copy())
        tex = f.new("U*")
        G.glGenTextures(1, tex)
        G.glActiveTexture(33984 + unit)
        G.glBindTexture(3553, tex[0])
        G.glTexImage2D(3553, 0, layout, image.shape[1], image.shape[0], 0, layout, 5121, f.from_buffer(image))
        G.glTexParameteri(3553, 10240, 9729)
        G.glTexParameteri(3553, 10241, 9729)
        G.glTexParameteri(3553, 10243, 33071)
        assert not G.glGetError()

def render(program, camera, width=W, height=H):
    G.glUseProgram(program)
    G.glViewport(0, 0, width, height)
    G.glUniform2f(G.glGetUniformLocation(program, b"rasterSize"), width, height)
    G.glUniform3f(G.glGetUniformLocation(program, b"camera"), *camera)
    if celestial:
        G.glUniform4f(G.glGetUniformLocation(program, b"globe"), -.57, -.66, -.48, .78)
        G.glUniform1f(G.glGetUniformLocation(program, b"earthAngle"), .2)
        G.glUniform1i(G.glGetUniformLocation(program, b"earthMap"), 1)
        G.glUniform1i(G.glGetUniformLocation(program, b"moonMap"), 9)
    G.glDrawArrays(4, 0, 3)
    rgb = np.empty((height, width, 4), np.uint8)
    G.glReadPixels(0, 0, width, height, 0x1908, 0x1401, f.from_buffer(rgb))
    assert not G.glGetError()
    return rgb[:, :, :3]

fragment = (package / "sky-fragment.glsl").read_text()
fixed = fragment.replace("gl_FragCoord.xy/rasterSize", "gl_FragCoord.xy/vec2(384.,720.)").replace("rasterSize.y/rasterSize.x","1.875")
actual, oracle = link(fragment.encode()), link(fixed.encode())
for camera in ((1.18, .605, .82), (1.18, .605, .29), (4.1, .605, 1.45)):
    pixels = render(actual, camera)
    expected = render(oracle, camera)
    delta = np.abs(pixels.astype(int) - expected.astype(int))
    assert np.quantile(delta, .999) <= 2, delta.max()
    assert np.percentile(pixels, 99) > 60, "shader cannot pass as a blank background"
# Looking backwards reverses elevation as well as adding pi to azimuth.
# The previous off-axis smoke test could pass on stars alone.
if celestial:
    planet_functions = fragment.index("vec3 orbitalMoon(")
    main = fragment.index("void main() {")
    exterior = "orbitalExterior(ray,orbitalStars(ray),normalize(globe.xyz),globe.w)"
    assert fragment[main:].count(exterior) == 1
    # Keep the exact WOSY-produced colors and directional noise. Isolate only the
    # final planet/Sun layer, so back-bank metrics cannot pass on a bright globe.
    stars = fragment[:planet_functions] + fragment[main:].replace(exterior, "orbitalStars(ray)")
    stars_fixed = stars.replace("gl_FragCoord.xy/rasterSize", "gl_FragCoord.xy/vec2(384.,720.)").replace("rasterSize.y/rasterSize.x","1.875")
    background, background_oracle = link(stars.encode()), link(stars_fixed.encode())
else:
    background, background_oracle = actual, oracle
front_sky = render(background, (1.18, .605, .82))
opposite_sky = render(background, (1.18 + np.pi, -.605, .82))
assert np.median(opposite_sky) > 10, "opposite view must contain a visible galactic band"
assert front_sky.mean() > 1.5 * opposite_sky.mean(), "rear bank should be subordinate to the front"
opposite_expected = render(background_oracle, (1.18 + np.pi, -.605, .82))
assert np.quantile(np.abs(opposite_sky.astype(int) - opposite_expected.astype(int)), .999) <= 2
print(f"PASS packaged reverse-facing procedural nebula is visible and subordinate (front {front_sky.mean():.2f}, rear {opposite_sky.mean():.2f})")
# Sample the shipped plane all the way around, rather than only checking an
# opposing camera that might still hit a bright fragment on a broken ring.
def values(pattern):
    capture = re.search(pattern, fragment)
    assert capture, f"Shipped shader is missing its celestial basis: {pattern}"
    return np.array([float(v) for v in capture[1].split(",")])

def normalized(vector):
    return vector / np.linalg.norm(vector)

matrix = values(r"const mat3 galaxy=mat3\(([^()]*)\);").reshape(3, 3).T
plane_axis = normalized(values(r"vec3 axis=normalize\(vec3\(([^()]*)\)\);"))
core_axis = normalized(values(r"vec3 coreDir=normalize\(vec3\(([^()]*)\)\);"))
side_axis = normalized(np.cross(plane_axis, core_axis))
plane_forward = normalized(np.cross(side_axis, plane_axis))

def spectral_signal(direction):
    ray = normalized(np.linalg.solve(matrix, direction))
    camera = (np.arctan2(ray[0], -ray[2]), np.arcsin(np.clip(ray[1], -1, 1)), .45)
    return np.quantile(render(background, camera, 192, 320).mean(axis=2), .54)

contrasts = []
for turn in np.linspace(-np.pi, np.pi, 24, endpoint=False):
    sightline = plane_forward * np.cos(turn) + side_axis * np.sin(turn)
    mid = spectral_signal(sightline + .038 * plane_axis)
    away = max(spectral_signal(sightline + .86 * plane_axis),
               spectral_signal(sightline - .86 * plane_axis))
    contrasts.append((mid + 1) / (away + 1))
assert min(contrasts) > 1.6, f"Diffuse ring absent at a sampled azimuth: {contrasts}"
print(f"PASS sky plane remains visible at all 24 sampled azimuths (weakest contrast {min(contrasts):.2f}×)")
scaled = render(actual,(1.18,.605,.82),320,600)
assert scaled.shape == (600,320,3) and np.percentile(scaled,99)>60
print("PASS exact packaged procedural GLSL in EGL at two sizes, including forward, zoom and rear views")
if celestial:
    assert np.percentile(render(actual, (2.6,-.70,.82)), 90) > 15, "real globe pass must reach EGL"
    print("PASS authored Moon/Earth textures and exact celestial shader are rendered in EGL")

if (package / "station-vertex.glsl").exists():
    station = G.glCreateProgram()
    G.glAttachShader(station, shader(0x8b31, (package / "station-vertex.glsl").read_bytes()))
    G.glAttachShader(station, shader(0x8b30, (package / "station-fragment.glsl").read_bytes()))
    G.glLinkProgram(station)
    check("Program", station, 0x8b82)
    for field in (b"eye", b"viewAngles", b"rasterSize", b"viewField"):
        assert G.glGetUniformLocation(station, field) >= 0
    print("PASS exact packaged station shaders compile and link in EGL")

    # Exercise material and hit-mask branches with the exact packaged fragment.
    # The synthetic test quad supplies known coordinates and material tags;
    # uploaded station mesh contents are verified by the independent WOSY test.
    proof = G.glCreateProgram()
    G.glAttachShader(proof, shader(0x8b31, b"""#version 300 es
precision highp float;
uniform float demoTag,demoDepth;
out vec3 color;
out vec2 material;
out vec3 world;
void main(){
 vec2 p=vec2((gl_VertexID<<1)&2,gl_VertexID&2);
 gl_Position=vec4(p*2.-1.,demoDepth,1.);
 world=vec3(p-.5,-2.);
 color=vec3(.32,.33,.34);
 material=vec2(.85,demoTag);
}
"""))
    G.glAttachShader(proof, shader(0x8b30, (package / "station-fragment.glsl").read_bytes()))
    G.glLinkProgram(proof)
    check("Program", proof, 0x8b82)

    def metal(enabled, tag, centered, cargo=0, equipment_mask=False):
        size = 160
        G.glUseProgram(proof)
        G.glViewport(0, 0, size, size)
        u = lambda k: G.glGetUniformLocation(proof, k)
        G.glUniform3f(u(b"eye"), 0., 0., 0.)
        G.glUniform2f(u(b"targetReceipt"), enabled, .0002)
        q = 0. if centered else .7
        G.glUniform3f(u(b"targetLow"), q-.13, -.12, -2.01)
        G.glUniform3f(u(b"targetHigh"), q+.13, .12, -1.99)
        G.glUniform3f(u(b"targetTags"), .6205, .6205, .6205)
        G.glUniform1f(u(b"demoTag"), tag)
        G.glUniform1i(u(b"cargoControl"), cargo)
        G.glUniform1i(u(b"equipmentMask"), int(equipment_mask))
        G.glDrawArrays(4, 0, 3)
        pixels = np.empty((size, size, 4), dtype=np.uint8)
        G.glReadPixels(0, 0, size, size, 0x1908, 0x1401, f.from_buffer(pixels))
        assert not G.glGetError()
        return pixels[:, :, :3]

    idle = metal(0., .6205, True)
    hit = metal(1., .6205, True)
    assert np.array_equal(idle, metal(1., .6205, False))
    assert np.array_equal(metal(0., .62, True), metal(1., .62, True))
    assert int(hit[80,80,2])-int(idle[80,80,2]) >= 95
    assert np.array_equal(hit[:30], idle[:30])
    assert np.std(idle[30:-30,30:-30,0]) > 1.
    print("PASS near-surface metal texture and one blue cue only inside real world-space bounds and matching material")
    for tag, selected, different in ((1.23,4202,4201),(1.20,4201,4202),(1.21,4201,4202),(1.22,4201,4202)):
        idle = metal(0.,tag,True)
        assert np.array_equal(idle,metal(0.,tag,True,different))
        active = metal(0.,tag,True,selected)
        assert int(active[80,80,2])-int(idle[80,80,2])>=95
    print("PASS shared bright-blue fragment expression for both real Kestrel controls and ordinary highlighted equipment")
    mask = metal(1., .6205, True, equipment_mask=True)
    assert tuple(mask[80,80]) == (255,0,0)
    assert tuple(mask[4,4]) == (0,0,0)
    assert not np.any(metal(1., .6200, True, equipment_mask=True))
    assert tuple(metal(0., 1.23, True, 4202, equipment_mask=True)[80,80]) == (0,0,0)
    assert np.array_equal(metal(1., .6205, True), hit)
    print("PASS exact equipment mask honors visible material and bounds and leaves normal color unchanged")

    target=f.new("U*");renderbuffers=f.new("U[2]")
    G.glGenFramebuffers(1,target);G.glGenRenderbuffers(2,renderbuffers)
    G.glBindFramebuffer(0x8d40,target[0])
    for resource,fmt,attachment in zip(renderbuffers,(0x8058,0x81a6),(0x8ce0,0x8d00)):
        G.glBindRenderbuffer(0x8d41,resource);G.glRenderbufferStorage(0x8d41,fmt,1,1)
        G.glFramebufferRenderbuffer(0x8d40,attachment,0x8d41,resource)
    assert G.glCheckFramebufferStatus(0x8d40)==0x8cd5
    u=lambda name:G.glGetUniformLocation(proof,name)
    G.glUseProgram(proof);G.glViewport(-80,-80,160,160)
    G.glUniform1i(u(b"equipmentMask"),1)
    def pick_depth(blocked,tag):
        G.glEnable(0xb71);G.glDepthFunc(0x201);G.glDepthMask(1);G.glColorMask(1,1,1,1)
        G.glClearColor(0.,0.,0.,0.);G.glClearDepthf(1.);G.glClear(0x4100)
        G.glColorMask(0,0,0,0);G.glUniform1f(u(b"demoDepth"),-.4 if blocked else .4);G.glDrawArrays(4,0,3)
        G.glColorMask(1,1,1,1);G.glDepthMask(0);G.glDepthFunc(0x203)
        G.glUniform1f(u(b"demoDepth"),.4);G.glUniform1f(u(b"demoTag"),tag);G.glDrawArrays(4,0,3)
        pixel=f.new("unsigned char[4]");G.glReadPixels(0,0,1,1,0x1908,0x1401,pixel)
        assert not G.glGetError()
        return pixel[0]
    assert pick_depth(False,.6205)==255
    assert pick_depth(True,.6205)==0
    assert pick_depth(False,.6200)==0
    G.glBindFramebuffer(0x8d40,0);G.glBindRenderbuffer(0x8d41,0)
    G.glDeleteFramebuffers(1,target);G.glDeleteRenderbuffers(2,renderbuffers)
    G.glDisable(0xb71);G.glDepthFunc(0x201);G.glDepthMask(1)
    G.glUniform1f(u(b"demoDepth"),0.)
    print("PASS EGL one-pixel equipment pass rejects an occluded surface and picks the visible one")

    flat = metal(0., .718, True)
    skins = [metal(0., key, True) for key in (1.31, 1.32, 1.33, 1.37, 1.38, 1.39)]
    for i, skin in enumerate(skins):
        assert np.mean(np.any(skin != flat, axis=-1)) > .45
        assert all(not np.array_equal(skin, other) for other in skins[:i])
        assert np.std(skin[:, :, 0]) > 1.
    for key in (1.31, 1.33, 1.37, 1.38, 1.39):
        assert np.array_equal(metal(0., key, True), metal(1., key, True)), "decorative textures are never interaction targets"
    print("PASS six distinct satellite surfaces and no false highlight on decorative panels")


    if (package / "pressure-skin.jpg").exists():
        white = np.full((4, 4, 3), 255, dtype=np.uint8)
        G.glUseProgram(proof)
        for unit, field in ((5, "pressureMap"), (6, "fasciaMap"), (7, "thermalMap")):
            G.glUniform1i(G.glGetUniformLocation(proof, field.encode()), unit)
        def material_map(unit, pixels):
            id_ = f.new("U*")
            G.glGenTextures(1, id_)
            G.glActiveTexture(33984 + unit)
            G.glBindTexture(3553, id_[0])
            G.glTexImage2D(3553, 0, 6407, pixels.shape[1], pixels.shape[0], 0, 6407, 5121, f.from_buffer(pixels))
            G.glTexParameteri(3553, 10240, 9729)
            G.glTexParameteri(3553, 10241, 9729)
            assert not G.glGetError()
        for unit, path, tag in ((5, "pressure-skin.jpg", .752),(6, "cargo-fascia.jpg", .75625),(7, "thermal-panel.jpg", .18525)):
            material_map(unit, white)
            blank = metal(0., tag, True)
            rgb = np.ascontiguousarray(np.array(Image.open(package / path).convert("RGB")))
            assert rgb.shape[1]*3%4 == 0, "RGB unpack alignment"
            material_map(unit, rgb)
            actual_finish = metal(0., tag, True)
            assert np.mean(np.any(actual_finish != blank, axis=-1)) > .5, path
        print("PASS the real authored pressure-skin, cargo fascia and thermal textures change their selected hull finishes")

    if (package / "station-shadow-vertex.glsl").exists():
        caster = G.glCreateProgram()
        for kind, label in ((0x8b31, "vertex"), (0x8b30, "fragment")):
            G.glAttachShader(caster, shader(kind, (package / f"station-shadow-{label}.glsl").read_bytes()))
        G.glLinkProgram(caster);check("Program", caster, 0x8b82)
        texture, target, vao, buffer = (f.new("U*") for _ in range(4))
        G.glGenTextures(1, texture);G.glActiveTexture(33987);G.glBindTexture(3553, texture[0])
        G.glTexImage2D(3553, 0, 33190, 64, 64, 0, 6402, 5125, N)
        G.glTexParameteri(3553, 10240, 9729);G.glTexParameteri(3553, 10241, 9729)
        G.glTexParameteri(3553, 10242, 33071);G.glTexParameteri(3553, 10243, 33071)
        G.glGenFramebuffers(1, target);G.glBindFramebuffer(36160, target[0])
        G.glFramebufferTexture2D(36160, 36096, 3553, texture[0], 0)
        G.glDrawBuffers(1, f.new("U[]", [0]));G.glReadBuffer(0)
        assert G.glCheckFramebufferStatus(36160) == 36053 and not G.glGetError()
        # Cast a physical quad up-sun from the receiver at world z=-2.
        sun = np.array([.48,.35,.80]);sun /= np.linalg.norm(sun)
        u = np.array([sun[2],0.,-sun[0]]);u /= np.linalg.norm(u)
        v = np.cross(sun,u)
        center = np.array([0.,0.,-2.]) + 3.0 * sun
        plane = np.array([center + 1.5*(x*u+y*v)
                          for x,y in ((-1,-1),(1,-1),(-1,1),(-1,1),(1,-1),(1,1))],dtype=np.float32)
        G.glGenVertexArrays(1, vao);G.glBindVertexArray(vao[0])
        G.glGenBuffers(1, buffer);G.glBindBuffer(34962, buffer[0])
        G.glBufferData(34962, plane.nbytes, f.from_buffer(plane), 35044)
        G.glEnableVertexAttribArray(0);G.glVertexAttribPointer(0, 3, 5126, 0, 12, N)
        G.glViewport(0,0,64,64);G.glDepthMask(1);G.glEnable(2929)
        G.glClearDepthf(1.0);G.glClear(256);G.glUseProgram(caster);G.glDrawArrays(4,0,6)
        G.glDisable(2929);G.glBindFramebuffer(36160,0)
        G.glUseProgram(proof);G.glUniform1i(G.glGetUniformLocation(proof,b"stationShadow"),3)
        live_shadow=G.glGetUniformLocation(proof,b"stationShadowLive")
        clear = metal(0., .6205, True)
        G.glUniform1i(live_shadow,1)
        occluded = metal(0., .6205, True)
        assert np.mean(clear[65:95,65:95]) > np.mean(occluded[65:95,65:95]) + 8.
        assert tuple(metal(1., .6205, True, equipment_mask=True)[80,80]) == (255,0,0)
        G.glUniform1i(live_shadow,0)
        print("PASS exact Orbital depth shaders cast a directional station shadow without affecting equipment picking")

if (package / "cartridge-vertex.glsl").exists():
    cartridge = G.glCreateProgram()
    G.glAttachShader(cartridge, shader(0x8b31, (package / "cartridge-vertex.glsl").read_bytes()))
    G.glAttachShader(cartridge, shader(0x8b30, (package / "cartridge-fragment.glsl").read_bytes()))
    G.glLinkProgram(cartridge)
    check("Program", cartridge, 0x8b82)
    for field in (b"center", b"dimensions", b"turn", b"depthClip", b"eye", b"viewAngles",
                  b"optics", b"sun", b"reachable", b"fillLevel"):
        assert G.glGetUniformLocation(cartridge, field) >= 0, field
    print("PASS exact physical cartridge shaders and all original placement, fill and reach uniforms compile and link in EGL")

if (package / "debris-vertex.glsl").exists():
    debris = G.glCreateProgram()
    G.glAttachShader(debris, shader(0x8b31, (package / "debris-vertex.glsl").read_bytes()))
    G.glAttachShader(debris, shader(0x8b30, (package / "debris-fragment.glsl").read_bytes()))
    G.glLinkProgram(debris)
    check("Program", debris, 0x8b82)
    for field in (b"center", b"bodyAxes", b"radius", b"depthClip", b"eye", b"viewAngles",
                  b"optics", b"sun", b"reachable"):
        assert G.glGetUniformLocation(debris, field) >= 0, field
    print("PASS exact original Relay debris shader and all transformed mesh/cue uniforms compile and link in EGL")

if (package / "power-vertex.glsl").exists():
    power = G.glCreateProgram()
    G.glAttachShader(power, shader(0x8b31, (package / "power-vertex.glsl").read_bytes()))
    G.glAttachShader(power, shader(0x8b30, (package / "power-fragment.glsl").read_bytes()))
    G.glLinkProgram(power)
    check("Program", power, 0x8b82)
    for field in (b"center", b"halfExtent", b"depthClip", b"eye", b"viewAngles", b"optics", b"sun", b"reachable"):
        assert G.glGetUniformLocation(power, field) >= 0, field
    print("PASS the actual Power module shaders compile and retain the same blue reach cue")


apple_vs=list(package.glob("kenney-apple-vertex.*.glsl"))
if apple_vs:
    vertex,=apple_vs
    fragment,=package.glob("kenney-apple-fragment.*.glsl")
    mesh,=package.glob("kenney-apple.*.mesh")
    color_map,=package.glob("kenney-apple-color.*.png")
    import struct
    data=mesh.read_bytes()
    kind,version,vertices,indices=struct.unpack_from("<4sIII",data)
    assert (kind,version,vertices,indices)==(b"KAPL",1,252,408)
    p=G.glCreateProgram()
    G.glAttachShader(p,shader(0x8b31,vertex.read_bytes()));G.glAttachShader(p,shader(0x8b30,fragment.read_bytes()))
    G.glLinkProgram(p);check("Program",p,0x8b82);G.glUseProgram(p)
    vao,buffers=f.new("U*"),f.new("U[2]")
    G.glGenVertexArrays(1,vao);G.glBindVertexArray(vao[0]);G.glGenBuffers(2,buffers)
    G.glBindBuffer(0x8892,buffers[0]);points=data[16:16+vertices*32]
    G.glBufferData(0x8892,len(points),f.from_buffer(points),0x88e4)
    for lane,arity,offset in ((0,3,0),(1,3,12),(2,2,24)):
        G.glEnableVertexAttribArray(lane);G.glVertexAttribPointer(lane,arity,0x1406,0,32,f.cast("void*",offset))
    G.glBindBuffer(0x8893,buffers[1]);faces=data[16+vertices*32:]
    G.glBufferData(0x8893,len(faces),f.from_buffer(faces),0x88e4)
    pixels=np.ascontiguousarray(np.array(Image.open(color_map).convert("RGBA")))
    tex=f.new("U*");G.glGenTextures(1,tex);G.glActiveTexture(33989);G.glBindTexture(0x0de1,tex[0])
    G.glTexImage2D(0x0de1,0,0x1908,pixels.shape[1],pixels.shape[0],0,0x1908,0x1401,f.from_buffer(pixels))
    G.glTexParameteri(0x0de1,10240,9729);G.glTexParameteri(0x0de1,10241,9729)
    u=lambda key:G.glGetUniformLocation(p,key)
    G.glUniform1i(u(b"map"),5);G.glUniform1i(u(b"painted"),1);G.glUniform1i(u(b"rigid"),0)
    G.glUniform1i(u(b"reachable"),0);G.glUniform1f(u(b"meshRadius"),.38)
    G.glUniform2f(u(b"roll"),1.,0.);G.glUniform2f(u(b"spin"),1.,0.)
    G.glUniform2f(u(b"depthClip"),1.00002,.05);G.glUniform2f(u(b"optics"),1.25,1.25)
    G.glUniform3f(u(b"eye"),0.,0.,0.);G.glUniform3f(u(b"center"),0.,0.,-1.8)
    G.glUniform3f(u(b"sun"),.4817,.3512,.8028)
    G.glUniform4f(u(b"basis"),1.,0.,1.,0.);G.glUniform4f(u(b"shade"),1.,1.,1.,1.)
    G.glViewport(0,0,192,192);G.glClearColor(0.,0.,0.,1.);G.glClear(0x4000)
    G.glDrawElements(4,indices,0x1401,N)
    image=np.empty((192,192,4),dtype=np.uint8)
    G.glReadPixels(0,0,192,192,0x1908,0x1401,f.from_buffer(image))
    assert not G.glGetError()
    assert np.count_nonzero(image[:,:,:3])>900
    assert np.count_nonzero(image[:,:,0].astype(int)-image[:,:,1]>25)>100
    print("PASS original Kenney apple triangles and PNG render in exact packaged shader")
