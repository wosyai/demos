import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {nativeWasi,nativeDocument,nativeTextFields,nativeNumericRecord} from '../web/browser-boundary.mjs';
const mod=new WebAssembly.Module(readFileSync(process.argv[2]));
const methods={};
let packet=0,power=0,intercept=0,site=0,cooling=0,mask=0,picked=0;
const touchNodes=new Map();
const touchDOM=nativeDocument({documentElement:{},getElementById(id){
 if(!touchNodes.has(id)){
  const listeners=[];
  touchNodes.set(id,{hidden:true,textContent:'',listeners,addEventListener:(type,run)=>listeners.push([type,run])});
 }
 return touchNodes.get(id);
}});
const fake={mission_message:()=>packet,network_route:()=>site,power_part:()=>power,
 interception_guidance:i=>[intercept,.3,.24,-.10][i]??0,cooling_fixture_ready:()=>cooling,
 mission_target:()=>33.4,mission_bearing:()=>3,power_reseat:i=>[4,0,0,0,.112,.27][i]??0,
 camera_clip:()=>1,spare_descriptor:()=>0,cooling_latch_action:()=>0,cargo_guidance:()=>0,
 interface_actions:()=>mask,relay_part_focus:()=>picked,debris_control:()=>0,kit_take:()=>{},network_release:()=>{},
 debris_pose:()=>0,relay_part_take:()=>0,kit_status:()=>0,secondary_input(){throw new Error("Unexpected secondary input");}};
for(const {module,name} of WebAssembly.Module.imports(mod)){
 if(module==='native_document'){assert(['hidden','text_slice','listen','listen_global','event_effect'].includes(name));continue;}
 if(module==='native_numeric_record'){assert(['number_at','present'].includes(name));continue;}
 if(module==='mission_browser'){assert.equal(name,'effect');continue;}
 if(module==='mission_view'){assert(['mission_prompt','mission_copy','mission_touch_copy','mission_metric_text','mission_metric_integer','mission_text_slot','mission_display'].includes(name));continue;}
 if(module==='wasi_snapshot_preview1'){assert.equal(name,'proc_exit');continue;}
 assert.equal(module,'mission_scene');
 assert.equal(typeof fake[name],'function');
 methods[name]=fake[name];
}
const fields=nativeTextFields(5),numbers=nativeNumericRecord();let drawing=false,display,line;
let current,copy="",metric="";const presentationEffects=[];const decoder=new TextDecoder();
const e=new WebAssembly.Instance(mod,{...touchDOM.imports,...numbers.imports,wasi_snapshot_preview1:nativeWasi('Mission HUD'),mission_scene:methods,mission_browser:{effect(op){presentationEffects.push(op);}},mission_view:{mission_prompt(p,n){
 current=Array.from(new Float64Array(e.memory.buffer,p,n));
}, mission_display(...scalars){display=scalars;},mission_text_slot:fields.select, mission_copy(p,n){if(drawing){fields.append(p,n);return;}const span=decoder.decode(new Uint8Array(e.memory.buffer,p,n),{stream:true});
 if(line!==undefined)line+=span;else copy+=span;},
mission_touch_copy(){},mission_metric_text(p,n,offset){if(drawing){fields.append(p,n,offset);return;}const span=new TextDecoder().decode(new Uint8Array(e.memory.buffer,p+offset,n));
 if(line!==undefined)line+=span;else metric+=span;},
mission_metric_integer(x){metric+=String(x);}
}}).exports;touchDOM.attach(e.memory);fields.attach(e.memory);e._start();
e.mission_hud_copy();const labels=(copy+decoder.decode()).split('\n');
assert.equal(labels[0],"");assert.equal(labels[1],"EVA / NETWORK SERVICE");
assert.equal(labels.length,256);
const data=(now=100)=>{const p=e.mission_hud_view(1,0,1,1,0,0,0,now);return p?current:null;};
assert.equal(data(),null);
packet=15|(1<<10);const travel=data();assert.equal(travel[7],33.4);assert(travel[5]>0);assert.equal(e.mission_metrics_render(travel[1],travel[7],travel[8]),1);assert.equal(metric,"Cooling station · 33 m");
function compareNativePresentation(live,now){
 const legacy=data(now),expected=legacy?legacy.slice(0,5).map((value,i)=>{
  line="";
  e.mission_hud_line(i,value,legacy[5],legacy[7],legacy[8]);
  const valueAtField=line;line=undefined;return valueAtField;
 }):null;
 display=undefined;
 const native=e.mission_hud_present;
 drawing=true;
 let shown;
 try{
  shown=fields.collect(native,live,1,0,1,1,0,0,0,now);
  const raw=new Float64Array(41);
  assert.deepEqual(fields.collect(()=>numbers.withRecord(raw,e.mission_hud_record,live,1,0,1,1,now)),shown);
  assert.deepEqual(fields.collect(()=>numbers.withRecord([],e.mission_hud_record,live,1,0,1,1,now)),shown);
 }finally{drawing=false;}
 assert.deepEqual(shown,live?expected:null);
 assert.deepEqual(display,live&&legacy?[legacy[1],legacy[6]]:[0,0]);
}
compareNativePresentation(1,100);
compareNativePresentation(0,100);
packet=0;compareNativePresentation(1,100);
packet=14;intercept=2;const catchRow=data();assert.equal(catchRow[7],30);assert.equal(catchRow[8],.24);assert.equal(catchRow[5],0);
assert.equal(e.mission_fixture_receipt(-(101*16+2),100),1);
assert.deepEqual(presentationEffects.splice(0),[4,1]);
assert.notEqual(data(200)[2],catchRow[2]);
assert.equal(e.mission_fixture_receipt(0,201),0);
assert.notEqual(data(202)[2],catchRow[2], "a no-op pickup must preserve the visible notice");
assert.equal(e.mission_fixture_receipt(42,203),0);
assert.deepEqual(presentationEffects,[]);
assert.equal(e.mission_fixture_receipt(4202,204),0);
assert.deepEqual(presentationEffects.splice(0),[4,1,3]);
assert.deepEqual(data(205),catchRow);
compareNativePresentation(1,205);
assert.equal(e.mission_hud_notice(-(101*16+2),300),1);
assert.notEqual(data(2599)[2],catchRow[2]);assert.deepEqual(data(2600),catchRow);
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

