import './fixtures/browser-shader-fetch.mjs';
import fs from 'node:fs';
import assert from 'node:assert/strict';
import {ApolloPose,ProceduralPose,observeRigBasis} from './fixtures/pose-observer.mjs';
import {openApolloGLB} from '../web/browser-boundary.mjs';
import {bindAvatarRig} from '../web/browser-boundary.mjs';
import {bindApolloHandPolicy} from './fixtures/component-interlink.mjs';
import {createFlightTraceTransport} from './fixtures/flight-session-bindings.mjs';
import {bindRelayParts} from './fixtures/component-interlink.mjs';

const [engineFile,handFile,relayFile,bodyFile,sessionFile]=process.argv.slice(2);
const mod=new WebAssembly.Module(fs.readFileSync(engineFile));
let engine, physics, visual, packet;
const imports={};
for(const {module,name} of WebAssembly.Module.imports(mod))
 (imports[module]??={})[name]=name==='frame'?(p,n)=>physics=[...new Float32Array(engine.memory.buffer,p,n)]:
  name==='visual'?(p,n)=>visual=[...new Float64Array(engine.memory.buffer,p,n)]:
  name==='avatar_rig'?(p,n)=>packet=[...new Float64Array(engine.memory.buffer,p,n)]:()=>0;
engine=new WebAssembly.Instance(mod,imports).exports;
engine._start();engine.select_deck(1);
engine.camera_mode(2);engine.camera_advance(1/60,0);
let scene,hand,rig,pose,stockAsset;
const raw=fs.readFileSync(bodyFile);
async function bindPose(){
 scene=await bindRelayParts(engine,fs.readFileSync(relayFile));
 hand=await bindApolloHandPolicy(engine,fs.readFileSync(handFile));
 rig=bindAvatarRig(engine,read=>{packet=null;read();return packet},hand,scene);
 stockAsset=openApolloGLB(raw.buffer.slice(raw.byteOffset,raw.byteOffset+raw.byteLength),scene);
 pose=new ApolloPose(stockAsset,rig,scene);
}
await bindPose();
const dist=(a,b)=>Math.hypot(...a.map((x,i)=>x-b[i]));
const dot=(a,b)=>a.reduce((s,v,i)=>s+v*b[i],0);
const sub=(a,b)=>a.map((x,i)=>x-b[i]);
const report=[];
for(const suit of ['stock','procedural'])for(const hz of [60,120,240]){
 let frameEnd=0;
 const advanceFrame=(ms,lease)=>engine.frame_input_alpha(ms,lease,frameEnd+=ms);
 engine=new WebAssembly.Instance(mod,imports).exports;
 engine._start();engine.select_deck(1);
 engine.camera_mode(2);engine.camera_advance(1/60,0);
 await bindPose();
 const body=suit==='stock'?pose:new ProceduralPose(rig);
 const step=1000/hz;
 engine.input_clear();engine.input_advance(0,0);
 function sample(alpha){
   engine.project_visual(alpha,16/9,2);
   const f=visual.slice(0,38);
   const solved=body.solve(f);
   const gear=hand.arm.worldBasis(false,f.slice(0,3),observeRigBasis(engine,read=>{packet=null;read();return packet},hand,f).body);
   const poseEquipment=rig.equipment(new Float32Array(hand.skeletonSize(0)*16),f,gear);
   const controls=poseEquipment.controls.map((x,i)=>{
     const m=x.mount,origin=m.slice(12,15);
     const j=solved.joints[i?'Right':'Left'];
     const wrist=sub(j.wrist,origin),palm=sub(j.palm,origin);
     const relative=p=>[0,4,8].map(k=>dot(p,m.slice(k,k+3)));
     const inGear = v=>[0,4,8].map(k=>dot(sub(v,gear.slice(12,15)),gear.slice(k,k+3)));
     return {relativePalm:relative(palm),relativeWrist:relative(wrist),localWrist:inGear(j.wrist),localMount:inGear(origin),targetGap:dist(j.wrist,j.requested)};
   });
   return {alpha,f,controls};
 }
 const next=()=>sample(advanceFrame(step,1));
 for(let i=0;i<8*hz/60;i++)next();
 const metrics={hz,suit,events:0,leftWristM:0,rightWristM:0,leftPalmM:0,rightPalmM:0,leftIKGapM:0,rightIKGapM:0,headMs:0,stickMs:0,headFirst:{},stickFirst:{},headAndSticks:true,didTickOnFirstHead:0,didTickOnFirstStick:0,firstControlFraction:[],halfTickRetainsTravel:[]};
 const rest=sample(1);
 for(let event=0;event<12;event++){
   const prior=sample(1),direction=event%2===0?1:-1;
   engine.input_stick(0,390,24*direction,-29*direction);
   engine.input_stick(1,390,0,-31*direction);
   engine.input_pointer(direction*28,direction*18,1);
   let head=0,stick=0;
   for(let n=1;n<=3*hz/60;n++){
    const x=next();
    assert.equal(x.f[9],0,'remains in free flight');assert.equal(x.f[8],0,'both gloves remain at controls');
    if(!head&&dist(x.f.slice(3,5),prior.f.slice(3,5))>1e-6){head=n;metrics.didTickOnFirstHead+=Boolean(engine.input_status()&8);}
    if(!stick&&x.controls.every((c,i)=>dist(c.localMount,prior.controls[i].localMount)>1e-6&&dist(c.localWrist,prior.controls[i].localWrist)>1e-6)){
     stick=n;metrics.didTickOnFirstStick+=Boolean(engine.input_status()&8);
     const settled=sample(1), lanes=f=>f.slice(33,37), span=dist(lanes(settled.f),lanes(prior.f));
     metrics.firstControlFraction.push(dist(lanes(x.f),lanes(prior.f))/span);
     metrics.halfTickRetainsTravel.push(dist(lanes(sample(.5).f),lanes(settled.f))>1e-6);
    }
    for(const [i,s] of ['left','right'].entries()){
     const c=x.controls[i],d=rest.controls[i];
     metrics[s+'WristM']=Math.max(metrics[s+'WristM'],dist(c.relativeWrist,d.relativeWrist));
     metrics[s+'PalmM']=Math.max(metrics[s+'PalmM'],dist(c.relativePalm,d.relativePalm));
     metrics[s+'IKGapM']=Math.max(metrics[s+'IKGapM'],c.targetGap);
    }
   }
   metrics.events++;metrics.headAndSticks&&=!!head&&!!stick;
   metrics.headMs=Math.max(metrics.headMs,head*step);metrics.stickMs=Math.max(metrics.stickMs,stick*step);
   metrics.headFirst[head]=(metrics.headFirst[head]??0)+1;metrics.stickFirst[stick]=(metrics.stickFirst[stick]??0)+1;
 }
 assert(metrics.headAndSticks,'all 12 events move head and both hands');
 if(!process.argv.includes('--measure-only')){
  assert.deepEqual(metrics.stickFirst,metrics.headFirst,'head and both controls respond on the same first consumed fixed tick');
  assert.equal(metrics.didTickOnFirstStick,metrics.events);
  assert(metrics.firstControlFraction.every(f=>f>0&&f<=.500001),'first frame starts moving without jumping to full travel');
  assert(metrics.halfTickRetainsTravel.every(Boolean),'the remaining subframes still interpolate');
 }
 for(const side of ['left','right']){
  assert(metrics[side+'WristM']<1e-6,'wrist stays registered to its moving joystick reference');
  assert(metrics[side+'PalmM']<1e-6,'palm stays registered to its moving joystick reference');
  assert(metrics[side+'IKGapM']<1e-6,'mounted pose remains reachable by the arm');
 }
 report.push(metrics);
}
console.log(JSON.stringify(report,null,2));

