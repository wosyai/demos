import {readFileSync} from "node:fs";
import assert from "node:assert/strict";

const app=process.argv[2]??new URL('../.wosy/artifacts/app/dev/main/main',import.meta.url);
const index=Number(process.argv[3]??12);
const module=new WebAssembly.Module(readFileSync(app));
let engine, state, visual;
const imports={};
for(const {module:space,name,kind} of WebAssembly.Module.imports(module)){
 assert.equal(kind,"function");
 (imports[space]??={})[name]=()=>{};
}
imports.orbital.frame=(ptr,length)=>{state=Array.from(new Float32Array(engine.memory.buffer,ptr,length));};
imports.orbital.visual=(ptr,length)=>{visual=Array.from(new Float64Array(engine.memory.buffer,ptr,length));};
if(imports.wasi_snapshot_preview1)imports.wasi_snapshot_preview1.proc_exit=(code)=>{throw Error("Unexpected game exit "+code);};
engine=new WebAssembly.Instance(module,imports).exports;
engine._start();engine.select_deck(1);engine.input_advance(1000/60,1);
// Engine fixture only; do not re-wire the production opening or avatar renderer.
engine.field_begin(0);
const part=8001+index, body=(a,b)=>Array.from({length:b-a+1},(_,n)=>engine.field_prop(index,a+n));
const center=()=>body(1,3), velocity=()=>body(11,13);
const sub=(a,b)=>a.map((v,i)=>v-b[i]),dot=(a,b)=>a.reduce((sum,v,i)=>sum+v*b[i],0);
const norm=v=>Math.hypot(...v), clamp=(v,min,max)=>Math.max(min,Math.min(max,v));
const step=(keys=0,yaw=0,pitch=0)=>engine.tick(1/60,keys,yaw,pitch);
function steer(delta){
 const cy=Math.cos(state[3]),sy=Math.sin(state[3]),cp=Math.cos(state[4]);
 engine.set_thrust(delta[0]*cy+delta[2]*sy,(delta[0]*sy-delta[2]*cy)/Math.max(.35,cp));
 return Math.abs(delta[1])>.065?(delta[1]>0?16:32):0;
}
function aim(pt){
 const d=sub(pt,state),yaw=Math.atan2(d[0],-d[2]),pitch=Math.atan2(d[1],Math.hypot(d[0],d[2]));
 return [clamp(Math.atan2(Math.sin(yaw-state[3]),Math.cos(yaw-state[3])),-.035,.035),clamp(pitch-state[4],-.035,.035)];
}
function fly(goal,maximum=1.5,near=.12){
 for(let i=0;i<12000;i++){
  const offset=sub(goal,state),distance=norm(offset),v=state.slice(5,8),speed=Math.min(maximum,distance*1.25);
  if(distance<near&&norm(v)<.23){engine.set_thrust(0,0);return;}
  step(steer(offset.map((v,k)=>clamp((v/Math.max(.01,distance)*speed-state[k+5])*1.45,-1,1))));
 }
 assert.fail("engine fixture cannot fly to "+goal+" from "+state.slice(0,8));
}
assert.equal(engine.field_prop(index,16),part);
const heavy=engine.field_prop(index,14)>=12;
if(index!==12){fly([.30,.17,.75],.6);fly([4.3,2.75,.73],1.3);if(index<3)fly([4.4,4.2,-8.7],1.5);}
// The distant prop is behind the hull from the airlock. Round the hull first.
if(index===7){fly([4.3,7,.73],1.4);fly([-7,7,.73],1.4);fly([-8,5,-8.7],1.4);}
const sideApproach=index===7||index===4||index===10;
const positioning=target=>{
 if(index!==4)return [target[0]+.58,target[1]+.15,target[2]];
 // Approach the tall casing along its own long axis, never through its side.
 const longAxis=body(7,9);
 return target.map((v,i)=>v-.83*longAxis[i]+(i===1?.12:0));
};

