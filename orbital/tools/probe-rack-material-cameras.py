"""Capture exact rack camera/material receipts from the canonical no-browser trajectory."""
import json,hashlib,os,pathlib,subprocess,sys,tempfile
package,path=map(pathlib.Path,sys.argv[1:]); path=path.resolve()
m=json.loads((package/'preview-receipt.json').read_bytes()); assert m['source_wosy'].startswith('11f1202')
env=os.environ.copy()
for name,key in {'ORBITAL_TEST_WASM':'wasm/engine.wasm','ORBITAL_AUDIO_WASM':'wasm/audio.wasm',
 'RELAY_PARTS_WASM':'wasm/relay_parts.wasm','ORBITAL_POINTER_WASM':'wasm/pointer.wasm',
 'TURNED_MESH_WASM':'wasm/turned_mesh.wasm','RACK_MESH':'assets/spacecraft-art.mesh'}.items():
 f=package/m['files'][key]['url'];assert hashlib.sha256(f.read_bytes()).hexdigest()==m['files'][key]['sha256'];env[name]=str(f.resolve())
env['RACK_RECEIPT']=str(path)
tools=pathlib.Path(__file__).resolve().parent;s=(tools/'replay-relay-packet.mjs').read_text()
def add(at,code):
 global s
 assert s.count(at)==1
 s=s.replace(at,code+'\n'+at)
add('e=new WebAssembly.Instance(w,im).exports;',r"""
let rackAppearanceMaterial,rackAppearanceSun;
for(const [name,cb] of [['material_art',v=>rackAppearanceMaterial=v],['sky_art',v=>rackAppearanceSun=v]])
 im.orbital[name]=(p,n)=>cb(Array.from(new Float64Array(e.memory.buffer,p,n)));
""")
add('const ephemera=process.env.VERIFY_EPHEMERA?',r"""
const {writeFileSync}=await import('node:fs');
const rackAppearanceMesh=readFileSync(process.env.RACK_MESH);
const rackAppearanceRows=new Map();
for(let i=0;i<42;i++){
 const r=Array.from({length:11},(_,j)=>rackAppearanceMesh.readFloatLE(i*44+j*4));
 rackAppearanceRows.set(r[0],r);
}
raw.material_profile();raw.celestial_profile();
const rackAppearanceViews={};
function rackAppearanceCapture(){
 const eye=V.slice(38,41),[a,b,c,d]=V.slice(54,58),[r,s]=V.slice(46,48);
 const [ox,oy]=V.slice(44,46);
 for(const id of [218,311]){
  const row=rackAppearanceRows.get(id),[x,y,z]=row.slice(1,4).map((v,i)=>v-eye[i]),dist=Math.hypot(x,y,z);
  const hz=-b*x+a*z,hy=c*y+d*hz,hx=a*x+b*z,w=d*y-c*hz;
  if(w<1||Math.abs((r*hx+s*hy)*ox/w)>0.75||Math.abs((-s*hx+r*hy)*oy/w)>0.75)continue;
  const oblique=Math.abs(z)/dist;
  if(oblique<.23)continue;
   for(const [key,score] of [[id+'-near',dist],[id+'-approach',Math.abs(dist-12)]]) {
   if(rackAppearanceViews[key]?.score<=score)continue;
   rackAppearanceViews[key]={id,cam:V.slice(38,49),basis:[a,b,c,d],eye,dist,side:z<0?1:-1,incidence:oblique,score};
  }

 }
}
""")
s=s.replace('raw.project_visual(.63,390/844,2);sample();draws++;','raw.project_visual(.63,390/844,2);rackAppearanceCapture();sample();draws++;')
add(" const coverage=cargo.summary();",r"""
 assert(rackAppearanceViews['218-near']&&rackAppearanceViews['218-approach']);
 assert(rackAppearanceViews['311-near']&&rackAppearanceViews['311-approach']);
 writeFileSync(process.env.RACK_RECEIPT,JSON.stringify({views:rackAppearanceViews,material:rackAppearanceMaterial,sun:rackAppearanceSun}));
""")
with tempfile.NamedTemporaryFile(mode='w',suffix='.mjs',dir=tools) as f:
 f.write(s);f.flush();subprocess.run(['node',f.name,'--deflect','--power'],env=env,check=True)
