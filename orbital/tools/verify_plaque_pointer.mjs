import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindPlaquePolicy} from '../web/wosy-wall-plaque-wosy.mjs';
const {wasm}=await bindPlaquePolicy(readFileSync(process.argv[2]),false);
let checks=0;
const ck=(a,b)=>{assert.equal(a,b);checks++};
for(let slot=0;slot<3;slot++){
 const call=(event,...facts)=>wasm.plaque_pointer(slot,event,...facts);
 for(let i=0;i<16;i++){
  const [primary,touches,hidden,guard]=Array.from({length:4},(_,k)=>i>>k&1);
  const denied=!primary||!!touches||(!hidden&&!guard);
  ck(call(0,primary,touches,hidden,guard,0,0),+(!denied&&!hidden));ck(call(4),+denied);
  ck(call(5),0);
 }
 call(0,1,0,0,1,0,0);ck(call(1,0,0,0,0,8,0),0);ck(call(1,0,0,0,0,4,7),2);
 ck(call(4),1);ck(call(3),280);call(5);ck(call(4),0);
 call(2);ck(call(4),1);ck(wasm.plaque_pointer((slot+1)%3,4,0,0,0,0,0,0),0);call(5);
}
console.log(checks+' independent link/start/controls pointer cases passed');
