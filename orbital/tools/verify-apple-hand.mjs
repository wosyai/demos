import './fixtures/browser-shader-fetch.mjs';
import fs from 'node:fs';
import assert from 'node:assert/strict';
import {openApolloGLB,ApolloPose,ProceduralPose} from './fixtures/apollo-hand-before.mjs';
import {bindAvatarRig as bindBaseline} from './fixtures/apollo-rig-before.mjs';
import {bindAvatarRig} from '../web/browser-boundary.mjs';
import {bindApolloHandPolicy} from './fixtures/component-interlink.mjs';
import {ApolloPose as Candidate,ProceduralPose as Procedural} from './fixtures/pose-observer.mjs';
import {openApolloGLB as candidateGLB} from '../web/browser-boundary.mjs';
const bin=process.env.ORBITAL_TEST_WASM??new URL('../.wosy/artifacts/app/dev/main/main',import.meta.url);
const M=new WebAssembly.Module(fs.readFileSync(bin));let e,S,V,rigRow;
const im={};for(const {module,name} of WebAssembly.Module.imports(M))(im[module]??={})[name]=name==='frame'?(p,n)=>S=[...new Float32Array(e.memory.buffer,p,n)]:name==='visual'?(p,n)=>V=[...new Float64Array(e.memory.buffer,p,n)]:name==='avatar_rig'?(p,n)=>rigRow=[...new Float64Array(e.memory.buffer,p,n)]:()=>0;
e=new WebAssembly.Instance(M,im).exports;e._start();e.select_deck(1);e.input_advance(1000/60,1);
e.field_begin(Number(process.env.AGE??0));
const col=(i,a,b)=>Array.from({length:b-a+1},(_,n)=>e.field_prop(i,a+n));
const point=i=>col(i,1,3),velocity=i=>col(i,11,13),sub=(a,b)=>a.map((x,i)=>x-b[i]),dot=(a,b)=>a.reduce((s,x,i)=>s+x*b[i],0),mag=a=>Math.hypot(...a);
const cl=(x,min,max)=>Math.max(min,Math.min(max,x));
const step=(k=0,y=0,p=0)=>e.tick(1/60,k,y,p);
function steer(delta){
 const cy=Math.cos(S[3]),sy=Math.sin(S[3]),cp=Math.cos(S[4]);
 e.set_thrust(delta[0]*cy+delta[2]*sy,(delta[0]*sy-delta[2]*cy)/Math.max(.35,cp));
 return Math.abs(delta[1])>.065?(delta[1]>0?16:32):0;
}
function aim(pt){
 const d=sub(pt,S),y=Math.atan2(d[0],-d[2]),p=Math.atan2(d[1],Math.hypot(d[0],d[2]));
 return [cl(Math.atan2(Math.sin(y-S[3]),Math.cos(y-S[3])),-.035,.035),cl(p-S[4],-.035,.035)];
}
function fly(goal,maximum=1.5,near=.12){
 for(let i=0;i<12000;i++){
  const r=sub(goal,S),d=mag(r),v=S.slice(5,8),speed=Math.min(maximum,d*1.25);
  if(d<near&&mag(v)<.23){e.set_thrust(0,0);return;}
  const dir=r.map((t,k)=>cl((t/Math.max(.01,d)*speed-v[k])*1.45,-1,1));
  step(steer(dir));
 }
 throw Error('waypoint '+JSON.stringify({goal,state:S.slice(0,8),fuel:e.network_status(1)}));
}
const i=Number(process.argv[2]??12),id=8001+i, mass=e.field_prop(i,14),heavy=mass>=12;
assert.equal(e.field_prop(i,16),id);
console.log('START',S.slice(0,9),'target',point(i),'mass',mass);
if(i!==12){fly([.30,.17,.75],.6);fly([4.3,2.75,.73],1.3);if(i<3)fly([4.4,4.2,-8.7],1.5);}
const begin=e.field_event(2), startCollisions=e.field_event(1);
const bare=e.field_grip?.(2,0)??0;
assert.equal(bare,0);
const buffer=fs.readFileSync(process.env.APOLLO_BODY??new URL('../assets/apollo-body.glb',import.meta.url));
const asset=openApolloGLB(buffer.buffer.slice(buffer.byteOffset,buffer.byteOffset+buffer.byteLength));
const engineRead=p=>{rigRow=null;p();return rigRow;};
const one=bindBaseline(e,engineRead);
const {bindRelayParts}=await import('./fixtures/component-interlink.mjs');
const skinPolicy=await bindRelayParts(e,fs.readFileSync(process.env.RELAY_PARTS_WASM??new URL('../.wosy/artifacts/relay_parts/dev/main/main',import.meta.url)));
const two=bindAvatarRig(e,engineRead,await bindApolloHandPolicy(e,fs.readFileSync(process.env.ORBITAL_APOLLO_HAND_WASM??new URL('../.wosy/artifacts/apollo_hand/dev/main/main',import.meta.url))),skinPolicy);
const exactAsset=candidateGLB(buffer.buffer.slice(buffer.byteOffset,buffer.byteOffset+buffer.byteLength),skinPolicy);
const poses=[new ApolloPose(asset,one),new Candidate(exactAsset,two,skinPolicy)];
const procedural=[new ProceduralPose(one),new Procedural(two)];
const registered=poses[1];
const expectedMasks=['Left','Right'].map(side=>{
 const words=new Uint32Array(3);
 registered.joints.forEach((node,joint)=>{
  if(registered.nodes[node].name.startsWith(side+'Hand'))words[joint>>>5]|=1<<(joint&31);
 });
 return words;
});
assert.deepEqual(registered.gloveMasks,expectedMasks);
assert.deepEqual(procedural[1].gloveMasks,[new Uint32Array(3),new Uint32Array(3)]);
function parity(old,candidate,frame,opts){
 const a=old.solve(frame,opts),b=candidate.solve(frame,opts);
 assert.equal(a.detailedHand,b.detailedHand);
 assert.deepEqual(a.activeGrip,b.activeGrip);
 let max=0;
 for(let row=0;row<a.palette.length;row++){
  assert(Number.isFinite(a.palette[row])&&Number.isFinite(b.palette[row]));
  max=Math.max(max,Math.abs(a.palette[row]-b.palette[row]));
 }
 assert.ok(max<2e-7,'station gear/rail/neutral pose tolerance: '+max);
 return max;
}
let maxParity=0;
let actual=false, beforeAcquire;
for(let n=0;n<6000;n++){
 const target=point(i),d=sub(target,S),r=mag(d),pv=velocity(i),v=S.slice(5,8);
 const [y,p]=aim(target);
 e.project_visual(1,390/844,2);
 const eye=V.slice(38,41),ray=sub(target,eye);
 const nearWithMomentum=r<.90&&mag(sub(pv,v))<.9;
 if(!heavy&&n%4===0&&S[15]===1){maxParity=Math.max(maxParity,parity(...poses,V.slice(0,38),{contact:null}),parity(...procedural,V.slice(0,38),{contact:null}));}
 if(n%180===0)console.log('TRACK',n,'pilot',S.slice(0,8),'prop',target,'r',r,'ready',e.field_ready?.(id), 'LOS',e.camera_clip(...eye,...target));
 if(!process.argv.includes("--bump")&&nearWithMomentum&&e.field_ready(id)>0){
  assert.equal(e.field_ready(id),heavy?2:1);
  assert.equal(e.field_event(2),begin,'getting within reach must not pick the target up');
  assert.equal(e.field_grip(2,0),0,'a click must precede grip');
  if(!heavy){
    const yaw=S[21],pitch=S[22];
    const right=[Math.cos(yaw),0,Math.sin(yaw)],forward=[Math.sin(yaw)*Math.cos(pitch),Math.sin(pitch),-Math.cos(yaw)*Math.cos(pitch)];
    const up=[-Math.sin(yaw)*Math.sin(pitch),Math.cos(pitch),Math.cos(yaw)*Math.sin(pitch)];
    const local=(x,y,z)=>S.slice(0,3).map((value,k)=>value+x*right[k]+y*up[k]+z*forward[k]);
    const pole=right.map((value,k)=>-.51*value-up[k]);
    e.avatar_object_pose(...local(-.255,-.167,.085),...local(-.2887152623,-.1758412891,.4841333545),...pole,...forward);
    assert.notEqual(e.avatar_object_motion(8),1,'the apple must not trigger a reach animation before pickup');
    assert.equal(e.avatar_object_motion(6),0,'the hand must not close around an unselected apple');
  }
  if(process.argv.includes("--silhouette")){
    assert.equal(i,3,'silhouette replay targets the first exterior tray');
    assert.ok(heavy);
    const axes=[col(i,4,6),col(i,7,9)];
    const [a,b]=axes;
    axes.push([a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]]);
    const radius=e.field_prop(i,10);
    assert.equal(e.field_prop(i,0),5);
    // Find a ray through the legacy picking sphere but outside the tray's
    // oriented interaction volume. Use the real presented camera, no state writes.
    const half=[.758610,.679360,.624259].map(scale=>scale*radius);
    const intersectsBox=dir=>{
     let enter=0,leave=4;
     for(let j=0;j<3;j++){
      const origin=dot(sub(eye,target),axes[j]),speed=dot(dir,axes[j]);
      if(Math.abs(speed)<1e-12){if(Math.abs(origin)>half[j])return false;continue;}
      const times=[(-half[j]-origin)/speed,(half[j]-origin)/speed];
      enter=Math.max(enter,Math.min(...times));leave=Math.min(leave,Math.max(...times));
     }
     return enter<=leave;
    };
    let miss;
    for(const factor of [.2,.35,.5,.65,.8,.92]){
     for(const axis of axes)for(const sign of [-1,1]){
      const dir=ray.map((x,k)=>x+axis[k]*sign*radius*factor);
      const normal=dir.map(x=>x/mag(dir)),projection=dot(ray,normal);
      const perpendicular=mag(ray.map((x,k)=>x-normal[k]*projection));
      if(!miss&&projection>0&&projection<4&&perpendicular<radius*.98&&!intersectsBox(normal))miss=dir;
     }
    }
    assert(miss,'expected visible space inside the old sphere but outside the panel');
    assert.equal(e.world_use_ray(...eye,...miss),0,'clicking beside the tray must not start acquisition');
    assert.equal(e.field_grip(0,15),0,'a miss must not start the reach');
    assert.equal(e.field_event(2),begin);
  }
  assert.equal(e.world_use_ray(...eye,...ray.map(x=>-x)),0);
  if(heavy)beforeAcquire=poses[1].solve(V.slice(0,38),{contact:null}).joints;
  assert.equal(e.world_use_ray(...eye,...ray),id);
  console.log("APPLE-CATCH",JSON.stringify({n,S:S.slice(0,9),V:V.slice(38,46),ray,center:target,propV:pv,ready:e.field_ready(id)}));actual=true;break;
 }
 if(process.argv.includes("--bump")&&e.field_event(1)>startCollisions&&r<.55){
  assert.equal(e.field_grip(2,0),0);
  console.log('PASS genuine suit contact without a grab',JSON.stringify({id,pilot:S.slice(0,8),prop:point(i),old:velocity(i),impulse:e.field_event_strength(1)}));
  process.exit(0);
 }
 const closing=Math.min(1.55,cl((r-(process.argv.includes("--bump")?0:.56))*1.32,-.43,1.55));
 const request=d.map((x,k)=>cl((x/r*closing+pv[k]-v[k])*1.48,-1,1));
 step(steer(request),y,p);
}
assert(actual,'must physically catch the normal scene prop without state writes');
if(!heavy){assert.equal(e.field_event(2),begin+1);assert.equal(e.field_grip(2,0),id);}
if(heavy){
 e.camera_mode(3);for(let j=0;j<12;j++)e.camera_advance(.05,0);
 assert.equal(e.camera_mode(0),1);
 const suit=poses[1],sides=['Left','Right'];let prev, maxCarryStep=0, maxGap=0;
 const solve=()=>suit.solve(V.slice(0,38),{contact:null});
 const coord=(j,name)=>sub(j[name].palm,j[name].shoulder);
 const immediate=solve();
 assert.deepEqual(immediate.activeGrip,[0,0]);assert.equal(e.field_grip(2,0),0);assert.equal(e.field_event(2),begin);
 const snap=Math.max(...sides.map(name=>mag(sub(beforeAcquire[name].palm,immediate.joints[name].palm))));
 assert(snap<.001,'click starts the reach without snapping either palm');
 if(process.argv.includes('--cancel-reach')){
  e.set_thrust(0,0);for(let n=0;n<7;n++)step();e.project_visual(1,16/9,2);
  const before=solve().joints;assert.equal(e.secondary_input(2,1,1,0,0),10);
  const after=solve();assert.deepEqual(after.activeGrip,[0,0]);
  const cancelSnap=Math.max(...sides.map(name=>mag(sub(before[name].palm,after.joints[name].palm))));
  assert(cancelSnap<.006);
  for(let n=0;n<24;n++)step();
  assert.equal(e.field_grip(2,0),0);assert.equal(e.field_grip(0,8),0);assert.equal(e.field_event(2),begin);
  console.log('PASS cancelled reach does not attach cargo',JSON.stringify({id,cancelSnap}));
  process.exit(0);
 }
 let approaching=immediate.joints, maxApproachStep=0, approachFrames=0;
 e.set_thrust(0,0);
 for(;approachFrames<25&&e.field_grip(2,0)===0;approachFrames++){
  const beforePoint=point(i);
  if(approachFrames<11)assert.equal(e.field_event(2),begin,'reach does not apply holding forces');
  step();e.project_visual(1,16/9,2);
  const after=solve();
  for(const name of sides)maxApproachStep=Math.max(maxApproachStep,mag(sub(coord(approaching,name),coord(after.joints,name))));
  assert(mag(sub(beforePoint,point(i)))<.025,'cargo may drift but never teleport');
  approaching=after.joints;
 }
 assert.equal(e.field_grip(2,0),id);assert.equal(e.field_event(2),begin+1);
 assert(approachFrames>=14&&approachFrames<=17&&maxApproachStep<.07,'grip takes about 250 ms and arms move continuously');
 for(let n=0;n<120;n++){
  e.project_visual((n%4)/3,16/9,2);
  const sol=solve();assert.deepEqual(sol.activeGrip,[1,1]);
  for(let side=0;side<2;side++){
   const name=sides[side],a=sol.joints[name],point=[1,2,3].map(k=>e.field_grip(side,k));
   maxGap=Math.max(maxGap,mag(sub(a.palm,point)));
   if(prev)maxCarryStep=Math.max(maxCarryStep,mag(sub(coord(sol.joints,name),coord(prev,name))));
  }
  prev=sol.joints;e.set_thrust(n<60?.6:-.4,n<45?.5:0);step(0,n<25?.012:0,n<22?.004:0);
 }
 assert(maxGap<.012&&maxCarryStep<.023);
 e.project_visual(1,16/9,2);const beforeDrop=solve().joints;
 assert.equal(e.secondary_input(2,1,1,0,0),10);assert.equal(e.field_grip(2,0),0);
 const atDrop=solve();assert.deepEqual(atDrop.activeGrip,[0,0]);
 const releaseSnap=Math.max(...sides.map(name=>mag(sub(beforeDrop[name].palm,atDrop.joints[name].palm))));
 assert(releaseSnap<.001,'release must not teleport either palm');
 let last=atDrop.joints,maxReleaseStep=0;
 e.set_thrust(0,0);
 for(let n=0;n<22;n++){
  step();e.project_visual(1,16/9,2);const sol=solve();
  assert.deepEqual(sol.activeGrip,[0,0]);
  for(const name of sides)maxReleaseStep=Math.max(maxReleaseStep,mag(sub(coord(sol.joints,name),coord(last,name))));
  last=sol.joints;
 }
 assert.equal(e.field_grip(0,8),0);assert.equal(e.field_grip(1,8),0);
 assert(maxReleaseStep<.065,'palms return at a continuous sub-6.5 cm step');
 console.log('PASS heavy cargo in third person',JSON.stringify({id,snap,approachFrames,maxApproachStep,maxGap,maxCarryStep,releaseSnap,maxReleaseStep}));
 process.exit(0);
}
const angle=(a,b)=>Math.acos(cl(dot(a,b)/(mag(a)*mag(b)),-1,1))*180/Math.PI;
const stats=[{roll:0,gap:0,penetration:0,avgGap:0,tips:0},{roll:0,gap:0,penetration:0,avgGap:0,tips:0}];
const last=[null,null];
const byView=[0,0];let held=0,alpha=0;
for(let n=0;n<240;n++){
 assert.equal(e.field_grip(2,0),id);
 const side=e.field_grip(0,0)?0:1,name=side===0?'Left':'Right';
 const contact=[1,2,3].map(j=>e.field_grip(side,j)),normal=[4,5,6].map(j=>e.field_grip(side,j));
 const radius=e.field_prop(i,10),center=point(i);
 assert(Math.abs(mag(sub(contact,center))-radius)<1e-7);
 e.camera_mode(n%30<15?2:3);e.camera_advance(1/60,0);
 const w=n%2?390:1920,h=n%2?844:1080;
 alpha=(n%4)/3;
 e.project_visual(alpha,w/h,2);
 const camera=e.camera_mode(0);
 byView[camera]++;
 const rendered=V.slice(0,38);
 // Draw/pick at exactly the same presented pose; the comparator leaves physical
 // held-state authoritative while visibility sampling changes.
 for(let k=0;k<2;k++){
  const p=poses[k],sol=p.solve(rendered,{contact:null}),j=sol.joints[name];
  const node=(s)=>p.globals[p.names.get(name+'Hand'+s)].slice(12,15);
  const across=sub(node('LittleMetacarpal'),node('IndexMetacarpal'));
  const radial=mag(sub(j.palm,center))-radius;
  const g=mag(sub(j.palm,contact));
  stats[k].avgGap+=g;stats[k].gap=Math.max(stats[k].gap,g);
  stats[k].penetration=Math.max(stats[k].penetration,-radial);
  const tips=['Thumb','Index','Middle','Ring','Little'].map(s=>mag(sub(node(s+'Tip'),center))-radius);
  stats[k].tips+=tips.reduce((x,y)=>x+y,0)/5;
  if(last[k])stats[k].roll=Math.max(stats[k].roll,angle(last[k],across));
  last[k]=across;
  assert(sol.palette.every(Number.isFinite));
  assert.equal(sol.activeGrip[side],1);
  assert.equal(sol.activeGrip[1-side],0);
 }
 maxParity=Math.max(maxParity,parity(...procedural,rendered,{contact:null}));
 held++;
 step(0,n<80?.07:n<140?-.08:.07,n<32?.035:n<81?-.05:.02);
}
for(const q of stats){q.avgGap/=held;q.tips/=held;}
const drop=e.field_event(3);
assert.equal(e.secondary_action(0),2);
for(let mask=0;mask<8;mask++){
 const [active,playing,paused]=Array.from({length:3},(_,i)=>mask>>i&1);
 const ready=active&&playing&&!paused;
 assert.equal(e.secondary_input(0,active,playing,paused,0),ready?2:0);
 if(!ready){
  assert.equal(e.secondary_input(1,active,playing,paused,2),0);
  assert.equal(e.secondary_input(2,active,playing,paused,0),0);
 }
}
for(const receipt of [-1,0,1,3,4,5,6,7])assert.equal(e.secondary_input(1,1,1,0,receipt),0);
assert.equal(e.field_event(3),drop); // neither a stale button nor a blocked key dropped the apple
assert.equal(e.secondary_input(2,1,1,0,0),8|2); // event consumed and current action accepted
assert.equal(e.secondary_input(0,1,1,0,0),0);
assert.equal(e.secondary_input(2,1,1,0,0),0);
console.log('PASS stock secondary action availability, stale hidden/disabled receipt and key consume/drop once');
assert.equal(e.field_event(3),drop+1);
assert.equal(e.field_grip(2,0),0);
for(let k=0;k<12;k++){
 step();
 e.project_visual((k%4)/3,390/844,2);
 const r=V.slice(0,38);
 for(const p of poses)assert.deepEqual(p.solve(r,{contact:null}).activeGrip,[0,0]);
 maxParity=Math.max(maxParity,parity(...poses,r,{contact:null}));
}
console.log("METRICS BEFORE ASSERT", JSON.stringify(stats));
assert(stats[1].avgGap<stats[0].avgGap*.5);
assert(stats[1].penetration<stats[0].penetration*.5);
assert(stats[1].roll<14);
console.log('APOLLO TRUSTED REPLAY',JSON.stringify({held,byView,stats,maxParity,drop:1}));
