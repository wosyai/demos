import {screenRay} from './fixtures/presented-ray-before.mjs';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const engineBytes=readFileSync(process.argv[2]??process.env.ORBITAL_TEST_WASM??new URL('../.wosy/artifacts/app/dev/main/main',import.meta.url));
const w=new WebAssembly.Module(engineBytes);
const nativePackage=process.argv.find(arg=>arg.startsWith('--native-package='))?.slice('--native-package='.length);
const clearance=process.argv.includes('--hatch-clearance')||Boolean(nativePackage);let e,S,V,lid,rigRow;
const im={};for(const {module,name} of WebAssembly.Module.imports(w)){(im[module]??={})[name]=name==='frame'?(p,n)=>{S=Array.from(new Float32Array(e.memory.buffer,p,n));}:name==='visual'?(p,n)=>{V=Array.from(new Float64Array(e.memory.buffer,p,n));}:()=>0;}
if(clearance){
 im.orbital.indexed=(vp,vn,ip,inCount,kind)=>{if(kind===8&&vn>0)lid=Array.from(new Float32Array(e.memory.buffer,vp,vn));};
 im.orbital.avatar_rig=(p,n)=>{rigRow=Array.from(new Float64Array(e.memory.buffer,p,n));};
}
e=new WebAssembly.Instance(w,im).exports;e._start();e.select_deck(1);
const cargoComparison=process.argv.includes('--compare-cargo')?
 await (await import('./fixtures/compare-standalone-cargo.mjs')).compareCargo(e,engineBytes):null;
// Passive draw-command QA in a fixed visible exterior view, without a tracked
// target. Uses the tick's real flight record and the engine's real horizon.
// ORBITAL_DRIFT_WASM and ORBITAL_OPENING_WASM can name exact artifacts for replay.
const drift=process.argv.includes('--compare-drift')?
 await (await import('./verify-drift-overlay.mjs')).compareDrift(e):null;
