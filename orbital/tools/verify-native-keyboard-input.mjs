import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {nativeDocument} from "../web/browser-boundary.mjs";

const port=nativeDocument({documentElement:{}});
const {keyboard_unit:unit,keyboard_length:length}=port.imports.native_document;
assert.equal(length(0),0);
assert.equal(unit(1,10),0);
port.observeEvent({code:"Numpad2",key:"💫"},()=>{
 assert.equal(length(0),7);
 assert.equal(unit(0,6),50);
 assert.equal(length(1),2);
 assert.equal(unit(1,0),0xd83d);
 assert.equal(unit(1,1),0xdcab);
 assert.equal(unit(1,2),0);
 assert.throws(()=>port.observeEvent({code:"",key:"ç"},()=>{
  assert.equal(unit(1,0),231);
  throw Error("reader failed");
 }),/reader failed/);
 assert.equal(unit(0,6),50);
 assert.throws(()=>unit(0,-1),RangeError);
 assert.throws(()=>length(2),RangeError);
});
assert.equal(length(1),0);
console.log("PASS unchanged native keyboard reads, UTF-16, nesting and exception cleanup");
const nativeGlobalCalls=[];
const nativeGlobalTargets=[];
const scoped=nativeDocument({
 documentElement:{},
 defaultView:{addEventListener:(type,callback)=>nativeGlobalTargets.push(["window",type,callback])},
 addEventListener:(type,callback)=>nativeGlobalTargets.push(["document",type,callback])
});
const memory=new WebAssembly.Memory({initial:1});
const type=new TextEncoder().encode("dragover");
new Uint8Array(memory.buffer,64,type.length).set(type);
scoped.attach(memory);
const modes=scoped.imports.native_document;
scoped.registerEvents((slot,operation,event)=>nativeGlobalCalls.push([slot,operation,event.target]),()=>{
 modes.listen_global(0,6,3,64,type.length);
 modes.listen_global(1,2,8,64,type.length);
 assert.throws(()=>modes.listen_global(8,1,1,64,type.length),RangeError);
});
for(const [target,type,dispatch] of nativeGlobalTargets){assert.equal(type,"dragover");dispatch({target});}
assert.deepEqual(nativeGlobalCalls,[[6,3,"window"],[2,8,"document"]]);
console.log("PASS unchanged generic scoped native event transport for unrelated drag targets");


if(process.argv[2]){
 class HTML{
  constructor(id){this.id=id;}
  matches(selector){return this.id===selector;}
  closest(selector){return this.matches(selector)?this:null;}
 }
 const nodes=Object.fromEntries(["view","select","button","wosy-plaque-link"].map(id=>[id,new HTML(id)]));
 const doc=nativeDocument({documentElement:{},defaultView:{HTMLElement:HTML},getElementById:id=>nodes[id]});
 const compiled=new WebAssembly.Module(readFileSync(process.argv[2])),imports=Object.create(null);
 for(const {module,name,kind} of WebAssembly.Module.imports(compiled)){
  assert.equal(kind,"function");(imports[module]??=Object.create(null))[name]=()=>0;
 }
 const menu=new WebAssembly.Instance(compiled,{...imports,...doc.imports}).exports;
 doc.attach(menu.memory);menu._start();
 const targets=[null,{},...Object.values(nodes)];
 const codes=["","KeyW","KeyG","KeyR","KeyQ","Numpad2","ArrowLeft","Space","ShiftLeft","Escape"];
 let count=0;
 for(const code of codes)for(const target of targets)for(let flags=0;flags<32;flags++)for(const down of [0,1]){
  const [shiftKey,altKey,ctrlKey,metaKey,repeat]=[1,2,4,8,16].map(bit=>!!(flags&bit));
  const event={code,key:code==="Escape"?"Escape":"a",target,shiftKey,altKey,ctrlKey,metaKey,repeat};
  const type=doc.observeEvent(event,menu.keyboard_native_code);
  const closest=mode=>doc.observeFocus(target instanceof HTML?target:null,menu.keyboard_document_focus,mode,shiftKey);
  const modified=Number(altKey||ctrlKey||metaKey);
  const actual=doc.observeEvent(event,menu.keyboard_observe_flight,down,1,1,1);
  assert.equal(actual,menu.keyboard_flight(type,down,1,1,modified,closest(0),repeat,1));
  assert.equal(doc.observeEvent(event,menu.keyboard_observe_mission,down,1),
   menu.keyboard_mission(type,down,modified,closest(1),repeat,1));
  count+=2;
 }
 let prevented=0;
 const attempted={target:nodes.view,key:"e",code:"KeyE",preventDefault(){prevented++;}};
 assert.equal(doc.observeEvent(attempted,menu.keyboard_observe_escape,0,1,4,1,0,0,200),0);
 assert.equal(prevented,0);
 const escape={...attempted,key:"Escape",code:"Escape"};
 const escapeRoute=doc.observeEvent(escape,menu.keyboard_observe_escape,0,1,4,1,0,0,201);
 assert.equal(escapeRoute,7);
 assert.equal(prevented,1);
 console.log("PASS "+count+" WOSY keyboard event/focus receipts and native escape key gating");
}