// Exercise a refresh cadence change on the same fixed step while holding both
// controls. A shorter render interval must not move either hand backwards.
const mixed=[];
for(const suit of ['stock','procedural'])for(const [firstMs,nextMs] of [[1000/60,1000/240],[1000/240,1000/60]]){
 let frameEnd=0;
 const advanceFrame=(ms,lease)=>engine.frame_input_alpha(ms,lease,frameEnd+=ms);
 engine=new WebAssembly.Instance(mod,imports).exports;
 engine._start();engine.select_deck(1);
 await bindPose();
 const body=suit==='stock'?pose:new ProceduralPose(rig);
 engine.input_clear();advanceFrame(0,0);
 const fixed=1000/60;
 for(let i=0;i<4;i++)advanceFrame(fixed,1);
 const sample=alpha=>{
  engine.project_visual(alpha,16/9,2);
  const f=visual.slice(0,38),solved=body.solve(f);
  const gear=hand.arm.worldBasis(false,f.slice(0,3),observeRigBasis(engine,read=>{packet=null;read();return packet},hand,f).body);
  const controls=rig.equipment(new Float32Array(hand.skeletonSize(0)*16),f,gear).controls;
  const wrists=controls.map((c,i)=>{
   const j=solved.joints[i?'Right':'Left'].wrist;
   assert(dist(j,solved.joints[i?'Right':'Left'].requested)<1e-6);
   return [0,4,8].map(k=>dot(sub(j,gear.slice(12,15)),gear.slice(k,k+3)));
  });
  return {axes:f.slice(33,37),wrists};
 };
 const zero=sample(1);
 engine.input_stick(0,390,22,-19);
 engine.input_stick(1,390,0,-26);
 engine.input_pointer(21,13,1);
 if(firstMs<fixed)advanceFrame(fixed-firstMs,1);
 const first=sample(advanceFrame(firstMs,1));
 assert.equal(engine.input_status()&8,8,'consume input on the scheduled first interval');
 const end=sample(1);
 // Fast→slow is a whole fixed interval; take a shorter initial slow
 // render within the same step, then complete that slower frame schedule.
 const interval=Math.min(nextMs,fixed*.8);
 const continued=sample(advanceFrame(interval,1));
 assert.equal(engine.input_status()&8,0,'compare within the same physics tick');
 const fraction=x=>dot(sub(x.axes,zero.axes),sub(end.axes,zero.axes))/dist(end.axes,zero.axes)**2;
 const handTravel=(x,i)=>{
  const direction=sub(end.wrists[i],zero.wrists[i]);
  return dot(sub(x.wrists[i],zero.wrists[i]),direction)/dot(direction,direction);
 };
 const a=fraction(first),b=fraction(continued);
 if(!process.argv.includes('--measure-only')){
  assert(b>=a&&b<1,'a mixed-cadence frame cannot reverse or snap input travel');
  for(let i=0;i<2;i++)assert(handTravel(continued,i)>=handTravel(first,i),'each mounted wrist moves monotonically');
 }
 mixed.push({suit,firstMs,nextMs:interval,first:a,continued:b,wrists:first.wrists.map((_,i)=>[handTravel(first,i),handTravel(continued,i)])});
}
console.log('mixed cadence',JSON.stringify(mixed));

