import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";

// Unit fixture only: exercises callbacks without the production selector.
const href="https://example.test/orbital/";
const memory=new WebAssembly.Memory({initial:1});
const encoder=new TextEncoder(), decoder=new TextDecoder();
const selectorBytes=new Uint8Array(memory.buffer);
let world;
const pinned=new Map([["assets/fixed","./asset.0123456789abcdef.bin"]]);
const document={
 URL:href,memory,opening_native_request(){return 0},opening_resource_count(){return 6},
 opening_asset_name(slot){
  if(slot===0){const name=encoder.encode("assets/fixed");selectorBytes.set(name,16);world.opening_resource_name(16,name.length);}
  if(slot===1){const name=encoder.encode("assets/missing");selectorBytes.set(name,32);world.opening_resource_name(32,name.length);}
  if(slot===2)world.opening_resource_name(0,513);
  if(slot===3){this.opening_asset_name(0);this.opening_asset_name(0);}
  if(slot===4)world.opening_resource_name(65535,4);
 },
 getElementById(key){return pinned.has(key)?{getAttribute(name){assert.equal(name,"data-wosy-resource");return pinned.get(key)}}:null}
};
const box=browserPort({document,location:{href},URL,fetch,WebAssembly,TextDecoder});
const file=readFileSync(process.argv[2]??".wosy/artifacts/single_browser_world/dev/main/main");
const {instance}=await WebAssembly.instantiate(file,{...box.imports,
 wasi_snapshot_preview1:{proc_exit(code){throw Error("Unexpected WASI exit "+code)}}});
world=instance.exports;box.attach(world);world.main();
const abi=box.imports.browser, owner=abi.root(0);
assert.equal(world.opening_resource_url(owner,0),0);
assert.equal(world.opening_accept_selector(owner),1);
assert.equal(world.opening_resource_url(owner,-1),0);
for(const slot of [1,2,3,4,5])assert.ok(world.opening_resource_url(owner,slot)<=1);
const handle=world.opening_resource_url(owner,0), at=world.memory.buffer.byteLength-64;
assert.ok(handle>1);
const length=abi.length(handle);
assert.equal(abi.encode(handle,at,length),length);
assert.equal(decoder.decode(new Uint8Array(world.memory.buffer,at,length)),pinned.get("assets/fixed"));
abi.release(handle);abi.release(owner);
console.log("PASS resource provider resolves a pinned local URL and rejects absent, repeated, oversized and out-of-range selector spans");
