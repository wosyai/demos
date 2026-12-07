import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {createFlightTraceTransport} from "./fixtures/flight-session-bindings.mjs";

const file=process.argv[2]??new URL("../components/flight_session/.wosy/artifacts/app/dev/main/main",import.meta.url);
const module=new WebAssembly.Module(readFileSync(file));
function make({brand=0, deck=1}={}){
 const facts=[0,1,brand,0,0,deck,1200,800,1,0,0,0,1,64,0,23,1,1,125,1];
 const operations=[], reads=[], clocks=[];
 let session;
 const transport=createFlightTraceTransport(()=>session,()=>[],{
  fact:index=>[facts[0],facts[10],session.flight_activity(7),facts[11]][index],
  effect:()=>0,
  inputFrame:(period,lease,endMs)=>{clocks.push([period,lease,endMs]);return 0;},
  lifecycleFact:l=>{assert(l in facts);reads.push(l);return facts[l];},
  lifecycleEffect:(kind,...values)=>{
   operations.push([kind,...values]);
   if(kind===12)facts[0]=values[0];
  },
  panelCommand:code=>{operations.push([50,code]);return code===3?2:3;},
  panelBack:()=>{operations.push([51]);return 2;},
  cameraToggle:(...inputs)=>{operations.push([52,...inputs]);return 1;},
  cameraGesture:(...inputs)=>{operations.push([53,...inputs]);return 47;},
 });
 session=new WebAssembly.Instance(module,transport.imports).exports;
 assert.equal(session.main(),0);
 assert.equal(session._start,undefined,"Flight Session is linked without a WASI entry");
 function dispatch(event,options={}){
  operations.length=0;reads.length=0;
  session.flight_lifecycle(event,options.slot??0,options.trusted??0,options.touch??0,options.fine??0);
  return outcome();
 }
 function outcome(){
  return {codes:operations.map(([id])=>id),values:Object.fromEntries(operations.map(([id,...values])=>[id,values])),reads:[...reads]};
 }
 function gesture(command,value,time){
  operations.length=0;reads.length=0;
  const result=session.flight_gesture(command,value,time);
  return {...outcome(),result};
 }
 function frame(time){
  operations.length=0;reads.length=0;
  const before=clocks.length;
  session.flight_frame_dispatch(time);
  assert.equal(clocks.length,before+1);
  assert.equal(clocks[before][2],time);
  return outcome();
 }
 function fatal(){
  operations.length=0;reads.length=0;
  session.flight_fatal_dispatch(brand);
  return outcome();
 }
 return {facts,session,dispatch,gesture,frame,clocks,fatal};
}
function assertOrder(result,expected){assert.deepEqual(result.codes,expected);}
// A zero native time is a valid origin, not an uninitialized clock.
const freshClock=make();
for(const now of [0,20,10,35])freshClock.frame(now);
assert.deepEqual(freshClock.clocks.map(row=>row[0]),[0,20,0,15]);
const resetClock=make();
resetClock.frame(25);
resetClock.facts[18]=0;
resetClock.dispatch(4,{trusted:1,fine:1});
resetClock.frame(20);
assert.equal(resetClock.clocks.at(-1)[0],20,"entry clock reset at time zero must not discard elapsed time");

