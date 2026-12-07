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
