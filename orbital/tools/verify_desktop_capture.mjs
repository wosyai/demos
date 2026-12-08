import {readFileSync} from 'node:fs';
import assert from 'node:assert/strict';
import {nativeBrowserEvent} from '../web/browser-boundary.mjs';
const bytes=readFileSync(process.argv[2]);
const browser=Object.fromEntries(['camera','stick','view','event_output','request_pointer_lock'].map(name=>[name,()=>0]));
let xy;browser.pick_point=(x,y)=>{xy=[x,y]};
const {instance}=await WebAssembly.instantiate(bytes,{...nativeBrowserEvent().imports,pointer_view:browser,pointer_runtime:{visual_record_value:()=>0,camera_mode:()=>0,interface_lens:()=>1,input_key_at(){},input_release_at(){},input_pointer_at(){},tick(){},network_release(){},world_use_ray(){return 0;}},wasi_snapshot_preview1:{proc_exit(code){throw new Error(`Pointer controls exited: ${code}`);}}});instance.exports._start();
const capture=instance.exports.desktop_capture, look=instance.exports.desktop_look_source;
for (const [fn,args,expected] of [
 [capture,[2,0,1,1],0],[capture,[0,0,0,1],0],[capture,[0,0,1,1],2],[capture,[0,0,1,1],1],
 [capture,[1,0,1,1],0],[look,[1,0,1,0,0],2],[capture,[0,0,1,1],2],[capture,[2,1,1,1],5],
 [look,[1,1,0,1,0],1],[capture,[2,0,1,1],4],[capture,[2,0,1,1],0],[look,[1,0,1,0,0],0],
 [capture,[3,0,1,1],0],[look,[1,0,1,0,0],2],[look,[1,0,1,1,0],0],[look,[1,0,1,0,1],0],
 [look,[0,1,1,0,0],0],[capture,[2,1,1,0],3],
]) assert.equal(fn(...args),expected);
console.log('18 desktop capture/escape/fallback checks passed');
for(let mask=0;mask<8;mask++){
 const [fine,locked,available]=Array.from({length:3},(_,i)=>mask>>i&1);
 assert.equal(instance.exports.desktop_hint(fine,locked,available),Number(fine&&!locked&&available));
}
console.log('8 desktop hint cases passed');

const app=new WebAssembly.Module(readFileSync(process.argv[3]??new URL('../.wosy/artifacts/app/dev/main/main',import.meta.url)));
const imports={};
for(const {module,name} of WebAssembly.Module.imports(app))(imports[module]??={})[name]=()=>0;
function launch(deck){
 const engine=new WebAssembly.Instance(app,imports).exports;
 engine._start();engine.select_deck(deck);return engine;
}
let cases=0;
for(const deck of [0,1])for(const start of [0,1]){
 const ref=launch(deck),port=launch(deck);
 for(const e of [ref,port])e.camera_mode(start?3:2);
 for(const mask of [0,1,2,3,4,5,6,7,7,0,7]){
  const [avatar,eva,paused]=Array.from({length:3},(_,i)=>mask>>i&1);
  const before=ref.camera_mode(0);
  const changed=avatar&&eva&&paused?ref.camera_mode(before?2:3)!==before:false;
  assert.equal(port.camera_pause_toggle(avatar,eva,paused),Number(changed));
  assert.equal(port.camera_mode(0),ref.camera_mode(0));
  cases++;
 }
 const commands=[[0,0,0],[1,50,1],[2,49,2],[3,20,5],[3,120,6],[4,0,10],
  [6,100,20],[6,50,30],[7,0,149],[7,0,150],[6,-180,200],[7,0,320],
  [6,NaN,400],[3,6,410],[3,20,420],[3,80,430],[5,0,440],[8,0,450]];
 for(const [cmd,value,time] of commands){
  const before=ref.camera_mode(0),receipt=ref.camera_gesture(cmd,value,time),after=ref.camera_mode(0);
  const effect=receipt<=0?0:before!==after?1:cmd===3||cmd===6?2:3;
  const packet=port.camera_gesture_packet(cmd,value,time);
  assert.equal(packet>>2,receipt);assert.equal(packet&3,effect);
  assert.equal(port.camera_mode(0),after);assert.equal(port.interface_lens(0,0),ref.interface_lens(0,0));
  cases++;
 }
}
console.log(cases+' camera transitions and gesture packet parity cases passed');

