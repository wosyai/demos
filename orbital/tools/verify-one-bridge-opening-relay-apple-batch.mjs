import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";
const part=new WebAssembly.Module(readFileSync(".wosy/artifacts/relay_parts/dev/main/main"));
assert.deepEqual(WebAssembly.Module.imports(part).filter(x=>x.module==="native_draw_batch").map(x=>x.name).sort(),["bind","value"]);
const handles=[[{marker:101},{marker:102}],[{marker:201},{marker:202}]];
const material=[new Float64Array([1,228,5125,0.1,0.2,0.4,1]),new Float64Array([0,12,5123,0,1,0,1])];
const document={handles,material,imports:Object.create(null),missing:Object.create(null)};
const box=browserPort({document,location:{href:"https://example.test/orbital/"},URL,WebAssembly,TextDecoder,String});
const input=readFileSync(process.argv[2]??".wosy/artifacts/single_browser_world/dev/main/main");
const {instance}=await WebAssembly.instantiate(input,{...box.imports,
 wasi_snapshot_preview1:{proc_exit(code){throw Error("Unexpected WASI exit "+code)}}});
const world=instance.exports;box.attach(world);world.main();
const browser=box.imports.browser,root=browser.root(0),owner=browser.root(18),encoder=new TextEncoder();
const at=world.memory.buffer.byteLength-64;
function get(parent,key){
 const chars=encoder.encode(key);new Uint8Array(world.memory.buffer).set(chars,at);
 return browser.get(parent,at,chars.length);
}
const [resources,numbers,imports,missing]=["handles","material","imports","missing"].map(key=>get(root,key));
assert.equal(world.opening_apple_batch_bind(imports,missing),0);
assert.equal(world.opening_apple_batch_bind(imports,owner),1);
const batch=document.imports.native_draw_batch;
assert.equal(world.opening_apple_batch_begin(resources,numbers),1);
for(const row of [0,1]){
 assert.equal(batch.bind(row),1);
 for(const [kind,expected] of handles[row].entries()){
  const marker=get(world.opening_apple_batch_resource(kind),"marker");
  assert.equal(browser.numeric(marker),expected.marker);browser.release(marker);
 }
 assert.deepEqual(Array.from({length:7},(_,lane)=>batch.value(row,lane)),Array.from(material[row]));
}
assert.equal(batch.bind(3),0);
assert.equal(world.opening_apple_batch_resource(0),0);
assert.equal(world.opening_apple_batch_end(),1);
material[0][4]=NaN;
assert.equal(world.opening_apple_batch_begin(resources,numbers),1);
assert.equal(batch.bind(0),0,"reject material before exposing mesh and texture");
assert.equal(world.opening_apple_batch_resource(0),0);
assert.equal(world.opening_apple_batch_end(),0);
for(const handle of [resources,numbers,imports,missing,owner,root])browser.release(handle);
console.log("PASS canonical Apple draw batches select exact meshes, textures, and bounded material values");
