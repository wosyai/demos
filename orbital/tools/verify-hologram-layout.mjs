import {isolatedMenuDocument,isolatedMenuSurface} from "./fixtures/menu-native-document.mjs";
import './fixtures/browser-shader-fetch.mjs';
import {createVisorArtTransport} from './fixtures/visor-art-host.mjs';
import {createControlInkTransport} from '../web/browser-boundary.mjs';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {createHologramLayout} from '../web/browser-boundary.mjs';
import {interfaceLayout} from './fixtures/menu-layout-before.mjs';
import {visorLayout} from './fixtures/visor-layout-before.mjs';

let w;
const adapter=createHologramLayout(()=>w);
w=(await WebAssembly.instantiate(readFileSync(process.env.ORBITAL_MENU_WASM??new URL('../components/menu_presentation/.wosy/artifacts/menu/dev/main/main',import.meta.url)),{
 ...createControlInkTransport().imports,...createVisorArtTransport(()=>w).imports,native_document:isolatedMenuDocument(),menu_view:{text(){},integer(){}},menu_surface_view:isolatedMenuSurface(),menu_layout_view:adapter.view,telemetry_view:{text(){},integer(){},fuel_ratio(){}}})).instance.exports;
w._start();
const edges=[{left:0,right:0,top:0,bottom:0},{left:24,right:12,top:38,bottom:34},{left:11,right:43,top:27,bottom:8},{left:4.25,right:13.125,top:8.5,bottom:9.125}];
const lanes=({left,right,top,bottom})=>[left,right,top,bottom];
let menus=0,views=0;
for(const x of [0,259,260,320,390,439,440,479,480,649,650,768,844,1366,1920])
 for(const y of [0,249,250,349,350,439,440,479,480,650,720,844,932,1080])
  for(const inset of edges){
   for(const count of [1,2,4,5,6,7,32]){
    assert.deepEqual(adapter.menu(x,y,lanes(inset),count),interfaceLayout(x,y,inset,count));menus++;
   }
   assert.deepEqual(adapter.menu(x,y,lanes(inset),0).rows,[]);
   for(const coarse of [false,true])for(const leave of [false,true])for(const slot of [0,1]){
    assert.deepEqual(adapter.visor(x,y,coarse,lanes(inset),leave,slot),visorLayout(x,y,coarse,inset,leave,slot));views++;
   }
  }
const safe=edges[1];
const phone=adapter.menu(390,844,lanes(safe),6);
assert.equal(phone.rows.length,6);
for(const row of phone.rows)assert(row[1]+row[3]<=844-safe.bottom,'touch row lies inside the safe viewport');
assert.equal(adapter.visor(259,844,true,lanes(safe),false,0),null);
console.log('PASS exact browser layout parity', {menus,views,mobileMenuRows:phone.rows.length});
if(process.env.ORBITAL_BASE_MENU_WASM){
 async function bind(bytes){
  let runtime,events=[];
  const decoder=new TextDecoder('utf-8',{fatal:true});
  runtime=(await WebAssembly.instantiate(bytes,{
   ...createControlInkTransport().imports,...createVisorArtTransport(()=>w).imports,native_document:isolatedMenuDocument(),menu_view:{text:(s,p,ptr,len)=>events.push([s,p,decoder.decode(new Uint8Array(runtime.memory.buffer,ptr,len))]),integer:i=>events.push(i)},
   menu_surface_view:isolatedMenuSurface(),menu_layout_view:{rect(){}},telemetry_view:{text(){},integer(){},fuel_ratio(){}}
  })).instance.exports;
  runtime._start();
  return (name,...args)=>{events=[];const result=runtime[name](...args);return [result,events];};
 }
 const old=await bind(readFileSync(process.env.ORBITAL_BASE_MENU_WASM));
 const expanded=await bind(readFileSync(process.env.ORBITAL_MENU_WASM??new URL('../components/menu_presentation/.wosy/artifacts/menu/dev/main/main',import.meta.url)));
 let checks=0;
 const match=(n,...args)=>{assert.deepEqual(expanded(n,...args),old(n,...args));checks++;};
 const bits=(mask,n)=>Array.from({length:n},(_,i)=>(mask>>i)&1);
 for(let phase=0;phase<=3;phase++)for(let mask=0;mask<128;mask++)
  match('interface_packet',phase,...bits(mask,7));
 for(let mask=0;mask<1024;mask++) match('flight_controls_packet',...bits(mask,10));
 for(let mask=0;mask<128;mask++) match('coast_command',...bits(mask,7));
 for(let mask=0;mask<16;mask++)for(const f of [1,1.436,2.208,3]) match('zoom_packet',mask&1,f,(mask>>1)&1,(mask>>2)&1);
 for(let mask=0;mask<16;mask++)for(const state of [0,1,2,3]) match('telemetry_packet',...bits(mask,4),state,.124,49.2,50.0,379,149.5,3.42,1);
 for(const n of [[390,844],[440,350],[1366,720]])
 for(let mask=0;mask<64;mask++)match('held_hud_packet',...bits(mask,6),...n);
 for(let code=0;code<20;code++)for(let mask=0;mask<4;mask++)match('secondary_packet',code,...bits(mask,2));
 console.log('PASS unchanged text/actions UTF-8 menu ABI',checks);
}