const pick=instance.exports.pick_from_presented;
const frame=[0,800,600,800,600,10,20,400,300,10,20,400,300];
for(const [x,y,expected] of [[210,170,[0,0]],[10,20,[-1,1]],[410,170,null],[210,320,null],[NaN,170,null],[210,Infinity,null]]){
 xy=null;assert.equal(pick(...frame,x,y),expected?1:0);assert.deepEqual(xy,expected);
}
for(const index of [0,1,2,3,4,5,6,7,8,9,10,11,12]){
 const changed=frame.slice();changed[index]++;xy=null;assert.equal(pick(...changed,210,170),-1);assert.equal(xy,null);
}
console.log('19 presented-frame pointer cases passed');

let pressCases=0;
for(const active of [0,1])for(const button of [-1,0,1,2])
 for(const [touch,mouse] of [[0,0],[1,0],[0,1]])for(const room of [0,1])
  for(const playing of [0,1])for(const locked of [0,1]){
   const expected=!active||button!==0?0:touch?1:!room?0:mouse&&playing?(locked?3:4):2;
   assert.equal(instance.exports.pointer_press(active,button,touch,mouse,room,playing,locked),expected);
   pressCases++;
  }
capture(3,0,1,1);
let moveCases=0;
for(let mask=0;mask<64;mask++)for(const x of [-20,0,20,Infinity,NaN])for(const y of [-20,0,20,-Infinity,NaN]){
 const [active,playing,locked,target,buttons,touch]=Array.from({length:6},(_,i)=>mask>>i&1);
 const enabled=active&&playing&&Number.isFinite(x)&&Number.isFinite(y);
 const expected=!enabled?0:locked?1:target&&!buttons&&!touch?2:0;
 assert.equal(instance.exports.desktop_motion(active,playing,locked,target,buttons,touch,x,y),expected);
 moveCases++;
}
console.log({pressCases,moveCases});

let pixelCases=0;
for(const size of [1,2,31,390,844,1920,8192]){
 for(const point of [-Infinity,-2,-1,-.999,-.5,0,.998,1,1.01,Infinity,NaN]){
  const old=Math.min(size-1,Math.max(0,Math.floor((point+1)*size*.5)))|0;
  assert.equal(instance.exports.equipment_pixel(point,size),old);
  pixelCases++;
 }
}
for(let red=0;red<256;red++)for(const id of [0,1,3,7,302,550]){
 assert.equal(instance.exports.equipment_hit(red,id),red===255?id:0);
}
console.log({pixelCases,equipmentReceiptCases:256*6});

for(let mask=0;mask<16;mask++){
 const [active,touch,canvas,thumb]=Array.from({length:4},(_,i)=>mask>>i&1);
 assert.equal(instance.exports.touch_roster_admit(active,touch,canvas,thumb),Number(active&&touch&&(canvas||thumb)));
}

for(const [edge,extent] of [[0,800],[-4,21],[10.25,80.5],[0,0]]){
 assert.equal(instance.exports.pointer_center(edge,extent),edge+extent/2);
}

