import {createFlightTraceTransport} from "./fixtures/flight-session-bindings.mjs";
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const bytes=readFileSync(process.argv[2]);
const {instance:{exports:w}}=await WebAssembly.instantiate(bytes,createFlightTraceTransport(()=>null,()=>null).imports);
assert.equal(w.main(),0);
for(let mask=0;mask<512;mask++){
 const [shell,orbital,procedural,debug,quality,sky,practical,finish,timing]=Array.from({length:9},(_,i)=>Boolean(mask>>i&1));
 const branded=shell&&!orbital&&!procedural;
 const expected=[branded,branded&&debug,quality,!procedural,!sky,!practical,!finish,timing].reduce((n,on,i)=>n+(Number(on)<<i),0);
 assert.equal(w.opening_options(shell,orbital,procedural,debug,quality,sky,practical,finish,timing),expected);
}
let n=0;
for(const on of [0,1])for(const frames of [0,5,6,42]){
 const times=[NaN,Infinity,-Infinity,-1,0,...[1,3,4.95,5.05,6,10].flatMap((t,i)=>[t-1e-9,t,t+1e-9,t+(i?.065:.05)-1e-9,t+(i?.065:.05),t+(i?.065:.05)+1e-9])];
 for(const t of times){
  const expected=on&&(frames<6||t>=1&&t<1.05||[3,4.95,5.05,6,10].some(age=>t>=age&&t<age+.065));
  assert.equal(w.opening_diagnostic(on,frames,t),Number(expected));n++;
 }
}
console.log('512 exact URL/shell combinations and '+n+' diagnostic boundary samples');
for(const branded of [0,1])for(const asset of [0,1]){
 assert.equal(w.opening_suit(0,branded,asset),branded?1:asset?2:3);
 assert.equal(w.opening_suit(1,asset,0),asset);
}
const {waitForNativeResource}=await import('../web/browser-boundary.mjs');
const stock={stockEyeSeat:{}},procedural={};
const budget=w.opening_suit(2,0,0);
assert.equal(budget,12000);
assert.equal(await waitForNativeResource(Promise.resolve(stock),budget),stock);
assert.equal(w.opening_suit(1,!!(await waitForNativeResource(Promise.resolve(procedural),budget))?.stockEyeSeat,0),0);
await assert.rejects(waitForNativeResource(Promise.reject(Error("asset failed")),budget),/asset failed/);
await assert.rejects(waitForNativeResource(new Promise(()=>{}),1,"Native fixture timed out"),/Native fixture timed out/);
console.log('PASS explicit/stock suit routes, stock-only opening, rejecting and timed out native assets');
const fresh=async()=>{
 const {instance:{exports:session}}=await WebAssembly.instantiate(bytes,createFlightTraceTransport(()=>null,()=>null).imports);
 assert.equal(session.main(),0);
 return session;
};
for(const reduced of [0,1]){
 const old=await fresh(),next=await fresh();
 for(const m of [old,next]){m.session(1,0,1,0);m.session(2,0,0,0);}
 assert.equal(next.opening_begin(1,1,reduced),old.session(3,0,1,reduced));
 let ink=1;
 for(let time=0;time<=1800;time+=16){
  const ready=time>1248,paused=time>200&&time<320,hidden=time>590&&time<701;
  if(time>1240&&!reduced)for(const m of [old,next])m.session(6,0,0,0);
  const from=old.session(0,0,0,0),to=old.session(5,time,!hidden,paused?2:Number(ready));
  const frame=old.session(8,0,0,0),nextInk=old.session(10,0,0,0);
  assert.equal(next.opening_tick(time,1,hidden,paused,ready,64,0,23,1,0,ink),
   Number(from===1&&to===2)+2*Number(frame>=0||nextInk!==ink));
  assert.equal(next.session(8,0,0,0),frame);
  assert.equal(next.session(10,0,0,0),nextInk);
  ink=nextInk;
 }
}
const raf=await fresh();
assert.equal(raf.timing_toggle(0),1);
let previous=0,refresh=0,epoch=0,samples=0;
const ring=[];
for(let i=1;i<300;i++){
 const time=i*17+(i%5),delta=time-previous;previous=time;
 const active=i%3!==0;
 ring.push(delta);if(ring.length>60)ring.shift();
 let flags=0;
 if(active){if(!epoch)epoch=time;samples++;flags|=1;}
 if(time-refresh>400){refresh=time;flags|=4;}
 assert.equal(raf.timing_frame(time,active,samples-Number(active)),flags);
 if(flags&1){assert.equal(raf.timing_value(0),time-epoch);assert.equal(raf.timing_value(1),delta);}
 if(flags&4)assert.equal(raf.timing_value(2),ring.slice().sort((a,b)=>a-b)[Math.floor((ring.length-1)*.9)]);
}
assert.equal(raf.timing_frame(previous+20,1,17999)&3,3);
assert.equal(raf.timing_toggle(18000),2);
console.log('PASS integrated boot progression and exact synthetic RAF recorder traces');

const failed=await fresh();
assert.equal(failed.flight_activity(1),1);
assert.equal(failed.flight_activity(5),4);
for(const operation of [0,1,2,3,4,5,1,2])assert.equal(failed.flight_activity(operation),0);
assert.equal(failed.flight_activity(6),4);
assert.equal((await fresh()).flight_activity(6),0);

const live=await fresh();
live.session(1,0,0,0);
assert.equal(live.flight_activity(7),1);
const branded=await fresh();
branded.session(1,0,1,0);
assert.equal(branded.flight_activity(7),0);
failed.session(1,0,0,0);
assert.equal(failed.flight_activity(7),0,'terminal load failure prevents playable receipt');

assert.equal((await fresh()).flight_fatal_step(-1,1),0);
for(const branded of [0,1]){
 const count=failed.flight_fatal_step(-1,branded);
 assert.equal(count,12);
 assert.deepEqual(Array.from({length:count},(_,slot)=>failed.flight_fatal_step(slot,branded)),
  [1,2,3,4,5,6,7,8,9,branded?10:0,11,12]);
 assert.equal(failed.flight_fatal_step(count,branded),0);
 assert.equal(failed.session_opening_failure(2,branded,0),branded?2:0);
}

for(const mode of [0,1]){
 const session=await fresh();
 session.session(1,0,mode,0);session.session(15,0,mode,0);
 assert.equal(session.session_opening_failure(0,mode,1),7);
 assert.equal(session.session_opening_failure(0,mode,0),mode?19:1);
 assert.equal(session.session_opening_failure(0,mode,0),mode?3:1);
 assert.equal(session.session_opening_failure(1,mode,0),0);
}
