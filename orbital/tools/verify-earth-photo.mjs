import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';

const module=new WebAssembly.Module(readFileSync(process.env.ORBITAL_TEST_WASM??new URL('../.wosy/artifacts/app/dev/main/main',import.meta.url)));
const native={};
for(const {module:ns,name} of WebAssembly.Module.imports(module))(native[ns]??={})[name]=()=>0;
const begin=()=>{
 const e=new WebAssembly.Instance(module,native).exports;
 e._start();
 return e.globe_photo;
};
const plan=begin();
let dimensions=0;
for(const original of [[1,1],[1024,512],[2048,1024],[4096,2048],[4095,2303],[8192,4096],[997,8191],[8191,997]]){
 for(const cap of [1,64,256,512,1024,2048,3001,4096,8192,16384]){
  const facts=[1,...original,cap],max=Math.max(...original);
  assert.equal(plan(0,...facts),max>cap?2:1);
  if(max>cap){
   assert.equal(plan(1,...facts),Math.round(original[0]*(cap/max)));
   assert.equal(plan(2,...facts),Math.round(original[1]*(cap/max)));
  }
  dimensions++;
 }
}
for(const order of [[1,2],[2,1],[1,1,2],[2,2,1],[2,1,2]]){
 const upload=begin();
 let level=0;
 for(const quality of order){
  const receipt=upload(0,quality,4096,2048,2048);
  assert.equal(receipt,quality>level?2:0);
  if(receipt){
   assert.equal(upload(0,quality,4096,2048,2048),receipt,'a plan is not an upload receipt');
   assert.equal(upload(3,quality,4096,2048,2048),1);
   assert.equal(upload(0,quality,4096,2048,2048),0);
   level=quality;
  }
 }
}
console.log('PASS',dimensions,'Earth image plans, exact resize dimensions and five upload orders');
