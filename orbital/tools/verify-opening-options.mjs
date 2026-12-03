import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const bytes=readFileSync(process.argv[2]);
const {instance:{exports:w}}=await WebAssembly.instantiate(bytes);
for(let mask=0;mask<256;mask++){
 const [shell,orbital,procedural,debug,quality,sky,practical,finish]=Array.from({length:8},(_,i)=>Boolean(mask>>i&1));
 const branded=shell&&!orbital&&!procedural;
 const expected=[branded,branded&&debug,quality,!procedural,!sky,!practical,!finish].reduce((n,on,i)=>n+(Number(on)<<i),0);
 assert.equal(w.opening_options(shell,orbital,procedural,debug,quality,sky,practical,finish),expected);
}
let n=0;
for(const on of [0,1])for(const frames of [0,5,6,42]){
 const times=[NaN,Infinity,-Infinity,-1,0,...[1,3,4.95,5.05,6,10].flatMap((t,i)=>[t-1e-9,t,t+1e-9,t+(i?.065:.05)-1e-9,t+(i?.065:.05),t+(i?.065:.05)+1e-9])];
 for(const t of times){
  const expected=on&&(frames<6||t>=1&&t<1.05||[3,4.95,5.05,6,10].some(age=>t>=age&&t<age+.065));
  assert.equal(w.opening_diagnostic(on,frames,t),Number(expected));n++;
 }
}
console.log('256 exact URL/shell combinations and '+n+' diagnostic boundary samples');
for(const branded of [0,1])for(const asset of [0,1]){
 assert.equal(w.opening_suit(0,branded,asset),branded?1:asset?2:3);
 assert.equal(w.opening_suit(1,asset,0),asset);
}
const {waitForPlaqueSuit}=await import('../web/wosy-wall-plaque-wosy.mjs');
const stock={stockEyeSeat:{}},procedural={};
const budget=w.opening_suit(2,0,0);
assert.equal(budget,12000);
assert.equal(await waitForPlaqueSuit(Promise.resolve(stock),budget),stock);
assert.equal(w.opening_suit(1,!!(await waitForPlaqueSuit(Promise.resolve(procedural),budget))?.stockEyeSeat,0),0);
await assert.rejects(waitForPlaqueSuit(Promise.reject(Error("asset failed")),budget),/asset failed/);
await assert.rejects(waitForPlaqueSuit(new Promise(()=>{}),1),/did not finish loading/);
console.log('PASS background/normal suit routes, stock-only opening, rejecting and timed out native assets');
