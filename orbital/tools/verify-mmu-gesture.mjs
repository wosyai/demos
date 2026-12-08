import './fixtures/browser-shader-fetch.mjs';
import fs from 'node:fs';
import {createHash} from 'node:crypto';
import assert from 'node:assert/strict';
import {ApolloPose,ProceduralPose,observeRigBasis} from './fixtures/pose-observer.mjs';
import {openApolloGLB} from '../web/browser-boundary.mjs';
import {bindAvatarRig} from '../web/browser-boundary.mjs';
import {bindApolloHandPolicy} from './fixtures/component-interlink.mjs';
import {bindRelayParts} from './fixtures/component-interlink.mjs';

const [engineFile,handFile,relayFile,bodyFile]=process.argv.slice(2);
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
const angle=(a,b)=>2*Math.asin(Math.min(1,dist(a,b)/2))*180/Math.PI;
const trs=hand.arm.localTRS;
const q=(values,p)=>values[Math.ceil(p*values.length)-1];
const metrics={firstHeadDeg:[],firstAxesJump:[],peakAxesSubstep:[],headRemainingDeg:[],gapLeftM:[],gapRightM:[],ikLeftM:[],ikRightM:[]};
const alphas=[0,.25,.5,.75,1];
function sample(alpha){
 engine.project_visual(alpha,16/9,2);
 const frame=visual.slice(0,38);
 const controls=rig.controls(frame);
 const solved=pose.solve(frame,{contact:rig.stationGripContact(rig.stationGripPacket(frame))});
 const gear=hand.arm.worldBasis(false,frame.slice(0,3),observeRigBasis(engine,read=>{packet=null;read();return packet},hand,frame).body);
 const expected=controls.map((c,i)=>{
  const p=rig.mmuGrasps()[i];
  return hand.arm.multiply(hand.arm.multiply(gear,c.pivot),trs(p.translation,p.orientation)).slice(12,15);
 });
 assert(solved.palette.every(Number.isFinite));
 return {frame,solved,expected};
}

for(let i=0;i<18;i++)engine.tick(1/60,0,0,0);
let previous=sample(1);
for(let i=0;i<96;i++){
 const dir=i%2===0?1:-1;
 engine.set_thrust(dir*.8,dir*.6);
 engine.set_rotator(dir*.55,-dir*.63);
 engine.tick(1/60,0,dir*.18,dir*.12);
 const now=alphas.map(sample);
 const current=now.at(-1);
 assert.equal(physics[9],0,'fixture must remain free drifting');
 assert.equal(physics[8],0,'fixture must keep both hands at MMU');
 metrics.firstHeadDeg.push(angle(previous.solved.helmetForward,now[0].solved.helmetForward));
 metrics.headRemainingDeg.push(angle(now[0].solved.helmetForward,current.solved.helmetForward));
 const command=o=>o.frame.slice(33,37);
 const jumps=now.map((x,j)=>dist(command(j?now[j-1]:previous),command(x)));
 metrics.firstAxesJump.push(jumps[0]);
 metrics.peakAxesSubstep.push(Math.max(...jumps));
 for(const s of now)for(const [side,j] of [['Left',0],['Right',1]]){
  metrics['gap'+side+'M'].push(dist(s.solved.joints[side].wrist,s.expected[j]));
  metrics['ik'+side+'M'].push(s.solved.joints[side].error);
 }
 previous=current;
}
console.log(JSON.stringify(Object.fromEntries(Object.entries(metrics).map(([k,v])=>{
 const sorted=v.sort((a,b)=>a-b);
 return [k,{p95:q(sorted,.95),max:sorted.at(-1)}];
})),null,2));

if(!process.argv.includes('--measure-only')){
 assert(q(metrics.firstHeadDeg,.95)>12,
  'helmet must take the new sampled aim on the first presented subframe');
 assert(Math.max(...metrics.headRemainingDeg)<1e-6,'head must not trail latest sampled aim');
 assert(Math.max(...metrics.firstAxesJump)<1e-6,'no whole control jump at tick boundary');
 assert(q(metrics.peakAxesSubstep,.95)<.66,'MMU travel should be spread across subframes');
 for(const side of ['Left','Right']){
  assert(Math.max(...metrics['gap'+side+'M'])<1e-6,'glove must remain on its moving control');
  assert(Math.max(...metrics['ik'+side+'M'])<1e-6,'MMU endpoint must remain within the arm span');
 }
}

