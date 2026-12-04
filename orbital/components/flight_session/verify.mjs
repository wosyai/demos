import {createFlightTraceTransport} from "../../web/scene-render-policy.mjs";
import {readFileSync} from 'node:fs';
import assert from 'node:assert/strict';
const {instance:{exports:{session:s}}}=await WebAssembly.instantiate(readFileSync(process.argv[2]),createFlightTraceTransport(()=>null,()=>null).imports);
let n=0;
const expect=(value,...args)=>{assert.equal(s(...args),value,args.join(','));n++;};
expect(2,1,0,0,0);expect(1,11,0,1,0);expect(2,11,0,0,1);expect(0,11,0,0,0);
expect(0,1,0,1,0);expect(0,3,0,1,0);expect(-1,11,0,1,0);
expect(0,2,0,0,0);expect(0,3,0,0,0);expect(1,3,0,1,0);expect(0,8,0,0,0);
expect(1,5,0,1,0);expect(1,5,10000,0,1);expect(1,5,10001,1,1);expect(0,8,0,0,0);
expect(1,6,0,0,0);
for(let i=1;i<=14;i++) expect(1,5,10001+200*i,1,1);
expect(1,8,0,0,0);expect(1,6,0,0,0);expect(1,5,12802,1,0);
expect(2,5,12803,1,1);expect(0,10,0,0,0);expect(2,5,12888,1,1);expect(.5,10,0,0,0);
expect(2,5,12890,1,2);expect(1,10,0,0,0);expect(2,11,0,0,1);
expect(0,9,0,1,0);expect(1,3,0,1,1);expect(-1,8,0,0,0);expect(1,5,13000,0,1);expect(1,5,13001,1,0);expect(2,5,13002,1,1);expect(1,10,0,0,0);
expect(0,9,0,1,0);expect(1,3,0,1,0);expect(1,4,0,0,0);expect(2,5,14000,1,1);expect(1,10,0,0,0);
// Browser startup is separate from mission pause or launch state.
for(const branded of [0,1]) {
 expect(0,15,0,branded,0);expect(0,19,0,0,0);
 expect(0,17,0,0,0);expect(branded,16,0,0,0);
 expect(0,16,0,0,0);expect(branded,19,0,0,0);
 expect(branded,17,0,0,0);expect(0,17,0,0,0);expect(0,19,0,0,0);
 expect(0,18,0,0,0);expect(0,16,0,0,0);
}
for(const attempted of [0,1]){
 expect(0,15,0,1,0);if(attempted)expect(1,16,0,0,0);
 expect(1,18,0,0,0);expect(0,18,0,0,0);
 expect(0,16,0,0,0);expect(0,17,0,0,0);expect(0,19,0,0,0);
}
expect(0,1,0,1,0);expect(0,15,0,1,0);expect(1,16,0,0,0);
expect(0,3,0,1,0);expect(1,17,0,0,0);
expect(1,3,0,1,0);expect(0,19,0,0,0);
console.log(`PASS ${n} real Wosy WASM assertions`);
