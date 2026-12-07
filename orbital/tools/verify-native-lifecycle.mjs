import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {nativeDocument} from "../web/browser-boundary.mjs";

const source=new WebAssembly.Module(readFileSync(process.argv[2]));
function make(){
 const registrations=[];
 const node=scope=>({addEventListener:(name,dispatch)=>registrations.push([scope,name,dispatch])});
 const dialog=node("dialog"),port=nativeDocument({...node("document"),documentElement:{},
  defaultView:node("window"),getElementById:id=>id==="pause"?dialog:null});
 const imports={...port.imports};
 for(const {module,name} of WebAssembly.Module.imports(source))(imports[module]??={})[name]??=()=>0;
 const wasm=new WebAssembly.Instance(source,imports).exports;
 port.attach(wasm.memory);wasm._start();
 return {port,wasm,registrations};
}
const prior=make(),now=make();
const actual=[];
now.port.registerEvents((slot,op,event)=>actual.push([slot,op,event.type]),now.wasm.lifecycle_document_bindings);
assert.deepEqual(now.registrations.map(([scope,name])=>[scope,name]),[
 ["window","blur"],["document","visibilitychange"],["window","blur"],["dialog","cancel"],
]);
for(const [,type,invoke] of now.registrations)invoke({type});
assert.deepEqual(actual,[[0,14,"blur"],[1,13,"visibilitychange"],[2,2,"blur"],[2,4,"cancel"]]);
let checks=0;
for(let flags=0;flags<128;flags++){
 const [modified,repeat,playing,active,dialog,shown,hidden]=Array.from({length:7},(_,i)=>flags>>i&1);
 for(const phase of [0,1,2])for(const sequence of [[1,0,0,1,4],[2,3,4,4,2,0]]) for(const t of [0,80,500]){
  for(const event of sequence){
   const args=[event,modified,repeat,playing,phase,active,dialog,shown+2*hidden,t];
   const bits=prior.wasm.keyboard_escape(...args);
   let defaults=0;
   const route=now.port.observeEvent({preventDefault(){defaults++;}},now.wasm.keyboard_escape_lifecycle,...args);
   assert.equal(defaults,!!(bits&256)?1:0,args);
   assert.equal(route,[0,11,7,8,16][bits&255],args);checks++;
  }
 }
}
console.log(`PASS authored lifecycle registrations and ${checks} exact Escape/default decisions`);