// Exercise the actual pointer policy and engine together, rather than assuming a routed
// wheel event changed the camera. Positive DOM delta means wheel away / zoom out.
{
 const e=launch(1),p=instance.exports;
 let now=1000;
 const route=(dy,ctrl=0,cancelable=1,occurred=now)=>p.wheel_intent(1,1,0,0,cancelable,ctrl,dy,e.camera_mode(0),e.interface_lens(0,0),occurred,now);
 const wheel=(dy,ctrl=0,cancelable=1)=>{
  const action=route(dy,ctrl,cancelable),pixels=p.scroll_pixels(dy,0,900);
  if(action===2)e.camera_gesture_effects(6,pixels,now);
  if(action===3)e.interface_lens(2,pixels);
  return action;
 };
 function settle(){
  now+=121;e.camera_gesture_effects(7,0,now);e.camera_advance(0.05,1);
 }
 assert.equal(wheel(-100),3);assert(e.interface_lens(0,0)>1);
 assert.equal(wheel(240),3);assert.equal(e.interface_lens(0,0),1);assert.equal(e.camera_mode(0),0);
 assert.equal(wheel(3),2);for(let i=0;i<9;i++){now+=5;wheel(3);}settle();assert.equal(e.camera_mode(0),1);
 assert.equal(wheel(-100),2);settle();assert.equal(e.camera_mode(0),0);
 assert.equal(wheel(60,1),2);settle();assert.equal(e.camera_mode(0),1);
 assert.equal(wheel(-60,1),2);settle();assert.equal(e.camera_mode(0),0);
 for(const [initial,final,expected] of [[120,60,1],[60,120,0]]){
  e.camera_gesture_effects(3,initial,++now);e.camera_gesture_effects(3,final,++now);
  e.camera_gesture_effects(4,0,++now);settle();assert.equal(e.camera_mode(0),expected);
 }
 now+=300;
 assert.equal(wheel(3,0,0),0,'an isolated noncancelable event may not start a gesture');
 assert.equal(route(2),2);
 p.wheel_cancel();
 assert.equal(route(2,0,0),0,'input clear disarms the owned wheel sequence');
 assert.equal(route(60,0,1,now-121),0,'a stale cancelable event must not reacquire a gesture');
 assert.equal(route(60,0,0),0);
 assert.equal(route(2,0,1,now-95),2);
 assert.equal(route(2,0,0,now-100),0,'a replayed tick preceding acquisition is not part of this gesture');
 now+=26;
 assert.equal(route(3,0,0,now-10),0,'a backed-up event cannot keep an expired gesture alive');
 assert.equal(route(3,1,0),0,'an uncancelable Ctrl gesture still belongs to the browser');
 assert.equal(wheel(3),2,'the cancelable first tick acquires the canvas gesture');
 for(let i=0;i<9;i++){now+=5;assert.equal(wheel(3,0,0),2,'later ticks in that gesture still reach WOSY');}
 settle();assert.equal(e.camera_mode(0),1,'a 30px trackpad gesture reaches third person');
 now+=300;
 assert.equal(wheel(-60,1,0),0,'noncancelable browser zoom is never routed to the game');
 assert.equal(wheel(-100),2);settle();assert.equal(e.camera_mode(0),0);
 for(const flags of [[0,1,0,0,1],[1,0,0,0,1],[1,1,1,0,1],[1,1,0,1,1],[1,1,0,0,0]])
  assert.equal(p.wheel_intent(...flags,0,60,0,1,now,now),0);
 console.log('PASS desktop normal wheel optical zoom, accumulated trackpad scroll, first/third round trip, Ctrl and touch pinch parity, input gates');
}

// Verify that both real Flight Session lifecycle receipts reach the reset
// boundary used by the host's clear() / clearPointers() effects.
if(process.argv[4]){
 const {createFlightTraceTransport}=await import('./fixtures/flight-session-bindings.mjs');
 const enginePointer=instance.exports;
 const facts=[1,1,0,0,0,1,1200,800,1,0,0,0,1,64,0,23,1,1,125,1];
 const reset=[];
 let flight;
 const trace=createFlightTraceTransport(()=>flight,()=>[],{
  lifecycleFact:index=>facts[index],
  lifecycleEffect:(kind,value)=>{
   if(kind===12)facts[0]=value;
   if(kind===10||kind===28){reset.push(kind);enginePointer.pointer_reset();}
  },
 });
 flight=(await WebAssembly.instantiate(readFileSync(process.argv[4]),trace.imports)).instance.exports;
 flight.flight_lifecycle(0,0,0,0,0);
 flight.flight_lifecycle(4,0,1,0,1);
 const host=readFileSync(new URL('../web/host.mjs',import.meta.url),'utf8');
 assert(host.includes('function clear(){engine?.input_clear();clearPointers();}'));
 assert(host.includes('function clearPointers(){pointerPolicy?.pointer_reset();'));
 for(const [event,effect] of [[14,10],[7,28]]){
  reset.length=0;facts[0]=1;
  assert.equal(enginePointer.wheel_intent(1,1,0,0,1,0,3,0,1,3000,3000),2);
  flight.flight_lifecycle(event,0,0,0,0);
  assert(reset.includes(effect),'blur/pause invokes the input reset');
  assert.equal(enginePointer.wheel_intent(1,1,0,0,0,0,3,0,1,3020,3020),0);
 }
 console.log('PASS real Flight Session blur and pause receipts disarm a pending wheel sequence');
}