// Flight Session, not a caller's invented flag, supplies the live and
// paused leases. Pause clears inputs but must not rewrite the in-flight pose.
const leaseMod=new WebAssembly.Module(fs.readFileSync(sessionFile));
const pauses=[];
for(const suit of ['stock','procedural']){
 let frameEnd=0;
 const advanceFrame=(ms,lease)=>engine.frame_input_alpha(ms,lease,frameEnd+=ms);
 engine=new WebAssembly.Instance(mod,imports).exports;
 engine._start();engine.select_deck(1);
 let sess;
 const transport=createFlightTraceTransport(()=>sess,()=>physics);
 sess=new WebAssembly.Instance(leaseMod,transport.imports).exports;
 assert.equal(sess.main(),0);
 sess.session(1,0,0,0);
 await bindPose();
 const body=suit==='stock'?pose:new ProceduralPose(rig);
 const step=(dt,active,paused)=>{
  const lease=sess.session(11,0,Number(active),Number(paused));
  const alpha=advanceFrame(dt,lease);
  engine.project_visual(alpha,16/9,2);
  const f=visual.slice(0,38);
  const v=body.solve(f);
  return {lease,alpha,tick:Boolean(engine.input_status()&8),axes:f.slice(33,37),head:f.slice(3,5),
   physics:[...physics],joints:v.joints};
 };
 const idle=step(0,false,false);
 assert.equal(idle.lease,0);
 for(let i=0;i<4;i++)step(1000/60,true,false);
 engine.input_stick(0,390,22,-19);engine.input_stick(1,390,0,-26);
 engine.input_pointer(21,13,1);
 const consume=step(1000/60,true,false), moving=step(1000/240,true,false);
 assert.deepEqual([consume.lease,consume.tick,moving.tick],[1,true,false]);
 const pause=step(200,true,true), still=step(100,true,true);
 assert.deepEqual([pause.lease,pause.tick,still.tick],[2,false,false]);
 const resume=step(0,true,false), sameTick=step(1000/240,true,false);
 assert.deepEqual([resume.lease,resume.tick,sameTick.tick],[1,false,false]);
 const next=step(1000/60,true,false);
 assert(next.tick,'resume consumes a subsequent step normally');
 // The pause path clears momentary input. The next tick returns controls
 // toward neutral, but the unchanged prior tick must stay frozen.
 assert.deepEqual(pause.physics,moving.physics);
 assert.deepEqual(resume.physics,moving.physics);
 assert.deepEqual(sameTick.physics,moving.physics);
 assert.notDeepEqual(next.physics.slice(33,37),moving.physics.slice(33,37));
 if(!process.argv.includes('--measure-only')){
  for(const x of [pause,still,resume]){
   assert.deepEqual(x.axes,moving.axes,'hold presentation controls while pause freezes pending time');
   assert.deepEqual(x.joints,moving.joints,'hold both posed gloves at the frozen mounts');
   assert.deepEqual(x.head,moving.head);
  }
  assert(dist(sameTick.axes,[0,0,0,0])>=dist(moving.axes,[0,0,0,0]),'continue the existing travel after resume');
  assert(dist(next.axes,[0,0,0,0])<dist(sameTick.axes,[0,0,0,0]),'clear sticks only when the next fixed tick consumes neutral input');
 }
 pauses.push({suit,leasePath:[consume.lease,pause.lease,resume.lease,next.lease],
  sameTickTravel:[moving,pause,still,resume,sameTick].map(x=>dist(x.axes,[0,0,0,0])),
  pauseWristDistance:['Left','Right'].map(side=>dist(pause.joints[side].wrist,moving.joints[side].wrist)),
  nextTravel:dist(next.axes,[0,0,0,0])});
}
console.log('pause and resume',JSON.stringify(pauses));
