import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";
const href="https://example.test/orbital/";
const binary=readFileSync(process.argv[2]??".wosy/artifacts/single_browser_world/dev/main/main");
for(const embedded of [true,false]){
 const memory=new WebAssembly.Memory({initial:1}), local=[], posted=[];
 const document={URL:href,memory,opening_native_request(){return 0},opening_resource_count(){return 0}};
 const api={document,location:{href},URL,WebAssembly,TextDecoder,String,JSON,CustomEvent,fetch,
  dispatchEvent(event){local.push([event.type,event.detail]);return true;}};
 api.parent=embedded?{postMessage(data,origin){posted.push([data,origin]);}}:api;
 const box=browserPort(api);
 const {instance}=await WebAssembly.instantiate(binary,{...box.imports,
  wasi_snapshot_preview1:{proc_exit(code){throw Error("WASI exit "+code)}}});
 const world=instance.exports;box.attach(world);world.main();
 const abi=box.imports.browser, owner=abi.root(0);
 assert.equal(world.opening_accept_selector(owner),1);
 const bytes=new Uint8Array(memory.buffer), encoder=new TextEncoder();
 function stage(index,value){
  const chunk=encoder.encode(value);bytes.set(chunk,256);world.opening_document_stage(index,0,256,chunk.length);
 }
 stage(0,"orbital:ready");stage(1,"ready");stage(2,"mode");stage(3,"opening");stage(4,"status");stage(5,'ok: "literal"');
 world.broadcast_pairs(0,1,2,2);
 assert.deepEqual(local,[["orbital:ready","ready"]]);
 assert.deepEqual(posted,embedded?[[{mode:"opening",status:'ok: "literal"'},"https://example.test"]]:[]);
 stage(4,"mode");world.broadcast_pairs(0,1,2,2);
 world.broadcast_pairs(0,1,1023,2);world.broadcast_pairs(0,1,2,33);
 assert.equal(local.length,1);
 assert.equal(posted.length,embedded?1:0);
 abi.release(owner);
}
console.log("PASS WOSY startup broadcasts validated data to same-origin parent only and dispatches inert CustomEvent locally");
