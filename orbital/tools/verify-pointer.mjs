import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindPointerIntent} from "./fixtures/pointer-fixture.mjs";

// Raw native event transport. WOSY owns both registrations and counts.
function createPointerContacts(policy,reportFailure) {
 const event=(op,id,active=0,up=0,x=0,y=0)=>{
  const command=policy()?.contact_event(op,id,active,up,x,y)??0;
  if(command<0)reportFailure();
  return command;
 };
 return {
  touchDown:id=>event(1,id),
  touchUp:id=>event(2,id),
  releaseRoute:(nativeTouch,id)=>event(6,id,nativeTouch),
  touchCount:()=>policy()?.active_touches()??0,
  beginFree:(e,active)=>event(3,e.pointerId,active,0,e.clientX,e.clientY)===1,
  moveFree:e=>event(4,e.pointerId,0,0,e.clientX,e.clientY),
  endFree:(e,up)=>event(5,e.pointerId,0,up,e.clientX,e.clientY)===1,
  canMouse:active=>event(7,0,active)===1,
  beginMouse:e=>event(8,e.pointerId,0,0,e.clientX,e.clientY),
  moveMouse(e,phase){policy().mouse_input(3,e.pointerId,0,0,phase,e.clientX,e.clientY);},
  endMouse(e,up){return policy().mouse_input(up?4:5,e.pointerId,0,0,0,e.clientX,e.clientY)===1;},
  clear(){policy()?.pointer_event(0,0,0,0,0,0,0);}
 };
}

