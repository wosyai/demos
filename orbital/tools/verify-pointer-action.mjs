import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {bindPointerIntent} from "./fixtures/pointer-fixture.mjs";
import {nativePointerLock} from "../web/browser-boundary.mjs";
const source=readFileSync(process.argv[2]);
let actual=[],expected=[],lockedResult=0;
const test=await bindPointerIntent(source,()=>0,(...p)=>actual.push(["look",...p]),()=>{},()=>0,()=>{},()=>{},
 (...p)=>actual.push(p),()=>{actual.push(["lock"]);return lockedResult;});
const previous=await bindPointerIntent(source,()=>0,(...p)=>expected.push(["look",...p]),()=>{},()=>0,()=>{},()=>{},()=>{assert.fail("Unexpected output from historical low-level calls");});
const reset=p=>p.pointer_event(0,0,0,0,0,0,0);
const clear=()=>{actual=[];expected=[];};
let cases=0;
for(let mask=0;mask<128;mask++){
 const [active,nonPrimary,touch,mouse,playing,locked,lockAccepted]=Array.from({length:7},(_,i)=>mask>>i&1);
 if(touch&&mouse)continue;
 lockedResult=lockAccepted;
 for(const available of [0,1])for(const phase of [0,2,3])for(const cancelable of [0,1])for(const up of [0,1]){
  for(const x of [101,160]){
   test.pointer_reset();reset(previous);test.desktop_capture(1,0,1,1);previous.desktop_capture(3,0,1,1);test.desktop_capture(3,0,1,1);
   const id=19,x0=100,y0=150,at=10;
   if(touch){previous.contact_event(1,id,0,0,0,0);test.observe({pointerType:"touch",pointerId:id,timeStamp:at},test.pointer_observe_roster,1,1,1);
    assert.equal(test.active_touches(),previous.active_touches());}
   clear();
   const pointerType=touch?"touch":mouse?"mouse":"pen";
   const dom={pointerType,pointerId:id,button:nonPrimary,clientX:x0,clientY:y0,timeStamp:at,cancelable};
   const room=previous.contact_event(7,0,active,0,0,0)===1;
   const press=previous.pointer_press(active,nonPrimary,touch,mouse,Number(room),playing,locked);
   if(press===1){
    const started=previous.contact_event(3,id,active,0,x0,y0);
    if(started<0)expected.push([11,0,0,at]);
    if(started===1)expected.push([9,id,0,at]);
   }
   if(press===3)expected.push([10,0,0,at]);
   if(press===4&&available){expected.push(["lock"]);if(!lockAccepted)expected.push([18,0,0,at]);}
   if(press===2||press===4&&(!available||!lockAccepted)){
    previous.contact_event(8,id,0,0,x0,y0);
    expected.push([9,id,0,at]);
   }
   test.observe(dom,test.pointer_observe_press,active,playing,locked,available);
   assert.deepEqual(actual,expected,["press",mask]);
   clear();
   if(touch){
    if(previous.contact_event(4,id,0,0,x,y0)===2&&cancelable)expected.push([0,1,0,at+2]);
   }else previous.mouse_input(3,id,0,0,phase,x,y0);
   for(const effect of expected)if(effect[0]==="look")effect[4]=at+2;
   test.observe({...dom,clientX:x,timeStamp:at+2},test.pointer_observe_move,phase);
   assert.deepEqual(actual,expected,["move",mask,x]);
   clear();
   if(touch){previous.contact_event(2,id,0,0,0,0);test.observe({pointerType:"touch",pointerId:id,timeStamp:at+3},test.pointer_observe_roster,0,0,0);
    assert.equal(test.active_touches(),previous.active_touches());}
   const route=previous.contact_event(6,id,touch,0,0,0);
   const released=route===1?previous.contact_event(5,id,0,up,x,y0):route===2?previous.mouse_input(up?4:5,id,0,0,0,x,y0):0;
   if(released===1)expected.push([12,0,x,y0]);
   test.observe({...dom,clientX:x,timeStamp:at+4},test.pointer_observe_release,up);
   assert.deepEqual(actual,expected,["release",mask,up]);
   cases++;
  }
 }
}
console.log(`PASS ${cases} composed native pointer press/move/release parity cases`);

const events=[];
const native=nativePointerLock({focus:facts=>events.push(["focus",facts]),requestPointerLock(){
 return Promise.reject(new Error("Native request refused"));
}},error=>events.push(["rejected",error.message]));
assert.equal(native(),1);
await Promise.resolve();
assert.deepEqual(events,[["focus",{preventScroll:true}],["rejected","Native request refused"]]);
const failing=nativePointerLock({focus(){},requestPointerLock(){throw new Error("Sync native refusal");}},()=>assert.fail("sync failure should return a fact"));
assert.equal(failing(),0);
