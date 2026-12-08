import {profileOrbitalMemory} from './fixtures/profile-orbital-memory.mjs';
import {observeEphemera} from './verify-ephemera-wosy.mjs';
import {observeTurnedMesh} from './turned-mesh-observer.mjs';
import {verifyCargo} from './verify-cargo-presentation.mjs';
import {makeVerifier,targetCamera} from './verify-relay-packet.mjs';
import {createHash} from "node:crypto";
import {bindRelayParts} from './fixtures/component-interlink.mjs';
import {bindPresentedRay} from './verify-presented-ray-wosy.mjs';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const engineBytes=readFileSync(process.env.ORBITAL_TEST_WASM??new URL('../.wosy/artifacts/app/dev/main/main',import.meta.url));
const w=new WebAssembly.Module(engineBytes);let e,S,V;
const memoryProfile=profileOrbitalMemory(process.env.ORBITAL_MEMORY_PACKAGE,engineBytes,()=>e);
const packets={};const im={};for(const {module,name} of WebAssembly.Module.imports(w)){(im[module]??={})[name]=name==='frame'?(p,n)=>{S=Array.from(new Float32Array(e.memory.buffer,p,n));}:name==='visual'?(p,n)=>{V=Array.from(new Float64Array(e.memory.buffer,p,n));}:()=>0;}
if(memoryProfile)Object.assign(im.orbital,memoryProfile.view);
const measureTransfer=process.argv.includes('--verify-transfer-guide');let transferSun;
if(measureTransfer)im.orbital.sky_art=(p,n)=>{
 assert.equal(n,37);transferSun=Array.from(new Float64Array(e.memory.buffer,p,3));
};
e=new WebAssembly.Instance(w,im).exports;e._start();e.select_deck(1);if(process.env.SEED_WORLD==="1")e.field_begin(0);
memoryProfile?.start();
if(measureTransfer)e.celestial_profile();
const transferAudit=measureTransfer?
 (await import('./fixtures/verify-transfer-guide.mjs')).verifyTransferGuide(e,await bindRelayParts(e,readFileSync(process.env.RELAY_PARTS_WASM)),transferSun):null;
const verifyPowerHud=process.argv.includes('--verify-power-hud');
const verifyWrongPart=process.argv.includes('--verify-wrong-part');
const verifyPowerPrerequisite=process.argv.includes('--verify-power-prerequisite');
const relayCue=process.argv.includes('--verify-relay-service-cue');
const dockBrake=process.argv.includes('--verify-brake-controls');
const missionObserver=dockBrake||relayCue||process.argv.includes('--verify-cooling-hud')||verifyPowerHud||verifyPowerPrerequisite||verifyWrongPart
 ? (await import('./verify-cooling-relay-hints.mjs')).bindCoolingHints(e) : null;
const coolingHud=process.argv.includes('--verify-cooling-hud')?missionObserver:null;


const {bindAudio}=await import('./fixtures/component-interlink.mjs');
let soundGain=0,mounted=0,visible=0,lateArc=0,cut=0,prior=0,isolated=0;
const audio=await bindAudio({module:await WebAssembly.compile(readFileSync(process.env.ORBITAL_AUDIO_WASM??new URL('../components/suit_audio/.wosy/artifacts/app/dev/main/main',import.meta.url))),engine:()=>e,continuousRelay:true,
 device:{clock:()=>0,voices:()=>0,emit:()=>1,reset(){},setArc:g=>{soundGain=g;}}});
function verifyArc(){
 audio.sample();
 const live=e.relay_effects(3)===1&&e.relay_effects(4)===1;
 assert.equal(e.relay_effects(11),Number(live));
 const expected=live&&e.network_route(2)===2?e.relay_effects(12):0;
 assert.equal(soundGain,expected);
 if(live){visible++;if(e.relay_effects(6)>3)lateArc++;}
 if(soundGain>0){assert(live);mounted++;}
 if(prior>0&&soundGain===0)cut++;
 if(e.relay_effects(3)===0&&e.network_route(2)===2){assert.equal(soundGain,0);isolated++;}
 prior=soundGain;
}
const raw=e;
const ephemera=process.env.VERIFY_EPHEMERA?await observeEphemera(raw):null;
const meshes=process.env.TURNED_MESH_WASM?await observeTurnedMesh(raw,process.env.TURNED_MESH_WASM):null;
const actualRay=await bindPresentedRay(raw);
const compare=await makeVerifier(raw), cargo=await verifyCargo(raw);
const cases={};const counts={};
function verifyPacket(where){
 for(const aspect of [320/700,390/844,430/932,16/9]) {
  for(const wanted of [0,1]) {
   assert.equal(raw.camera_mode(2+wanted),wanted);
   for(let i=0;i<45;i++)raw.camera_advance(1/60,1);
   raw.project_visual(1,aspect,2);
   assert.equal(raw.camera_mode(0),wanted);
   const cam={eye:V.slice(38,41),basis:V.slice(54,58),optics:V.slice(44,46),roll:V.slice(46,48)};
   compare(true,cam,true);compare(true,cam,false);compare(false,cam,true);
   counts[where]=(counts[where]??0)+1;
   for(const slot of [1,2]){
    const phase=raw.relay_part_descriptor(slot,0);
    if(phase!==1)continue;
    const center=[2,3,4].map(lane=>raw.relay_part_descriptor(slot,lane));
    const d= wanted?.83:.51;
    const rays=[[0,0,1],[0,0,-1],[1,0,0],[-1,0,0],[0,1,0],[0,-1,0],[1,1,-1],[-1,-1,-1]];
    for(const distance of [d,2,4,8,16])for(const dir of rays){
     const eye=center.map((n,i)=>n+dir[i]*distance),aim=targetCamera(eye,center,aspect,cam.roll);
     const near=raw.camera_clip(...eye,...center);
     const report=compare(true,aim,true);
     const drawn=report.ink.some(r=>r[0]===11+slot);
     assert.equal(drawn,near>=.97);
     const back={...aim,basis:targetCamera(eye,eye.map((n,i)=>2*n-center[i]),aspect).basis};
     assert.ok(!compare(true,back,true).ink.some(r=>r[0]===11+slot));
     const key=wanted+':'+(drawn?'visible':'occluded');
     cases[key]=(cases[key]??0)+1;
    }
   }
  }
 }
 raw.camera_mode(2);for(let i=0;i<45;i++)raw.camera_advance(1/60,1);
}
verifyPacket('start');

const cadence=Number(process.env.VISUAL_HZ??60),skip=Boolean(process.env.CULL);
const hash=createHash("sha256"); let ticks=0, carried=0, draws=0;
let maxBrace=0,maxClosure=0,poseRows=0,physicalMassRows=0;
const cartridgeRender={gripFrames:0,seatFrames:0,gripTravel:0,maxGripError:0};
let initialGrip,receivedSocket;
const sample=()=>{
 meshes?.sample();
 const p=S.slice(0,3);
 const yaw=S[21],pitch=S[22],right=[Math.cos(yaw),0,Math.sin(yaw)],forward=[Math.sin(yaw)*Math.cos(pitch),Math.sin(pitch),-Math.cos(yaw)*Math.cos(pitch)],up=[-Math.sin(yaw)*Math.sin(pitch),Math.cos(pitch),Math.cos(yaw)*Math.sin(pitch)];
 const local=(x,y,z)=>p.map((v,i)=>v+x*right[i]+y*up[i]+z*forward[i]);
 const shoulder=local(-.255,-.167,.085),rest=local(-.2887152623,-.1758412891,.4841333545),pole=right.map((x,i)=>-.51*x-up[i]);
 e.avatar_object_pose(...shoulder,...rest,...pole,...forward);
 const row=Array.from({length:11},(_,i)=>e.avatar_object_motion(i));
 assert(row.every(Number.isFinite));return row;
};
const summary=()=>{
 const coverage=cargo.summary();assert(coverage.count>100&&coverage.phases.length>=4&&coverage.located>0&&coverage.hiddenScan>0);
 console.log('PASS real cargo rendering decisions from Kestrel through live route:',coverage);
 if(process.argv.includes('--verify-cooling-grip')){
  assert.ok(cartridgeRender.gripFrames>30&&cartridgeRender.seatFrames>10,JSON.stringify(cartridgeRender));
  assert.ok(cartridgeRender.gripTravel>3&&cartridgeRender.maxGripError<.00003);
  console.log('PASS Cooling cartridge draw follows the physical glove in flight, then stays on the socket:',cartridgeRender);
 }
 if(process.argv.includes('--power')){meshes?.finish();ephemera?.finish();}
 memoryProfile?.summary();transferAudit?.report();
 console.log('POSEHASH',hash.digest("hex"),JSON.stringify({ticks,carried,draws,maxBrace,maxClosure,poseRows,physicalMassRows}));};
