"""Offline optical-work probe. Never starts a browser; the game payload is read-only."""
import argparse, os, pathlib, subprocess, tempfile
p=argparse.ArgumentParser();p.add_argument('package',type=pathlib.Path);a=p.parse_args();pkg=a.package.resolve()
def file(pattern):
    hits=list(pkg.glob(pattern));assert len(hits)==1, (pattern,hits);return str(hits[0])
tools=pathlib.Path(__file__).resolve().parent
base=(tools/'replay-relay-packet.mjs').read_text()
def insert(anchor, lines):
    global base
    assert base.count(anchor)==1, anchor
    base=base.replace(anchor,lines+'\n'+anchor)
insert('e=new WebAssembly.Instance(w,im).exports;',r"""
const proof={samples:0,tested:0,culled:0,allVerticesChecked:0,trianglesAvoided:0,drawsAvoided:0,hullUploads:0,nonEVA:0,exactPlaneRejected:0,minTrueMargin:Infinity,phase:{}};
let hull,bbox,tris;
// This instrumentation observes only the static hull, kind 0; no actuator slices.
im.orbital.indexed=(p,n,q,m,k,b,start)=>{
 if(k!==0)return;
 assert.equal(b,0);assert.equal(start,0);assert.equal(n%8,0);assert.equal(m%3,0);
 const verts=new Float32Array(e.memory.buffer,p,n), ix=new Uint16Array(e.memory.buffer,q,m);
 hull=Array.from(new Set(ix)).flatMap(i=>[verts[i*8],verts[i*8+1],verts[i*8+2]]);tris=m/3;
 let lo=[Infinity,Infinity,Infinity],hi=lo.map(x=>-x);
 for(let i=0;i<hull.length;i++){const d=i%3,v=hull[i];assert(Number.isFinite(v));lo[d]=Math.min(lo[d],v);hi[d]=Math.max(hi[d],v);}
 bbox={bounds:[lo.map(x=>x-1),hi.map(x=>x+1)]};proof.hullUploads++;
};
""")
insert("const ephemera=process.env.VERIFY_EPHEMERA?",r"""
const {bindSpacecraftArt}=await import('../web/spacecraft-art.mjs');
const mesh=readFileSync(process.env.SHIP_MESH);
const ship=await bindSpacecraftArt(raw,readFileSync(process.env.SHIP_WASM),mesh.buffer.slice(mesh.byteOffset,mesh.byteOffset+mesh.byteLength));
const ghost=()=>{};const rnd=Math.fround;
const {bindPointerIntent}=await import('../web/pointer-intent.mjs');
const ptr=await bindPointerIntent(readFileSync(process.env.ORBITAL_POINTER_WASM),()=>0,ghost,ghost,ghost,()=>0,ghost);
const {bindSceneRenderPolicy}=await import('../web/scene-render-policy.mjs');
const scenePolicy=await bindSceneRenderPolicy(readFileSync(process.env.RENDER_WASM),ghost);
function checkHull(){
 if(!V||!hull)return;
 const cam={eye:V.slice(38,41),basis:V.slice(54,58),optics:V.slice(44,46),roll:V.slice(46,48)};
 const eva=!!(ptr.render_view(V[15],V[32],V[43],...cam.optics,1,1,1)&1);proof.samples++;
 if(!(scenePolicy.mesh(eva,true,true,true,true,1,0)&1)){proof.nonEVA++;return;}proof.tested++;
 if(ship.visible([bbox],cam).length)return;
 const eye=cam.eye.map(rnd),[cy,sy,cp,sp]=cam.basis.map(rnd),[cr,sr]=cam.roll.map(rnd),[ox,oy]=cam.optics.map(rnd);
 // Independent shader-coordinate oracle, not the tested WOSY AABB algorithm.
 // Project every indexed vertex using GLSL highp-style float32 operations. A
 // common strictly outside clip plane certifies every triangle is invisible.
 const max=[-Infinity,-Infinity,-Infinity,-Infinity,-Infinity];
 const sum=(a,b)=>rnd(rnd(a)+rnd(b)); const mul=(a,b)=>rnd(a*b);
 for(let i=0;i<hull.length;i+=3){
  const x=rnd(hull[i]-eye[0]),y=rnd(hull[i+1]-eye[1]),z=rnd(hull[i+2]-eye[2]);
  const qx=sum(mul(cy,x),mul(sy,z)), qz=sum(mul(-sy,x),mul(cy,z));
  const ay=sum(mul(cp,y),mul(sp,qz)), w=-sum(mul(-sp,y),mul(cp,qz));
  const X=mul(sum(mul(cr,qx),mul(sr,ay)),ox),Y=mul(sum(mul(-sr,qx),mul(cr,ay)),oy);
  max[0]=Math.max(max[0],w);max[1]=Math.max(max[1],w+X);max[2]=Math.max(max[2],w-X);
  max[3]=Math.max(max[3],w+Y);max[4]=Math.max(max[4],w-Y);
 }
 const gap=-Math.min(...max);assert(gap>0,'potential false rejection: '+gap);
 proof.exactPlaneRejected++;proof.minTrueMargin=Math.min(proof.minTrueMargin,gap);
 proof.allVerticesChecked+=hull.length/3;proof.culled++;proof.trianglesAvoided+=tris;proof.drawsAvoided++;
}
""")
insert(" meshes?.sample();"," checkHull();")
insert(" const coverage=cargo.summary();"," console.log('HULL_PROBE',JSON.stringify({...proof,bbox,verts:hull.length/3,tris}));")
env=os.environ.copy()
for key,pat in {'ORBITAL_TEST_WASM':'engine.*.wasm','ORBITAL_AUDIO_WASM':'audio.*.wasm','RELAY_PARTS_WASM':'relay_parts.*.wasm','ORBITAL_POINTER_WASM':'pointer.*.wasm','TURNED_MESH_WASM':'turned_mesh.*.wasm','SHIP_MESH':'spacecraft-art.*.mesh','SHIP_WASM':'spacecraft.*.wasm','RENDER_WASM':'render_scene.*.wasm'}.items():env[key]=file(pat)
with tempfile.NamedTemporaryFile(mode='w',suffix='.mjs',dir=tools) as task:
    task.write(base);task.flush()
    subprocess.run(['node',task.name,'--deflect','--power'],env=env,check=True)
