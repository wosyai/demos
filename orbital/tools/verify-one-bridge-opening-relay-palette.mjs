import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";
const canonical=new WebAssembly.Module(readFileSync(".wosy/artifacts/relay_parts/dev/main/main"));
assert.deepEqual(WebAssembly.Module.imports(canonical).filter(x=>x.module==="apollo_palette_view").map(x=>x.name).sort(),
 ["banks","skin_packet","source_joint"]);
const relay={memory:new WebAssembly.Memory({initial:1})};
const joints=Array.from({length:119},(_,j)=>Float64Array.from({length:16},(_,lane)=>j-lane/2));
const inverse=Array.from({length:84},(_,j)=>Float64Array.from({length:16},(_,lane)=>j+lane/2));
const order=Int32Array.from({length:84},(_,j)=>118-j);
const output=new Float32Array(1344);
const document={relay,joints,inverse,order,output,imports:Object.create(null),missing:Object.create(null)};
const port=browserPort({document,location:{href:"https://example.test/orbital/"},URL,WebAssembly,TextDecoder,String});
const bytes=readFileSync(process.argv[2]??".wosy/artifacts/single_browser_world/dev/main/main");
const {instance}=await WebAssembly.instantiate(bytes,{...port.imports,
 wasi_snapshot_preview1:{proc_exit(code){throw Error("Unexpected WASI exit "+code)}}});
const world=instance.exports;port.attach(world);world.main();
const browser=port.imports.browser,root=browser.root(0),owner=browser.root(18),encoder=new TextEncoder();
const at=world.memory.buffer.byteLength-64;
function handle(key){
 const name=encoder.encode(key);new Uint8Array(world.memory.buffer).set(name,at);
 return browser.get(root,at,name.length);
}
const [imports,relayHandle,jointHandle,orderHandle,inverseHandle,out,missing]=
 ["imports","relay","joints","order","inverse","output","missing"].map(handle);
assert.equal(world.opening_palette_bind(imports,missing),0);
assert.equal(world.opening_palette_bind(imports,owner),1);
const palette=document.imports.apollo_palette_view;
assert.equal(world.opening_palette_begin(relayHandle,jointHandle,missing,inverseHandle,out),0);
function begin(){assert.equal(world.opening_palette_begin(relayHandle,jointHandle,orderHandle,inverseHandle,out),1);}
begin();palette.banks(0,16384,32768,1344,16);
for(const j of [0,47,83]){
 const worldAt=j*128, inverseAt=16384+j*128;
 palette.source_joint(j,worldAt,inverseAt,16);
 assert.deepEqual(new Float64Array(relay.memory.buffer,worldAt,16),joints[order[j]]);
 assert.deepEqual(new Float64Array(relay.memory.buffer,inverseAt,16),inverse[j]);
}
const rendered=new Float32Array(relay.memory.buffer,32768,1344);
for(let i=0;i<rendered.length;i++)rendered[i]=i/3;
palette.skin_packet(32768,1344);
assert.equal(world.opening_palette_end(),1);
assert.deepEqual(output,rendered);
begin();palette.source_joint(0,1,16384,16);palette.skin_packet(32768,1344);
assert.equal(world.opening_palette_end(),0);
for(const id of [imports,relayHandle,jointHandle,orderHandle,inverseHandle,out,missing,owner,root])browser.release(id);
console.log("PASS canonical Apollo palette validates full typed skeleton, joint order, and skin packet transfers");