// Use the same WOSY ingress as browser touch controls, with two presentation
// samples per fixed simulation step. The touch look and thrust events coincide.
engine.select_deck(1);
engine.input_clear();
engine.input_advance(0,0);
engine.input_advance(1000/60,1);
const before=sample(1),beforeTick=[...physics];
engine.input_stick(0,390,20,-20);
engine.input_stick(1,390,0,-23);
engine.input_pointer(36,-17,1);
const early=engine.input_advance(1000/120,1);
assert.equal(engine.input_status()&8,0);
assert.deepEqual(physics,beforeTick,'a half-step render must not advance physics');
assert.ok(angle(sample(early).solved.helmetForward,before.solved.helmetForward)<1e-6);
const first=engine.input_advance(1000/120,1);
assert.equal(engine.input_status()&8,8);
const firstPose=sample(first);
const end=sample(1);
const visibleAngle=angle(firstPose.solved.helmetForward,before.solved.helmetForward);
const after=engine.input_advance(1000/120,1);
assert.equal(engine.input_status()&8,0);
const laterAngle=angle(sample(after).solved.helmetForward,before.solved.helmetForward);
const interval=1000/120;
const result={sampledInputToFirstPoseMs:visibleAngle>1e-6?2*interval:laterAngle>1e-6?3*interval:null,
 firstVisibleDegrees:visibleAngle,remainingDegrees:angle(firstPose.solved.helmetForward,end.solved.helmetForward),
 leftFixedTick:physics.slice(33,35),rightFixedTick:physics.slice(35,37)};
console.log('touch',JSON.stringify(result));
if(!process.argv.includes('--measure-only')){
 assert.equal(result.sampledInputToFirstPoseMs,2*interval);
 assert(visibleAngle>7);
 assert(result.remainingDegrees<1e-6);
 assert(Math.hypot(...result.leftFixedTick)>0&&Math.hypot(...result.rightFixedTick)>0);
 for(const [j,side] of ['Left','Right'].entries())
  assert(dist(firstPose.solved.joints[side].wrist,firstPose.expected[j])<1e-6);
}

// Use a fresh stock engine/rig for each stream, and approach and grab the
// actual first rail before delivering the same inputs the browser forwards.
async function startRail(){
 engine=new WebAssembly.Instance(mod,imports).exports;
 engine._start();engine.select_deck(1);
 await bindPose();
 engine.input_clear();
 engine.input_advance(0,0);
 engine.tick(1/60,0,0,0);
 for(let i=0;i<260&&physics[10]!==1;i++)engine.tick(1/60,4,0,0);
 assert.equal(physics[10],1,'reach the first rail');
 engine.tick(1/60,64,0,0);
 for(let i=0;i<64&&physics[9]!==2;i++)engine.tick(1/60,0,0,0);
 assert.equal(physics[9],2,'hold the first rail');
 for(let i=0;i<8;i++)engine.input_advance(1000/60,1);
 return sample(1);
}

