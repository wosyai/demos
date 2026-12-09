import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";

// Exercises only the URL provider, without instantiating the production selector.
const href="https://example.test/orbital/?entry=orbital&suit=procedural&long=1234567890123";
const memory=new WebAssembly.Memory({initial:1});
const sessionMemory=new WebAssembly.Memory({initial:1});
const session={memory:sessionMemory,opening_native_options(){return 0},opening_native_field(){return 1},session_opening_failure(){return 0}};
const document={URL:href,memory,session,opening_native_request(){return 0},opening_resource_count(){return 0}};
const port=browserPort({document,location:{href},URL,fetch,WebAssembly,TextDecoder});
const binary=readFileSync(process.argv[2]??".wosy/artifacts/single_browser_world/dev/main/main");
const {instance}=await WebAssembly.instantiate(binary,{...port.imports,
 wasi_snapshot_preview1:{proc_exit(code){throw Error("Unexpected WASI exit "+code)}}});
const world=instance.exports;port.attach(world);world.main();
const browser=port.imports.browser;
assert.equal(world.opening_query_length(0,5),0);
const owner=browser.root(0);
assert.equal(world.opening_accept_selector(owner),1);
assert.equal(world.opening_accept_selector(owner),0);
const bytes=new Uint8Array(memory.buffer), encoder=new TextEncoder();
for(const [address,key,expected] of [[16,"entry","orbital"],[32,"suit","procedural"],[48,"long",""],[64,"missing",""]]){
 const name=encoder.encode(key);bytes.set(name,address);
 assert.equal(world.opening_query_length(address,name.length),expected.length,key);
 for(let i=0;i<expected.length;i++)assert.equal(world.opening_query_unit(address,name.length,i),expected.charCodeAt(i));
 assert.equal(world.opening_query_unit(address,name.length,expected.length),0);
}
assert.equal(world.opening_query_length(65534,5),0);
assert.equal(world.opening_query_unit(16,5,-1),0);
const slot=world.memory.buffer.byteLength-32;
const field=encoder.encode("session");
new Uint8Array(world.memory.buffer).set(field,slot);
const second=browser.get(owner,slot,field.length);
assert.equal(world.opening_accept_session(second),1);
assert.equal(world.opening_accept_session(second),0);
new Uint8Array(sessionMemory.buffer).set(encoder.encode("suit!"),16);
assert.equal(world.session_query_length(16,5),0,"selector memory must never bleed into session");
new Uint8Array(sessionMemory.buffer).set(encoder.encode("suit"),16);
assert.equal(world.session_query_length(16,4),10);
assert.equal(world.session_query_unit(16,4,0),112);
assert.equal(world.opening_query_length(16,5),7);
browser.release(second);
browser.release(owner);
console.log("PASS runtime opening URL provider reads matching options and rejects invalid spans/values");
