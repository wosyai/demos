import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {nativeDocument} from "../web/browser-boundary.mjs";
const events=[],receipts=[];
const target=scope=>({addEventListener:(name,run,options)=>events.push([name,run,options,scope])});
const view=target("window"), container=target("app"), canvas=target("view"),move=target("move-stick"),elevation=target("elevation-stick");
const port=nativeDocument({...target("document"),defaultView:view,documentElement:{},getElementById:id=>({"wosy-application":container,view:canvas,"move-stick":move,"elevation-stick":elevation})[id]});
const wasm=new WebAssembly.Module(readFileSync(process.argv[2]));
const imports={...port.imports};
for(const {module,name} of WebAssembly.Module.imports(wasm))(imports[module]??={})[name]??=()=>0;
const menu=new WebAssembly.Instance(wasm,imports).exports;
port.attach(menu.memory);menu._start();
port.registerEvents((slot,edge,event)=>{
 receipts.push([slot,edge,event.type,event.pointerId]);
 if(slot===0)port.imports.native_document.event_effect(1);
},menu.canvas_input_bindings);
const thumbTypes=["pointerdown","pointermove","pointerup","pointercancel","lostpointercapture"];
const thumbTargets=["move-stick","elevation-stick"];
assert.deepEqual(events.map(([name,,options,scope])=>[name,options,scope]),[
 ["pointerdown",{capture:true},"app"],
 ["pointerup",{capture:true},"window"],["pointercancel",{capture:true},"window"],["lostpointercapture",{capture:true},"window"],
 ["wheel",{capture:false,passive:false},"view"],
 ["pointerdown",{capture:false},"view"],["pointermove",{capture:false},"view"],["pointerup",{capture:false},"view"],
 ["pointercancel",{capture:false},"view"],["lostpointercapture",{capture:false},"view"],
 ...thumbTargets.flatMap(scope=>thumbTypes.map(type=>[type,{capture:false},scope])),
 ["pointerlockerror",{capture:false},"document"],["pointerlockchange",{capture:false},"document"],["mousemove",{capture:false},"window"],
]);
let prevented=0;
for(let i=0;i<events.length;i++){
 const [type,dispatch]=events[i];
 dispatch({type,pointerId:i+7,preventDefault(){prevented++;}});
}
assert.deepEqual(receipts,[
 [4,0,"pointerdown",7],[5,0,"pointerup",8],[5,0,"pointercancel",9],[5,0,"lostpointercapture",10],
 [0,0,"wheel",11],[1,0,"pointerdown",12],[2,0,"pointermove",13],[3,1,"pointerup",14],[3,0,"pointercancel",15],[3,0,"lostpointercapture",16],
 ...thumbTargets.flatMap((_,zone)=>thumbTypes.map((type,index)=>[zone+6,[2,3,4,4,4][index],type,17+5*zone+index])),
 [8,1,"pointerlockerror",27],[8,2,"pointerlockchange",28],[9,0,"mousemove",29],
]);
assert.equal(prevented,1);
console.log("PASS WOSY authors native canvas and ancestor roster inputs, passive/capture options, and release edges");