const degrees=180/Math.PI;
const railReport=[];
for(const hz of [60,120,240]){
 for(const events of [1,3,9]){
  const initial=await startRail();
  const px=36/events;
  const dt=1000/hz;
  let current,firstEligible,seen=0;
  const pitch0=initial.frame[4];
  engine.input_stick(1,390,0,-25);
  for(let i=0;i<events;i++){
   engine.input_pointer(0,px,1);
   for(let j=0;j<hz/60;j++){
    const a=engine.input_advance(dt,1);
    const moved=(engine.input_status()&8)!==0;
    current=sample(a);
    if(moved){
     seen++;
     if(seen===1)firstEligible=current;
    }
    if(!process.argv.includes('--measure-only')){
     const expected=pitch0-px*0.0033*seen;
     assert(Math.abs(current.frame[4]-expected)<1e-6,'every impulse appears once, in the first eligible frame');
    }
    assert.equal(physics[9],2,'look and stick do not disturb rail contact');
    if(moved)assert.ok(dist(current.solved.joints.Right.wrist,current.expected[1])<1e-6,
      'unoccupied stock glove follows its MMU control while the other glove holds the rail');
    assert(current.solved.joints.Left.wrist.every(Number.isFinite),'stock left rail grip solves');
   }
  }
  assert.equal(seen,events);
  assert.ok(firstEligible,'capture the first frame after a fixed step consumed input');
  railReport.push({hz,events,firstEligibleFrameDegrees:(pitch0-firstEligible.frame[4])*degrees,
    finalPresentedDegrees:(pitch0-current.frame[4])*degrees,
    finalTickDegrees:(pitch0-sample(1).frame[4])*degrees});
 }
}
const initial=await startRail();
engine.input_pointer(0,600,1);
let alpha=engine.input_advance(1000/60,1);
const bottom=sample(alpha);
engine.input_pointer(0,-1200,1);
alpha=engine.input_advance(1000/60,1);
const top=sample(alpha);
assert.ok(bottom.frame[4]>=-1.48-1e-6 && bottom.frame[4]>=bottom.frame[22]-.86-1e-6);
assert.ok(top.frame[4]<=1.48+1e-6 && top.frame[4]<=top.frame[22]+.37+1e-6);
if(!process.argv.includes('--measure-only')){
 assert(bottom.frame[4]<initial.frame[4]-.25);
 assert(top.frame[4]>initial.frame[4]+.25);
}
engine.input_release(1);
engine.input_action(0);
let leftRail=false;
for(let i=0;i<64;i++){
 const a=engine.input_advance(1000/60,1);
 const next=sample(a);
 assert(next.solved.joints.Left.wrist.every(Number.isFinite));
 if(physics[9]!==2){leftRail=true;break;}
}
assert(leftRail,'production detach action leaves the latched mode and stock pose still solves');
console.log('rail gaze timings',JSON.stringify(railReport));

// Reproduce both visual discontinuities through physical gameplay input.
// The frame callback stays authoritative for physics; the rendered frame is
// sampled separately at the actual alpha returned by the engine.
async function railBoundary(hz, neutralize){
 engine=new WebAssembly.Instance(mod,imports).exports;
 engine._start();engine.select_deck(1);
 await bindPose();
 engine.input_clear();engine.input_advance(0,0);engine.tick(0,0,0,0);
 const advance=()=>sample(engine.input_advance(1000/hz,1));
 let prev=sample(1);
 engine.input_stick(1,390,0,-32);
 for(let i=0;i<hz*4&&!physics[10];i++)prev=advance();
 assert.equal(physics[10],1);
 engine.input_release(1);
 for(let i=0;i<neutralize*hz/60;i++)prev=advance();
 engine.input_action(0);
 for(let i=0;i<hz&&physics[9]===0;i++){
  const cur=advance();
  if(physics[9]===1){
   assert.equal(physics[34],0,'rail seat still stops the physical command');
   assert(Math.abs(prev.frame[34]-cur.frame[34])<1e-6,'grab does not instantly zero the visual translation handle');
   const direction=x=>{const {wrist,palm}=x.solved.joints.Left;const d=palm.map((y,k)=>y-wrist[k]);return d.map(y=>y/Math.hypot(...d));};
   assert(angle(direction(prev),direction(cur))<1e-4,'left glove rotation remains continuous on the first grab frame');
  }
  prev=cur;
 }
 assert.equal(physics[9],1);
 for(let i=0;i<hz&&physics[9]===1;i++)advance();
 assert.equal(physics[9],2);
 for(let i=0;i<hz/5;i++)advance();
 return advance;
}
const boundaryReport=[];
for(const hz of [60,120,240])for(const neutralize of [0,4]){
 for(const [look,physicalStick] of [[true,false],[false,true],[true,true]]){
  const advance=await railBoundary(hz,neutralize);
  const initial=advance();
  if(look)engine.input_pointer(0,36,1);
  if(physicalStick)engine.input_stick(0,390,0,-23);
  let actual;
  for(let i=0;i<hz/60+1;i++){const s=advance();if(engine.input_status()&8){actual=s;break;}}
  assert(actual,'fixed step must consume the received input');
  const pitchDelta=initial.frame[4]-actual.frame[4];
  assert(Math.abs(pitchDelta-(look?36*.0033:0))<1e-6);
  assert.equal(actual.frame[35],0,'vertical look does not originate a horizontal MMU command');
  if(physicalStick){
   assert(Math.abs(actual.frame[36]-(23/(390*.105)-.10)/.90)<1e-6,'actual signed elevation reaches the right MMU with or without gaze');
  }else{
   assert.equal(actual.frame[36],0,'look-only must not move the visible right MMU');
   assert(dist(actual.solved.joints.Right.wrist,initial.solved.joints.Right.wrist)<.005,'look-only must not tug the loaded right glove');
  }
  assert(dist(actual.solved.joints.Right.wrist,actual.expected[1])<1e-6);
  boundaryReport.push({hz,neutralize,look,physicalStick,pitchDelta,right:actual.frame.slice(35,37)});
 }
}
console.log('rail boundary/gaze controls',JSON.stringify(boundaryReport));