const engineModule=new WebAssembly.Module(readFileSync(process.argv[2]));
const bytes=readFileSync(process.argv[3]);
const {createFreeTouches}=await import(process.argv[4]);
function real(){
 let engine,now=0,visual,frame;
 const events=[];
 const imports={};
 for(const {module,name} of WebAssembly.Module.imports(engineModule)){
  (imports[module]??={})[name]=name==='frame'?(p,n)=>{frame=Array.from(new Float32Array(engine.memory.buffer,p,n));}:
   name==='visual'?(p,n)=>{visual=Array.from(new Float64Array(engine.memory.buffer,p,n));}:()=>0;
 }
 engine=new WebAssembly.Instance(engineModule,imports).exports;
 engine._start();engine.select_deck(1);engine.tick(1/60,0,0,0);
 return {get time(){return now;},events,engine,
  advance(width,height){now+=1000/60;engine.input_advance(1/60,0);engine.project_visual(1,width/height,0);return [frame,visual,engine.camera_mode(0),engine.interface_lens(0,0)];},
  camera(command,value=0){const r=engine.camera_gesture(command,value,now);events.push(['gesture',command,value,r]);return r;},
  look(dx,dy,kind){events.push(['look',kind===2?Math.fround(dx):dx,kind===2?Math.fround(dy):dy,kind]);if(kind===2)engine.tick(0,0,dx,dy);else engine.input_pointer(dx,dy,kind);},
  stick(zone,width,x,y,sx,sy){events.push(['stick',zone,width,x,y,sx,sy]);engine.input_stick(zone,width,x,y);},
  tap(x,y){events.push(['presented-frame-pick',x,y]);},
  release(zone){events.push(['release',zone]);engine.input_release(zone);},
  inputClear(){engine.input_clear();}
 };
}
const raw=(id,x,y)=>({pointerId:id,clientX:x,clientY:y});
function baseline(real){
 const touches=new Set(),free=createFreeTouches(real.camera);
 let mouse=null;
 const sticks=new Map();
 return {
  down(id,x,y,kind){
   if(kind!=='mouse'){touches.add(id);
    if(touches.size>1){free.suppressTap();if(mouse)mouse.suppress=true;}
   }
   if(kind==='free')return !mouse&&free.begin(id,x,y,touches.size>1);
   if(kind==='mouse'){
    if(mouse||free.size())return false;
    mouse={id,x,y,sx:x,sy:y,moved:false,suppress:touches.size>1||sticks.size>0};return true;
   }
   if(sticks.has(kind))return false;
   sticks.set(kind,{id,x,y,moved:false});return true;
  },
  move(id,x,y,kind,width){
   if(kind==='free'){
    const s=free.move(id,x,y);if(s?.look)real.look(...s.look,1);return;
   }
   if(kind==='mouse'){
    if(mouse?.id!==id)return;
    mouse.moved||=Math.hypot(x-mouse.sx,y-mouse.sy)>7;
    real.look(x-mouse.x,y-mouse.y,0);mouse.x=x;mouse.y=y;return;
   }
   const s=sticks.get(kind);if(s?.id!==id)return;
   const dx=kind===0?x-s.x:0,dy=y-s.y;
   s.moved||=Math.hypot(dx,dy)>9;
   if(s.moved){
    const radius=Math.max(32,Math.min(width*.105,48)),scale=Math.min(1,radius/(Math.hypot(dx,dy)||1));
    real.stick(kind,width,dx,dy,dx*scale*.55,dy*scale*.55);
   }
  },
  end(id,x,y,kind,termination){
   // Capture loss is treated like a cancellation for browser contact lifetime.
   if(kind!=='mouse')touches.delete(id);
   const up=termination==='up';
   if(kind==='free'){if(free.end(id,x,y,up))real.tap(x,y);return;}
   if(kind==='mouse'){
    if(mouse?.id!==id)return;
    const p=mouse;mouse=null;
    if(up&&!p.moved&&!p.suppress&&Math.hypot(x-p.sx,y-p.sy)<=7)real.tap(x,y);
    return;
   }
   if(sticks.get(kind)?.id===id){sticks.delete(kind);real.release(kind);}
  },
  clear(){real.inputClear();free.clear();touches.clear();mouse=null;sticks.clear();}
 };
}
async function candidate(real){
 const wasm=await bindPointerIntent(bytes,real.camera,real.look,real.stick,()=>0,()=>{});
 const p=createPointerContacts(()=>wasm,()=>assert.fail("native contact allocation"));
 return {wasm,
  down(id,x,y,kind){
   if(kind!=='mouse')p.touchDown(id);
   const e=raw(id,x,y);
   if(kind==='free')return p.beginFree(e,true);
   if(kind==='mouse'){
    if(!p.canMouse(true))return false;
    return p.beginMouse(e)===1;
   }
   return wasm.thumb_input(2,kind,id,1,1,1,0,x,y)===1;
  },
  move(id,x,y,kind,width){
   const e=raw(id,x,y);
   if(kind==='free'){p.moveFree(e);return;}
   if(kind==='mouse'){p.moveMouse(e,2);return;}
   wasm.thumb_input(3,kind,id,1,1,1,width,x,y);
  },
  end(id,x,y,kind,termination){
   const e=raw(id,x,y),up=termination==='up';
   if(kind!=='mouse')p.touchUp(id);
   if(kind==='free'){if(p.endFree(e,up))real.tap(x,y);return;}
   if(kind==='mouse'){if(p.endMouse(e,up))real.tap(x,y);return;}
   if(wasm.thumb_input(4,kind,id,1,1,1,0,x,y))real.release(kind);
  },
  clear(){real.inputClear();p.clear();}
 };
}
const trace=[
 ['down',1,100,100,'mouse'],['move',1,107,100,'mouse'],['end',1,107,100,'mouse','up'],
 ['down',2,100,100,'mouse'],['move',2,107.01,100,'mouse'],['move',2,102,100,'mouse'],['end',2,102,100,'mouse','up'],
 ['down',2,120,110,'mouse'],['end',2,123,116,'mouse','lost'],
 ['down',1,100,100,'free'],['move',1,103,100,'free'],['end',1,103,100,'free','up'],
 ['down',1,100,100,'free'],['move',1,107,100,'free'],['move',1,109,100,'free'],['end',1,103,100,'free','up'],
 ['down',1,100,100,'free'],['down',2,240,100,'free'],['move',2,173,100,'free'],['move',2,120,100,'free'],
 ['end',2,120,100,'free','up'],['end',1,100,100,'free','up'],
 ['down',1,100,100,'free'],['down',2,160,100,'free'],['move',2,219,100,'free'],['move',2,360,100,'free'],
 ['end',1,100,100,'free','cancel'],['end',2,360,100,'free','up'],
 ['down',1,100,100,'free'],['down',2,180,100,'free'],['down',3,250,140,'free'],['move',1,118,130,'free'],
 ['end',3,250,140,'free','lost'],['end',2,180,100,'free','up'],['end',1,118,130,'free','up'],
 ['down',1,120,150,'free'],['down',5,200,300,0],['move',5,209,300,0],['move',5,209.01,300,0],['move',5,200,300,0],
 ['down',6,280,300,1],['move',6,330,291,1],['move',6,340,290.99,1],['move',5,120,364,0],
 ['end',6,340,290,1,'lost'],['end',5,120,364,0,'cancel'],['end',1,120,150,'free','up'],
 ['down',1,150,100,'free'],['end',1,150,100,'free','up'],
 ['down',1,150,100,'free'],['clear'],['end',1,150,100,'free','up'],
 ['down',5,120,300,0],['move',5,190,310,0],['clear'],['move',5,198,320,0],
 ['down',6,120,200,1],['move',6,150,280,1],['end',6,150,280,1,'up']
];
let ticks=0,states=new Set(),taps=0;
for(const [w,h] of [[320,568],[390,844],[844,390],[1280,720]]){
 const left=real(),right=real(),a=baseline(left),b=await candidate(right);
 for(const [action,...args] of trace){
  if(action==='move')args.push(w);
  assert.equal(a[action](...args),b[action](...args),JSON.stringify([action,args]));
  assert.deepEqual(left.events,right.events,JSON.stringify([action,args]));
  const ref=left.advance(w,h),trial=right.advance(w,h);
  states.add(trial[2]);assert.deepEqual(ref,trial);ticks++;
 }
 const arrows=[[-.052,0],[.052,0],[0,.052],[0,-.052]];
 for(let i=0;i<arrows.length;i++){
  assert.equal(b.wasm.pointer_opener(i+1,0),1);
  left.look(...arrows[i],2);
  assert.deepEqual(left.advance(w,h),right.advance(w,h));
 }
 for(let openerPhase of [1,2])assert.equal(b.wasm.pointer_opener(1,openerPhase),0);
 b.wasm.pointer_look(2,1,90,-120);left.look(50,-50,0);
 b.wasm.pointer_look(0,1,-90,120);left.look(-50*.0033,-50*.0033,2);
 assert.deepEqual(left.events,right.events);
 taps+=right.events.filter(([event])=>event==='presented-frame-pick').length;
}
assert.deepEqual(Array.from(states).sort(),[0,1]);
assert.equal(taps,12);
console.log(JSON.stringify({ticks,cameraStates:[...states],taps,layouts:[320,390,844,1280],exact:true}));


