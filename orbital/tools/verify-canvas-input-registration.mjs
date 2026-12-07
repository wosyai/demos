import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {nativeDocument} from "../web/browser-boundary.mjs";
const events=[],receipts=[];
const canvas={addEventListener:(name,run,options)=>events.push([name,run,options])};
const port=nativeDocument({documentElement:{},getElementById:id=>id==="view"?canvas:null});
const wasm=new WebAssembly.Module(readFileSync(process.argv[2]));
const imports={...port.imports};
for(const {module,name} of WebAssembly.Module.imports(wasm))(imports[module]??={})[name]??=()=>0;
const menu=new WebAssembly.Instance(wasm,imports).exports;
port.attach(menu.memory);menu._start();
port.registerEvents((slot,edge,event)=>{
 receipts.push([slot,edge,event.type,event.pointerId]);
 if(slot===0)port.imports.native_document.event_effect(1);
},menu.canvas_input_bindings);
assert.deepEqual(events.map(([name,,options])=>[name,options]),[
 ["wheel",{capture:false,passive:false}],
 ["pointerdown",{capture:false}],["pointermove",{capture:false}],["pointerup",{capture:false}],
 ["pointercancel",{capture:false}],["lostpointercapture",{capture:false}],
]);
let prevented=0;
for(let i=0;i<events.length;i++){
 const [type,dispatch]=events[i];
 dispatch({type,pointerId:i+7,preventDefault(){prevented++;}});
}
assert.deepEqual(receipts,[
 [0,0,"wheel",7],[1,0,"pointerdown",8],[2,0,"pointermove",9],[3,1,"pointerup",10],[3,0,"pointercancel",11],[3,0,"lostpointercapture",12],
]);
assert.equal(prevented,1);
console.log("PASS WOSY authors all six native canvas inputs, passive/capture options, and release edges");
