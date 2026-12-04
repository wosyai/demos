"""Offline optical-work probe. Never starts a browser; the game payload is read-only."""
import argparse, os, pathlib, subprocess, tempfile
p=argparse.ArgumentParser();p.add_argument('package',type=pathlib.Path);p.add_argument('--spacecraft-candidate',type=pathlib.Path);a=p.parse_args();pkg=a.package.resolve()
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
let hull,bbox,tris,hullBinding,hullPayload;
// This instrumentation observes only the static hull, kind 0; no actuator slices.
im.orbital.indexed=(p,n,q,m,k,b,start)=>{
 if(k!==0)return;
 assert.equal(b,0);assert.equal(start,0);assert.equal(n%8,0);assert.equal(m%3,0);
 const verts=new Float32Array(e.memory.buffer,p,n), ix=new Uint16Array(e.memory.buffer,q,m);
 if(process.env.SHIP_CANDIDATE){
  if(hullBinding)hullBinding.captureHull(verts,ix);
  else hullPayload=[verts.slice(),ix.slice()];
 }
 hull=Array.from(new Set(ix)).flatMap(i=>[verts[i*8],verts[i*8+1],verts[i*8+2]]);tris=m/3;
 let lo=[Infinity,Infinity,Infinity],hi=lo.map(x=>-x);
 for(let i=0;i<hull.length;i++){const d=i%3,v=hull[i];assert(Number.isFinite(v));lo[d]=Math.min(lo[d],v);hi[d]=Math.max(hi[d],v);}
 bbox={bounds:[lo.map(x=>x-1),hi.map(x=>x+1)]};proof.hullUploads++;
};
""")
insert("const ephemera=process.env.VERIFY_EPHEMERA?",r"""
const {bindSpacecraftArt}=await import('../web/browser-boundary.mjs');
const mesh=readFileSync(process.env.SHIP_MESH);
const ship=await bindSpacecraftArt(raw,readFileSync(process.env.SHIP_WASM),mesh.buffer.slice(mesh.byteOffset,mesh.byteOffset+mesh.byteLength));
if(process.env.SHIP_CANDIDATE){
 hullBinding=ship;
 // The fourth (unreferenced) vertex is visible in every case. It must not widen the hull.
 const tri=(x,z)=>new Float32Array([x-.1,0,z,0,0,0,0,0,x+.1,0,z,0,0,0,0,0,x,.1,z,0,0,0,0,0,0,0,-5,0,0,0,0,0]);
 const ix=new Uint16Array([0,1,2]),cam={eye:[0,0,0],basis:[1,0,1,0],optics:[1,1],roll:[1,0]};
 for(const [x,z,expected] of [[0,-5,true],[10,-5,false],[5,-5,true],[0,5,false]]){
  ship.captureHull(tri(x,z),ix);assert.equal(ship.hullVisible(cam),expected,`contrast ${x},${z}`);
 }
 assert.throws(()=>ship.captureHull(tri(0,-5),new Uint16Array([0,1,4])),/Invalid Wosy hull extent/);
 assert.throws(()=>ship.captureHull(tri(NaN,-5),ix),/Invalid Wosy hull extent/);

}
const ghost=()=>{};const rnd=Math.fround;
const {bindPointerIntent}=await import('../web/browser-boundary.mjs');
let optics;
const ptr=await bindPointerIntent(readFileSync(process.env.ORBITAL_POINTER_WASM),()=>0,ghost,ghost,()=>0,(x,y)=>optics=[x,y],ghost);
const {bindSceneRenderPolicy}=await import('../web/browser-boundary.mjs');
const scenePolicy=await bindSceneRenderPolicy(readFileSync(process.env.RENDER_WASM),ghost);
if(process.env.SHIP_CANDIDATE){
 // Exercise the authored GL bridge with a recorder, not a second copy of its mask logic.
 const host=readFileSync(new URL('../web/host.mjs',import.meta.url),'utf8');
 const picker=readFileSync(new URL('../web/browser-boundary.mjs',import.meta.url),'utf8');
 assert.match(host,/meshes\(depth,eva\);/);assert.match(host,/meshes\(scene,eva,hullView,stationView\);/);
 assert.match(picker,/drawWorld\(program,eva\);/);
 const fixture=await bindSpacecraftArt({...raw,scenery_motion:()=>0},readFileSync(process.env.SHIP_WASM),mesh.buffer.slice(mesh.byteOffset,mesh.byteOffset+mesh.byteLength));
 let current,draws=[];const gl={vertexAttrib4f:ghost,uniform4f:ghost,bindVertexArray:v=>current=v,drawElements:()=>draws.push(current)};
 const batch=vao=>({num:3,indices:true,vao});
 const source=host.slice(host.indexOf('function meshes('),host.indexOf('let skyFbo'));
 const draw=Function('gl','room','hull','hatchMesh','networkHull','sceneRender','spacecraftArt',source+'\nreturn meshes;')
  (gl,batch('room'),batch('hull'),batch('hatch'),batch('network'),scenePolicy,fixture);
 const cam={eye:[100,0,0],basis:[1,0,1,0],optics:[1,1],roll:[1,0]};
 const pass=(program,view)=>{draws=[];draw(program,true,view);return draws;};
 const color={},depth={},pick={};
 const tri=new Float32Array([-.1,0,-5,0,0,0,0,0,.1,0,-5,0,0,0,0,0,0,.1,-5,0,0,0,0,0]);
 const ix=new Uint16Array([0,1,2]);
 fixture.captureHull(tri,ix);fixture.captureRoom(tri,ix);
 assert.deepEqual(pass(color,cam),['room','hatch','network']);
 assert.deepEqual(pass(color,{...cam,eye:[0,0,0]}),['room','hull','hatch','network']);
 assert.deepEqual(pass(depth),['room','hull','hatch','network']);
 assert.deepEqual(pass(pick),['room','hull','hatch','network']);
 if(hullPayload){ship.captureHull(...hullPayload);hullPayload=undefined;}
}
function checkHull(){
 if(!V||!hull)return;
 const eva=!!(ptr.render_view(V[15],V[32],V[43],V[44],V[45],1,1,1)&1);proof.samples++;
 const cam={eye:V.slice(38,41),basis:V.slice(54,58),optics,roll:V.slice(46,48)};
 if(!(scenePolicy.mesh(eva,true,true,true,true,1,0)&1)){proof.nonEVA++;return;}proof.tested++;
 const oracle=ship.visible([bbox],cam).length===1;
 const visible=process.env.SHIP_CANDIDATE?ship.hullVisible(cam):oracle;
 assert.equal(visible,oracle,'indexed extent must match expanded reference');
 if(visible)return;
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
if a.spacecraft_candidate:
    env['SHIP_WASM']=str(a.spacecraft_candidate.resolve(strict=True))
    env['SHIP_CANDIDATE']='1'
with tempfile.NamedTemporaryFile(mode='w',suffix='.mjs',dir=tools) as task:
    task.write(base);task.flush()
    subprocess.run(['node',task.name,'--deflect','--power'],env=env,check=True)
