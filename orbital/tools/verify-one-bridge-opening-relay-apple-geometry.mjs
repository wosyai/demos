import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";
const canonical=new WebAssembly.Module(readFileSync(".wosy/artifacts/relay_parts/dev/main/main"));
assert.deepEqual(WebAssembly.Module.imports(canonical).filter(x=>x.module==="apple_asset_buffer").map(x=>x.name).sort(),
 ["position_words","read","triangle_index","write"]);
const glb=readFileSync("assets/art/kenney-apple.glb"), jsonSize=glb.readUInt32LE(12), bin=28+jsonSize;
const doc=JSON.parse(glb.subarray(20,20+jsonSize).toString("utf8")), first=doc.meshes[0].primitives[0];
function sample(id,width,element,read) {
 const accessor=doc.accessors[id], view=doc.bufferViews[accessor.bufferView];
 const from=bin+(view.byteOffset??0)+(accessor.byteOffset??0), stride=view.byteStride??element*width;
 return Array.from({length:accessor.count*width},(_,lane)=>glb[read](from+Math.floor(lane/width)*stride+(lane%width)*element));
}
const pos=Float32Array.from(sample(first.attributes.POSITION,3,4,"readFloatLE"));
const indexType=doc.accessors[first.indices].componentType;
const readers={5121:[1,"readUInt8"],5123:[2,"readUInt16LE"],5125:[4,"readUInt32LE"]};
const index=Uint32Array.from(sample(first.indices,1,...readers[indexType]));
const document={parts:[{pos}],index,imports:Object.create(null)};
const box=browserPort({document,location:{href:"https://example.test/orbital/"},URL,WebAssembly,TextDecoder});
const input=readFileSync(process.argv[2]??".wosy/artifacts/single_browser_world/dev/main/main");
const {instance}=await WebAssembly.instantiate(input,{...box.imports,
 wasi_snapshot_preview1:{proc_exit(code){throw Error("Unexpected WASI exit "+code)}}});
const world=instance.exports;box.attach(world);world.main();
const browser=box.imports.browser,root=browser.root(0),owner=browser.root(18),encoder=new TextEncoder();
const at=world.memory.buffer.byteLength-64;
function get(key){const name=encoder.encode(key);new Uint8Array(world.memory.buffer).set(name,at);return browser.get(root,at,name.length);}
const [imports,parts,indices]=["imports","parts","index"].map(get);
assert.equal(world.opening_apple_geometry_bind(imports,owner),1);
const geometry=document.imports.apple_asset_buffer;
assert.equal(world.opening_apple_geometry_begin(parts,indices),1);
assert.equal(geometry.position_words(0),pos.length);
assert.equal(geometry.triangle_index(1),index[1]);
assert.equal(geometry.read(0,1,2),pos[5]);
geometry.write(0,1,1.25,-2.5,3.75);
assert.deepEqual(Array.from(pos.subarray(3,6)),[1.25,-2.5,3.75]);
assert.equal(world.opening_apple_geometry_end(),1);
assert.equal(world.opening_apple_geometry_begin(parts,indices),1);
assert(Number.isNaN(geometry.read(0,-1,0)));
assert.equal(geometry.triangle_index(index.length),-1);
assert.equal(world.opening_apple_geometry_end(),0);
for(const id of [imports,parts,indices,owner,root])browser.release(id);
console.log("PASS actual Apple asset and canonical Relay geometry imports use bounded WOSY positions and indices");