e=new Proxy({...raw},{get(obj,k){const f=obj[k];return k==='tick'?(...args)=>{
 const out=f(...args);verifyArc();
 if(args[0]===0)return out;
 ticks++;memoryProfile?.tick(ticks);
 if(V&&ticks%3===0){
  const {got}=cargo(S[15]===1&&S[32]!==1,true,true,V.slice(38,41));
  if(process.argv.includes('--verify-cooling-grip')&&S[15]===1&&S[32]!==1){
   const phase=raw.spare_descriptor(0);
   if(phase===2){
    assert.equal(got.located,1,'Held cartridge reaches the draw packet');
    const row=sample();
    const error=Math.hypot(...got.position.map((v,i)=>v-row[i]-.11*row[i+3]));
    cartridgeRender.maxGripError=Math.max(cartridgeRender.maxGripError,error);
    initialGrip??=got.position;
    cartridgeRender.gripTravel=Math.max(cartridgeRender.gripTravel,Math.hypot(...got.position.map((v,i)=>v-initialGrip[i])));
    cartridgeRender.gripFrames++;
   }else if(phase>=3){
    assert.equal(got.located,1,'Seated cartridge reaches the draw packet');
    receivedSocket??=got.position;
    assert.deepEqual(got.position,receivedSocket,'Seated cartridge stops following the pilot');
    cartridgeRender.seatFrames++;
   }
  }
 }
 if(ticks%3===0)ephemera?.(true,ticks%6===0,1,raw.kit_status());
 const held=raw.power_part(0)===3;
 if(held)carried++;
 if(cadence>0&&ticks%(60/cadence)===0&&(!skip||ticks%173<77)&&ticks%60!==0){
  raw.project_visual(.63,390/844,2);sample();draws++;
 }
 if(ticks%60===0){
  // Read legs first so a missing hand draw cannot initialize them.
  const legs=[0,1].flatMap(side=>Array.from({length:13},(_,i)=>raw.eva_leg_sample(side,i)));
  const row=sample(), again=sample();assert.deepEqual(row,again);
  if(held){maxBrace=Math.max(maxBrace,row[10]);maxClosure=Math.max(maxClosure,row[6]);poseRows++;if(Math.abs(row[10]-.62*8/95)<1e-9)physicalMassRows++;}
  if(V)transferAudit?.sample(V);
  hash.update(JSON.stringify({S,legs,row,power:Array.from({length:12},(_,i)=>raw.power_part(i))}));
 }
 return out;
}:["network_select","debris_control"].includes(k)?(...args)=>{const r=f(...args);verifyArc();return r;}:f;}});
process.on("exit",summary);
function finishArc(){
 if(process.argv.includes("--deflect")){
  assert.deepEqual({mounted,visible,lateArc,cut},{mounted:0,visible:0,lateArc:0,cut:0},"successful deflection must never emit a damage arc");
 }else{
  assert(mounted>0&&visible>0&&cut>0&&isolated>0,JSON.stringify({mounted,visible,lateArc,cut,isolated}));
 }
 console.log('R7 ARCS',JSON.stringify({mounted,visible,lateArc,cut,isolated}));
}
const step=(k=0,x=0,y=0)=>e.tick(1/60,k,x,y),until=(f,k=0,n=750)=>{for(let j=0;j<n&&!f();++j)step(k);assert.ok(f(),'did not arrive: '+JSON.stringify(S.slice(0,20)));};
const guided=typeof e.cargo_guidance==='function';
const seen=[];
function guide(route,abi){
 if(!guided)return;
 assert.equal(e.cargo_guidance(0),route);
 if(abi!==undefined)assert.equal(e.cargo_guidance(4),abi);
 for(const model of [0,2]){
  e.project_visual(1,390/844,model);assert.equal(V[60],route);
  if(route!==0){
   const p=[1,2,3].map(i=>e.cargo_guidance(i));
   assert(p.every(Number.isFinite)&&p.some(v=>v!==0));
   assert(Math.abs(V[61])<=1&&Math.abs(V[62])<=1);assert(V[63]>=0&&V[63]<=4);
   if(model===2)seen.push([route,V[63],p]);
  }
 }
}
const goals=typeof e.mission_goal==='function', verifiedGoals=[];
function goal(id, ready){
 if(!goals)return;
 assert.equal(e.mission_goal(0),id,'correct real objective identity');
 if(ready!==undefined)assert.equal(e.mission_goal(4),ready);
 const q=[1,2,3].map(j=>e.mission_goal(j));
 if(id===0)assert.deepEqual(q,[0,0,0]);else assert(q.some(x=>x!==0)&&q.every(Number.isFinite));
 if([101,102,103,201,202,203,301,302,303].includes(id)){
  const site=Math.floor(id/100),row=Array.from({length:e.network_shape(site,-1,0)},(_,j)=>j).find(j=>e.network_shape(site,j,0)===id);
  assert(row!==undefined);
  const physical=[1,2,3].map(j=>e.network_shape(site,row,j));
  physical[2]+=e.network_shape(site,row,6);
  assert(Math.hypot(...physical.map((p,i)=>p-q[i]))<=.011,'exact real fixture front');
 }
 if(id===4101)assert.deepEqual(q,[2,3,4].map(i=>e.relay_part_descriptor(1,i)));
 if(id===304)assert.deepEqual(q,[1,2,3].map(i=>e.power_part(i)));
 if(id===318)assert.deepEqual(q,[12,13,14].map(i=>e.power_part(i)));
 for(const desired of [0,1]){
  if(e.camera_mode(0)!==desired)assert.equal(e.camera_mode(1),desired);
  e.project_visual(1,390/844,2);
  assert.equal(e.mission_goal(0),id);
  if(id!==0){assert(V[60]!==0);assert(Math.abs(V[61])<=1&&Math.abs(V[62])<=1);}
  else assert.equal(V[60],0);
 }
 assert.equal(e.camera_mode(1),0);
 e.project_visual(1,390/844,2);
 verifiedGoals.push([id,q]);
}
const late=process.argv.includes("--late-kit");
const empty=process.argv.includes("--empty");
const stage=()=>e.spare_descriptor(0);
step();assert.equal(stage(),0);e.spare_take();assert.equal(stage(),0);
for(let i=0;i<3;i++){until(()=>S[10]===1,260);step(64);until(()=>S[9]===2,64);console.log("grip", i, S[16],S[2]);for(let j=0;j<30;j++)step();step(64);if(i<2){until(()=>S[16]===i+1);step();} }
until(()=>S[17]===1);step();step(64);until(()=>S[19]===1);until(()=>S[0]>.77);
function fly(x,y,z,max=1.1,near=.12){
 const goal=[x,y,z];for(let j=0;j<12000;j++){
  let d=goal.map((n,i)=>n-S[i]),r=Math.hypot(...d),v=S.slice(5,8);
  if(r<near&&Math.hypot(...v)<.22){e.set_thrust(0,0);console.log("WAY",goal,e.network_status(1));return;}
  let cruise=Math.min(max,Math.sqrt(r)*.94,r*1.1),a=d.map((n,i)=>(n/r*cruise-v[i])*2/1.52);
  let cy=Math.cos(S[3]),sy=Math.sin(S[3]);e.set_thrust(a[0]*cy+a[2]*sy,a[0]*sy-a[2]*cy);
  step(Math.abs(a[1])>.09?(a[1]>0?16:32):0);
 }
 throw Error('flight missed '+goal+' from '+S.slice(0,8)+' fuel '+e.network_status(1));
}
guide(4,e.interface_actions()&512?4202:0);
fly(1.63,-.04,-4.19,.68,.11);
guide(4,4202);
console.log('CONSOLE',S.slice(0,8),e.interface_actions(),e.camera_clip(...S.slice(0,3),1.255,-.27,-4.83));
until(()=>Boolean(e.interface_actions()&512),0,750); // No alignment/velocity counterforce needed; existing initial push takes us into physical reach.
assert.equal(e.cargo_cycle(0),0);assert.equal(stage(),0);assert.equal(e.cargo_event(1),1);assert.equal(e.cargo_cycle_action(4201),0); // premature hatch
const center=()=>[2,3,4].map(i=>e.spare_descriptor(i));
const initial=center();
const port=[0,1,2].map(e.cargo_scene);
const worldV=()=>[4,5,6].map(e.cargo_cycle);
const state3Ray=()=>[1.255,-.27,-4.657].map((x,i)=>x-S[i]);
const room=()=>Array.from({length:e.cargo_scene(4)},(_,i)=>[0,1,2,3,4,5].map(k=>e.cargo_shell(i,k)));
const assertTubeClear=(cart)=>{
 const half=[.119,.074,.189];
 const hit=room().findIndex(b=>half.every((r,i)=>Math.abs(b[i]-cart[i])+0.0001<r+b[i+3]));
 assert.equal(hit,-1,'cartridge intersects physical conduit '+JSON.stringify({hit,cart}));
};
e.set_thrust(1,0);until(()=>Math.hypot(...S.slice(5,8))>.34,0,45);e.set_thrust(0,0);
assert.equal(e.interface_actions()&512,512);
const consoleEye=S.slice(0,3),consoleRay=state3Ray();
assert.equal(e.world_use_ray(...consoleEye,...consoleRay.map(v=>-v)),0);
assert.equal(e.world_use_ray(...consoleEye,...consoleRay),4202);
assert.equal(e.cargo_cycle_action(4202),0);
guide(10,0);assert.equal(e.cargo_cycle(0),1);assert.equal(stage(),0);assert.equal(e.cargo_event(2),2);
const fills=new Set([e.cargo_cycle(1)]);
while(e.cargo_cycle(0)===1){step();fills.add(e.cargo_cycle(1));assert.equal(stage(),0);assert.deepEqual(center(),initial);}
assert.ok(fills.size>=8);assert.equal(e.cargo_cycle(0),2);assert.equal(e.cargo_cycle(1),1);
assert.equal(e.mission_message()&255,29);assert.equal(e.cargo_cycle_action(4201),0);
assert.equal(e.cargo_scene(4),5);
assert.ok(room().every(r=>r[1]-r[4]>-.40),'no exposed conduit below endpoint assemblies');
let prev=0;
while(e.cargo_scene(3)<.9999999){
 step();const progress=e.cargo_scene(3);
 assert.ok(progress>=prev);prev=progress;
 assert.equal(e.cargo_cycle(8),0,'hidden inside the hull during coolant transfer');
 assert.equal(stage(),0);assert.equal(e.spare_descriptor(8),0);
}
assert.equal(e.mission_message()&255,27);
assert.equal(stage(),0);assert.ok(Math.hypot(...center().map((v,i)=>v-[port[0]-.16,port[1],port[2]][i]))<.0001);
assert.equal(e.cargo_guidance(0),6);
assert.equal(e.world_use_ray(...port.map((v,i)=>v+(i===0?.6:0)),-1,0,0),0,'no pickup through shutter');
assert(e.camera_clip(port[0]+.6,port[1],port[2],port[0]-.06,port[1],port[2])<.97,'closed shutter actually occludes');
step(0,-S[3],-S[4]);
fly(1.62,-.22,-2.18,.65,.10);
for(const [xx, yy, zz] of [[.22,-.14,-2.05],[.17,.02,-1.99],[.12,-.30,-2.05]]){
 fly(xx,yy,zz,.45,.025);
 assert.equal(e.interface_actions()&1024,1024,'front approach sees blue from multiple headings/heights');
 guide(6,4201);
}
fly(.12,-.14,-2.16,.48,.025);
assert.equal(e.interface_actions()&1024,1024);guide(6,4201);
e.interface_command(1);assert.equal(e.cargo_cycle_action(4201),0);e.interface_command(2);
const lever=[1,2,3].map(e.cargo_guidance),eye=S.slice(0,3),aim=lever.map((x,i)=>x-eye[i]);
assert.equal(e.world_use_ray(...eye,...aim.map(x=>-x)),0);
assert.equal(e.world_use_ray(...eye,...aim),4201);
assert.equal(e.cargo_cycle_action(4201),0);assert.equal(e.cargo_event(4),4);guide(11,0);
const start=center(),doors=new Set();let crossed=false;
while(e.cargo_cycle(0)===3){
 doors.add(e.cargo_cycle(2));assert.equal(stage(),0);assert.equal(e.spare_descriptor(8),0);step();
 const p=center();
 assert(Math.abs(p[2]-port[2])<1e-5&&Math.abs(p[1]-port[1])<1e-5);if(e.cargo_cycle(8)===1)assertTubeClear(p);
 if(p[0]>port[0])crossed=true;
}
assert.ok(doors.has(0)&&doors.has(.5)&&doors.has(1));assert(crossed);guide(7,0);
assert.equal(e.cargo_event(5),5);assert.ok(center()[0]>=port[0]+.18999);
assert.deepEqual(worldV().slice(1,3),[0,0]);assert.ok(Math.abs(worldV()[0]-.09)<1e-6);
console.log('PORT',port,'at release',center(),worldV());
const launch=center();
for(let k=0;k<60;k++){step();assertEqualHorizontal();}
function assertEqualHorizontal(){assert.deepEqual(center().slice(1,3),launch.slice(1,3));}
assert.ok(center()[0]>launch[0]+.085,'straight normal free drift');
console.log("REACH-AT-LEVER",S.slice(0,3),center(),e.spare_descriptor(8),e.camera_clip(...S.slice(0,3),...center()));
if(!empty){
 let k=0;
 while(!e.spare_descriptor(8)&&k<1600){
  k++;
  const p=center(),dir=p.map((n,i)=>n-S[i]),v=S.slice(5,8),r=Math.hypot(...dir),speed=.85;
  const desired=dir.map((n,i)=>(n*speed/Math.max(r,.15)-v[i])*2/1.52);
  const cs=Math.cos(S[3]),sn=Math.sin(S[3]);e.set_thrust(desired[0]*cs+desired[2]*sn,desired[0]*sn-desired[2]*cs);
  step(Math.abs(desired[1])>.09?(desired[1]>0?16:32):0);
 }
 e.set_thrust(0,0);
 const pos=S.slice(0,3),vector=center().map((x,i)=>x-pos[i]);
 console.log('PICK',pos,center(),e.spare_descriptor(8),k);
 assert.equal(e.spare_use_ray(...pos,...vector.map(v=>-v)),0);
 assert.equal(e.world_use_ray(...pos,...vector),4001);
 assert.equal(stage(),2);guide(14,0);assert.ok(e.cargo_event(6)>=6);
 assert.notEqual(e.world_use_ray(...pos,...vector),4001,'same cartridge cannot be acquired twice');

}
const expected=empty?1:2;
console.log(empty?'LEFT CARTRIDGE AT CRADLE':'REAL PICKUP',S.slice(0,3),'fuel',e.network_status(1));

