import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {bindPointerIntent} from "./fixtures/pointer-fixture.mjs";
const source=readFileSync(process.argv[2]);
let actual=[],expected=[];
const fresh=await bindPointerIntent(source,()=>0,(...f)=>actual.push(["look",...f]),()=>{},()=>0,()=>{},()=>{},(...f)=>actual.push(f));
const prior=await bindPointerIntent(source,()=>0,(...f)=>expected.push(["look",...f]),()=>{},()=>0,()=>{},()=>{},()=>assert.fail("unexpected old transport receipt"));
let total=0;
for(const available of [0,1])for(const active of [0,1])for(const playing of [0,1])for(const sequence of [
 [[0,0],[1,0],[2,1],[2,0],[2,0]],
 [[0,0],[0,0],[2,0],[2,1],[2,0]],
 [[2,1],[3,1],[2,0],[3,0],[2,0]],
]){
 for(const [[event,locked],idx] of sequence.map((f,i)=>[f,i])){
  actual=[];expected=[];
  const a=prior.desktop_capture(event,locked,available,active);
  if(event===0)assert.equal(fresh.desktop_capture(event,locked,available,active),a);
  else {
   if(a===3)expected.push([15,0,0,idx]);
   else {
    if(a===4)expected.push([16,0,0,idx],[17,0,0,idx]);
    if(a||event===1)expected.push([18,0,0,idx]);
   }
   fresh.desktop_capture_route(event,locked,available,active,idx);
   assert.deepEqual(actual,expected,{event,locked,available,active,idx});
  }
  for(const phase of [0,2,3])for(const target of [0,1])for(const buttons of [0,1])for(const touch of [0,1]){
   actual=[];expected=[];
   const args=[active,playing,locked,target,buttons,touch];
   const x=12,y=-8;
   const source=prior.desktop_motion(...args,x,y);
   if(source)prior.pointer_look(phase,source-1,x,y);
   for(const effect of expected)if(effect[0]==="look")effect[4]=idx+10.25;
   fresh.observe({buttons,sourceCapabilities:touch?{firesTouchEvents:true}:undefined,movementX:x,movementY:y,timeStamp:idx+10.25},
    fresh.pointer_observe_desktop,active,playing,locked,target,phase);
   assert.deepEqual(actual,expected,{args,phase,idx});total++;
  }
 }
}
console.log(`PASS ${total} lock-edge and desktop motion parity outcomes`);
