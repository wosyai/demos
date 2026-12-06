"""Check registered world pixels during a camera pan and after the raster budget settles."""
import json
from pathlib import Path
import subprocess
import sys

root = Path(__file__).resolve().parent.parent
gpu = (root / 'tools/verify-shadow-stability.py').read_text()
setup = gpu.split('old,new=map(program,sys.argv[1:])', 1)[0]
exec(setup)
state = subprocess.check_output([
    'node', str(root / 'tools/verify-shadow-budget-history.mjs'), sys.argv[1]
], text=True)
budget = json.loads(state)
profile = budget['shadowMapProfile']
shadow = program(root / 'web/shaders/host-sunCompare-7.glsl')

# A fixed slant and a vertical occluder cast stationary shadow edges. Scroll
# the same projected surface across screen while keeping sunlight and world
# sample points constant. Compare the registered overlap, not screen pixels.
x, y = np.meshgrid(np.arange(profile), np.arange(profile), indexing='xy')
edge = (x + .2*(y-profile/2) < profile/2) & (x > profile*.498)
depth = np.ascontiguousarray(np.where(edge, 0x33333333, 0xcccccccc).astype(np.uint32))
texture = f.new('U *')
GL.glGenTextures(1, texture)
GL.glBindTexture(0x0DE1, texture[0])
for key, value in ((0x2801, 0x2601), (0x2800, 0x2601), (0x2802, 0x812F),
                   (0x2803, 0x812F), (0x884C, 0x884E), (0x884D, 0x0203)):
    GL.glTexParameteri(0x0DE1, key, value)
GL.glTexImage2D(0x0DE1, 0, 0x81A6, profile, profile, 0,
                0x1902, 0x1405, f.from_buffer(depth))
assert GL.glGetError() == 0

def pan(px, fraction, detail):
    GL.glUseProgram(shadow)
    GL.glUniform1i(GL.glGetUniformLocation(shadow, b'sunMap'), 0)
    GL.glUniform1i(GL.glGetUniformLocation(shadow, b'detailedShadow'), detail)
    GL.glUniform1f(GL.glGetUniformLocation(shadow, b'renderFraction'), fraction)
    GL.glViewport(px, 0, W, H)
    GL.glDrawArrays(4, 0, 3)
    pixels = np.empty((H, W, 4), dtype=np.uint8)
    GL.glReadPixels(0, 0, W, H, 0x1908, 0x1401, f.from_buffer(pixels))
    assert GL.glGetError() == 0
    return pixels

for detail in (0, 1):
    baseline = pan(0, budget['settled'], detail)
    assert np.any(baseline[:, :, 0] == 0) and np.any(baseline[:, :, 0] == 255)
    for frame in range(120):
        offset = (frame % 47) - 23 if frame < 60 else 0
        fraction = budget['moving'] if frame < 60 + budget['settleFrame'] else budget['settled']
        shifted = pan(offset, fraction, detail)
        assert np.array_equal(shifted[:, 48+offset:208+offset], baseline[:, 48:208]), (detail, frame)
print('PASS zero registered shadow pixels changed across 120 frames with pan and quality settling, in both shadow profiles')
