import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {nativeWasi} from '../web/browser-boundary.mjs';
const mod=new WebAssembly.Module(readFileSync(process.argv[2]));
const methods={};
let packet=0,power=0,intercept=0,site=0,cooling=0;
const fake={mission_message:()=>packet,network_route:()=>site,power_part:()=>power,
 interception_guidance:i=>[intercept,.3,.24,-.10][i]??0,cooling_fixture_ready:()=>cooling,
 mission_target:()=>33.4,mission_bearing:()=>3,power_reseat:i=>[4,0,0,0,.112,.27][i]??0,
 camera_clip:()=>1,spare_descriptor:()=>0,cooling_latch_action:()=>0,cargo_guidance:()=>0,
 interface_actions:()=>0,relay_part_focus:()=>0,debris_control:()=>0,kit_take:()=>{},network_release:()=>{},
 debris_pose:()=>0,relay_part_take:()=>0,kit_status:()=>0};
for(const {module,name} of WebAssembly.Module.imports(mod)){
 if(module==='mission_view'){assert(['mission_prompt','mission_copy','mission_touch_copy','mission_metric_text','mission_metric_integer'].includes(name));continue;}
 if(module==='wasi_snapshot_preview1'){assert.equal(name,'proc_exit');continue;}
 assert.equal(module,'mission_scene');
 assert.equal(typeof fake[name],'function');
 methods[name]=fake[name];
}
let current,copy="",metric="";const decoder=new TextDecoder();
const e=new WebAssembly.Instance(mod,{wasi_snapshot_preview1:nativeWasi('Mission HUD'),mission_scene:methods,mission_view:{mission_prompt(p,n){
 current=Array.from(new Float64Array(e.memory.buffer,p,n));
}, mission_copy(p,n){copy+=decoder.decode(new Uint8Array(e.memory.buffer,p,n),{stream:true});},
mission_touch_copy(){},mission_metric_text(p,n,offset){metric+=new TextDecoder().decode(new Uint8Array(e.memory.buffer,p+offset,n));},
mission_metric_integer(x){metric+=String(x);}
}}).exports;e._start();
e.mission_hud_copy();const labels=(copy+decoder.decode()).split('\n');
assert.equal(labels[0],"");assert.equal(labels[1],"EVA / NETWORK SERVICE");
assert.equal(labels.length,256);
const data=(now=100)=>{const p=e.mission_hud_view(1,0,1,1,0,0,0,now);return p?current:null;};
assert.equal(data(),null);
packet=15|(1<<10);const travel=data();assert.equal(travel[7],33.4);assert(travel[5]>0);assert.equal(e.mission_metrics_render(travel[1],travel[7],travel[8]),1);assert.equal(metric,"Cooling station · 33 m");
packet=14;intercept=2;const catchRow=data();assert.equal(catchRow[7],30);assert.equal(catchRow[8],.24);assert.equal(catchRow[5],0);
assert.equal(e.mission_hud_notice(-(101*16+2),100),1);
assert.notEqual(data(2399)[2],catchRow[2]);assert.deepEqual(data(2400),catchRow);
packet=7;power=3;site=3;assert.equal(data()[7],12);assert.equal(data()[8],.27);
// The first legal berth can be outside reach; pilots can move along the tether.
intercept=0;power=0;site=1;
for(const [code,id,name] of [[19,102,'socket'],[20,103,'latch']]){
 packet=code|(1<<8);cooling=-id;
 for(const compact of [0,1]){
  assert.equal(e.mission_hud_view(compact,0,1,1,0,0,0,3000),1);
  const [help,short,prompt]=current.slice(2,5).map(i=>labels[i]);
  assert.match(help,/Stay docked/);assert.match(help,new RegExp('toward the marked '+name));
  assert.equal(short,'Move closer to the '+name+'.');
  assert.equal(prompt,compact?'Use the movement stick. Stay tethered.':'Use the movement keys. Stay tethered.');
 }
}
console.log('Mission HUD standalone FFI/view/notice/rounding/power smoke passed.');