let displayCases=0;
for(const active of [0,1])for(const playing of [0,1])for(const show of [0,1])
 for(const code of [0,24,25,26,27,281,282])for(const coarse of [0,1])for(const camera of [0,1])
  for(const held of [0,8000,8001,8013,8014])for(const left of [0,1])for(const right of [0,1])
   for(const width of [259,260,449,649,650])for(const height of [549,550,844])
    for(const phase of [0,7])for(const model of [0,1,6]){
     const placement=w.held_telemetry_packet(coarse,+(camera===0),+(active&&playing),held,left,right,width,height,phase,model);
     const expected=placement|((active&&playing&&[25,26].includes(code&255))?8:0)|(show?16:0);
     assert.equal(w.visor_display(active,playing,show,code,coarse,camera,held,left,right,width,height,phase,model),expected);
     displayCases++;
    }
for(const pixels of [0,1,800,1920])for(const css of [-1,0,.5,1,375,Infinity,NaN]){
 assert.equal(w.visor_canvas_density(pixels,css),pixels/Math.max(1,css));
}
console.log('PASS',displayCases,'display receipts and 28 pixel densities agree with the pre-port rules');

let recipes=0,rasterCases=0;
for(let state=0;state<3;state++)for(let slot=1;slot<=23;slot++)for(let held=0;held<8;held++)
 for(let facts=0;facts<16;facts++){
  const [touch,network,relay,retry]=Array.from({length:4},(_,i)=>facts>>i&1);
  let expected=0;
  if(state===2&&slot<18)expected=5|(slot===4?8:0);
  if(state===1){
   if(slot===14)expected=1;
   if((slot===15||slot===16)&&touch)expected=2|(held&(slot===15?2:4)?0:16);
   if(slot===18||slot===19||(slot===20||slot===21)&&network)expected=3;
   if(slot===22&&relay&&!retry)expected=4;
   if(slot===23&&relay&&retry)expected=3;
  }
  assert.equal(w.menu_ink_recipe(state,slot,held,touch,network,relay,retry),expected);recipes++;
 }
for(const width of [0,.9,1,259,390,768,1920])for(const height of [0,.9,1,249,844,1080,2160]){
 for(const shown of [false,true]){
  assert.equal(w.menu_ink_visible(shown,width,height),+(shown&&width>=1&&height>=1));
 }
 for(const density of [1,1.25,1.33333333333333,1.5,2,3,4])for(const paused of [false,true]){
  const scale=w.ink_density(width,height,density,paused);
  assert.equal(w.menu_ink_pixels(width,scale),Math.ceil(width*scale));
  assert.equal(w.menu_ink_pixels(height,scale),Math.ceil(height*scale));rasterCases++;
 }
}
console.log('PASS',recipes,'hologram control recipes and',rasterCases,'exact backing-raster pairs');