const forwarded=[];
touchDOM.registerEvents((index,operation,event)=>forwarded.push([index,operation,event]),e.mission_touch_register);
assert.equal(e.mission_touch_count(),2);
for(const [index,id] of ['network-touch-primary','network-touch-secondary'].entries()){
 const listeners=touchNodes.get(id).listeners;
 const types=['pointerdown','pointerup','pointercancel','lostpointercapture','click'];
 assert.deepEqual(listeners.map(([type])=>type),types);
 for(const [type,run] of listeners)run({type});
 assert.deepEqual(forwarded.slice(index*5),( [0,1,1,1,2] ).map((operation,i)=>[index,operation,{type:types[i]}]));
}
console.log('PASS WOSY declares event targets, order and operation IDs without native app routing tables');
let docCases=0;
for(const active of [0,1])for(const deck of [0,1])for(const pointers of [0,1,3])for(const key of [0,1,2])
for(const actions of [0,1,2,4,8,16,128,256,15,144,511]){
 mask=actions;picked=key;intercept=pointers===1?5:7;
 const receipt=[];
 for(let index=0;index<2;index++){
  const state=e.mission_hud_touch(active,deck,index,pointers>>index&1);
  metric='';e.mission_hud_touch_label(state);const expected=metric;
  metric='';
  assert.equal(e.mission_hud_touch_document(active,deck,index,pointers>>index&1),state);
  const control=touchNodes.get(index?'network-touch-secondary':'network-touch-primary');
  assert.equal(control.hidden,!state);
  if(state){assert.equal(metric,expected);assert.equal(control.textContent,expected);}
  receipt.push(state);
 }
 assert.equal(e.mission_touch_group_document(...receipt),Number(receipt.some(Boolean)));
 assert.equal(touchNodes.get('network-touch').hidden,!receipt.some(Boolean));
 docCases++;
}
mask=16;intercept=5;picked=0;
const nativeEffects=[];
touchDOM.registerEvents((index,operation,event)=>{
 const visible=e.mission_hud_touch(1,1,index,0);
 return e.mission_touch_dispatch(operation,index,event.pointerId,1,1,visible,1);
},e.mission_touch_register);
const control=touchNodes.get('network-touch-primary');
const pointer={pointerId:73,currentTarget:{setPointerCapture:id=>nativeEffects.push(['capture',id])},
 stopPropagation:()=>nativeEffects.push(['stop']),preventDefault:()=>nativeEffects.push(['prevent'])};
assert.equal(control.listeners[5][1](pointer),1); // pointerdown
assert.deepEqual(nativeEffects,[['stop'],['prevent'],['capture',73]]);
assert.equal(control.listeners[5][1](pointer),0); // duplicate pointerdown
assert.equal(control.listeners[6][1]({...pointer,pointerId:74}),0); // wrong pointerup
assert.equal(control.listeners[6][1](pointer),1); // pointerup
assert.deepEqual(nativeEffects,[['stop'],['prevent'],['capture',73],['stop']]);
console.log('PASS mission touch labels, visibility and indexed native controls across',docCases,'states');

mask=16;intercept=5;picked=0;
presentationEffects.length=0;
const pose=new Float32Array(38);pose[15]=1;
assert.equal(numbers.withRecord(pose,e.mission_touch_update_record,1,1,1),1);
assert.equal(e.mission_hud_capture(5),0);
touchDOM.registerEvents((index,operation,event)=>
 numbers.withRecord(pose,e.mission_touch_event_record,operation,index,event.pointerId,1,1),e.mission_touch_register);
const admitted=control.listeners.at(-5)[1];
const released=control.listeners.at(-4)[1];
nativeEffects.length=0;
admitted(pointer);
assert.equal(e.mission_hud_capture(5),1);
assert.deepEqual(nativeEffects,[['stop'],['prevent'],['capture',73]]);
assert.deepEqual(presentationEffects,[1,2,3]);
released({...pointer,pointerId:74});assert.equal(e.mission_hud_capture(5),1);
released(pointer);assert.equal(e.mission_hud_capture(5),0);
assert.deepEqual(nativeEffects,[['stop'],['prevent'],['capture',73],['stop']]);
admitted(pointer);assert.equal(e.mission_hud_capture(5),1);
numbers.withRecord(pose,e.mission_touch_blur_record,1,1);assert.equal(e.mission_hud_capture(5),0);
assert.equal(e.mission_touch_update_document(0,0,1,1),0);
assert.equal(touchNodes.get('network-touch').hidden,true);
console.log('PASS WOSY owns the published touch receipts, matching native pointer, blur release and group visibility');
