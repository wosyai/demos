"""Draw the packaged boot visor using real Menu WASM vertex data on EGL/GLES."""
import re
import sys
from pathlib import Path

site, mesh = map(Path, sys.argv[1:3])
html = (site / "index.html").read_text()
source = Path(__file__).with_name("render-rack-material-proof.py").read_text().split("root,atlas=map", 1)[0]
source = source.replace("W=H=32", "W,H=384,720").replace("void glUniform3f", """
void glUniform2f(I,float,float);void glGenVertexArrays(I,U*);void glBindVertexArray(U);
void glGenBuffers(I,U*);void glBindBuffer(U,U);void glBufferData(U,long,const void*,U);
void glEnableVertexAttribArray(U);void glVertexAttribPointer(U,I,U,unsigned char,I,const void*);
void glClearColor(float,float,float,float);void glClear(U);void glUniform3f""")
exec(source)


def pinned(kind):
    match = re.search(r'data-wosy-resource="\./(orbital-boot-' + kind + r'\.[0-9a-f]{16}\.glsl)"', html)
    assert match, f"Missing exact {kind} boot shader"
    return (site / match[1]).read_bytes()


program = G.glCreateProgram()
G.glAttachShader(program, shader(0x8B31, pinned("vertex")))
G.glAttachShader(program, shader(0x8B30, pinned("fragment")))
G.glLinkProgram(program)
check("Program", program, 0x8B82)
vertices = np.fromfile(mesh, np.float32)
assert len(vertices) % 7 == 0 and len(vertices) > 300 * 7
count = len(vertices) // 7

vao, buffer = f.new("U*"), f.new("U*")
G.glGenVertexArrays(1, vao)
G.glBindVertexArray(vao[0])
G.glGenBuffers(1, buffer)
G.glBindBuffer(34962, buffer[0])
G.glBufferData(34962, vertices.nbytes, f.from_buffer(vertices), 35044)
for lane, size, offset in ((0, 2, 0), (1, 2, 8), (2, 3, 16)):
    G.glEnableVertexAttribArray(lane)
    G.glVertexAttribPointer(lane, size, 5126, 0, 28, f.cast("void*", offset))
G.glUseProgram(program)
G.glViewport(0, 0, 384, 720)
G.glUniform2f(G.glGetUniformLocation(program, b"viewport"), 384, 720)
progress = G.glGetUniformLocation(program, b"progress")
assert progress >= 0

def frame(phase):
    G.glClearColor(0, 0, 0, 0)
    G.glClear(16384)
    G.glUniform1f(progress, phase)
    G.glDrawArrays(4, 0, count)
    pixels = np.empty((720, 384, 4), np.uint8)
    G.glReadPixels(0, 0, 384, 720, 6408, 5121, f.from_buffer(pixels))
    assert not G.glGetError()
    return pixels

before, first, middle = frame(-1.0), frame(0.0), frame(0.55)
assert not np.any(before[..., :3]), "before the authored signal, the draw should be transparent"
active = np.count_nonzero(middle[..., 1] > 120)
changed = np.count_nonzero(np.any(first[..., :3] != middle[..., :3], axis=2))
assert active > 100 and changed > 100, (active, changed)
print(f"PASS exact packaged Orbital boot visor: {count} native Menu vertices, {active} lit pixels at phase 0.55")
