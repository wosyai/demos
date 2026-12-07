import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {bindPointerIntent} from "../web/browser-boundary.mjs";
const output=[];
const pointer=await bindPointerIntent(readFileSync(process.argv[2]),()=>0,(...fields)=>output.push(["look",...fields]),()=>{},()=>0,()=>{},()=>{},(...receipt)=>output.push(receipt));
let cases=0;
for(let packet=0;packet<512;packet++)for(const down of [0,1])for(const phase of [0,1])for(const repeat of [0,1]){
 const timestamp=21.5;
 if(pointer.keyboard_effect(packet))output.push([0,1,0,timestamp]);
 const result=pointer.keyboard_dispatch(packet,down),key=result&15;
 switch(result>>4){
  case 1:output.push([3,key,1,timestamp]);break;
  case 2:output.push([3,key,0,timestamp]);break;
  case 3:if(pointer.pointer_opener(key,phase))output.push([0,1,0,timestamp]);break;
  case 4:output.push([4,1,repeat,timestamp]);break;
  case 5:output.push([5,0,0,timestamp]);break;
  case 6:output.push([6,0,0,timestamp],[7,0,0,timestamp],[8,0,0,timestamp]);break;
 }
 const expected=output.splice(0);
 pointer.keyboard_route(packet,down,phase,repeat,timestamp);
 assert.deepEqual(output.splice(0),expected,JSON.stringify({packet,down,phase,repeat}));
 cases++;
}
console.log("PASS "+cases+" raw WOSY keyboard dispatch receipt permutations against prior browser ordering");
