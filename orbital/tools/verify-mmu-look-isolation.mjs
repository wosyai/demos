import './fixtures/browser-shader-fetch.mjs';
import fs from 'node:fs';
import assert from 'node:assert/strict';
import {createHash} from 'node:crypto';
import {ApolloPose,ProceduralPose,observeRigBasis} from './fixtures/pose-observer.mjs';
import {openApolloGLB} from '../web/browser-boundary.mjs';
import {bindAvatarRig} from '../web/browser-boundary.mjs';
import {bindApolloHandPolicy} from './fixtures/component-interlink.mjs';
import {bindRelayParts} from './fixtures/component-interlink.mjs';
const [engineFile,handFile,relayFile,bodyFile]=process.argv.slice(2).filter(arg=>!arg.startsWith('--'));
const justMeasure=process.argv.includes('--measure-only');
const module=new WebAssembly.Module(fs.readFileSync(engineFile));
const handBytes=fs.readFileSync(handFile),relayBytes=fs.readFileSync(relayFile),raw=fs.readFileSync(bodyFile);
const glb=raw.buffer.slice(raw.byteOffset,raw.byteOffset+raw.byteLength);
const distance=(a,b)=>Math.hypot(...a.map((v,i)=>v-b[i]));
const local=(v,b)=>[0,4,8].map(l=>[0,1,2].reduce((sum,k)=>sum+(v[k]-b[12+k])*b[l+k],0));
const delta=(to,from)=>to.map((v,i)=>v-from[i]);
const digest=x=>createHash("sha256").update(JSON.stringify(x)).digest("hex");
const measure=[];
for(const suit of ['stock','procedural'])for(const hz of [60,120,240])for(const held of [false,true]){
 let engine,visual,physics,rigPacket;
 const imports={};
 for(const {module:domain,name} of WebAssembly.Module.imports(module)){
  const receive=(pointer,count)=>{
   const lanes=name==='frame'?new Float32Array(engine.memory.buffer,pointer,count):new Float64Array(engine.memory.buffer,pointer,count);
   if(name==='frame')physics=Array.from(lanes);
   if(name==='visual')visual=Array.from(lanes);
   if(name==='avatar_rig')rigPacket=Array.from(lanes);
  };
  (imports[domain]??={})[name]=['frame','visual','avatar_rig'].includes(name)?receive:()=>0;
 }
 let frameEnd=0;
 const advanceFrame=(ms,lease)=>engine.frame_input_alpha(ms,lease,frameEnd+=ms);
 engine=new WebAssembly.Instance(module,imports).exports;
 engine._start();engine.select_deck(1);engine.tick(0,0,0,0);
 const hand=await bindApolloHandPolicy(engine,handBytes);
 const scene=await bindRelayParts(engine,relayBytes);
 const rig=bindAvatarRig(engine,produce=>{rigPacket=null;produce();return rigPacket;},hand,scene);
 const body=suit==='stock'?new ApolloPose(openApolloGLB(glb,scene),rig,scene):new ProceduralPose(rig);
 const step=1000/hz;
 const sample=()=>{
  const alpha=advanceFrame(step,1);
  const consumed=Boolean(engine.input_status()&8);
  engine.project_visual(alpha,16/9,2);
  const frame=visual.slice(0,38),gear=hand.arm.worldBasis(false,frame.slice(0,3),observeRigBasis(engine,read=>{rigPacket=null;read();return rigPacket},hand,frame).body);
  const {joints}=body.solve(frame);
  return {consumed,axes:frame.slice(33,37),head:frame.slice(3,5),physical:physics.slice(33,37),physicsState:physics,
   mounts:Object.values(joints).filter(r=>r.wrist).map(r=>local(r.wrist,gear))};
 };
 engine.input_clear();advanceFrame(0,0);
 if(held){engine.input_stick(0,390,19,-18);engine.input_stick(1,390,0,-22);}
 let settled;
 for(let j=0;j<8*hz/60;j++)settled=sample();
 assert(settled&&settled.mounts.length===2);
 engine.input_pointer(19,-14,1);
 const looked=[];
 for(let j=0;j<4*hz/60;j++)looked.push(sample());
 const head=Math.max(...looked.map(x=>distance(x.head,settled.head)));
 const displayChange=Math.max(...looked.map(x=>distance(x.axes.slice(2),settled.axes.slice(2))));
 const right=Math.max(...looked.map(x=>distance(x.mounts[1],settled.mounts[1])));
 const left=Math.max(...looked.map(x=>distance(x.mounts[0],settled.mounts[0])));
 const physicsChange=Math.max(...looked.map(x=>distance(x.physical.slice(2),settled.physical.slice(2))));
 assert(head>.02,'the look input actually changed head projection');
 assert(physicsChange>.5,'the historical simulation still consumes the native look request');
 engine.input_key(1,1); // ArrowLeft: actual yaw control in addition to the look gesture.
 engine.input_stick(0,390,-19,18);engine.input_stick(1,390,0,22);
 engine.input_pointer(19,14,1); // Opposes the actual yaw key; the gesture is not a virtual hand command.
 const physical=[];
 for(let j=0;j<4*hz/60;j++)physical.push(sample());
 const physicalAxes=Math.max(...physical.map(x=>distance(x.axes,settled.axes)));
 const changed=Math.max(...physical.map(x=>distance(x.mounts[1],settled.mounts[1])));
 assert(physicalAxes>.1&&changed>.005,'a real control command moves both the displayed axis and its right hand');
 if(!justMeasure){
  assert(displayChange<1e-7&&right<1e-7&&left<1e-7,'head rotation alone cannot twitch the hands in body space');
  const first=physical.find(f=>f.consumed);
  assert(first&&distance(first.axes,settled.axes)>1e-5,'mixed look/physical controls still start following on the first consumed tick');
  assert(first.physical[2]>0,'the recorded simulation blends the opposing native look and yaw key');
  assert(Math.min(...physical.map(x=>x.axes[2]))<-.99,'the visible right MMU follows the physical yaw key, not the opposing look');
 }
 measure.push({suit,hz,held,headRadians:head,lookOnlyDisplayAxis:displayChange,lookOnlyRightWristM:right,lookOnlyLeftWristM:left,physicsChange,manualMoveM:changed,
  physicsAndHeadSha256:digest([settled,...looked,...physical].map(step=>[step.consumed,step.physicsState,step.head])),
  settled: settled.axes,lookPhysicalTrace:looked.filter(x=>x.consumed).map(x=>delta(x.physical,settled.physical))});
}
console.log(JSON.stringify(measure,null,2));
