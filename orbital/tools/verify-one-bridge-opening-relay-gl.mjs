import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";
const canonical=new WebAssembly.Module(readFileSync(".wosy/artifacts/relay_parts/dev/main/main"));
const original=new Set(WebAssembly.Module.imports(canonical).filter(x=>x.module==="native_webgl").map(x=>x.name));
const recorded=[];
const target={marker:13},program={marker:18},resources=[target],locations=[];
const gl={getUniformLocation(program,name){return {name};}};
for(const method of ["activeTexture","bindTexture","uniform1i","uniform2fv","uniform4fv","uniform3fv","uniformMatrix3fv",
 "enableVertexAttribArray","vertexAttribPointer","vertexAttribIPointer","drawElements","texImage2D"])
 gl[method]=(...args)=>recorded.push([method,...args.map(value=>ArrayBuffer.isView(value)?Array.from(value):value)]);
const relay={memory:new WebAssembly.Memory({initial:1})};
const encoder=new TextEncoder(),name=encoder.encode("worldBasis");
new Uint8Array(relay.memory.buffer).set(name,32);
new Float32Array(relay.memory.buffer,128,9).set([1,0,0,0,1,0,0,0,-1]);
const document={relay,gl,program,resources,locations,imports:Object.create(null)};
const box=browserPort({document,location:{href:"https://example.test/orbital/"},URL,WebAssembly,TextDecoder,String});
const input=readFileSync(process.argv[2]??".wosy/artifacts/single_browser_world/dev/main/main");
const {instance}=await WebAssembly.instantiate(input,{...box.imports,
 wasi_snapshot_preview1:{proc_exit(code){throw Error("Unexpected WASI exit "+code)}}});
const world=instance.exports;box.attach(world);world.main();
const browser=box.imports.browser,root=browser.root(0),owner=browser.root(18);
const at=world.memory.buffer.byteLength-64;
function get(key){const chars=encoder.encode(key);new Uint8Array(world.memory.buffer).set(chars,at);return browser.get(root,at,chars.length);}
const [imports,module,device,p,items,slots]=["imports","relay","gl","program","resources","locations"].map(get);
assert.equal(world.opening_relay_gl_bind(imports,owner),1);
const port=document.imports.native_webgl;
for(const key of Object.keys(port))assert(original.has(key));
assert(!Object.hasOwn(port,"volume_storage"));assert(!Object.hasOwn(port,"volume_upload"));
assert.equal(Object.keys(port).length,5);
assert.equal(world.opening_relay_gl_begin(module,device,p,items,slots),1);
port.define_uniform(32,name.length,4);
assert.equal(locations.length,5);
assert.deepEqual(locations[4],{name:"worldBasis"});
port.uniform_float_span(4,128,9,9);
port.execute(2,4,1,2,0,0);port.execute(5,0,5,0,0,0);
port.attribute(0,3,5126,0,12,0);port.integer_attribute(3,4,5123,0,0);
port.execute(14,0,4,24,5123,0);
assert.equal(world.opening_relay_gl_finish(),1);
assert(recorded.some(([name,slot,transpose,values])=>name==="uniformMatrix3fv"&&slot.name==="worldBasis"&&
 transpose===false&&values.length===9&&values[8]===-1));
assert.deepEqual(recorded.filter(([x])=>x==="bindTexture"),[["bindTexture",3553,target]]);
assert.deepEqual(recorded.at(-1),["drawElements",4,24,5123,0]);
assert.equal(world.opening_relay_gl_begin(module,device,p,items,slots),1);
port.uniform_float_span(4,129,9,9);assert.equal(world.opening_relay_gl_finish(),0);
for(const handle of [imports,module,device,p,items,slots,owner,root])browser.release(handle);
console.log("PASS canonical ordinary Relay WebGL indexed geometry, attributes, and bounded matrix packets");
