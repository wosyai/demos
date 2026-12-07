import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {nativeDocument} from "../web/browser-boundary.mjs";
const events=[],receipts=[];
const target=scope=>({addEventListener:(type,handler,options)=>events.push({scope,type,handler,options})});
const controls=["wosy-plaque-link","wosy-start-action","wosy-controls-action"];
const elements=new Map(controls.map(id=>[id,target(id)]));
const port=nativeDocument({defaultView:target("window"),documentElement:{},getElementById:id=>elements.get(id)});
const module=new WebAssembly.Module(readFileSync(process.argv[2]));
const imports={...port.imports};
for(const {module:space,name} of WebAssembly.Module.imports(module))(imports[space]??={})[name]??=()=>0;
const wasm=new WebAssembly.Instance(module,imports).exports;
port.attach(wasm.memory);wasm._start();
port.registerEvents((slot,operation,event)=>receipts.push([slot,operation,event.type,event.pointerId]),wasm.plaque_document_bindings,0);
const routes=[
 ["focus",7,false],["blur",7,false],["pointerenter",7,false],["pointerleave",7,false],
 ["pointerdown",0,false],["pointermove",1,true],["pointercancel",2,true],["pointerup",3,true],["click",4,false]
];
assert.deepEqual(events.map(({scope,type,options})=>[scope,type,Boolean(options?.capture)]),
 controls.flatMap(id=>routes.map(([type,,capture])=>[capture?"window":id,type,capture])));
events.forEach(({handler,type},i)=>handler({type,pointerId:100+i}));
assert.deepEqual(receipts,controls.flatMap((_,i)=>routes.map(([type,operation],j)=>[i,operation,type,100+i*9+j])));
assert.equal(new Set(events.map(x=>x.handler)).size,27);
console.log("PASS real WASM authors all 27 plaque event subscriptions and delivers exact ordered native facts");
