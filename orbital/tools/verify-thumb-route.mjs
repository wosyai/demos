import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {bindPointerIntent} from "./fixtures/pointer-fixture.mjs";

const source=readFileSync(process.argv[2]);
let actual=[],expected=[];
const test=await bindPointerIntent(source,()=>0,()=>{},(...f)=>actual.push(["stick",...f]),()=>0,()=>{},()=>{},
 (...f)=>actual.push(f));
const prior=await bindPointerIntent(source,()=>0,()=>{},(...f)=>expected.push(["stick",...f]),()=>0,()=>{},()=>{},
 ()=>assert.fail("Old direct control cannot emit events"));
let count=0;
for(const zone of [0,1,-1,2])for(const active of [0,1])for(const playing of [0,1])for(const touch of [0,1]){
 test.pointer_reset();
 prior.pointer_reset();
 for(const [op,id,x,y,t] of [[2,5,150,140,1],[2,5,130,100,2],[3,6,220,190,3],[3,5,210,180,4],[4,6,210,180,5],[4,5,210,180,6],[4,5,210,180,7]]){
  actual=[];expected=[];
  const result=prior.thumb_input(op,zone,id,touch,active,playing,400,x,y);
  if(result&&op===2)expected.push([13,zone,id,t]);
  if(result&&op===4)expected.push([14,zone,0,t]);
  for(const effect of expected)if(effect[0]==="stick")effect[7]=t;
  test.observe({pointerId:id,pointerType:touch?"touch":"mouse",clientX:x,clientY:y,timeStamp:t},
   test.pointer_observe_thumb,op,zone,active,playing,400);
  assert.deepEqual(actual,expected,{op,zone,id,touch,active,playing,t});count++;
 }
}
console.log(`PASS ${count} exact WOSY thumb capture/motion/release outcomes`);
