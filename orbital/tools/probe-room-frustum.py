"""Offline optical-work probe. Never starts a browser; the game payload is read-only."""
import argparse, os, pathlib, subprocess, tempfile
p=argparse.ArgumentParser();p.add_argument('package',type=pathlib.Path);p.add_argument('--candidate',type=pathlib.Path);p.add_argument('--actuator-flow',action='store_true');a=p.parse_args();pkg=a.package.resolve()
def file(pattern):
    hits=list(pkg.glob(pattern));assert len(hits)==1, (pattern,hits);return str(hits[0])
tools=pathlib.Path(__file__).resolve().parent
base=(tools/'replay-relay-packet.mjs').read_text()
def insert(anchor, lines):
    global base
    assert base.count(anchor)==1, anchor
    base=base.replace(anchor,lines+'\n'+anchor)
insert('e=new WebAssembly.Instance(w,im).exports;',r"""
const proof={samples:0,safeCandidates:0,insideBoxVeto:0,nonEVAOrEntryVeto:0,asDrawn:0,projectionChecks:0,trianglesAvoided:0,roomUploads:0,exactPlaneRejected:0,minTrueMargin:Infinity};
let roomVertices,bbox,tris,packed,ship;
let pendingRoom,gpu,dirty=false;const updateKinds={};
function roomFrame(engine,p,n,q,m,k,b,start){
 if(k!==1)return null;
 assert.equal(b,0);assert.equal(start,0);assert.equal(n%8,0);assert.equal(m%3,0);
 const verts=new Float32Array(engine.memory.buffer,p,n),ix=new Uint16Array(engine.memory.buffer,q,m);
 return {packedVertices:verts,indices:ix,tris:m/3,packed:n/8,...describeRoom(verts,ix)};
}
function describeRoom(verts,ix){
 const n=verts.length;
 const touched=Array.from(new Set(ix));
 assert(touched.every(i=>i<n/8),'room index outside submitted vertices');
 const vertices=touched.flatMap(i=>[verts[i*8],verts[i*8+1],verts[i*8+2]]);
 let lo=[Infinity,Infinity,Infinity],hi=lo.map(x=>-x);
 for(let i=0;i<vertices.length;i++){const d=i%3,v=vertices[i];assert(Number.isFinite(v));lo[d]=Math.min(lo[d],v);hi[d]=Math.max(hi[d],v);}
 return {vertices,box:{bounds:[lo.map(x=>x-1),hi.map(x=>x+1)]}};
}
im.orbital.indexed=(p,n,q,m,kind,base,start)=>{
 if(kind===1){
  const r=roomFrame(e,p,n,q,m,kind,base,start);
  gpu=[r.packedVertices.slice(),r.indices.slice()];
  ({vertices:roomVertices,box:bbox,tris,packed}=r);dirty=false;proof.roomUploads++;
  if(process.env.ROOM_CANDIDATE){
   if(ship)ship.captureRoom(...gpu);
   else pendingRoom=gpu.map(v=>v.slice());
  }
 }else if(kind>=2&&kind<=6){
  const v=new Float32Array(e.memory.buffer,p,n),ix=new Uint16Array(e.memory.buffer,q,m);
  assert.equal(n%8,0);assert.equal(m%3,0);
  assert(base*8+v.length<=gpu[0].length&&start+ix.length<=gpu[1].length);
  assert(ix.every(i=>i>=base&&i<base+n/8));
  gpu[0].set(v,base*8);gpu[1].set(ix,start);dirty=true;
  updateKinds[kind]=(updateKinds[kind]??0)+1;
  if(process.env.ROOM_CANDIDATE)ship.captureRoomSlice(kind-2,base,start,v,ix);
 }
};

""")
insert("const ephemera=process.env.VERIFY_EPHEMERA?",r"""
const {bindSpacecraftArt}=await import('../web/browser-boundary.mjs');
const mesh=readFileSync(process.env.SHIP_MESH);
ship=await bindSpacecraftArt(raw,readFileSync(process.env.SHIP_WASM),mesh.buffer.slice(mesh.byteOffset,mesh.byteOffset+mesh.byteLength));
if(pendingRoom){ship.captureRoom(...pendingRoom);pendingRoom=undefined;}
const ghost=()=>{};const rnd=Math.fround;
const {bindPointerIntent}=await import('../web/browser-boundary.mjs');
let optics;
const ptr=await bindPointerIntent(readFileSync(process.env.ORBITAL_POINTER_WASM),()=>0,ghost,ghost,()=>0,(x,y)=>optics=[x,y],ghost);
const {bindSceneRenderPolicy}=await import('../web/browser-boundary.mjs');
const scenePolicy=await bindSceneRenderPolicy(readFileSync(process.env.RENDER_WASM),ghost);
const inBox=(box,eye)=>eye.every((x,i)=>x>=box.bounds[0][i]&&x<=box.bounds[1][i]);
function possible(flags,box,cam){
 return (flags&8)!==0&&!inBox(box,cam.eye)&&!ship.visible([box],cam).length;
}
function gapFor(vertices,cam){
 const eye=cam.eye.map(rnd),[cy,sy,cp,sp]=cam.basis.map(rnd),[cr,sr]=cam.roll.map(rnd),[ox,oy]=cam.optics.map(rnd);
 // Independent shader-coordinate oracle, not the tested WOSY AABB algorithm.
 // Project every indexed vertex using GLSL highp-style float32 operations. A
 // common strictly outside clip plane certifies every triangle is invisible.
 const max=[-Infinity,-Infinity,-Infinity,-Infinity,-Infinity];
 const sum=(a,b)=>rnd(rnd(a)+rnd(b)); const mul=(a,b)=>rnd(a*b);
 for(let i=0;i<vertices.length;i+=3){
  const x=rnd(vertices[i]-eye[0]),y=rnd(vertices[i+1]-eye[1]),z=rnd(vertices[i+2]-eye[2]);
  const qx=sum(mul(cy,x),mul(sy,z)), qz=sum(mul(-sy,x),mul(cy,z));
  const ay=sum(mul(cp,y),mul(sp,qz)), w=-sum(mul(-sp,y),mul(cp,qz));
  const X=mul(sum(mul(cr,qx),mul(sr,ay)),ox),Y=mul(sum(mul(-sr,qx),mul(cr,ay)),oy);
  max[0]=Math.max(max[0],w);max[1]=Math.max(max[1],w+X);max[2]=Math.max(max[2],w-X);
  max[3]=Math.max(max[3],w+Y);max[4]=Math.max(max[4],w-Y);
 }
 return -Math.min(...max);
}
function checkRoom(){
 if(!V||!roomVertices)return;
 if(dirty){({vertices:roomVertices,box:bbox}=describeRoom(...gpu));dirty=false;}
 const flags=ptr.render_view(V[15],V[32],V[43],V[44],V[45],1,1,1);proof.samples++;
 const cam={eye:V.slice(38,41),basis:V.slice(54,58),optics,roll:V.slice(46,48)};
 proof.asDrawn+=tris;
 const rejected=possible(flags,bbox,cam);
 if(process.env.ROOM_CANDIDATE)assert.equal(!ship.roomVisible(!!(flags&8),cam),rejected,'production room decision must match bounds observer');
 if(!(flags&8)){proof.nonEVAOrEntryVeto++;return;}
 if(inBox(bbox,cam.eye)){proof.insideBoxVeto++;return;}
 proof.safeCandidates++;
 if(!rejected)return;
 const gap=gapFor(roomVertices,cam);assert(gap>0,'potential false room rejection '+gap);
 proof.exactPlaneRejected++;proof.minTrueMargin=Math.min(proof.minTrueMargin,gap);
 proof.projectionChecks+=roomVertices.length/3;proof.trianglesAvoided+=tris;
}
let roomFixtureMoves=false;
const roomBoundaryFixture=process.env.ROOM_CANDIDATE?await bindSpacecraftArt({...raw,scenery_motion:i=>roomFixtureMoves?(i===0||i===1?24:i===11?3:0):0},readFileSync(process.env.SHIP_WASM),mesh.buffer.slice(mesh.byteOffset,mesh.byteOffset+mesh.byteLength)):null;
function verifyRoomNegativeCases(){
 const mainShip=ship;
 if(roomBoundaryFixture)ship=roomBoundaryFixture;
 const host=readFileSync(new URL('../web/host.mjs',import.meta.url),'utf8');
 const picker=readFileSync(new URL('../web/browser-boundary.mjs',import.meta.url),'utf8');
 assert.match(host,/meshes\(depth,eva\);/);assert.match(host,/meshes\(scene,eva,hullView(?:,stationView)?\);/);
 assert.match(picker,/drawWorld\(program,eva\);/);
 let current,draws=[];const gl={vertexAttrib4f:ghost,uniform4f:ghost,bindVertexArray:v=>current=v,drawElements:()=>draws.push(current)};
 const batch=vao=>({num:3,indices:true,vao});
 const src=host.slice(host.indexOf('function meshes('),host.indexOf('let skyFbo'));
 const draw=Function('gl','room','hull','hatchMesh','networkHull','sceneRender','spacecraftArt',src+'\nreturn meshes;')
  (gl,batch('room'),batch('hull'),batch('hatch'),batch('network'),scenePolicy,ship);
 const cam={eye:[0,0,0],basis:[1,0,1,0],optics:[1,1],roll:[1,0]};
 const shadow={},pick={},color={};
 function placed(x){const verts=[x,0,-5,x+.2,0,-5,x,.2,-5];return {verts,box:{bounds:[[x-1,-1,-6],[x+1.2,1.2,-4]]}};}
 const pack=verts=>Float32Array.from(verts.flatMap((x,i)=>i%3===2?[x,0,0,0,0,0]:[x]));
 const ix=new Uint16Array([0,1,2]);
 if(process.env.ROOM_CANDIDATE){
  ship.captureHull(pack(placed(9).verts),ix);
  ship.captureRoom(pack(placed(0).verts),ix);
  assert(!ship.hullVisible(cam),'room capture must not overwrite hull');
  assert(ship.roomVisible(true,cam),'room near');
  ship.captureRoom(pack(placed(8).verts),ix);
  assert(!ship.roomVisible(true,cam),'room outside');
  ship.captureHull(pack(placed(0).verts),ix);
  assert(!ship.roomVisible(true,cam),'hull capture must not overwrite room');
  assert.throws(()=>ship.captureRoom(pack(placed(0).verts),new Uint16Array([0,1,3])),/Invalid Wosy room extent/);
  assert.throws(()=>ship.captureRoom(pack([NaN,0,-5,0,0,-5,0,.2,-5]),ix),/Invalid Wosy room extent/);
  ship.captureRoom(pack(placed(8).verts),ix);
 }
 for(const [program,eva,view,station,expected] of [[shadow,true,undefined,false,true],[pick,true,undefined,false,true],[color,true,cam,false,true],[color,false,cam,false,true],[color,true,cam,true,!process.env.ROOM_CANDIDATE]]){
  draws=[];draw(program,eva,view,station);assert.equal(draws.includes('room'),expected);
 }
 for(const [x,expected] of [[0,false],[5,false],[5.5,false],[8,true]]){
  const a=placed(x);assert.equal(possible(9,a.box,cam),expected);
  assert.equal(possible(1,a.box,cam),false,'reentry protects room even if EVA bit is set');
  assert.equal(possible(0,a.box,cam),false,'interior protects room');
  if(expected)assert(gapFor(a.verts,cam)>0);
  if(process.env.ROOM_CANDIDATE){
   ship.captureRoom(pack(a.verts),ix);
   assert.equal(!ship.roomVisible(true,cam),expected);
   assert(ship.roomVisible(false,cam),'non-station always draws its room');
  }
 }
 if(process.env.ROOM_CANDIDATE){
  const boundsHit=placed(8);ship.captureRoom(pack(boundsHit.verts),ix);
  assert(ship.roomVisible(true,{...cam,eye:[9.2,0,-5]}),'camera on expanded room boundary must not reject');
 }
 if(process.env.ROOM_CANDIDATE){
  const far=placed(8),next=placed(9),front=placed(0);
  const vert=pack([...far.verts,...next.verts]),ids=new Uint16Array([0,1,2,3,4,5]);
  roomFixtureMoves=true;
  ship.captureRoom(vert,ids);
  assert(!ship.roomVisible(true,cam));
  const baseWords=3*8,sliceIds=new Uint16Array([3,4,5]);
  const moved=pack(front.verts);
  ship.captureRoomSlice(0,3,3,moved,sliceIds);
  vert.set(moved,baseWords);ids.set(sliceIds,3);
  const {box,vertices}=describeRoom(vert,ids);
  assert(gapFor(vertices,cam)<=0,'genuine visible vertex crosses the original silhouette');
  assert(ship.roomVisible(true,cam));
  ship.captureRoomSlice(0,3,3,pack(next.verts),sliceIds);
  assert(!ship.roomVisible(true,cam),'previous visible position must not accumulate forever');
  assert.throws(()=>ship.captureRoomSlice(0,3,3,pack(next.verts),new Uint16Array([0,4,5])),/Invalid Wosy room slice extent/);
  assert.throws(()=>ship.captureRoomSlice(0,3,3,pack(next.verts),sliceIds),/Invalid Wosy room slice extent/);
  ship.captureRoom(pack([...far.verts,...next.verts]),new Uint16Array([0,1,2,3,4,5]));
  ship.invalidateRoom();
  assert.throws(()=>ship.captureRoomSlice(0,3,3,pack(next.verts),sliceIds),/Invalid Wosy room slice extent/);
  ship=mainShip;
 }
 let other,visual,interiorRoom;
 const imports=Object.fromEntries(Object.entries(im).map(([k,v])=>[k,{...v}]));
 imports.orbital.visual=(p,n)=>visual=Array.from(new Float64Array(other.memory.buffer,p,n));
 imports.orbital.frame=ghost;
 imports.orbital.indexed=(...xs)=>{const r=roomFrame(other,...xs);if(r){interiorRoom=r;}};
 other=new WebAssembly.Instance(w,imports).exports;other._start();other.select_deck(0);
 let views=0;
 for(const aspect of [320/700,390/844,16/9]){
  for(let j=0;j<96;j++){
   other.tick(1/60,0,.08*Math.cos(j*.13),.04*Math.sin(j*.17));
   other.project_visual(1,aspect,2);
   if(!interiorRoom||!visual)continue;
   const flags=ptr.render_view(visual[15],visual[32],visual[43],visual[44],visual[45],1,1,1);
   const camera={eye:visual.slice(38,41),basis:visual.slice(54,58),optics,roll:visual.slice(46,48)};
   assert.equal(flags&8,0); assert(!possible(flags,interiorRoom.box,camera));
   views++;
  }
 }
 assert.equal(views,288,'actual independent interior views');
 return {views,interiorTris:interiorRoom.tris,actualMode:'deck 0',untouchedPasses:['color','shadow','pick']};
}

""")
insert(" meshes?.sample();"," checkRoom();")
insert(" const coverage=cargo.summary();"," console.log('ROOM_PROBE',JSON.stringify({...proof,bbox,packed,verts:roomVertices.length/3,tris,updateKinds,negative:verifyRoomNegativeCases()}));")
env=os.environ.copy()
for key,pat in {'ORBITAL_TEST_WASM':'engine.*.wasm','ORBITAL_AUDIO_WASM':'audio.*.wasm','RELAY_PARTS_WASM':'relay_parts.*.wasm','ORBITAL_POINTER_WASM':'pointer.*.wasm','TURNED_MESH_WASM':'turned_mesh.*.wasm','SHIP_MESH':'spacecraft-art.*.mesh','SHIP_WASM':'spacecraft.*.wasm','RENDER_WASM':'render_scene.*.wasm'}.items():env[key]=file(pat)
if a.candidate:
    env['SHIP_WASM']=str(a.candidate.resolve(strict=True))
    env['ROOM_CANDIDATE']='1'
