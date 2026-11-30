import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const bin=process.env.ORBITAL_TEST_WASM??new URL('../.wosy/artifacts/app/dev/main/main',import.meta.url);
const module=await WebAssembly.compile(readFileSync(bin));
const dt=1000/60;
function simulation(look,third,move){
 let engine,frame,view;
 const imports={};
 for(const spec of WebAssembly.Module.imports(module)){
  const m=imports[spec.module]??={};
  m[spec.name]=spec.name==='frame'?(p,n)=>{frame=[...new Float32Array(engine.memory.buffer,p,n)];}:
   spec.name==='visual'?(p,n)=>{view=[...new Float64Array(engine.memory.buffer,p,n)];}:()=>0;
 }
 engine=new WebAssembly.Instance(module,imports).exports;
 engine._start();engine.select_deck(1);engine.tick(0,0,0,0);
 if(third){
  assert.equal(engine.camera_mode(3),1);
  for(let i=0;i<48;i++)engine.camera_advance(1/60,0);
 }
 engine.input_pointer(...look,0);
 engine.input_advance(dt,1);
 engine.project_visual(1,390/844,2);
 const velocity0=frame.slice(5,8),ground=[...view.slice(54,58)];
 if(move==='key')engine.input_key(5,1);
 if(move==='stick')engine.input_stick(1,390,0,-48);
 engine.input_advance(dt,1);
 return {before:velocity0,after:frame.slice(5,8),ground,pilot:view.slice(3,5)};
}
let dot=1,cases=0;
for(const look of [[0,145],[0,-145],[-90,125],[90,125],[140,-115]])for(const third of [false,true]){
 const baseline=simulation(look,third,null);
 for(const input of ['key','stick']){
  const m=simulation(look,third,input);
  const [cy,sy,cp,sp]=m.ground;
  const [yaw,pitch]=m.pilot;
  const v=m.after.map((x,i)=>x-m.before[i]-(baseline.after[i]-baseline.before[i]));
  // The over-the-shoulder camera is intentionally tilted to frame the suit.
  // Propulsion follows pilot gaze; in 1P that is the displayed center line.
  const aim=third?[Math.sin(yaw)*Math.cos(pitch),Math.sin(pitch),-Math.cos(yaw)*Math.cos(pitch)]:[sy*cp,sp,-cy*cp];
  assert(Math.hypot(...v)>.02,JSON.stringify({look,third,input,v,aim}));
  const alignment=v.reduce((s,x,i)=>s+x*aim[i],0)/(Math.hypot(...v)*Math.hypot(...aim));
  assert(alignment>.999,JSON.stringify({look,third,input,alignment,v,aim}));
  assert(Math.abs(v[1])>.005&&Math.sign(v[1])===Math.sign(aim[1]),'gaze pitch must change the vertical impulse');
  cases++;dot=Math.min(dot,alignment);
 }
}
console.log('PASS gaze-aligned real propulsion',cases,'keyboard/stick and 1P/3P cases, min dot',dot);