const centers = [[44,18,-35],[-36,-18,-43],[-10,39,31]];
const approachSamples=[];
const rackAudit=process.argv.includes('--verify-rack-approach');
const rackGuide=rackAudit?await bindRelayParts(e,readFileSync(process.env.RELAY_PARTS_WASM)):null;
function observeRackApproach(site){
 if(!rackAudit||e.network_route(2)!==0)return;
 const packet=e.mission_message(),target=(packet>>10)&3;
 if(target!==site)return;
 const p=[0,1,2].map(i=>e.mission_target(site,i));
 const dir=p.map((x,i)=>x-S[i]);
 if(Math.hypot(...dir)>8)return;
 const saved=S.slice(3,5);
 const want=[Math.atan2(dir[0],-dir[2]),Math.atan2(dir[1],Math.hypot(dir[0],dir[2]))];
 for(const [w,h] of [[1280,720],[390,844]]){
  e.tick(0,0,want[0]-S[3],want[1]-S[4]); e.project_visual(1,w/h,2);
  const eye=V.slice(38,41);
  let row=-1;
  if(site===2)for(let i=0;i<e.network_shape(2,-1,0);i++)if(e.network_shape(2,i,0)===201)row=i;
  const fixture=row<0?p:[e.network_shape(2,row,1),e.network_shape(2,row,2),
   e.network_shape(2,row,3)+e.network_shape(2,row,6)+.004];
  const clip=e.camera_clip(...eye,...fixture);
  const front=row<0||eye[2]>=e.network_shape(2,row,3);
  const clear=front&&clip>=.97;
  const args=[...eye,...V.slice(54,58),...V.slice(46,48),...V.slice(44,46),1,...V.slice(60,64)];
  const marker=[...rackGuide.waypoint(...args)];
  const code=packet&255;
  if(site===2&&(code===16||code===17)&&((packet>>8)&3)===0&&V[60]===0){
   assert(row>=0);
   const delta=fixture.map((v,j)=>v-eye[j]),[a,b,c,d]=V.slice(54,58),[r,s]=V.slice(46,48),[ox,oy]=V.slice(44,46);
   const qx=a*delta[0]+b*delta[2],qz=-b*delta[0]+a*delta[2],up=c*delta[1]+d*qz,depth=d*delta[1]-c*qz;
   const x=(r*qx+s*up)*ox,y=(-s*qx+r*up)*oy,extent=Math.max(Math.abs(x),Math.abs(y));
   const visible=depth>=.05&&extent<=depth;
   if(!clear)assert.equal(marker[0],0,'Relay marker must not point through obstructed or rear-facing couplers');
   else{
    assert.equal(marker[0],201,'the unobstructed Relay coupler must stay navigable offscreen');
    if(visible){assert.equal(marker[3],0);assert(Math.abs(marker[1]-x/depth)<1e-7&&Math.abs(marker[2]-y/depth)<1e-7);}
    else{
     assert.equal(marker[3],Math.abs(x)>=Math.abs(y)?(x>=0?1:2):(y>=0?3:4));
     assert(Math.abs(Math.max(Math.abs(marker[1]),Math.abs(marker[2]))-.86)<1e-7);
    }
   }
  }
  e.scan_contacts(0,0,1);
  assert.deepEqual([...rackGuide.waypoint(...args)],marker,'the viewport waypoint is independent of the scan cache');
  const scan=[0,1,2,3,4].map(l=>e.scan_value(site+1,l));
  approachSamples.push({site,w,h,clip,front,clear,marker,scan,dist:e.mission_target(site,3)});
 }
 e.tick(0,0,saved[0]-S[3],saved[1]-S[4]);
}
function relative(from,points){const c=centers[from-1];for (const [x,y,z,speed,near] of points){fly(c[0]+x,c[1]+y,c[2]+z,speed,near);observeRackApproach(from);}}
function checkApproachCoverage(){
 if(!rackAudit)return;
 const relay=approachSamples.filter(x=>x.site===2);
 assert(relay.some(x=>x.clear&&x.marker[0]===201&&x.marker[3]===0),'on-screen clear Relay coupler');
 assert(relay.some(x=>x.clear&&x.marker[0]===201&&x.marker[3]!==0),'offscreen clear Relay coupler');
 assert(relay.some(x=>x.clip<.97&&x.marker[0]===0),'obstructed Relay coupler');
 assert(relay.some(x=>!x.front&&x.marker[0]===0),'clear rear silhouette must not be navigated');
 console.log('RACK APPROACH',JSON.stringify(approachSamples));
}
if(!empty){
 const order=[],startFuel=e.network_status(1);
 for(const [id,text] of [[14,30],[15,30],[16,31]]){
  assert.equal(e.cargo_guidance(0),id);assert.equal(e.mission_message(),text);
  assert.equal(e.cargo_guidance(4),0,'air lane has no clickable equipment');
  const pos=[1,2,3].map(e.cargo_guidance);
  const result=e.world_use_ray(...S.slice(0,3),...pos.map((x,i)=>x-S[i]));assert.equal(result,0);
  assert(e.camera_clip(...S.slice(0,3),...pos)>=.97,'guidance points through open air');
  guide(id,0);e.camera_mode(3);for(let i=0;i<28;i++)e.camera_advance(1/60,0);guide(id,0);
  e.camera_mode(2);for(let i=0;i<28;i++)e.camera_advance(1/60,0);
  const from=S.slice(0,3);fly(...pos,.55,.035);
  order.push({id,from,pos,finished:S.slice(0,3)});
 }
 assert.equal(e.cargo_guidance(0),8);assert.equal(e.mission_message()&255,21);
 assert.equal((e.mission_message()>>10)&3,1,'distant Cooling resumes only in open space');
 assert(e.network_status(1)>startFuel-6);
 console.log('PASS local visible route after real catch, no fake action, then Cooling',JSON.stringify(order));
}else{fly(3.15,-.11,-.95,.85);fly(5,-.11,-4.8);fly(10,3.0,-7.0,.9);}
relative(1, [[-.34,-.20,4.3,1.6,.10],[-.34,-.20,2.36,.38,.08]]);