let driftFrames=0,driftDraws=0,driftSamples=0,impactFrames=0,cachedDraws=0;
const ankleTracks=[null,null];let largestBootResponse=0;
const step=(k=0,x=0,y=0)=>{
 e.tick(1/60,k,x,y);
 if(cargoComparison)cargoComparison.sample(S.slice(0,3));
 if(drift){
  const row=drift.step({frame:S,now:++driftFrames*1000/60});
  driftDraws+=row.origin.length;impactFrames+=row.type.filter(type=>type===1).length;
  if(row.samples===driftSamples)cachedDraws+=row.origin.length;
  driftSamples=row.samples;
 }
 if(process.argv.includes('--verify-leg-ik'))for(let side=0;side<2;side++){
  const at=n=>Array.from({length:3},(_,i)=>e.eva_leg_sample(side,n+i));
  const hip=at(1),knee=at(4),toe=at(10),ankle=[toe[0],toe[1],toe[2]-.17];
  const dist=(a,b)=>Math.hypot(...a.map((v,i)=>v-b[i]));
  assert(Math.abs(dist(hip,knee)-.42)<.0002&&Math.abs(dist(knee,ankle)-.41)<.0002,'both leg bones retain length through thrust, bracing and release');
  if(!ankleTracks[side])ankleTracks[side]=ankle;
  largestBootResponse=Math.max(largestBootResponse,dist(ankle,ankleTracks[side]));
 }
},until=(f,k=0,n=750)=>{for(let j=0;j<n&&!f();++j)step(k);assert.ok(f(),'did not arrive: '+JSON.stringify(S.slice(0,20)));};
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
if(process.argv.includes("--physical-hatch-push")){
 fly(-.55,-.06,-2.36,.45,.035);
 e.set_thrust(0,0);
 const start=S.slice(0,3), closed=process.argv.includes("--closed-control");
 const originalFuel=e.network_status(1);
 if(!closed)assert.equal(e.cargo_cycle_action(4201),4201);
 let maxTravel=0, previous=e.cargo_shell(2,0), motionFrames=0;
 for(let i=0;i<150;i++){
  step();
  const progress=e.cargo_shell(2,0);
  assert(progress>=previous-1e-6,"the panel cannot reverse from contact");
  if(progress>previous+1e-6)motionFrames++;
  previous=progress;
  maxTravel=Math.max(maxTravel,Math.hypot(...S.slice(0,3).map((x,k)=>x-start[k])));
 }
 assert.equal(e.network_status(1),originalFuel,"the astronaut uses no impulse during contact");
 if(closed){assert.equal(e.cargo_cycle(0),2);assert.equal(motionFrames,0);assert(maxTravel<.12);}
 else{assert.equal(e.cargo_cycle(0),4);assert(motionFrames>=20);assert(maxTravel>.4);}
 console.log("PASS physical hatch push",JSON.stringify({closed,frames:150,motionFrames,maxTravel}));
 process.exit(0);
}
if(clearance){
 fly(-.55,-.06,-2.36,.45,.035);
 let solve;
 if(nativePackage){
  const {join}=await import('node:path');
  const {nativeHatchPose}=await import('./fixtures/native-hatch-pose.mjs');
  assert.deepEqual(engineBytes,readFileSync(join(nativePackage,'orbital-engine.wasm')),"the physical hatch engine is the exact packaged one");
  solve=await nativeHatchPose(e,nativePackage);
 }else{
  await import('./fixtures/browser-shader-fetch.mjs');
  const {bindAvatarRig,openApolloGLB}=await import('../web/browser-boundary.mjs');
  const {ApolloPose}=await import('./fixtures/pose-observer.mjs');
  const {bindApolloHandPolicy,bindRelayParts}=await import('./fixtures/component-interlink.mjs');
  const load=(setting,path)=>readFileSync(process.env[setting]??new URL(path,import.meta.url));
  const rel=await bindRelayParts(e,load('RELAY_PARTS_WASM','../.wosy/artifacts/relay_parts/dev/main/main'));
  const hand=await bindApolloHandPolicy(e,load('ORBITAL_APOLLO_HAND_WASM','../.wosy/artifacts/apollo_hand/dev/main/main'));
  const rig=bindAvatarRig(e,p=>{rigRow=null;p();return rigRow;},hand,rel);
  const bytes=load('APOLLO_BODY','../assets/apollo-body.glb');
  const pose=new ApolloPose(openApolloGLB(bytes.buffer.slice(bytes.byteOffset,bytes.byteOffset+bytes.byteLength),rel),rig,rel);
  solve=()=>pose.solve(V.slice(0,38),{contact:null}).joints;
 }
 e.camera_mode(3);for(let n=0;n<10;n++)e.camera_advance(.05,0);assert.equal(e.camera_mode(0),1);
 const start=S.slice(0,3), opening=!process.argv.includes('--closed-control');
 if(opening)assert.equal(e.cargo_cycle_action(4201),4201);
 const hinge=[-1.266,.27,-3.239], prior=new Map();let count=0,maxStep=0,minGap=Infinity, measured=0;
 for(let i=0;i<150;i++){
  step();e.project_visual(1,16/9,2);assert(lid);
  const joints=solve();
  const ring=Array.from({length:lid.length/8},(_,k)=>[lid[k*8],lid[k*8+2]]);
  const center=ring.reduce(([sx,sz],[x,z])=>[sx+x,sz+z],[0,0]).map(x=>x/ring.length);
  const dx=center[0]-hinge[0],dz=center[1]-hinge[2],len=Math.hypot(dx,dz);
  for(const [side,appendage] of Object.entries(joints))for(const [kind,point] of Object.entries(appendage)){
   if(!Array.isArray(point)||point.length!==3||!['wrist','elbow','ankle','knee','hip','palm'].includes(kind))continue;
   const key=side+kind, before=prior.get(key);
   if(before)maxStep=Math.max(maxStep,Math.hypot(...point.map((v,j)=>v-before[j])));
   prior.set(key,point.slice());
   const [x,y,z]=point.map((v,j)=>v-hinge[j]);
   if(Math.hypot((x*dx+z*dz)/len-.639,y)<.639){minGap=Math.min(minGap,(x*dz-z*dx)/len);measured++;}
  }
  count++;
 }
 const travel=Math.hypot(...S.slice(0,3).map((x,k)=>x-start[k]));
 assert.equal(count,150);assert(measured>0&&minGap>.12&&maxStep<.09);
 if(opening){assert.equal(e.cargo_cycle(0),4);assert(travel>.4);}else{assert.equal(e.cargo_cycle(0),2);assert(travel<.12);}
 console.log(nativePackage?'PASS exact packaged Apollo joint clearance against emitted hatch mesh':
  'PASS third-person rendered joint clearance against emitted hatch mesh',JSON.stringify({opening,frames:count,measured,minGap,maxStep,travel}));
 process.exit(0);
}
const lever=[1,2,3].map(e.cargo_guidance),eye=S.slice(0,3),aim=lever.map((x,i)=>x-eye[i]);
assert.equal(e.world_use_ray(...eye,...aim.map(x=>-x)),0);
assert.equal(e.world_use_ray(...eye,...aim),4201);
assert.equal(e.cargo_cycle_action(4201),0);assert.equal(e.cargo_event(4),4);guide(11,0);
const start=center(),doors=new Set();let crossed=false;
for(let opening=0;e.cargo_cycle(0)===3;opening++){
 assert(opening<1500,'hatch failed to clear its swept volume within 25 seconds');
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
 // Compare the rendered prop with the actual solved wrist/palm packet as the pilot turns.
 for(let t=0;t<45;t++){
  step(0,t===4?.45:0,t===12?.20:0);
  const sy=Math.sin(S[21]),cy=Math.cos(S[21]),sp=Math.sin(S[22]),cp=Math.cos(S[22]);
  const right=[cy,0,sy],up=[-sy*sp,cp,cy*sp],forward=[sy*cp,sp,-cy*cp];
  const shoulder=right.map((x,i)=>S[i]-.255*x-.167*up[i]+.085*forward[i]);
  const pole=right.map((x,i)=>-.51*x-up[i]);
  e.avatar_object_pose(...shoulder,...shoulder,...pole,...forward);
  const glove=[0,1,2].map(i=>e.avatar_object_motion(i)+.11*e.avatar_object_motion(i+3));
  assert.equal(e.avatar_object_motion(8),2,'solver is in carrying phase');
  assert(Math.hypot(...center().map((x,i)=>x-glove[i]))<.001,'coolant center stays eleven centimeters along the rendered palm on every frame');
 }
 // Continue with flight controls, not direct positioning or injected mission state.
 for(const route of [14,15,16]){
  if(e.cargo_guidance(0)===route)fly(...[1,2,3].map(e.cargo_guidance),.8,.048);
 }
 assert.equal(e.cargo_guidance(0),8,'after exiting the Kestrel, guidance leads to the real cooling berth');
 const dock=[1,2,3].map(e.cargo_guidance);
 fly(dock[0],dock[1],dock[2]+.86,2,.12);
 const clickMode=process.argv.includes('--click')||process.argv.includes('--click-chase');
 if(process.argv.includes('--click-chase')){
  e.camera_mode(3);for(let i=0;i<10;i++)e.camera_advance(.05,0);
  assert.equal(e.camera_mode(0),1);
 }
 const useFixture=()=>{
  if(!clickMode)return e.context_action();
  e.project_visual(1,16/9,2);
  const eye=V.slice(38,41),focus=[1,2,3].map(e.cargo_guidance);
  return e.world_use_ray(...eye,...focus.map((value,i)=>value-eye[i]));
 };
 assert.equal(useFixture(),101,'mount the coupler');
 if(cargoComparison)cargoComparison.sample(S.slice(0,3));
 assert.equal(useFixture(),101,'refill while docked');
 for(const [id,route,phase] of [[102,12,3],[103,13,4]]){
  assert.equal(e.cargo_guidance(0),route);
  const aim=[1,2,3].map(e.cargo_guidance);
  fly(aim[0],aim[1],aim[2]+.90,.6,.12);
  assert.equal(stage(),phase-1,'arrival alone cannot seat or lock the cartridge');
  assert.equal(useFixture(),id);
  assert.equal(stage(),phase);
  if(cargoComparison)cargoComparison.sample(S.slice(0,3));
 }
 console.log('Cooling satellite: physical egress, approach, dock, refill, seat and lock passed with',clickMode?(e.camera_mode(0)?'third-person click rays':'first-person click rays'):'context input');



}
if(process.argv.includes('--verify-leg-ik')){assert(largestBootResponse>.10,'control inputs move the foot independently of the suit');console.log('Fixed-length legs, max boot displacement:',largestBootResponse);}
console.log("Kestrel internal liquid path → release → physical catch passed.");
if(cargoComparison)cargoComparison.finish();
if(drift){
 assert(driftDraws>0&&driftDraws<driftFrames,'both visible and empty emissions');
 assert(driftSamples>0&&cachedDraws>0&&impactFrames>0,'cache reuse and contact emissions');
 console.log(JSON.stringify({driftFrames,driftDraws,driftSamples,cachedDraws,impactFrames}));
}
