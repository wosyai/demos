import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";
const canonical=new WebAssembly.Module(readFileSync(".wosy/artifacts/relay_parts/dev/main/main"));
const ports=Object.groupBy(WebAssembly.Module.imports(canonical),row=>row.module);
for(const [group,names] of Object.entries({native_asset_spans:["blob_view","integer_lane","typed_view"],
 apple_packed_browser:["input","output"],glb_material_browser:["white_pixel"]}))
 assert.deepEqual(ports[group].map(row=>row.name).sort(),names);
const bytes=readFileSync("assets/apollo-body.glb"), jsonSize=bytes.readUInt32LE(12);
const source=bytes.buffer.slice(bytes.byteOffset,bytes.byteOffset+bytes.byteLength);
const stock=JSON.parse(bytes.subarray(20,20+jsonSize).toString("utf8"));
const document={relay:{memory:new WebAssembly.Memory({initial:1})},stock,source,imports:Object.create(null)};
const box=browserPort({document,location:{href:"https://example.test/orbital/"},URL,WebAssembly,TextDecoder,String,Uint8Array,Blob});
const input=readFileSync(process.argv[2]??".wosy/artifacts/single_browser_world/dev/main/main");
const {instance}=await WebAssembly.instantiate(input,{...box.imports,
 wasi_snapshot_preview1:{proc_exit(code){throw Error("Unexpected WASI exit "+code)}}});
const world=instance.exports;box.attach(world);world.main();
const browser=box.imports.browser,root=browser.root(0),owner=browser.root(18),encoder=new TextEncoder();
const at=world.memory.buffer.byteLength-128;
function get(parent,key){
 const chars=encoder.encode(key);new Uint8Array(world.memory.buffer).set(chars,at);
 return browser.get(parent,at,chars.length);
}
function number(parent,key){const value=get(parent,key);const result=browser.numeric(value);browser.release(value);return result;}
const [relay,asset,metadata,imports]=["relay","source","stock","imports"].map(key=>get(root,key));
assert.equal(world.opening_asset_bind(imports,owner),1);
const {native_asset_spans:span,apple_packed_browser:pack,glb_material_browser:material}=document.imports;
function begin(value=asset){assert.equal(world.opening_asset_begin(value,relay),1);}
begin();span.typed_view(5121,0,12);let result=world.opening_asset_finish();
assert.equal(number(result,"length"),12);
for(let i=0;i<12;i++)assert.equal(number(result,String(i)),bytes[i]);browser.release(result);
begin();span.typed_view(5126,1,12);assert.equal(world.opening_asset_finish(),0);
begin();span.typed_view(5121,bytes.byteLength-1,2);assert.equal(world.opening_asset_finish(),0);
begin();pack.input(32,0,12);pack.output(32,12,5121);result=world.opening_asset_finish();
new Uint8Array(document.relay.memory.buffer,32,12).fill(0);
assert.equal(number(result,"0"),bytes[0],"output must be copied from Relay memory");browser.release(result);
begin(0);new Uint8Array(document.relay.memory.buffer,64,4).fill(255);material.white_pixel(64,4);
result=world.opening_asset_finish();assert.equal(number(result,"3"),255);browser.release(result);
const image=stock.images[0],view=stock.bufferViews[image.bufferView];
const key=encoder.encode("/images/$0/mimeType");new Uint8Array(document.relay.memory.buffer).set(key,128);
assert.equal(world.opening_relay_json_begin(metadata,relay),1);
assert.equal(world.opening_relay_json_read(128,key.length,0,0,0,5),image.mimeType.length);
begin();span.blob_view(28+jsonSize+(view.byteOffset??0),view.byteLength,image.mimeType.length);
result=world.opening_asset_finish();assert.equal(number(result,"size"),view.byteLength);
const type=get(result,"type");assert.equal(browser.length(type),image.mimeType.length);browser.release(type);browser.release(result);
world.opening_relay_json_end();
assert.equal(world.opening_asset_integer_begin(),1);
span.integer_lane(0,stock.skins[0].inverseBindMatrices);
for(const index of stock.skins[0].joints)span.integer_lane(1,index);
result=world.opening_asset_integer_take(1);assert.equal(number(result,"length"),stock.skins[0].joints.length);
assert.equal(number(result,"0"),stock.skins[0].joints[0]);browser.release(result);
world.opening_asset_integer_end();
for(const id of [relay,asset,metadata,imports,root,owner])browser.release(id);
console.log("PASS canonical asset spans, original Apollo texture extents, Apple packed copies, and stock joint indices");
