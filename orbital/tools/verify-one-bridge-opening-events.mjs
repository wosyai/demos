import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";
const href="https://example.test/orbital/";
const memory=new WebAssembly.Memory({initial:1}), seen=[];
function target(){
 const listeners=new Map();
 return {listeners,addEventListener(name,fn,options){
  if(listeners.has(name))throw Error("Duplicate fixture event");
  listeners.set(name,{fn,options});
 },removeEventListener(name,fn,options){
  assert.equal(listeners.get(name)?.fn,fn);assert.equal(listeners.get(name)?.options,options);listeners.delete(name);
 }};
}
const node=target(), media=target(), global=target();
const document={URL:href,memory,...target(),getElementById(name){return name==="start"?node:null},
 opening_event(slot,op,value){assert.ok(value>3);seen.push([slot,op]);}};
const box=browserPort({document,location:{href},URL,WebAssembly,TextDecoder,fetch,...global,
 matchMedia(){return media}});
const binary=readFileSync(process.argv[2]??".wosy/artifacts/single_browser_world/dev/main/main");
const {instance}=await WebAssembly.instantiate(binary,{...box.imports,
 wasi_snapshot_preview1:{proc_exit(code){throw Error("WASI exit "+code)}}});
const world=instance.exports;box.attach(world);world.main();
const abi=box.imports.browser, owner=abi.root(0);
assert.equal(world.opening_events_attach(owner),1);
const bytes=new Uint8Array(memory.buffer), encoder=new TextEncoder();
function put(at,value){const data=encoder.encode(value);bytes.set(data,at);return data.length;}
assert.equal(world.opening_events_consumer(owner),1);
world.listen_options(1,2,16,put(16,"start"),32,put(32,"click"),3);
world.listen_global_options(0,2,3,48,put(48,"blur"),0);
world.listen_media(1,3,4,64,put(64,"(pointer:coarse)"));
assert.equal(world.opening_events_end(),1);
assert.equal(node.listeners.get("click").options.passive,false);
assert.equal(node.listeners.get("click").options.capture,true);
node.listeners.get("click").fn({});global.listeners.get("blur").fn({});media.listeners.get("change").fn({});
assert.deepEqual(seen,[[1,2],[2,3],[3,4]]);
world.opening_events_clear();
assert.equal(node.listeners.size+global.listeners.size+media.listeners.size,0);
assert.equal(world.opening_events_consumer(owner),1);
world.listen(0,0,100,put(100,"missing"),32,5);
assert.equal(world.opening_events_end(),0);
assert.equal(node.listeners.size,0);
abi.release(owner);
console.log("PASS WOSY opening event registration, exact capture/passive, dispatch, missing-target refusal and unregister");