const {nativeDocument}=await import('../web/browser-boundary.mjs');
const nodes=new Map();
const nodeFor=id=>{
 if(!nodes.has(id))nodes.set(id,{
  attrs:new Map(),classes:new Map(),classList:{toggle:(name,value)=>nodeFor(id).classes.set(name,value)},
  setAttribute:(name,value)=>nodeFor(id).attrs.set(name,value),
  hasAttribute:name=>nodeFor(id).attrs.has(name),
  removeAttribute:name=>nodeFor(id).attrs.delete(name)
 });
 return nodes.get(id);
};
let flight;
const dom=nativeDocument({documentElement:{},getElementById:nodeFor});
flight=(await WebAssembly.instantiate(readFileSync(process.env.ORBITAL_MENU_WASM??new URL('../components/menu_presentation/.wosy/artifacts/menu/dev/main/main',import.meta.url)),{
 ...dom.imports,...createControlInkTransport().imports,...createVisorArtTransport(()=>flight).imports,
 menu_view:{text(){},integer(){}},menu_surface_view:isolatedMenuSurface(),menu_layout_view:{rect(){}},telemetry_view:{text(){},integer(){},fuel_ratio(){}}
})).instance.exports;
dom.attach(flight.memory);
flight._start();
dom.renderProvidedText('Fixture speed 7.5 m/s',flight.flight_readout_document);
assert.equal(nodeFor('flight-speed').textContent,'Fixture speed 7.5 m/s');
dom.renderProvidedText('',flight.flight_readout_document);
assert.equal(nodeFor('flight-speed').textContent,'');
flight.coast_copy();
assert.equal(nodeFor('coast').textContent,'Coast ×120');
const instrument=nodeFor('flight-instrument');
instrument.setAttribute('aria-hidden','true');
for(const [phase,label] of [[0,'ready'],[1,'starting'],[2,'playing'],[3,'']]){
 flight.flight_document_phase(phase);
 assert.equal(nodeFor('wosy-application').attrs.get('data-wosy-session'),label);
}
let scenes=0;
for(const active of [0,1])for(const playing of [0,1])for(const entry of [0,1])for(const lock of [0,1])
for(const eva of [0,1])for(const suit of [0,1])for(const camera of [0,1])
for(const cue of [0,16])for(const kit of [0,2])for(const input of [0,2]){
 const args=[active,playing,entry,lock,eva,suit,camera,cue,kit,input];
 const flags=flight.flight_controls_packet(...args);
 const contact=entry*2,burn=eva*64;
 assert.equal(flight.flight_document_update(...args,contact,burn),flags);
 for(const held of [0,2,4,7])for(const slot of [15,16,18,19]){
  assert.equal(flight.interface_live_ink(1,slot,held),flight.menu_ink_recipe(1,slot,held,(flags>>1)&1,0,0,0));
 }
 assert.equal(flight.interface_shortcut_visible(19,0),(flags>>6)&1);

 for(const [key,bit] of [['touch-controls',2],['coast',64],['flight-instrument',1],['controls',1],['visor-instructions',1],['entry-keys',4],['flight-keys',8]])
  assert.equal(nodeFor(key).hidden,!(flags&bit));
 assert.equal(nodeFor('camera').disabled,!!(flags&16));
 assert.equal(nodeFor('camera').attrs.get('aria-label'),camera?'Switch to first-person camera':'Switch to third-person camera');
 assert.equal(nodeFor('camera').attrs.get('aria-pressed'),String(!!(flags&32)));
 assert.equal(nodeFor('coast').attrs.get('aria-pressed'),String(!!(flags&128)));
 assert.equal(nodeFor('flight-instrument').classes.get('burn'),!!burn);
 assert.equal(nodeFor('flight-instrument').classes.get('contact'),!!contact);
 scenes++;
}
assert.equal(instrument.attrs.has('aria-hidden'),false);
assert.equal(instrument.attrs.get('role'),'region');
assert.equal(instrument.attrs.get('aria-label'),'Flight telemetry');
assert.equal(instrument.attrs.get('aria-live'),'off');
console.log('PASS flight DOM packet through the generic native document bridge',scenes);
let shortcuts=0;
for(const network of [0,1]){
 flight.interface_network_controls(network);
 for(const nativeVisible of [0,1])for(const slot of [20,21]){
  assert.equal(flight.interface_shortcut_visible(slot,nativeVisible),nativeVisible);
  assert.equal(flight.interface_live_ink(1,slot,0),network?3:0);
  shortcuts++;
 }
}
for(const active of [0,1])for(const held of [0,1])for(let code=0;code<=7;code++){
 const expected=active&&code>=1&&code<=6&&!(held&&code===4)?code:0;
 assert.equal(flight.secondary_document_packet(code,held,active),expected);
 assert.equal(flight.interface_secondary_receipt(),expected);
 assert.equal(flight.interface_shortcut_visible(18,1),Number(Boolean(expected)));
 assert.equal(nodeFor('push-off').hidden,!expected);
 shortcuts++;
}
assert.equal(dom.lookupNode(flight.interface_shortcut_text_node,22),nodeFor('relay-asset-message'));
assert.equal(dom.lookupNode(flight.interface_shortcut_text_node,23),null);
console.log('PASS WOSY flight shortcut visibility, live receipts and relay readiness',shortcuts);


