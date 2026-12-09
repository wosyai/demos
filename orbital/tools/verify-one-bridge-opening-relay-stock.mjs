import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {createHash} from "node:crypto";
import {browserPort} from "../platform/browser.mjs";
const canonical=new WebAssembly.Module(readFileSync(".wosy/artifacts/relay_parts/dev/main/main"));
assert.deepEqual(WebAssembly.Module.imports(canonical).filter(x=>x.module==="apollo_asset_buffer").map(x=>x.name).sort(),
 ["covered","hash_byte","joint","keep","latin","triangle_index","vertex","weight","word"]);
const bytes=readFileSync("assets/apollo-body.glb"), hash=createHash("sha256").update(bytes).digest();
assert.equal(hash.toString("hex"),"eb11bcc9a7c4817035dddc5cb6f85e979e4ea2cce9f283761e03f6a6012c79c1");
const stock={binary:bytes.buffer.slice(bytes.byteOffset,bytes.byteOffset+bytes.byteLength),hash,
 label:"LeftArmUpper",joints:new Uint16Array([2,1,0]),armClasses:new Uint8Array([0,0,1]),
 weights:new Float32Array([0.625,0.25,0.125]),triangles:new Uint16Array([0,1,2]),
 coverage:new Uint8Array(3),kept:new Uint16Array(3)};
const document={stock,imports:Object.create(null)};
const box=browserPort({document,location:{href:"https://example.test/orbital/"},URL,WebAssembly,TextDecoder,String,DataView});
const input=readFileSync(process.argv[2]??".wosy/artifacts/single_browser_world/dev/main/main");
const {instance}=await WebAssembly.instantiate(input,{...box.imports,
 wasi_snapshot_preview1:{proc_exit(code){throw Error("Unexpected WASI exit "+code)}}});
const world=instance.exports;box.attach(world);world.main();
const browser=box.imports.browser,root=browser.root(0),owner=browser.root(18),encoder=new TextEncoder();
const at=world.memory.buffer.byteLength-64;
function get(key){const chars=encoder.encode(key);new Uint8Array(world.memory.buffer).set(chars,at);return browser.get(root,at,chars.length);}
const imports=get("imports"), context=get("stock");
assert.equal(world.opening_stock_bind(imports,owner),1);
assert.equal(world.opening_stock_begin(context),1);
const fields=document.imports.apollo_asset_buffer;
assert.equal(fields.word(0),bytes.readInt32LE(0));
assert.deepEqual(Array.from({length:32},(_,i)=>fields.hash_byte(i)),Array.from(hash));
assert.equal(fields.latin(4),stock.label.charCodeAt(4));
assert.equal(fields.joint(0),1);
assert.equal(fields.joint(1),0);
assert.equal(fields.weight(0),0.625);
assert.equal(fields.triangle_index(2),2);
fields.vertex(0,1);assert.equal(fields.covered(0),1);
fields.keep(0,1,2);assert.equal(world.opening_stock_end(),3);
assert.deepEqual(Array.from(stock.kept),[0,1,2]);
assert.equal(world.opening_stock_begin(context),1);
assert.equal(fields.word(bytes.length-1),-1);
assert.equal(world.opening_stock_end(),-1);
for(const id of [imports,context,owner,root])browser.release(id);
console.log("PASS original Apollo GLB identity and canonical typed sleeve/asset records");
