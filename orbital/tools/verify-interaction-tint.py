"""Render the actual shared actionable-surface colour expression in GLES."""
from pathlib import Path
root=Path(__file__).resolve().parents[1]
common=(root/'tools/render-rack-material-proof.py').read_text().split('root,atlas=map',1)[0]
exec(common)
expression=(root/'web/shaders/cargo-interaction-mix-interactionMix-1.glsl').read_text().strip()
vert=shader(0x8b31,b'''#version 300 es
void main(){
 vec2 uv=vec2((gl_VertexID<<1)&2,gl_VertexID&2);
 gl_Position=vec4(uv*2.-1.,0.,1.);
}''')
fragment=shader(0x8b30,('''#version 300 es
precision highp float;
uniform vec3 lit;
uniform float rim;
out vec4 pix;
void main(){pix=vec4('''+expression+''',1.);}
''').encode())
program=G.glCreateProgram()
G.glAttachShader(program,vert);G.glAttachShader(program,fragment)
G.glLinkProgram(program);check('Program',program,0x8b82)
G.glUseProgram(program);G.glViewport(0,0,W,H)
base=G.glGetUniformLocation(program,b'lit');angle=G.glGetUniformLocation(program,b'rim')
for rim_style in (0.,.2,.5,.85,1.):
 rows=[]
 for base_light in ((0.,0.,0.),(.17,.23,.25),(.96,.14,.06),(.89,.48,.12),(.11,.21,.93),(.90,.96,1.)):
  G.glUniform3f(base,*base_light);G.glUniform1f(angle,rim_style)
  G.glDrawArrays(4,0,3);rgb=f.new('unsigned char[4]')
  G.glReadPixels(16,16,1,1,0x1908,0x1401,rgb);assert not G.glGetError()
  r,g,b,_=list(rgb);assert b>215 and g>170
  assert abs(r/b-.28)<.008 and abs(g/b-.79)<.008, (r,g,b)
  rows.append(b)
 assert 7<=max(rows)-min(rows)<=14,'preserve actual surface relief without carrying different base pigments'
print('PASS shared bright-blue action tint: six surface pigments and five viewing angles')
