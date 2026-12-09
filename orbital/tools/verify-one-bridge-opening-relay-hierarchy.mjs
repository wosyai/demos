import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";
const canonical=new WebAssembly.Module(readFileSync(".wosy/artifacts/relay_parts/dev/main/main"));
assert.deepEqual(WebAssembly.Module.imports(canonical).filter(x=>x.module==="apollo_hierarchy_input").map(x=>x.name).sort(),
 ["matrix","publish","read","write"]);
const relay={memory:new WebAssembly.Memory({initial:1})};
const columns=Array.from({length:5},()=>new Int32Array(2));
const worldBank=[new Float64Array(16),new Float64Array(16)];
const authored=Float64Array.from({length:16},(_,lane)=>lane===0||lane===5||lane===10||lane===15?1:lane/17);
const matrices=[[authored],worldBank,[authored.slice(),authored.slice()]];
const document={relay,columns,matrices,imports:Object.create(null),missing:Object.create(null)};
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
const [imports,relayHandle,columnHandle,banks,missing]=["imports","relay","columns","matrices","missing"].map(handle);
assert.equal(world.opening_hierarchy_bind(imports,missing),0);
assert.equal(world.opening_hierarchy_bind(imports,owner),1);
const table=document.imports.apollo_hierarchy_input;
assert.equal(world.opening_hierarchy_begin(missing,columnHandle,banks),0);
assert.equal(world.opening_hierarchy_begin(relayHandle,columnHandle,banks),1);
assert.equal(world.opening_hierarchy_begin(relayHandle,columnHandle,banks),0);
table.write(2,1,-1);assert.equal(table.read(2,1),-1);assert.equal(columns[2][1],-1);
const inMemory=new Float64Array(relay.memory.buffer,1024,16);
table.matrix(0,0,1024);assert.deepEqual(inMemory,authored);
inMemory[12]=-17.25;
table.publish(1,1,1024);assert.deepEqual(worldBank[1],inMemory);
assert.equal(world.opening_hierarchy_end(),1);
assert.equal(world.opening_hierarchy_begin(relayHandle,columnHandle,banks),1);
table.matrix(0,0,7);table.publish(1,0,relay.memory.buffer.byteLength-64);
assert.equal(table.read(0,99),-1);
assert.deepEqual(worldBank[0],new Float64Array(16));
assert.equal(world.opening_hierarchy_end(),0);
const fixtureImports=Object.create(null);
for(const {module,name,kind} of WebAssembly.Module.imports(canonical)){
 assert.equal(kind,"function");
 (fixtureImports[module]??=Object.create(null))[name]=module==="apollo_hierarchy_input"?table[name]:
  (..._fields)=>{throw Error(`Unexpected non-hierarchy import in isolated fixture: ${module}.${name}`);};
}
const scene=new WebAssembly.Instance(canonical,fixtureImports).exports;
document.scene=scene;
document.sceneColumns=[
 new Int32Array([-1,-1]),new Int32Array(2),new Int32Array(2),new Int32Array(2),new Int32Array(2),
 new Int32Array([0]),new Int32Array([1]),new Int32Array([0,1,1]),new Int32Array([1]),
];
const identity=Float64Array.from({length:16},(_,i)=>i%5===0?1:0);
const rootLocal=identity.slice(), childLocal=identity.slice();
rootLocal[12]=2;childLocal[13]=3;
const resulting=[new Float64Array(16),new Float64Array(16)];
document.sceneMatrices=[[identity],resulting,[rootLocal,childLocal]];
const [sceneHandle,sceneColumns,sceneMatrices]=["scene","sceneColumns","sceneMatrices"].map(handle);
assert.equal(world.opening_hierarchy_begin(sceneHandle,sceneColumns,sceneMatrices),1);
assert.equal(scene.apollo_hierarchy_columns(),5);
assert.equal(scene.apollo_hierarchy_prepare(2,1,1),2);
scene.apollo_hierarchy_apply(2);
assert.deepEqual(Array.from(resulting[1].slice(12,15)),[2,3,0]);
assert.equal(world.opening_hierarchy_end(),1);
for(const id of [sceneHandle,sceneColumns,sceneMatrices])browser.release(id);
for(const id of [imports,relayHandle,columnHandle,banks,missing,owner,root])browser.release(id);
console.log("PASS canonical Apollo hierarchy typed transfers and rejected invalid lanes/spans");