const direct=make();
assertOrder(direct.dispatch(0),[]);
assertOrder(direct.dispatch(12),[37,38,39]);
const setup=direct.dispatch(1);assertOrder(setup,[0,1,2]);assert.deepEqual(setup.values[1],[1,0,0,0]);assert.deepEqual(setup.values[2],[0,0,0,0]);
assertOrder(direct.dispatch(2),[35,23,14]);
const enabled=direct.dispatch(3);assertOrder(enabled,[36]);assert.deepEqual(enabled.values[36],[25,26,27,0]);
const enter=[3,4,5,6,8,9,10,11,12,13,14];
const flight=direct.dispatch(4,{trusted:1,fine:1});
assertOrder(flight,[...enter,15,26]);assert.deepEqual(flight.values[11],[2,1,0,0]);
const practice=direct.dispatch(4,{slot:1,trusted:1,touch:1,fine:1});
assertOrder(practice,enter);assert.deepEqual(practice.values[11],[0,0,0,0]);
const reentry=direct.dispatch(4,{slot:2,trusted:0,fine:1});
assertOrder(reentry,enter);assert.deepEqual(reentry.values[11],[1,2,0,0]);
const paused=direct.dispatch(7);assertOrder(paused,[4,12,8,27,28,29,14,22,20,30,31]);assert.deepEqual(paused.values[22],[20,0,0,0]);assert.deepEqual(paused.values[31],[21,0,0,0]);
assert.equal(direct.facts[0],0);
assertOrder(direct.dispatch(7),[4,12]);
const resume=[20,21,22,23,12,24,25,14];
const resumed=direct.dispatch(8,{trusted:1,fine:1});assertOrder(resumed,[...resume,26]);assert.deepEqual(resumed.values[22],[19,0,0,0]);
assert.equal(direct.facts[0],1);
assert.equal(direct.session.frame_clock(0,130),5);
direct.facts[4]=1;
const restart=direct.dispatch(6,{fine:1});assertOrder(restart,[...resume,...enter]);assert.deepEqual(restart.values[11],[1,2,0,0]);
direct.facts[1]=0;assertOrder(direct.dispatch(5),[]);direct.facts[1]=1;
assertOrder(direct.dispatch(13,{slot:1}),[27,10,23]);
assertOrder(direct.dispatch(13,{slot:0}),[23]);
assertOrder(direct.dispatch(14),[27,10]);
assertOrder(direct.dispatch(15),[40]);
const escapePanel=direct.dispatch(16);assertOrder(escapePanel,[20,31]);assert.deepEqual(escapePanel.values[31],[22,0,0,0]);
const options=direct.dispatch(17);assertOrder(options,[50,31]);assert.deepEqual(options.values[50],[3]);assert.equal(options.values[31][0],24);
const controls=direct.dispatch(18);assertOrder(controls,[50,31]);assert.deepEqual(controls.values[50],[5]);assert.equal(controls.values[31][0],24);
const back=direct.dispatch(19);assertOrder(back,[51,31]);assert.equal(back.values[31][0],23);
const pauseCamera=direct.dispatch(20);assertOrder(pauseCamera,[52,8,9,5,42,41,14]);assert.deepEqual(pauseCamera.values[52],[1,1,0]);assert.equal(pauseCamera.values[41][0],3);
const wheel=direct.gesture(6,-32,142);assertOrder(wheel,[53,8,9,14,5,42,23]);assert.equal(wheel.result,2);assert.deepEqual(wheel.values[53],[6,-32,142]);assert.equal(wheel.values[9][2],1);

const plaque=make({brand:1});
plaque.dispatch(0);
assertOrder(plaque.dispatch(21,{slot:1}),[]);
plaque.dispatch(3);
assertOrder(plaque.dispatch(21,{slot:0}),[]);
const dismissed=plaque.dispatch(21,{slot:1});
assertOrder(dismissed,[7]);assert.deepEqual(dismissed.values[7],[0,0,5,0]);
assertOrder(plaque.dispatch(21,{slot:1}),[]);

const branded=make({brand:1});
assertOrder(branded.dispatch(0),[]);
const preview=branded.dispatch(3);
assertOrder(preview,[36,17,...enter,18,7,19,14]);
assert.deepEqual(preview.values[11],[0,1,0,0]);
assert.deepEqual(preview.values[7],[1,0,5,0]);
assertOrder(branded.dispatch(5),[16,17,3,4,5,6,7,8,9,10,11,12,13,14,18,7]);
branded.session.session(17,0,0,0);
assertOrder(branded.dispatch(9,{slot:18,fine:1}),[10,17,32,33,25]);
assertOrder(branded.dispatch(11),[34,10,29,17,7,32,15,14]);
assert.deepEqual(branded.frame(126).values[34],[0,-1,1,0]);
branded.session.flight_activity(5);
const fatal=branded.fatal();
assert.deepEqual(fatal.values[48],[19,0,0,0]);
assert.deepEqual(fatal.values[51],[25,26,27,0]);
assertOrder(branded.dispatch(5),[]);
assertOrder(branded.dispatch(7),[4,12]);
console.log("PASS exact ordered Flight Session receipts for direct/branded entry, runtime preview reset, normal flight, training, reentry, pause/resume, restart, native capture, boot completion, visibility and fatal state");