const menuNodes=['pause-heading','resume','pause-options','pause-controls','pause-restart','pause-source',
 'pause-back','camera','quality-toggle','pause-suit-audio','flight-guide-0','flight-guide-1','flight-guide-2',
 'flight-guide-3','menu','move-stick','elevation-stick','flight-guide-4'];
let menuCases=0;
for(const phase of [0,1,2,3,4])for(let bits=0;bits<128;bits++){
 const flags=Array.from({length:7},(_,index)=>(bits>>index)&1);
 const args=[phase,...flags];
 assert.equal(dom.renderText(flight.interface_document_packet,...args),flight.interface_packet(...args));
 const visible=new Set(Array.from({length:flight.interface_row(-1)},(_,index)=>flight.interface_row(index)));
 for(const slot of [1,2,3,4,5,6,7,8,9,10,11,12,13,17])
  assert.equal(nodeFor(menuNodes[slot]).hidden,!visible.has(slot));
 for(const address of visible)
  assert.equal(dom.lookupNode(flight.interface_document_node,address),nodeFor(menuNodes[address]));
 if(visible.has(17))assert.equal(nodeFor(menuNodes[17]).textContent,flags[2]
  ?'Spread two fingers to zoom in. Pinch inward past 1× for third person. Spread in third person to return.'
  :'Esc: PAUSE');
 if(visible.has(9))assert.equal(nodeFor('pause-suit-audio').textContent,flags[5]?'Suit audio: ON':'Suit audio: MUTED');
 if(visible.has(15))assert.equal(nodeFor('move-stick').attrs.get('aria-label'),'SIDE / UP-DOWN');
 menuCases++;
}
console.log('PASS menu DOM text and element admission by WOSY across',menuCases,'combinations');
const secondaryText=[null,'Push off','Drop object','Drop part','Let go','Drop cartridge','Drop module'];
for(const held of [0,1])for(const active of [0,1])for(let code=-1;code<=7;code++){
 const receipt=active&&code>=1&&code<=6&&!(code===4&&held)?code:0;
 assert.equal(flight.secondary_document_packet(code,held,active),receipt);
 const button=nodeFor('push-off');
 assert.equal(button.hidden,!receipt);
 if(receipt){
  assert.equal(button.textContent,secondaryText[receipt]);
  assert.equal(button.attrs.get('aria-keyshortcuts'),'Q');
 }
}
console.log('PASS secondary object-action labels and accessibility across 36 combinations');
assert.equal(flight.relay_asset_document(1,0,0,0,0,0),0);
assert.equal(nodeFor('relay-asset-retry').textContent,'Retry debris load');
for(const [operation,state] of [[1,1],[4,3],[6,1],[3,2]]){
 flight.relay_asset(operation,1);
 assert.equal(flight.relay_asset(0,0),state);
 for(const active of [0,1])for(const deck of [0,1])for(const contact of [0,1])for(const kit of [0,2])for(const route of [0,1]){
  const local=active&&deck&&(contact||kit===2&&route===1);
  const visible=Boolean(local&&(state===1||state===3)),retry=state===3;
  assert.equal(flight.relay_asset_document(0,active,deck,contact,kit,route),Number(visible)+2*Number(retry));
  assert.equal(nodeFor('relay-asset-panel').hidden,!visible);
  assert.equal(nodeFor('relay-asset-retry').hidden,!retry);
  assert.equal(nodeFor('relay-asset-message').textContent,retry?'Debris unavailable. You can keep flying.':'Loading debris…');
  assert.equal(flight.interface_relay_visible(),Number(visible));
  assert.equal(flight.interface_shortcut_visible(22,0),Number(visible));
  assert.equal(flight.interface_shortcut_visible(23,0),Number(retry));
  for(const slot of [22,23])assert.equal(flight.interface_live_ink(1,slot,0),flight.menu_ink_recipe(1,slot,0,0,0,Number(visible),Number(retry)));
 }
}
console.log('PASS relay asset state, live text and retry visibility across 128 combinations');
for(const [zoom,label] of [[1,'VISOR 1.0×'],[1.26,'VISOR 1.3×'],[2.08,'VISOR 2.1×'],[4,'VISOR 4.0×']]){
 const node=dom.lookupNode(flight.zoom_document_node);
 assert.equal(node,nodeFor('visor-zoom'));
 assert.equal(dom.renderText(flight.zoom_document_packet,1,zoom,1,1),1200);
 assert.equal(node.textContent,label);
 assert.equal(node.hidden,false);
 flight.zoom_document_hide();
 assert.equal(node.hidden,true);
 for(const facts of [[0,zoom,1,1],[1,zoom,0,1],[1,zoom,1,0]]){
  assert.equal(dom.renderText(flight.zoom_document_packet,...facts),0);
  assert.equal(node.hidden,true);
 }
}
console.log('PASS zoom target, text, timing and visibility across 16 display combinations');

