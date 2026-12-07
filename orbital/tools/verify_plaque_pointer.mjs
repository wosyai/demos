import './fixtures/browser-shader-fetch.mjs';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {nativeDocument,bindPlaquePolicy} from '../web/browser-boundary.mjs';
const {wasm}=await bindPlaquePolicy(readFileSync(process.argv[2]),false,nativeDocument({documentElement:{}}));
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
const dimensions=[
 [832,30,144,115,82,64,10,33,31,820,39,42,33,33,31,29,41],
 [519,34,130,111,76,61,16,35,34,580,42,49,43,47,36,32,44],
];
for(const form of [0,1,2]){
 const expected=dimensions[Number(form!==0)];
 for(let k=0;k<expected.length;k++)assert.equal(wasm.plaque_measure(form,k),expected[k]);
 for(const invalid of [-1,17])assert.equal(wasm.plaque_measure(form,invalid),0);
}
console.log('51 responsive layout dimensions + 6 invalid index checks passed');