function fixture(id){let n=Math.floor(id/100);for(let i=0;i<e.network_shape(n,-1,0);i++)if(e.network_shape(n,i,0)===id)return [1,2,3].map(c=>e.network_shape(n,i,c));throw Error('no fixture');}
function use(id){const pt=fixture(id),site=Math.floor(id/100);let row=0;while(e.network_shape(site,row,0)!==id)row++;const q=pt.map((x,i)=>{const h=e.network_shape(site,row,i+4)*.97;return Math.max(x-h,Math.min(x+h,S[i]));});e.network_select(id,...q);}
const reject=(id,reason)=>-(id*16+reason);
function hit(id,cam=2){
 e.project_visual(1,390/844,cam);
 const eye=V.slice(38,41),target=fixture(id),dir=target.map((v,i)=>v-eye[i]);
 return e.world_use_ray(...eye,...dir);
}
const coupler=fixture(101);
function coolFixture(ready){assert.equal(e.cooling_fixture_ready(),ready);}

if(process.argv.includes('--receipt')){
 const events=()=>[3,4,5].map(e.suit_event), none=events();
 fly(coupler[0],coupler[1],coupler[2]+2.2,.4,.05);
 console.log('FAR',S.slice(0,8),coupler,hit(101));
 assert.equal(hit(101),reject(101,1));
 assert.equal(e.context_action(),reject(101,1));
 assert.equal(e.camera_mode(1),1);
 for(let i=0;i<28;i++)e.camera_advance(1/60,0);
 assert.equal(hit(101),reject(101,1),'third-person view uses the same physical body range');
 assert.equal(e.camera_mode(1),0);
 for(let i=0;i<28;i++)e.camera_advance(1/60,0);
 assert.deepEqual(events(),none);
 step(0,-S[3],-S[4]);
 e.set_thrust(0,1);
 until(()=>S[7]<-.50,0,60);e.set_thrust(0,0);
 until(()=>S[2]<=coupler[2]+1.12,0,190);
 assert.ok(Math.hypot(...S.slice(5,8))>.30);
 console.log('FAST',S.slice(0,8),hit(101),e.context_action(),events());
 assert.equal(hit(101),reject(101,2));
 assert.equal(e.context_action(),reject(101,2));
 assert.equal(e.network_route(2),0);assert.deepEqual(events(),none);
 if(dockBrake){
  missionObserver.checkDockBrake(hit(101));
  const speed=()=>Math.hypot(...S.slice(5,8));
  const coast=speed();
  for(let i=0;i<3;i++)e.input_advance(1000/60,1);
  assert.ok(Math.abs(speed()-coast)<.001,'releasing thrust does not brake in free flight');
  const keyboard=process.argv.includes('--keyboard');
  if(keyboard)missionObserver.reverseKey(true);else e.input_stick(1,390,0,42);
  const yaw=S[3];
  e.input_pointer(4,0,Number(!keyboard));
  let ticks=0;
  while(speed()>.27&&ticks<90){e.input_advance(1000/60,1);ticks++;}
  if(keyboard)missionObserver.reverseKey(false);else e.input_release(1);
  assert.ok(Math.abs(S[3]-yaw)>.001,'look and reverse thrust were consumed simultaneously');
  assert.ok(speed()<=.27);
  console.log('DOCK BRAKE INPUT',JSON.stringify({keyboard,coast,speed:speed(),ticks}));
 }else{e.set_thrust(0,-1);until(()=>Math.hypot(...S.slice(5,8))<=.27,0,90);e.set_thrust(0,0);}
 const dock=process.argv.includes('--keyboard')?e.context_action():hit(101);
 assert.equal(dock,101);assert.equal(e.network_route(2),1);assert.notEqual(e.suit_event(3),none[0]);
  assert.equal(e.cooling_latch_action(0),0);
 const refill=process.argv.includes('--keyboard')?e.context_action():hit(101);
 assert.equal(refill,101);assert.equal(e.network_status(1),50);assert.equal(e.network_status(0),600);
 const postRefill=events();assert.notEqual(e.suit_event(4),none[1]);
 if(coolingHud){
  coolFixture(-102);
  coolingHud.check('socket-remote');
  coolingHud.rejectQ();
 }

 for(let i=0;i<30;i++)step();
 const remaining=e.network_status(0);assert.ok(remaining<600);
 assert.equal(hit(101),reject(101,8));assert.equal(e.network_status(0),remaining);assert.deepEqual(events(),postRefill);
 assert.equal(e.network_route(2),1);
 if(process.argv.includes('--normal-cooling-berth')){
  coolFixture(-102);
  const before=S.slice(0,3);
  let ticks=0;
  function moveIntoReach(id){
   const panel=fixture(id);
   // Stop on the game’s physical reach test, not an arbitrary test-only parking coordinate.
   const service=[panel[0],panel[1],coupler[2]+.8];
   while(e.cooling_fixture_ready()!==id&&ticks<520){
    const delta=service.map((x,i)=>x-S[i]), cos=Math.cos(S[3]), sin=Math.sin(S[3]);
    const strafe=delta[0]*cos+delta[2]*sin, forward=delta[0]*sin-delta[2]*cos;
    e.set_thrust(Math.max(-1,Math.min(1,strafe*3)),Math.max(-1,Math.min(1,forward*3)));
    step(Math.abs(delta[1])<.024?0:(delta[1]>0?16:32));ticks++;
    assert.equal(e.network_route(2),1,'service movement must not release the tether');
   }
   e.set_thrust(0,0);
   assert.equal(e.cooling_fixture_ready(),id,'ordinary movement brings the actual fixture within reach');
  }
  moveIntoReach(102);
  assert(Math.hypot(...S.slice(0,3).map((x,i)=>x-before[i]))>.5);
  const parked=S.slice(0,3);
  for(let i=0;i<10;i++)step();
  assert.deepEqual(S.slice(0,3),parked,'releasing input holds position on the tether');
  assert.equal(hit(102),102,'seat the carried coolant without undocking');
  assert.equal(stage(),3);
  moveIntoReach(103);
  assert.equal(hit(103),103,'lock the latch without a special offset redock');
  assert.equal(stage(),4);
  assert.equal(e.network_route(2),1);
  console.log('PASS first ordinary Cooling berth: tethered traverse, physical seat and lock',ticks);
  process.exit(0);
 }
 if(coolingHud)coolingHud.releaseByKeyboard();else e.network_release();
 step();assert.equal(e.network_route(2),0);
 fly(coupler[0],coupler[1],coupler[2]+2.4,.55,.05);
 relative(1, [[-.34,-.20,4.3,1.6,.10],[-.34,-.20,2.36,.38,.08]]);
 assert.equal(hit(103),reject(103,4),'can see actual latch, but not docked');
 assert.equal(e.context_action(),101);
 assert.equal(e.network_route(2),1);
 const offsetDock=events();
 assert.equal(hit(103),reject(103,7),'physical latch refuses before cartridge seated');assert.deepEqual(events(),offsetDock);
 use(101);assert.equal(e.network_status(0),600);assert.notEqual(e.suit_event(4),postRefill[1]);
 // The following physical maintenance is naturally reachable from this offset berth.

 assert.equal(e.context_action(),102,'keyboard seats actual physical cartridge');
 assert.equal(stage(),3);
 if(coolingHud){
  coolingHud.releaseByKeyboard();
  fly(coupler[0]-.20,coupler[1]-.14,coupler[2]+1.05,.50,.05);
  assert.equal(hit(101),101);assert.equal(hit(101),101);
  coolFixture(-103);
  coolingHud.check('latch-remote');
  coolingHud.rejectQ();
  coolingHud.releaseByTouch();
  fly(coupler[0],coupler[1],coupler[2]+2.4,.55,.05);
  relative(1, [[-.34,-.20,4.3,1.6,.10],[-.34,-.20,2.36,.38,.08]]);
  assert.equal(e.context_action(),101);use(101);
 }
 assert.equal(e.context_action(),103,'keyboard locks actual physical latch');assert.equal(stage(),4);
 assert.equal(hit(103),reject(103,8));
 assert.equal(e.mission_message()&255,8);
 const finished=events();
 e.network_release();step();
 // Inspect a real fixture from behind actual Cooling hull, without changing pilot pose by injection.
 fly(42.7,17.5,-29.0,.7,.06);
 fly(39,17.5,-29.0,.7,.06);
 fly(39,17.82,-33.74,.7,.06);
 fly(40.24,17.82,-33.74,.5,.06);
 assert(e.camera_clip(...S.slice(0,3),...coupler)<.90,'real station body crosses the ray');
 assert.equal(hit(101),0,'hull in the ray may not reveal or activate hidden coupler');assert.equal(e.network_route(2),0);assert.deepEqual(events(),finished);
 console.log('PASS natural release/delivery to Cooling; range -> speed -> brake -> dock -> reject early latch -> fill once -> physical seat/lock',process.argv.includes('--keyboard')?'Space':'ray',events());
 process.exit(0);
}
use(102);assert.equal(stage(),expected);use(101);assert.equal(e.network_route(2),1);use(103);assert.equal(stage(),expected);use(202);assert.equal(stage(),expected);
const fuelBeforeCooling=e.network_status(1);assert.ok(fuelBeforeCooling<48);use(101);assert.equal(e.network_status(1),50);assert.equal(e.network_status(0),600);assert.equal(e.mission_message()&255,empty?18:19);
console.log('DOCKED',S.slice(0,3),'fuel',e.network_status(1));if(!empty)guide(12,0);
e.network_select(199,...fixture(102));e.network_select(102,0,0,0);assert.equal(stage(),expected);
assert.equal(e.cooling_latch_action(1),0);assert.equal(e.interface_actions()&256,0);assert.equal(e.context_action(),empty?0:102);assert.equal(e.mission_message()&255,empty?18:20);assert.equal(stage(),empty?1:3);assert.equal(e.network_status(3),empty?0:1);use(102);assert.equal(stage(),empty?1:3);
if(empty){assert.equal(e.cooling_latch_action(0),0);assert.equal(e.cooling_latch_action(1),0);}else{
 guide(13,0);assert.equal(e.cooling_latch_action(0),103);assert.equal(e.interface_actions()&256,256);
 assert.equal(e.cooling_latch_action(99),0);assert.equal(stage(),3);
 e.interface_command(1);assert.equal(e.cooling_latch_action(0),0);assert.equal(e.cooling_latch_action(1),0);assert.equal(e.interface_actions()&256,0);
 e.interface_command(2);assert.equal(stage(),3);
 assert.equal(e.cooling_latch_action(1),103);assert.equal(e.cooling_latch_action(1),0);assert.equal(e.interface_actions()&256,0);
}assert.equal(e.mission_message()&255,empty?18:8);assert.equal(stage(),empty?1:4);assert.equal(e.network_status(3),empty?0:2);use(103);assert.equal(stage(),empty?1:4);
if(!empty){goal(101,0);console.log("CARGO GUIDE",JSON.stringify(seen));}
if(coolingHud&&!empty){
 coolingHud.check('ready-relay');
 coolingHud.releaseByTouch();
 assert.equal(e.network_route(2),0);
 assert.equal((e.mission_message()>>10)&3,2,'leaving Cooling targets Relay');
}else{e.network_release();}
if(!empty)goal(201);assert.equal(stage(),empty?1:4);e.spare_take();assert.equal(stage(),empty?1:4);
e.relay_render_ready(1);

