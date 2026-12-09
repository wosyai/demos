import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";
const authored=new WebAssembly.Module(readFileSync(".wosy/artifacts/relay_parts/dev/main/main"));
assert.deepEqual(WebAssembly.Module.imports(authored).filter(row=>row.module==="native_json_fields").map(row=>row.name),["read"]);
const rig=readFileSync("assets/apollo-body.glb");
const stock=JSON.parse(rig.subarray(20,20+rig.readUInt32LE(12)).toString("utf8"));
const fixture={"own":{"x/y":{"u~v":"mão"}}, slots:[true,false,null,4], digits:{"00":17}};
const memory=new WebAssembly.Memory({initial:1});
const document={memory:{memory},stock,fixture,imports:Object.create(null),missing:Object.create(null)};
const port=browserPort({document,location:{href:"https://example.test/orbital/"},URL,WebAssembly,TextDecoder,String});
const binary=readFileSync(process.argv[2]??".wosy/artifacts/single_browser_world/dev/main/main");
const {instance}=await WebAssembly.instantiate(binary,{...port.imports,
 wasi_snapshot_preview1:{proc_exit(code){throw Error("Unexpected WASI exit "+code)}}});
const world=instance.exports;port.attach(world);world.main();
const browser=port.imports.browser,root=browser.root(0), owner=browser.root(18), encoder=new TextEncoder();
const hostAt=world.memory.buffer.byteLength-64;
function handle(key){
 const bytes=encoder.encode(key);new Uint8Array(world.memory.buffer).set(bytes,hostAt);
 return browser.get(root,hostAt,bytes.length);
}
const [imports,stockHandle,fixtureHandle,source,missing]=["imports","stock","fixture","memory","missing"].map(handle);
assert.equal(world.opening_relay_json_bind(imports,missing),0);
assert.equal(world.opening_relay_json_bind(imports,owner),1);
const reader=document.imports.native_json_fields.read;
function read(key,op,i=0,j=0,k=0){
 const bytes=encoder.encode(key);new Uint8Array(memory.buffer).set(bytes,16);
 return reader(16,bytes.length,i,j,k,op);
}
assert.equal(read("/scene",1),-3);
assert.equal(world.opening_relay_json_begin(stockHandle,source),1);
assert.equal(world.opening_relay_json_begin(fixtureHandle,source),0);
assert.equal(read("/skins/$0/joints",2),stock.skins[0].joints.length);
assert.equal(read("/scenes/$0/nodes/$1",7),stock.scenes[0].nodes[0]);
assert.equal(read("/accessors/$0/count",1),stock.accessors[0].count);
assert.equal(read("/nodes/$0/name",5),stock.nodes[0].name.length);
assert.equal(world.opening_relay_json_unit(0),stock.nodes[0].name.charCodeAt(0));
world.opening_relay_json_end();
assert.equal(world.opening_relay_json_begin(fixtureHandle,source),1);
assert.equal(read("/slots/$0",6,0),1);
assert.equal(read("/slots/$1",6,0,1),0);
assert.equal(read("/slots/$2",0,0,0,2),3);
assert.equal(read("/slots/3",0),1);
assert.equal(read("/slots/03",0),0);
assert.equal(read("/digits/00",7),17);
assert.equal(read("/slots/length",0),0);
assert.equal(read("/toString",0),0);
assert.equal(read("/own/x~1y/u~0v",5),3);
assert.equal(world.opening_relay_json_unit(1),"ã".charCodeAt(0));
assert.equal(read("/own/x~4y",0),0);
assert.equal(reader(memory.buffer.byteLength-1,2,0,0,0,0),0);
world.opening_relay_json_end();
for(const id of [imports,stockHandle,fixtureHandle,source,missing,owner,root])browser.release(id);
console.log("PASS canonical Relay JSON observer against original Apollo metadata, typed own values, paths, and bounds");