if a.actuator_flow:
    assert a.candidate
    base=(tools/'verify-wasm.mjs').read_text()
    env['ORBITAL_FLIGHT_HUD_WASM']=file('flight_hud.*.wasm')
    insert('engine=new WebAssembly.Instance(wasm,{orbital:{',r"""
const {bindSpacecraftArt}=await import('../web/browser-boundary.mjs');
const asset=readFileSync(process.env.SHIP_MESH);
const roomCulling=await bindSpacecraftArt({scenery_motion:i=>engine.scenery_motion(i),network_shape:(...x)=>engine.network_shape(...x)},readFileSync(process.env.SHIP_WASM),asset.buffer.slice(asset.byteOffset,asset.byteOffset+asset.byteLength));
const actuatorCounts={};
function compareActuatorRoom(positions,indices){
 const lo=[Infinity,Infinity,Infinity],hi=[-Infinity,-Infinity,-Infinity];
 for(const i of new Set(indices))for(let axis=0;axis<3;axis++){
  const x=positions[i*8+axis];assert(Number.isFinite(x));
  lo[axis]=Math.min(lo[axis],x);hi[axis]=Math.max(hi[axis],x);
 }
 const box={bounds:[lo.map(x=>x-1),hi.map(x=>x+1)]};
 for(const sign of [-1,1])for(const offset of [-.001,0,.001,10]){
  const eye=[lo[0]+sign*offset,(lo[1]+hi[1])/2,hi[2]+3];
  const cam={eye,basis:[sign,0,1,0],optics:[1,1],roll:[1,0]};
  assert.equal(roomCulling.roomVisible(true,cam),roomCulling.visible([box],cam).length>0);
 }
}
""")
    insert('   room=expand(vertices,elements);roomLoads++;','   roomCulling.captureRoom(vertices,elements);')
    insert('   roomPatches.push({id,start,len});',r"""
   roomCulling.captureRoomSlice(id,base,first,vertices,elements);
   actuatorCounts[id+2]=(actuatorCounts[id+2]??0)+1;
   compareActuatorRoom(roomVertices,roomElements);
""")
    base+="""
console.log('ACTUATOR_FLOW',JSON.stringify(actuatorCounts));
"""
with tempfile.NamedTemporaryFile(mode='w',suffix='.mjs',dir=tools) as task:
    task.write(base);task.flush()
    subprocess.run(['node',task.name]+([env['ORBITAL_TEST_WASM']] if a.actuator_flow else ['--deflect','--power']),env=env,check=True)