function arm(){
 const sy=Math.sin(state[21]),cy=Math.cos(state[21]),sp=Math.sin(state[22]),cp=Math.cos(state[22]);
 const right=[cy,0,sy],up=[-sy*sp,cp,cy*sp],front=[sy*cp,sp,-cy*cp];
 const shoulder=right.map((v,i)=>state[i]-.255*v-.167*up[i]+.085*front[i]);
 const pole=right.map((v,i)=>-.51*v-up[i]);
 engine.avatar_object_pose(...shoulder,...shoulder,...pole,...front);
 return {wrist:[0,1,2].map(i=>engine.avatar_object_motion(i)),phase:engine.avatar_object_motion(8),closure:engine.avatar_object_motion(6)};
}
const begin=engine.field_event(2);
let approachFrames=0, selected=false, stable=0;
for(let n=0;n<6000;n++){
 approachFrames++;
 const target=center(),offset=sub(target,state),range=norm(offset),pv=velocity(),v=state.slice(5,8);
 const [yaw,pitch]=aim(target);
 engine.project_visual(1,390/844,2);
 const near=range<(index===4?.98:.90)&&norm(sub(pv,v))<(index===4?.42:sideApproach?.13:.9)&&engine.field_ready(part)>0;
 stable=near?stable+1:0;
 assert.equal(engine.field_event(2),begin,"proximity and collisions cannot acquire an object");
 assert.equal(engine.field_grip(2,0),0);
 const pre=arm();
 assert.notEqual(pre.phase,1,"proximity must not start the wrist reach");
 assert.equal(pre.closure,0,"the hand cannot close before a click");
 if(near&&stable>=(index===4?18:sideApproach?24:1)){
  {
   assert.equal(engine.field_ready(part),heavy?2:1);
   engine.project_visual(1,390/844,2);
   const eye=visual.slice(38,41),ray=sub(target,eye);
   assert.equal(engine.world_use_ray(...eye,...ray.map(x=>-x)),0,"a click away does not pick up an object");
   assert.equal(engine.field_grip(2,0),0);
   if(engine.world_use_ray(...eye,...ray)===part){selected=true;break;}
  }
 }
 const closing=Math.min(1.55,clamp((range-.56)*1.32,-.43,1.55));
 const goal=sideApproach?sub(positioning(target),state):offset;
 const request=goal.map((x,k)=>clamp(((sideApproach?clamp(x*1.26,-1.4,1.4):x/range*closing)+pv[k]-v[k])*1.48,-1,1));
 step(steer(request),yaw,pitch);
}
assert(selected&&approachFrames>30,"explicit ray selects after a real physical approach ("+approachFrames+" frames)");
if(!heavy){
 assert.equal(engine.field_event(2),begin+1);
 assert.equal(engine.field_grip(2,0),part);
 const side=engine.field_grip(0,0)?0:1;
 const contact=[1,2,3].map(j=>engine.field_grip(side,j));
 assert(Math.abs(norm(sub(contact,center()))-engine.field_prop(index,10))<1e-6);
 console.log("PASS "+(index===12?"apple":engine.field_prop(index,14)+" kg")+": no proximity pickup, miss does nothing, explicit click alone attaches at the physical surface");
}else{
 assert.equal(engine.field_event(2),begin);
 assert.equal(engine.field_grip(2,0),0,"a heavy item does not teleport into the hands");
 assert.equal(engine.field_grip(0,15),1,"the actual two-hand acquisition begins");
 engine.set_thrust(0,0);
 let frames=0, sawReach=false;
 let previous=arm().wrist;
 while(frames<26&&engine.field_grip(2,0)===0){
  const before=center();
  if(sideApproach){
    const [y,p]=aim(before), delta=sub(positioning(before),state), drift=velocity();
    const request=delta.map((x,k)=>clamp((x*1.26+drift[k]-state[5+k])*1.48,-1,1));
    step(steer(request),y,p);
  }else step();
  frames++;
  assert(norm(sub(center(),before))<.025,"the heavy object only drifts during the reach, never teleports");
  const pose=arm();
  sawReach||=pose.phase===1;
  assert(norm(sub(pose.wrist,previous))<.09,"the wrist cannot snap between reach frames");
  previous=pose.wrist;
 }
 assert(sawReach,"the left arm actually moves toward its selected grip");
 assert(frames>=14&&frames<=17,"both hands acquire the heavy prop after about 250ms");
 assert.equal(engine.field_grip(2,0),part);
 assert.equal(engine.field_grip(0,0),1);assert.equal(engine.field_grip(1,0),1);
 step();assert.equal(arm().phase,2,"actual two-hand grip advances the arm to the physical carrying pose");
 const before=center();
 for(let j=0;j<(index===7?100:35);j++){engine.set_thrust(.26,.13);step();}
 assert.equal(engine.field_grip(2,0),part,"two-handed transport retains the physical heavy prop");
 assert(norm(sub(center(),before))>.02);
 assert.equal(engine.secondary_input(2,1,1,0,0),10,"explicit drop releases the prop");
 assert.equal(engine.field_grip(2,0),0);
 const release=center();engine.set_thrust(0,0);
 for(let j=0;j<16;j++)step();
 assert(norm(sub(center(),release))>.006,"the released heavy prop conserves nonzero drift");
 console.log("PASS "+engine.field_prop(index,14)+" kg: explicit two-handed reach, continuous motion, transport, and momentum after release");
}
