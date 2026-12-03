import assert from "node:assert/strict";
import fs from "node:fs";
const mod=new WebAssembly.Module(fs.readFileSync(process.argv[2]));
const imports={};let wasm,mask=0,slot=0,phase=0,copy="",events=[],local=1,kit=1;
const f={kit_status:()=>kit,kit_take:()=>events.push("kit"),network_release:()=>events.push("release"),debris_control:c=>events.push("debris:"+c),
 relay_part_take:s=>events.push("part:"+s),cooling_latch_action:c=>events.push("coolant:"+c),debris_pose:()=>local,
 interface_actions:()=>mask,relay_part_focus:()=>slot,interception_guidance:()=>phase,mission_touch_copy(p,n){
 copy+=new TextDecoder().decode(new Uint8Array(wasm.memory.buffer,p,n));
}};
for(const {module,name} of WebAssembly.Module.imports(mod))(imports[module]??={})[name]=f[name]??(()=>0);
wasm=new WebAssembly.Instance(mod,imports).exports;
wasm._start();wasm.mission_hud_touch_labels();
const labels=copy.split("\n");
assert.deepEqual(labels,["","Take EVA kit","Release berth","Install dish","Start interception","Hold to grab","Pick up part","Lock cartridge","Pick up dish","Pick up keyboard","Release to let go","Keep holding","Lift to release grip"]);
const order=[1,2,4,8,16,128,256];
for(const first of [0,1028,65540])for(const second of [0,1028,65540]){
 assert.equal(wasm.mission_touch_group(first,second),Number(Boolean(first||second)));
 assert.equal(wasm.mission_touch_host(first),first?1:2);
}
let checks=0;
for(mask=0;mask<4096;mask++)for(slot=0;slot<3;slot++)for(let i=0;i<2;i++){
 const active=order.map((bit,index)=>[bit,index+1]).filter(([bit])=>mask&bit);
 const action=active[i]?.[1]??0;
 const label=action===6?(slot===1?8:slot===2?9:6):action;
 const expected=action|(label<<8)|(action===6?slot<<16:0);
 assert.equal(wasm.mission_hud_touch(1,1,i,0),expected);
 checks++;
}
for(phase=0;phase<10;phase++)for(let rank=0;rank<2;rank++){
 assert.equal(wasm.mission_hud_touch(1,1,rank,1),5|((phase===7?10:phase===5||phase===6?11:12)<<8));
 assert.equal(wasm.mission_hud_touch(0,1,rank,1),0);
 assert.equal(wasm.mission_hud_touch(1,2,rank,1),0);
 checks+=3;
}
console.log("PASS",checks,"cases: action priority, relay part copy, pointer-hold captions, disabled/other deck");

const dispatch=(gesture,shown,ready=1)=>wasm.mission_hud_apply_touch(gesture,1,1,0,shown,ready);
function verify(bit,part,event,expected,call,ready=1){
 mask=bit;slot=part;events=[];
 const row=wasm.mission_hud_touch(1,1,0,0);
 assert.equal(dispatch(event,row,ready),expected);assert.deepEqual(events,call?[call]:[]);
}
verify(1,0,2,1,"kit");
verify(2,0,2,1,"release");
verify(4,0,2,1,"debris:5");
local=0;verify(8,0,2,0,null,1); // relay not yet eligible
local=1;verify(8,0,2,1,"debris:4");
verify(8,0,2,2,null,0); // host gets load receipt, not gameplay side effects
verify(16,0,0,1,"debris:1");
verify(16,0,2,0,null);
verify(16,0,1,1,"debris:2");
verify(128,1,2,1,"part:1");
verify(128,2,2,1,"part:2");
verify(128,0,2,0,null);
verify(256,0,2,1,"coolant:1");
mask=1;const stale=wasm.mission_hud_touch(1,1,0,0);mask=2;events=[];
assert.equal(dispatch(2,stale),0);
assert.deepEqual(events,[]);
console.log("PASS 14 dispatch cases, including stale UI, load-only receipt, and held input");
function shortcut(intent,active,ready,n,call){
 events=[];
 assert.equal(wasm.mission_hud_shortcut(intent,active,ready),n);
 assert.deepEqual(events,call?[call]:[]);
}
shortcut(1,1,1,1,"debris:1");
shortcut(1,0,1,0,"");
shortcut(2,0,1,1,"debris:2");
shortcut(3,1,1,1,"kit");
kit=2;shortcut(3,1,1,0,"");
shortcut(4,1,0,2,"");
shortcut(4,1,1,1,"debris:4");
local=0;shortcut(4,1,1,0,"");
shortcut(5,1,1,1,"debris:5");
shortcut(99,1,1,0,"");
console.log("PASS 10 shortcut routes including blur release, readiness, and inactive veto");

const touch=(op,i,id,shown=0,ready=1,enabled=1,d=1)=>wasm.mission_hud_capture(op,i,id,enabled,d,shown,ready);
for(const id of [0,1,-1,2147483647,-2147483648]){
 mask=16;events=[];
 const shown=wasm.mission_hud_touch(1,1,0,0);
 assert.equal(touch(0,0,id,shown,1,0),0);
 assert.equal(touch(0,0,id,shown,1,1,2),0);
 assert.equal(touch(0,0,id,0),0);
 assert.equal(touch(0,0,id,shown),29);
 assert.equal(touch(0,0,id,shown),0);
 assert.equal(touch(4,0,0),1);assert.equal(touch(5),1);
 assert.equal(touch(1,0,id^1),0);assert.equal(touch(4,0,0),1);
 assert.equal(touch(1,0,id),5);
 assert.equal(touch(1,0,id),0);assert.equal(touch(3,0),0);
 assert.equal(touch(5),0);assert.deepEqual(events,['debris:1','debris:2']);
}
mask=16;events=[];
assert.equal(touch(0,0,11,wasm.mission_hud_touch(1,1,0,0)),29);
mask=17;
assert.equal(touch(0,1,12,wasm.mission_hud_touch(1,1,1,0)),29);
assert.equal(touch(1,0,12),0);assert.equal(touch(1,1,11),0);
assert.equal(touch(3,0),1);assert.equal(touch(4,0,0),0);assert.equal(touch(5),1);
assert.equal(touch(3,0),0);assert.equal(touch(3,1),1);assert.equal(touch(5),0);
assert.deepEqual(events,['debris:1','debris:1','debris:2','debris:2']);

mask=8;local=1;events=[];
const shown=wasm.mission_hud_touch(1,1,0,0);
assert.equal(touch(2,0,0,shown,0),7); // native click stops propagation, requests asset and refresh
assert.deepEqual(events,[]);
assert.equal(touch(2,0,0,shown,1),5);assert.deepEqual(events,['debris:4']);
mask=1;events=[];
assert.equal(touch(2,0,0,shown),4); // stale receipt consumes no game action
assert.deepEqual(events,[]);
assert.equal(touch(0,-1,0,shown),0);assert.equal(touch(0,2,0,shown),0);
console.log('PASS five native pointer ID boundaries, two-slot isolation, repeated capture/release, hidden/blur clearing, and load-only/stale click receipts');
