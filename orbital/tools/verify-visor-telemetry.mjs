import './fixtures/browser-shader-fetch.mjs';
import {createVisorArtTransport} from './fixtures/visor-art-host.mjs';
import {createControlInkTransport} from '../web/browser-boundary.mjs';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {visorNumbers} from './fixtures/visor-telemetry-before.mjs';
const decoder=new TextDecoder('utf-8',{fatal:true});
let w,text="",slots=[],ratio=null;
const read=(p,n)=>decoder.decode(new Uint8Array(w.memory.buffer,p,n));
w=(await WebAssembly.instantiate(readFileSync(process.env.ORBITAL_MENU_WASM??new URL('../components/menu_presentation/.wosy/artifacts/menu/dev/main/main',import.meta.url)),{
 ...createControlInkTransport().imports,...createVisorArtTransport(()=>w).imports,native_document:{text(){},has_attribute(){return 1;},erase_attribute(){},set_attribute(){},hidden(){},disabled(){},aria(){},class_toggle(){},focus_matches(){return 0;},stage_text(){},stage_integer(){},present_text(){},select_node(){}},menu_view:{text(_i,_k,p,n){text+=read(p,n);},integer(i){text+=String(i);}},
 menu_layout_view:{rect(){}},
 telemetry_view:{text(i,p,n){slots[i]+=read(p,n);},integer(i,n){slots[i]+=String(n);},fuel_ratio(n){ratio=n;}}
})).instance.exports;
w._start();
let filters=0;
for(let mask=0;mask<16;mask++)for(let state=0;state<=7;state++){
 for(const warp of [0,1,1.00001,1.25,4,8])for(const speed of [0,.05,.14999,.4999,18.331])
 for(const number of [0,.00001,.4999,.5,1,1.11,16.825,49.183,50,64.50001,102.24]){
  const [active,entry,eva,far]=Array.from({length:4},(_,i)=>(mask>>i)&1);
  const inputs=[active,entry,eva,far,state,speed,number,(number===0?0:50),Math.max(0,600-number),number*87.12,number*.348,warp];
  text="";w.telemetry_packet(...inputs);
  const p=visorNumbers(text);
  slots=new Array(7).fill("");ratio=null;w.visor_telemetry(...inputs);
  const refs=[p.state,p.speed===null?"":p.speed.toFixed(1),p.altitude??"",p.fuel??"",p.capacity??"",p.oxygen?.replace(/([0-9])(s|min)$/u,'$1 $2')??"",p.other];
  assert.deepEqual(slots,refs,JSON.stringify(inputs));assert.equal(ratio,p.fuelRatio);
  if((filters&255)===0){
   const raw=inputs.slice();raw[9]*=1000;raw[10]*=1000;
   const metric=raw.slice();metric[9]/=1000;metric[10]/=1000;
   text="";w.telemetry_packet(...metric);const expectedText=text;
   slots=new Array(7).fill("");ratio=null;w.visor_telemetry(...metric);
   const expectedSlots=slots,expectedRatio=ratio;
   text="";slots=new Array(7).fill("");ratio=null;w.telemetry_world(...raw);
   assert.equal(text,expectedText);assert.deepEqual(slots,expectedSlots);assert.equal(ratio,expectedRatio);
  }
  filters++;
 }
}
console.log('PASS byte-exact human-visible telemetry fields without parsing text, including O₂, safe zero and warp/reentry/EVA',filters);

for(const [field,label] of [[4,"Helmet systems starting."],[5,"Flight systems online."]]){
 text="";w.opening_copy(0,field);assert.equal(text,"");
 w.opening_copy(1,field);assert.equal(text,label);
}