const shortcutIDs=["push-off","coast","network-touch-primary","network-touch-secondary","relay-asset-panel","relay-asset-retry"];
for(const [index,id] of shortcutIDs.entries()){
 const slot=flight.interface_shortcut_slot(index);
 assert.equal(dom.lookupNode(flight.interface_document_node,slot),nodeFor(id));
}
assert.equal(flight.interface_shortcut_slot(-1),-1);
assert.equal(flight.interface_shortcut_slot(6),-1);
assert.equal(dom.lookupNode(flight.interface_document_node,-1),null);
console.log("PASS WOSY-selected shortcut native node identities");
let controlRoutes=0;
for(const state of [0,1,2])
 for(const network of [0,1])for(const active of [0,1])
  for(const held of [0,2,4,6])for(const visible of [0,1]){
   // The real presentation policy owns menu and shortcut scope; this
   // comparator derives native routing from the former browser semantics.
   w.interface_network_controls(network);
   w.flight_document_update(active,1,0,0,1,1,0,1,0,0,0,0);
   for(let slot=1;slot<24;slot++){
    const legacy=w.interface_live_ink(state,slot,held),kind=legacy&7;
    const expected=slot>=18?
     (kind&&w.interface_shortcut_visible(slot,visible)?legacy:0):
     legacy|((kind===5?1:kind===1?2:0)<<5)|((kind===2?slot-14:0)<<7);
    assert.equal(w.interface_ink_route(state,slot,held,visible),expected);
    controlRoutes++;
   }
  }
console.log('PASS WOSY hologram route has identical style, placement, motion and shortcut rules',controlRoutes);
{
const {nativeDocument}=await import('../web/browser-boundary.mjs');
const styleRows=new Map();
for(const id of ['move-stick','elevation-stick']){
 const values=new Map(),styles={values,getPropertyValue:key=>values.get(key)??'',
  setProperty:(key,value)=>values.set(key,value),removeProperty:key=>values.delete(key)};
 styleRows.set(id,{style:styles});
}
const surface=nativeDocument({documentElement:{},getElementById:id=>styleRows.get(id)});
const styleModule=await WebAssembly.instantiate(readFileSync(process.env.ORBITAL_MENU_WASM??
 new URL('../components/menu_presentation/.wosy/artifacts/menu/dev/main/main',import.meta.url)),{
 ...createControlInkTransport().imports,...createVisorArtTransport(()=>w).imports,native_document:surface.imports.native_document,
 menu_view:{text(){},integer(){}},menu_surface_view:isolatedMenuSurface(),menu_layout_view:adapter.view,telemetry_view:{text(){},integer(){},fuel_ratio(){}}
});
const sticks=styleModule.instance.exports;
surface.attach(sticks.memory);sticks._start();
sticks.flight_thumb_style(0,1,12.125,-8.0625);
sticks.flight_thumb_style(1,1,0,38.75);
assert.deepEqual([...styleRows.get('move-stick').style.values],[['--stick-x','12.125px'],['--stick-y','-8.0625px']]);
assert.deepEqual([...styleRows.get('elevation-stick').style.values],[['--stick-x','0px'],['--stick-y','38.75px']]);
sticks.flight_thumb_style(0,0,0,0);
assert.equal(styleRows.get('move-stick').style.values.size,0);
assert.equal(styleRows.get('elevation-stick').style.values.size,2);
sticks.flight_thumb_style(-1,0,0,0);
assert.equal(styleRows.get('elevation-stick').style.values.size,0);
console.log('PASS WOSY owns exact thumb CSS property routing and one-or-both reset');
}