const extra=real(),native=await candidate(extra),wasm=native.wasm;
for(const id of [0,1,-1,-2147483648,2147483647]){
 native.clear();extra.events.length=0;
 const stick=(op,zone,k,touch=1,active=1,playing=1)=>wasm.thumb_input(op,zone,k,touch,active,playing,390,100,200);
 assert.equal(stick(2,0,id,0),0);
 assert.equal(stick(2,0,id,1,0),0);
 assert.equal(stick(2,0,id,1,1,0),0);
 assert.equal(stick(2,2,id),0);
 assert.equal(stick(2,0,id),1);assert.equal(stick(2,0,id^1),0);
 assert.equal(stick(2,1,id^1),1);assert.equal(stick(4,1,id),0);assert.equal(stick(4,0,id^1),0);
 assert.equal(native.down(id^1,200,200,'mouse'),true);
 native.end(id^1,200,200,'mouse','up');
 assert(!extra.events.some(([event])=>event==='presented-frame-pick'),'held joystick suppresses mouse tap');
 assert.equal(stick(4,0,id),1);assert.equal(stick(4,0,id),0);assert.equal(stick(4,1,id^1),1);
 assert.equal(native.down(id,200,200,'mouse'),true);
 assert.equal(native.down(id^1,200,200,'mouse'),false);
 native.move(id^1,300,300,'mouse',390);native.end(id^1,200,200,'mouse','up');
 assert.equal(wasm.mouse_input(0),1);
 native.end(id,200,200,'mouse','up');
 assert.equal(wasm.mouse_input(0),0);
 assert.equal(extra.events.filter(([event])=>event==='presented-frame-pick').length,1);
 assert.equal(stick(2,0,id),1);native.clear();assert.equal(stick(4,0,id),0);
}
console.log('PASS five native pointer-ID ranges, two fixed sticks remain independent, wrong ID and clear are exact');

for(const touch of [false,true])for(const roster of [false,true])
 assert.equal(wasm.pointer_release_route(touch,roster),touch||roster?1:2);