for (const n of [1,2,3]){
 const site=centers[n-1];
 const port=fixture(n*100+1);
 assert(Math.hypot(...port.map((v,j)=>v-site[j]))<4);
 const body=[1,2,3].map(k=>e.network_shape(n,0,k)); assert(e.camera_clip(body[0],body[1],body[2]+8,...body)<.99);
 const origin=[0,0,0], target=[0,1,2].map(c=>e.mission_target(n,c));
 assert(Math.hypot(...target.map((v,j)=>v-port[j]))<.35);
 const prop=Array.from({length:3},(_,k)=>e.field_debris(3*n,k+1));
 if(process.env.SEED_WORLD!=="1")assert(Math.hypot(...prop.map((v,j)=>v-site[j]))<13);
 else{assert(prop.every(Number.isFinite));assert.equal(e.field_prop(3*n,16),8001+3*n);}
 console.log('GEOMETRY',n,site,port,target);
}
relative(1,[[-.34,-.2,5.5,1.0,.14]]);
relative(2,[[-1.4,-4.6,7.0,1.6,.14],[-1.4,-4.6,1.77,1.0,.14],[-1.4,-3.19,1.77,.5,.15]]);
use(201);assert.equal(e.network_route(2),2);goal(201);
if(process.argv.some(v=>["--ignore","--hold","--deflect"].includes(v))){
use(201);goal(202);
if(relayCue){
 assert.equal(Boolean(e.mission_message()&16384),false,'first Relay berth is outside dial reach');
 missionObserver.checkRelayService();
 e.network_release();step();
 relative(2,[[-1.4,-4.6,1.77,.65,.14],[.04,-4.6,1.77,.65,.12],[.04,-3.14,1.77,.4,.07]]);
 use(201);assert.equal(e.network_route(2),2);use(201);
 assert.equal(Boolean(e.mission_message()&16384),true,'redocking at the near end brings the real dial within reach');
 missionObserver.checkRelayService();
 const keyboard=process.argv.includes('--keyboard');
 for(const id of [202,203]){
  const eye=S.slice(0,3),object=fixture(id);
  assert.equal(Boolean(e.mission_message()&16384),true,'the intended service fixture is in reach');
  const actual=keyboard?e.context_action():e.world_use_ray(...eye,...object.map((v,i)=>v-eye[i]));
  console.log('RELAY PRODUCTION ACTION',JSON.stringify({keyboard,id,actual,job:e.network_route(5)}));
  assert.equal(actual,id,'the real contextual key or ray chooses the indicated fixture');
  assert.equal(e.network_route(5),id-201);
  if(id===202)missionObserver.checkRelayService();
 }
 console.log('PASS Relay berth → use dial and lock via production action');
 process.exit(0);
}
e.network_release();step();goal(4501,0);
relative(2,[[-1.4,-4.6,1.77,.6,.14]]);
relative(2,[[-1.2143,-4.6,.223,.55,.09]]);
relative(2,[[-1.2143,-3.7976,.223,.55,.035]]);
console.log('AT INTERCEPT',S.slice(0,8),e.debris_pose(22),e.network_status(1));
goal(4501,0);e.interface_command(1);goal(0,0);e.interface_command(2);goal(4501,0);
const pilotAtLaunch=S.slice(0,8);
const attempt = process.argv.includes('--ignore')?'ignore':process.argv.includes('--hold')?'hold':'deflect';
e.debris_control(4); assert.equal(e.debris_pose(0),1);assert.equal(e.debris_status(0),1);goal(0,0);
const rockAtLaunch=Array.from({length:15},(_,i)=>e.debris_pose(i));
const guidance=typeof e.interception_guidance==='function';
const contextual=process.argv.includes('--contextual');
const seen=new Set();let armedAt=-1,readySteps=0;
if(guidance){
 assert.equal(e.interception_guidance(0),2);
 assert.ok(e.interception_guidance(1)>.13);assert.equal(e.interface_actions()&16,0);
}
if(attempt!=='ignore'&&!contextual)e.debris_control(1);
let gripAt=-1,warnClear=-1,min=Infinity,final=0,radial=0;
for(let i=0;i<1000&&e.debris_pose(0);i++){
 if(guidance){
  const phase=e.interception_guidance(0),gap=e.interception_guidance(1);
  seen.add(phase);if(phase===5)readySteps++;
  if(phase===2){assert.ok(gap>.13);assert.equal(e.interface_actions()&16,0);}
  if(phase===3||phase===4)assert.equal(e.interface_actions()&16,0);
  if(phase===5||phase===6||phase===7)assert.equal(e.interface_actions()&16,16);
  if(goals&&phase===7){assert.equal(e.mission_goal(0),0);assert.equal(e.mission_goal(4),0);}
  if(phase===5&&contextual&&attempt!=='ignore'&&armedAt<0){
   assert.ok(gap<=.13);e.debris_control(1);armedAt=i;assert.equal(e.interception_guidance(0),6);
  }
 }
 const d=[1,2,3].map((j,k)=>e.debris_pose(j)-[-36.81,-20.53,-42][k]);final=Math.hypot(...d);min=Math.min(final,min);radial=d.reduce((sum,x,k)=>sum+x*e.debris_pose(11+k),0);
 if(gripAt<0&&e.debris_status(5)>0){gripAt=i;if(attempt==='deflect')e.input_key(0,1);}
 if(gripAt>=0&&warnClear<0&&e.debris_status(0)===0)warnClear=i;
 if(gripAt>=0&&i===gripAt+66){e.debris_control(2);e.input_key(0,0);}
 ephemera?.(true,true,1,raw.kit_status());
 e.input_advance(1000/60,1);
}
console.log({attempt,gripAt,warnClear,min,final,radial,damage:e.debris_status(7),pilot:S.slice(0,8)});
console.log("RESULT "+JSON.stringify({attempt,pilotAtLaunch,rockAtLaunch,gripAt,warnClear,min,final,radial,damage:e.debris_status(7)}));
assert.equal(e.debris_pose(0),0,'rehearsal ended');
if(guidance){
 assert.equal(e.interception_guidance(0),0);assert.equal(e.interface_actions()&16,0);
 assert(seen.has(2));if(attempt!=='ignore')assert(seen.has(7));
 if(contextual&&attempt!=='ignore')assert(armedAt>=0&&gripAt>=armedAt);
 console.log('GUIDANCE', [...seen], 'armed at',armedAt,'actual grip',gripAt,'unarmed ready frames',readySteps);
}
if(attempt==='deflect'){
 assert.ok(gripAt>0&&warnClear>gripAt&&warnClear-gripAt<6);
 goal(301);assert.equal(e.debris_status(7),0);assert.ok(min>.58&&radial>0&&final>min+.25);
 assert.equal(e.network_route(5),0,"interception does not change physical relay controls");
 assert.equal((e.mission_message()>>10)&3,3,"successful deflection selects Power");
}else{
 assert.equal(e.debris_status(7),220);assert.equal(e.debris_status(6),1);
 assert.notEqual((e.mission_message()>>10)&3,3,"impact and holding alone cannot advance");
 if(attempt==='hold')assert.ok(gripAt>0);
 const desc=(slot,lane)=>e.relay_part_descriptor(slot,lane);
 const assertStillBroken=()=>{assert.equal(e.debris_status(7),220);assert.equal(e.network_shape(2,10,0),0);};
 const surfaceUse=id=>{const center=fixture(id);let site=Math.floor(id/100),row=0;while(e.network_shape(site,row,0)!==id)row++;const local=center.map((c,i)=>{const r=e.network_shape(site,row,i+4)*.97;return Math.max(c-r,Math.min(c+r,S[i]));});e.network_select(id,...local);};
 function pick(slot){
   assert.equal(desc(slot,0),1);
   const target=goals&&slot===1?[1,2,3].map(lane=>e.mission_goal(lane)):[2,3,4].map(lane=>desc(slot,lane));
   fly(target[0],target[1]-.28,target[2]+.34,.40,.12);
   const eye=S.slice(0,3),aim=target.map((v,i)=>v-eye[i]);
   assert.equal(e.relay_part_use_ray(...eye,...aim.map(x=>-x)),0,'reversed ray');
   e.interface_command(1);
   assert.equal(e.world_use_ray(...eye,...aim),0,'paused ray');
   e.interface_command(2);
   assert.equal(e.world_use_ray(...eye,...aim),4100+slot);
   assert.equal(desc(slot,0),2);
   verifyPacket("carried-"+slot);
 }
 function returnDock(){
   relative(2,[[-1.4,-4.6,1.77,.65,.14]]);
   relative(2,[[0.04,-4.6,1.77,.65,.12]]);
   relative(2,[[0.04,-3.14,1.77,.4,.07]]);
   surfaceUse(201);assert.equal(e.network_route(2),2);surfaceUse(201);
 }
 goal(4101);
 assert.equal(desc(1,0),1);
 assert.equal(desc(2,0),1);assert.equal(e.network_shape(2,10,0),0);assert.equal(e.network_shape(2,11,0),221);
 verifyPacket("broken-live");
 assert.equal(e.mission_message()&255,23);
 assert.notEqual(desc(1,1),desc(2,1));
 assert.equal(e.relay_part_take(2),0,'no remote grab');
 e.debris_control(5);assertStillBroken();
 let beforeDrop=[2,3,4].map(lane=>desc(2,lane));
 if(attempt==='ignore'){
 pick(2);goal(0,0);
 assert.equal(e.relay_part_take(1),0,'cannot swap out an already carried item');
 returnDock();
 e.debris_control(5);assertStillBroken();
 surfaceUse(203);assert.equal(e.network_route(5),0);
 e.network_select(220,...fixture(202));assert.equal(e.network_route(5),0);assertStillBroken();
 e.network_select(202,...fixture(203));assert.equal(e.network_route(5),0);
 surfaceUse(202);assert.equal(e.network_route(5),1);assert.equal(e.relay_effects(4),0);
 e.debris_control(5);assertStillBroken();
 surfaceUse(203);assert.equal(e.network_route(5),2);assertStillBroken();
 e.debris_control(5);assertStillBroken();
 assert.equal(e.mission_message()&255,24);
 assert.equal(e.interface_actions()&4,0);
 assert.equal(desc(2,0),2,'incorrect actual part stays attached to suit');
 assert.equal(e.relay_part_take(0),0,'no dropping into active berth');
 if(verifyWrongPart){
  missionObserver.checkWrongRelayPart(true);
  if(process.argv.includes('--keyboard'))missionObserver.releaseByKeyboard(2);
  else missionObserver.releaseByTouch(2);
  assert.equal(desc(2,0),2,'releasing the berth alone does not drop the keyboard');
  missionObserver.checkWrongRelayPart(false);
 }else{e.network_release();}
 step();
 relative(2,[[0.05,-4.6,1.77,.55,.11]]);
 beforeDrop=[2,3,4].map(lane=>desc(2,lane));
 if(verifyWrongPart)missionObserver.dropWrongRelayPart(!process.argv.includes('--keyboard'));
 else assert.equal(e.relay_part_take(0),1);
 assert.equal(desc(2,0),1,'wrong part is now loose');
 goal(4101);
 assert.deepEqual([2,3,4].map(lane=>desc(2,lane)),beforeDrop,'wrong item persists at actual release pose');
 pick(1);goal(201);
 }else{
   pick(1);
   assert.equal(e.mission_message()&255,11);
   returnDock();goal(202);
   e.debris_control(5);assertStillBroken(); // Correct part still cannot bypass isolation.
   assert.equal(e.interface_actions()&4,0);
   surfaceUse(202);assert.equal(e.network_route(5),1);goal(203);assert.equal(e.relay_effects(4),0);
   e.debris_control(5);assertStillBroken(); // Correct part still cannot bypass lock.
   assert.equal(e.interface_actions()&4,0);
   surfaceUse(203);assert.equal(e.network_route(5),2);
   goal(220,1);assert.equal(e.interface_actions()&4,4);
   e.network_release();step();
 }
 const carried=[2,3,4].map(lane=>desc(1,lane));
 e.debris_control(5);assertStillBroken();assert.equal(desc(1,0),2);
 returnDock();
 assert.notDeepEqual([2,3,4].map(lane=>desc(1,lane)),carried,'correct part follows the player');
 e.interface_command(1);e.debris_control(5);assertStillBroken();e.interface_command(2);
 e.debris_control(5);
 assert.equal(e.debris_status(7),0);assert.equal(e.relay_effects(3),0);assert.equal(e.relay_effects(4),1);
 assert.equal(desc(1,0),3);assert.equal(e.network_shape(2,10,0),220);
 assert.equal(e.network_shape(2,11,0),221);
 verifyPacket("mounted");
 assert(cases["0:visible"]&&cases["1:visible"]&&cases["0:occluded"]&&cases["1:occluded"],JSON.stringify(cases));
 console.log("PASS exact engine packet 1P/3P",counts,cases);
 assert.deepEqual([2,3,4].map(lane=>desc(1,lane)),[1,2,3].map(lane=>e.network_shape(2,10,lane)));
 assert.equal(desc(2,0),1);
 assert.deepEqual([2,3,4].map(lane=>desc(2,lane)),beforeDrop);
 const repairedSerial=e.relay_effects(2);e.debris_control(5);assert.equal(e.relay_effects(2),repairedSerial);
 console.log('PASS relay restore: actual wrong item and wrong order rejected; correct installation restores visible dish descriptor');
 if(!process.argv.includes("--power")){e.reset();assert.equal(desc(1,0),0);assert.equal(desc(2,0),0);}
}

if(!process.argv.includes("--power"))process.exit(0);
}
e.network_release();step();
relative(2,[[-1.4,-4.6,7.0,1,.14]]);
goal(301);
const power=fixture(301);
fly(power[0],power[1],power[2]+6,1.7,.15);
fly(power[0],power[1],power[2]+1.13,.55,.11);
use(301);assert.equal(e.network_route(2),3);goal(301);
use(301);goal(302);
console.log('PASS translated sites with real rails/cargo/propulsion to all 3 docks');
const p=()=>[1,2,3].map(j=>e.power_part(j));
assert.equal(e.network_shape(3,8,0),318);
assert.equal(e.power_action(303),0);
const socket=p();
e.network_release();step();
fly(socket[0]-.4,socket[1],socket[2]+1.15,.5,.12);
use(301);
assert.equal(e.network_route(2),3);
use(301);goal(302);
use(303);assert.equal(e.power_part(0),0);
const relayUnattempted=process.argv.includes("--unattempted");
if(verifyPowerPrerequisite)missionObserver.checkPowerPrerequisite(relayUnattempted);
if(relayUnattempted){
 use(302);assert.equal(e.power_part(0),0);assert.equal(e.power_part(8),0);
 if(verifyPowerPrerequisite){
  if(process.argv.includes('--keyboard'))missionObserver.releaseByKeyboard(3);
  else missionObserver.releaseByTouch(3);
  assert.equal((e.mission_message()>>10)&3,2,'after releasing an unavailable Power berth, the mission points back to Relay');
 }
 console.log("PASS unfired Relay never unlocks Power");process.exit(0);
}
use(302);assert.equal(e.power_part(0),1);goal(303);
use(302);assert.equal(e.power_part(0),1);
use(303);assert.equal(e.power_part(0),2);goal(301);
assert.deepEqual(p(),socket);assert.equal(e.network_shape(3,8,0),0);
for(let k=0;k<40;k++)step();
assert(p()[2]>socket[2]+.05);
use(302);assert.equal(e.power_part(0),2);
if(verifyPowerHud){
 assert.equal(e.network_route(2),3);
 assert.equal(e.power_part(7),0,'module cannot be focused while tethered');
 assert.equal(e.power_action(304),0,'module cannot be grabbed before releasing the berth');
 missionObserver.checkPowerRecovery(true);
 if(process.argv.includes('--keyboard'))missionObserver.releaseByKeyboard(3);
 else missionObserver.releaseByTouch(3);
}else{e.network_release();}
step();
assert.equal(e.network_route(2),0);
if(verifyPowerHud)missionObserver.checkPowerRecovery(false);
goal(304);
const moving=p();fly(moving[0],moving[1]+.12,moving[2]+.80,.45,.04);
const here=S.slice(0,3), ray=p().map((v,k)=>v-here[k]);
console.log("MODULE PICK",here,p(),e.power_part(7),e.camera_clip(...here,...p()));
assert(Math.abs(e.power_part(9))+Math.abs(e.power_part(10))>0.0001,"suit sweep imparted lateral velocity to the free module");
assert.equal(e.world_use_ray(...here,...ray.map(v=>-v)),0);
assert.equal(e.world_use_ray(...here,...ray),304);
assert.equal(e.power_part(0),3);goal(318,0);
assert.ok(e.power_reseat(0)>=2&&e.power_reseat(0)<=5);
assert.deepEqual([1,2,3].map(j=>e.power_reseat(j)),socket);
assert.ok(e.power_reseat(4)>.06);
e.project_visual(1,390/844,2);
assert.equal(V[60],9,'Wosy projects the actual Power socket rather than an old waypoint');
assert.equal(e.power_part(7),0,'no ready control before alignment');
const before=p(),vu=[9,10,11].map(j=>e.power_part(j));assert.equal(e.power_action(305),305);
assert.deepEqual(p(),before);assert.deepEqual([9,10,11].map(j=>e.power_part(j)),vu);
assert.equal(e.power_action(305),0);assert.equal(e.power_action(304),304);
assert.equal(e.power_action(303),0);
fly(socket[0],socket[1]+.12,socket[2]+.91,.32,.015);
for(let k=0;k<100;k++)step();
goal(303,1);assert.equal(e.power_reseat(0),6);assert.ok(e.power_reseat(4)<=.06);assert.ok(e.power_reseat(5)<=.2);assert.equal(e.power_part(7),303);
console.log('SEAT',p(),socket,S.slice(0,8));
const pointId=303;
let ix=0;while(e.network_shape(3,ix,0)!==pointId)ix++;
const where=[1,2,3].map(i=>e.network_shape(3,ix,i));
where[2]+=e.network_shape(3,ix,6);
const project=(point,visual)=>{
 const [dx,dy,dz]=point.map((n,i)=>n-visual[38+i]),[a,b,c,d]=visual.slice(54,58),[r,s]=visual.slice(46,48),[ox,oy]=visual.slice(44,46);
 const xx=a*dx+b*dz,zz=-b*dx+a*dz,yy=c*dy+d*zz,depth=d*dy-c*zz;
 return [(r*xx+s*yy)*ox/depth,(-s*xx+r*yy)*oy/depth];
};
const dim=process.argv.find(o=>o.startsWith('--tap='))?.slice(6);
if(dim){
 const [w,h]=dim.split('x').map(Number);
 const before=S.slice(0,38),gap=e.power_reseat(4),speed=e.power_reseat(5);
 e.project_visual(1,w/h,2);
 const [nx,ny]=project(where,V);
 const x=(1+nx)*w/2,y=(1-ny)*h/2;
 console.log('LATCH viewport',w,h,'actual pixel',x,y,'marker pixel',(1+V[61])*w/2,(1-V[62])*h/2,'camera',V.slice(38,48));
 if(!process.argv.includes('--observe')){
  assert(x>24&&x<w-24&&y>24&&y<h-24,'real fixture must be visibly inside screen');
  assert.equal(V[60],9);assert.equal(V[63],0);assert.ok(Math.abs(V[61]-nx)<.015&&Math.abs(V[62]-ny)<.015);
 }
 assert.deepEqual(S.slice(0,38),before,'presentation never writes flight/pose state');assert.equal(e.power_reseat(4),gap);assert.equal(e.power_reseat(5),speed);
 const cam={eye:V.slice(38,41).map(Math.fround),basis:V.slice(54,58).map(Math.fround),optics:V.slice(44,46).map(Math.fround),roll:V.slice(46,48).map(Math.fround)};
 if(process.argv.includes('--observe'))assert.equal(e.power_action(303),303);
 else assert.equal(actualRay(nx,ny,cam),303,'same rendered camera ray must really seat id303');
}else assert.equal(e.power_action(303),303);
assert.equal(e.power_part(0),4);goal(302);assert.equal(e.power_reseat(0),0);assert.equal(e.network_shape(3,8,0),318);
use(302);assert.equal(e.power_part(0),5);goal(0,0);assert.equal(e.mission_message()&255,1,"both valid Relay outcomes permit actual mission completion");assert.equal((e.mission_message()>>10)&3,0,"completed mission has no false next target");assert.equal(e.power_part(8),7);
use(302);assert.equal(e.power_part(8),7);
assert(carried>60&&maxClosure>.5&&poseRows>1,'observe settled Power animation from real mission');
if(!process.env.LEGACY)assert(physicalMassRows>1,'settled brace uses actual 8kg rigid module, not 24kg');
console.log('PASS Power: isolate, actual extraction, direct ray pick, release, seat, energize; out-of-order and duplicate rejected');

console.log('VERIFIED OBJECTIVES',JSON.stringify(verifiedGoals));
checkApproachCoverage();
finishArc();
