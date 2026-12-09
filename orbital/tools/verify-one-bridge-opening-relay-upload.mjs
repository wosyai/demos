import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";
const canonical=new WebAssembly.Module(readFileSync(".wosy/artifacts/relay_parts/dev/main/main"));
assert.deepEqual(WebAssembly.Module.imports(canonical).filter(row=>row.module==="apollo_upload_graph").map(row=>row.name).sort(),
 ["apple_part","image","part","vertex"]);
const document={imports:Object.create(null)};
const box=browserPort({document,location:{href:"https://example.test/orbital/"},URL,WebAssembly,TextDecoder,String,JSON});
const input=readFileSync(process.argv[2]??".wosy/artifacts/single_browser_world/dev/main/main");
const {instance}=await WebAssembly.instantiate(input,{...box.imports,
 wasi_snapshot_preview1:{proc_exit(code){throw Error("Unexpected WASI exit "+code)}}});
const world=instance.exports;box.attach(world);world.main();
const browser=box.imports.browser,root=browser.root(0),owner=browser.root(18),json=browser.root(22),encoder=new TextEncoder();
const at=world.memory.buffer.byteLength-1024, data=new Uint8Array(world.memory.buffer);
function key(name){
 const text=encoder.encode(name);data.set(text,at);return text.length;
}
const imports=browser.get(root,at,key("imports"));
assert.equal(world.opening_upload_bind(imports,owner),1);
const graph=document.imports.apollo_upload_graph;
function result(){
 const plan=world.opening_upload_finish();assert(plan>1);
 new Float64Array(world.memory.buffer,at+128,2).set([1,plan]);
 const text=browser.call(json,at,key("stringify"),at+128,1);
 const bytes=browser.encode(text,at+160,768);
 const output=JSON.parse(new TextDecoder().decode(data.subarray(at+160,at+160+bytes)));
 browser.release(text);browser.release(plan);return output;
}
const channels=[[0,19,3,5126,0],[1,20,3,5126,0],[2,21,2,5126,0],[3,22,4,5123,1],[4,23,4,5126,0]];
assert.equal(world.opening_upload_begin(),1);
graph.image(1);graph.part(2,1,18,5123,22,23,1,0.5,0,1);
for(const lane of channels)graph.vertex(...lane);
assert.deepEqual(result(),[[1],[[[2,1,18,5123,22,23],[1,0.5,0,1],channels]]]);
assert.equal(world.opening_upload_begin(),1);
graph.apple_part(19,20,21,18,5123,1,1,1,0,0,1);
assert.deepEqual(result(),[[],[[[19,20,21,18,5123,1,1],[1,0,0,1]]]]);
assert.equal(world.opening_upload_begin(),1);
graph.part(2,1,18,5123,22,23,1,0.5,0,1);
graph.vertex(...channels[0]);
assert.equal(world.opening_upload_finish(),0,"incomplete skinned primitive cannot escape");
for(const id of [imports,json,owner,root])browser.release(id);
console.log("PASS canonical GLB upload plan keeps exact image order, primitive data, and typed vertex records in WOSY");
