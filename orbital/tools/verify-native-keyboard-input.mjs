import assert from "node:assert/strict";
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
