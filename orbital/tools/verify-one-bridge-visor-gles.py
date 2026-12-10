"""Render the exact authored in-flight visor shaders outside a browser."""
from hashlib import sha256
from pathlib import Path
import re
import sys

site = Path(sys.argv[1]).resolve(strict=True)
html = (site / "index.html").read_text()
assert '<meta id="wosy-one-bridge-flight-visor" content="pinned">' in html
bytes_ = []
for stage, ordinal in (("vertex", 1), ("fragment", 2)):
    key = f"web/shaders/visor-holograph-thin-{stage}-{ordinal}.glsl"
    row = re.search(r'<meta id="' + re.escape(key) + r'" data-wosy-resource="\./([^"/]+)">', html)
    assert row, f"Missing pinned in-flight visor shader: {key}"
    payload = (site / row[1]).read_bytes()
    assert row[1] == f"orbital-flight-visor-{stage}.{sha256(payload).hexdigest()[:16]}.glsl"
    assert payload == (Path(__file__).resolve().parents[1] / key).read_bytes()
    bytes_.append(payload)

driver = Path(__file__).with_name("render-rack-material-proof.py").read_text().split("root,atlas=map", 1)[0]
driver = driver.replace("W=H=32", "W,H=1280,844")
driver = driver.replace("void glUniform3f", """
void glUniform2f(I,float,float);void glUniform4fv(I,I,const float*);void glUniform1fv(I,I,const float*);
void glClearColor(float,float,float,float);void glClear(U);
void glUniform3f""")
exec(driver)

program = G.glCreateProgram()
for stage, payload in zip((0x8b31, 0x8b30), bytes_, strict=True):
    G.glAttachShader(program, shader(stage, payload))
G.glLinkProgram(program)
check("Program", program, 0x8b82)
G.glUseProgram(program)
uniform = lambda name: G.glGetUniformLocation(program, name.encode())

# Deliberately distinct values by tile, at the dimensions of the WOSY atlas.
# This checks the shader's geometry and sampling, not font or game state.
atlas = np.zeros((448, 512, 4), dtype=np.uint8)
atlas[:224] = (65, 217, 200, 255)
atlas[224:348] = (84, 135, 221, 255)
atlas[352:442] = (251, 168, 85, 255)
texture = f.new("U*")
G.glGenTextures(1, texture)
G.glActiveTexture(33984)
G.glBindTexture(3553, texture[0])
G.glTexImage2D(3553, 0, 6408, 512, 448, 0, 6408, 5121, f.from_buffer(atlas))
G.glTexParameteri(3553, 10240, 9728)
G.glTexParameteri(3553, 10241, 9728)
G.glUniform1i(uniform("visorInk"), 0)
G.glUniform1f(uniform("inkReveal"), 1.0)
uv = f.new("float[]", [
    2/512, 2/448, 510/512, 222/448, 2/512, 226/448, 510/512, 346/448,
    2/512, 354/448, 510/512, 440/448, *([0.0] * 12),
])
G.glUniform4fv(uniform("texCoords[0]"), 6, uv)
G.glUniform1fv(uniform("motion[0]"), 6, f.new("float[]", [0.0] * 6))

def render(width, height, flat):
    zones = [
        20, 28, width * .63, 115, width * .36, height - 112, width * .58, 68,
        width * .28, height * .56, width * .45, 52, *([-1024, -1024, 1, 1] * 3),
    ]
    G.glUniform4fv(uniform("zones[0]"), 6, f.new("float[]", zones))
    G.glViewport(0, 0, width, height)
    G.glUniform2f(uniform("viewport"), width, height)
    G.glUniform1i(uniform("detached"), int(flat))
    G.glClearColor(0, 0, 0, 0)
    G.glClear(0x4000)
    G.glDrawArrays(4, 0, 216)
    pixels = np.empty((height, width, 4), dtype=np.uint8)
    G.glReadPixels(0, 0, width, height, 0x1908, 0x1401, f.from_buffer(pixels))
    assert not G.glGetError()
    return pixels[::-1]

for width, height in ((390, 844), (1280, 720)):
    curved = render(width, height, False)
    detached = render(width, height, True)
    for pigment in ((65, 217, 200), (84, 135, 221), (251, 168, 85)):
        assert (curved[:, :, :3] == pigment).all(axis=2).sum() > 900
    assert not curved[:8, :, :3].any(), "visor leaks over an untouched safe strip"
    assert np.count_nonzero(np.any(curved[:, :, :3] != detached[:, :, :3], axis=2)) > 120, "must distinguish curved and detached projections"
    print(f"PASS exact in-flight visor GLSL renders three curved tiles in EGL at {width}×{height}")