// Completion keeps the actual outgoing cylindrical rail attached to the
// residual visual grip, independent of the already-completed physical vault.
const stockGloveVertices=(asset)=>{
 const left=asset.json.skins[0].joints.map(n=>asset.json.nodes[n].name.startsWith('LeftHand'));
 return asset.json.meshes.flatMap(mesh=>mesh.primitives.flatMap(({attributes:a})=>{
  const p=asset.accessor(a.POSITION),j=asset.accessor(a.JOINTS_0),w=asset.accessor(a.WEIGHTS_0),out=[];
  for(let i=0;i<j.length/4;i++){
   const joints=Array.from(j.slice(4*i,4*i+4)),weights=Array.from(w.slice(4*i,4*i+4));
   if(joints.reduce((sum,slot,k)=>sum+(left[slot]?weights[k]:0),0)>.5)
    out.push([p.slice(3*i,3*i+3),joints,weights]);
  }
  return out;
 }));
};
const radial=(p,rail)=>Math.hypot(p[1]-rail.center[1],p[2]-rail.center[2])-rail.radius;
const skinnedRadial=(vertices,palette,rail)=>{
 let min=Infinity;
 for(const [[x,y,z],joints,weights] of vertices){
  let wy=0,wz=0;
  for(let i=0;i<4;i++){
   if(weights[i]===0)continue;
   const at=joints[i]*16,w=weights[i];
   wy+=w*(palette[at+1]*x+palette[at+5]*y+palette[at+9]*z+palette[at+13]);
   wz+=w*(palette[at+2]*x+palette[at+6]*y+palette[at+10]*z+palette[at+14]);
  }
  min=Math.min(min,radial([0,wy,wz],rail));
 }
 return min;
};
const releaseResults=[];
for(const releaseCase of ["completed","prevented-at-start","cancelled-after-motion"])for(const hz of [60,120,240])for(const gaze of [0,36]){
 const initial=await startRail();
 const rail=rig.stationGrip(initial.frame);
 assert.ok(rail,'stock glove is holding the first rail');
 const vertices=stockGloveVertices(stockAsset);assert(vertices.length>100,'actual stock left-glove skin is sampled');
 const dt=1000/hz;
 const trace=createHash("sha256");
 if(gaze)engine.input_pointer(0,gaze,1);
 for(let i=0;i<hz/5;i++)sample(engine.input_advance(dt,1));
 engine.input_action(0);
 let motionBeforeCancelM=0;
 if(releaseCase==="cancelled-after-motion"){
  const start=physics.slice(0,3);
  for(let i=0;i<40 && motionBeforeCancelM<.001;i++){
   sample(engine.input_advance(1000/60,1));
   assert.equal(physics[9],2,'the vault starts moving before manual cancellation, with grip still held');
   assert.ok(physics[8]>0);
   motionBeforeCancelM=dist(start,physics.slice(0,3));
  }
  assert.ok(motionBeforeCancelM>=.001,'a real vault tick displaced the body before stick input');
 }
 if(releaseCase!=="completed"){
  engine.input_stick(2,390,23,-18);
  if(releaseCase==="cancelled-after-motion"){
   sample(engine.input_advance(1000/60,1));
   assert.equal(physics[9],3,'manual input cancels the already moving vault into release');
  }
 }
 let terminal=false,residual=false,zero=false,previous,leftMax=0,fullPeak=0,angleMax=0,minClear=Infinity,minMeshClear=Infinity,firstFreeDelta;
 const relative=s=>s.solved.joints.Left.wrist.map((x,i)=>x-s.solved.joints.Left.shoulder[i]);
 const direction=s=>{
  const a=s.solved.joints.Left,d=a.palm.map((x,i)=>x-a.wrist[i]);
  return d.map(x=>x/Math.hypot(...d));
 };
 for(let i=0;i<hz*2;i++){
  const cur=sample(engine.input_advance(dt,1));
  trace.update(JSON.stringify(physics));
  if(physics[9]===3)terminal=true;
  if(!terminal)continue;
  if(physics[9]===0&&cur.frame[8]>0){
   residual=true;
   assert.equal(cur.frame[9],3,'the remaining glove arc still belongs to the outgoing release');
   assert.equal(cur.frame[16],initial.frame[16],'the visible glove cannot switch to the incoming rail');
   if(releaseCase!=="completed")assert.equal(physics[16],cur.frame[16],'cancelled or prevented vault does not advance the route');
   else assert.notEqual(physics[16],cur.frame[16],'gameplay route already advanced');
  }
  if(previous)fullPeak=Math.max(fullPeak,dist(relative(previous),relative(cur)));
  if(cur.frame[8]<=.18){
   minMeshClear=Math.min(minMeshClear,skinnedRadial(vertices,cur.solved.palette,rail));
   for(const landmark of [cur.solved.joints.Left.wrist,cur.solved.joints.Left.palm]){
    minClear=Math.min(minClear,radial(landmark,rail));
   }
   if(previous&&previous.frame[8]<=.18){
    leftMax=Math.max(leftMax,dist(relative(previous),relative(cur)));
    angleMax=Math.max(angleMax,angle(direction(previous),direction(cur)));
   }
  }
  if(physics[9]===0&&cur.frame[8]>0&&firstFreeDelta===undefined){
   firstFreeDelta=dist(relative(sample(0)),relative(sample(1)));
  }
  if(physics[9]===0&&cur.frame[8]===0){
   zero=true;
   assert.equal(cur.frame[9],0);
   assert.equal(cur.frame[16],physics[16],'outgoing rail is retired at zero visual grip');
   assert.ok(dist(cur.expected[0],cur.solved.joints.Left.wrist)<1e-6,'stock hand re-seats on the MMU');
   break;
  }
  previous=cur;
 }
 assert(terminal&&residual&&zero,'exercise both interpolation boundaries of rail release');
 assert(minMeshClear>=0,'no sampled stock glove vertex enters the outgoing rail cylinder');
 assert(minClear>=0,'wrist and palm landmarks do not enter the outgoing rail cylinder in the release tail');
 assert(firstFreeDelta<.09327/2,'the last fixed step must use less than half the measured 93.27 mm reference jump');
 assert(leftMax<0.047*60/hz,'stock release tail advances at most 47 mm per 60 Hz frame');
 assert(angleMax<15*60/hz,'tail orientation is continuous at the release frame cadence');
 releaseResults.push({hz,gaze,releaseCase,motionBeforeCancelM,relativeWristStepM:leftMax,fullReleasePeakM:fullPeak,physicsSha256:trace.digest("hex"),firstFreeTickDeltaM:firstFreeDelta,wristStepDegrees:angleMax,landmarkClearanceM:minClear,gloveVertices:vertices.length,gloveClearanceM:minMeshClear});
}
for(const releaseCase of ["completed","prevented-at-start","cancelled-after-motion"])for(const gaze of [0,36]){
 const [low,mid,high]=releaseResults.filter(r=>r.gaze===gaze&&r.releaseCase===releaseCase);
 assert(mid.relativeWristStepM<low.relativeWristStepM,'late wrist step decreases with the first substep refinement');
 assert(high.relativeWristStepM<mid.relativeWristStepM,'late wrist step decreases with the second substep refinement');
}
console.log('outgoing rail tail',JSON.stringify(releaseResults));

