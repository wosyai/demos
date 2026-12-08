import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {bindRelayParts as bindLive,nativeWasmInterlinks} from "../web/browser-boundary.mjs";
import {bindRelayParts as bindExplicit} from "./fixtures/component-interlink.mjs";

const [engineFile,relayFile,pointerFile]=process.argv.slice(2);
const game=new WebAssembly.Module(readFileSync(engineFile)), parts=new WebAssembly.Module(readFileSync(relayFile));
const make=()=>{
 const imports={};let visual,wasm;
 for(const {module,name} of WebAssembly.Module.imports(game)){
  (imports[module]??={})[name]=name==="visual"?(p,n)=>{visual=new Float64Array(wasm.memory.buffer,p,n).slice();}:()=>0;
 }
 wasm=new WebAssembly.Instance(game,imports).exports;
 wasm._start();wasm.select_deck(1);
 return {wasm,row:()=>visual};
};
const observed=make(),explicit=make();
const provider=new Map([[0,observed.wasm]]);
const receiver=await bindLive(parts,nativeWasmInterlinks(parts,[["relay_parts_scene",0],["earth_residency_scene",0]],provider));
const oracle=await bindExplicit(explicit.wasm,parts);
const pointerSource=new WebAssembly.Module(readFileSync(pointerFile)),pointerImports={};
for(const {module,name} of WebAssembly.Module.imports(pointerSource))(pointerImports[module]??={})[name]=()=>0;
const pointer=new WebAssembly.Instance(pointerSource,{...pointerImports,
 ...nativeWasmInterlinks(pointerSource,[["pointer_runtime",0]],provider)}).exports;
pointer._start();
let compared=0;
for(const size of [[390,820],[1280,720],[2560,1440]])for(const zoom of [1,1.5,2.75]){
 for(const look of [[0,0],[.3,-.08],[-.53,.23],[1.44,-.32]]){
  for(const machine of [observed.wasm,explicit.wasm]){
   machine.tick(0,0,...look);machine.interface_lens(1,zoom);machine.project_viewport(1,...size,0);
   machine.scan_contacts(1.0,3,zoom);
  }
  const record=observed.row();
  assert.deepEqual(record,explicit.row());
  assert.deepEqual(record,Float64Array.from({length:64},(_,i)=>observed.wasm.visual_record_value(i)));
  for(const avatar of [0,1])for(const stock of [0,1]){
   assert.equal(pointer.render_view_observed(zoom,avatar,stock),
    pointer.render_view(...[15,32,43,44,45].map(lane=>record[lane]),zoom,avatar,stock));
  }
  const camera={eye:record.slice(38,41),optics:record.slice(44,46).map(value=>value*zoom),roll:record.slice(46,48),basis:record.slice(54,58)};
  for(const age of [0,.4,1.4]){
   assert.equal(!!receiver.appleFrame(1,age,.04,zoom),oracle.appleFrame(1,age,.04,camera));
   assert.deepEqual(receiver.apple,oracle.apple);
  }
  for(const station of [0,1])for(const playing of [0,1]){
   assert.equal(receiver.prepareCargo(station,1,playing),oracle.prepareCargo(station,1,playing,camera.eye));
   assert.deepEqual(receiver.cargo,oracle.cargo);
   const ink=[],expected=[];
   assert.equal(receiver.packet(station,playing,zoom,ink),oracle.packet(station,camera,playing,expected));
   assert.deepEqual(ink,expected);
   assert.deepEqual(receiver.poses,oracle.poses);
  }
  compared++;
 }
}
console.log("PASS "+compared+" live WOSY camera records and exact cargo/apple/contact receipts through typed module links");