// The deliberately selected procedural suit shares the release arc. Solve
// that production rig explicitly, not through the Apollo GLB fallback path.
const proceduralResults=[];
for(const releaseCase of ["completed","prevented-at-start","cancelled-after-motion"])for(const hz of [60,120,240]){
 const initial=await startRail();
 const body=new ProceduralPose(rig);
 const dt=1000/hz;
 const solve=(alpha)=>{
  engine.project_visual(alpha,16/9,2);
  const frame=visual.slice(0,38);
  const view=body.solve(frame,{contact:rig.stationGrip(frame)});
  return {frame,view};
 };
 const step=()=>solve(engine.input_advance(dt,1));
 const wrist=x=>x.view.joints.Left.wrist.map((p,i)=>p-x.view.joints.Left.shoulder[i]);
 const armed=step();
 engine.input_pointer(0,36,1);
 engine.input_stick(0,390,0,-23);
 let aimed;
 for(let i=0;i<hz/60+1;i++){const row=step();if(engine.input_status()&8){aimed=row;break;}}
 assert.ok(aimed);
 assert(Math.abs(armed.frame[4]-aimed.frame[4]-36*.0033)<1e-6);
 assert(Math.abs(aimed.frame[36]-(23/(390*.105)-.10)/.90)<1e-6);
 assert.equal(physics[9],2);
 engine.input_release(0);
 engine.input_action(0);
 if(releaseCase==="cancelled-after-motion"){
  const start=physics.slice(0,3);
  for(let i=0;i<40&&dist(start,physics.slice(0,3))<.001;i++){
   solve(engine.input_advance(1000/60,1));assert.equal(physics[9],2);
  }
  assert.ok(dist(start,physics.slice(0,3))>=.001);
 }
 if(releaseCase!=="completed")engine.input_stick(2,390,23,-18);
 let measured,ended=false,prior,peak=0,fullPeak=0,terminal=false;
 for(let i=0;i<hz*2;i++){
  const cur=step(),glove=cur.view.joints.Left;
  assert(cur.view.palette.every(Number.isFinite));
  assert(glove.requested.every(Number.isFinite));
  if(physics[9]===3)terminal=true;
  if(terminal&&prior)fullPeak=Math.max(fullPeak,dist(wrist(prior),wrist(cur)));
  if(prior&&cur.frame[8]<=.18&&prior.frame[8]<=.18)peak=Math.max(peak,dist(wrist(prior),wrist(cur)));
  if(physics[9]===0&&cur.frame[8]>0){
   assert.equal(cur.frame[9],3);
   assert.equal(cur.frame[16],initial.frame[16]);
   if(releaseCase==="completed")assert.notEqual(cur.frame[16],physics[16]);
   else assert.equal(cur.frame[16],physics[16]);
   if(measured===undefined)measured=dist(wrist(solve(0)),wrist(solve(1)));
  }
  if(measured!==undefined&&cur.frame[8]===0){
   assert.equal(cur.frame[9],0);
   assert.equal(cur.frame[16],physics[16]);
   const next=step();
   assert(dist(wrist(cur),wrist(next))<.003,'procedural control rest remains settled');
   ended=true;break;
  }
  prior=cur;
 }
 assert(ended&&Number.isFinite(measured),'exercise both boundaries with the explicit procedural rig');
 proceduralResults.push({hz,releaseCase,lastTickDeltaM:measured,tailStepM:peak,fullReleasePeakM:fullPeak});
}
// Same route on the published pre-retiming Wasm, measured separately.
const proceduralBaseline=[.060386931,.063782273,.054290906];
for(const [i,row] of proceduralResults.filter(row=>row.releaseCase==="completed").entries()){
 assert(row.lastTickDeltaM<.029598886/2,'reduce the measured procedural terminal step');
 assert(row.tailStepM<proceduralBaseline[i]/2,'reduce the largest prior subframe step at this cadence');
 if(i>0)assert(row.tailStepM<proceduralResults[i-1].tailStepM,'subframe refinement reduces the largest step');
}
console.log('procedural outgoing rail tail',JSON.stringify(proceduralResults));
