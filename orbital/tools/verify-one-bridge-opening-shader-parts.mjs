import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";
const href="https://example.test/orbital/";
const box=browserPort({location:{href},URL,fetch,WebAssembly,String});
const file=readFileSync(process.argv[2]??".wosy/artifacts/single_browser_world/dev/main/main");
const {instance}=await WebAssembly.instantiate(file,{...box.imports,
 wasi_snapshot_preview1:{proc_exit(code){throw Error("Unexpected WASI exit "+code)}}});
const world=instance.exports;box.attach(world);world.main();
const abi=box.imports.browser, encoder=new TextEncoder(), decoder=new TextDecoder();
const address=world.memory.buffer.byteLength-256;
function string(value){
 const bytes=encoder.encode(value);new Uint8Array(world.memory.buffer).set(bytes,address);
 return abi.string(address,bytes.length);
}
function read(handle){
 assert.ok(handle>1);
 const length=abi.length(handle);
 assert.equal(abi.encode(handle,address,length),length);
 const value=decoder.decode(new Uint8Array(world.memory.buffer,address,length));
 abi.release(handle);return value;
}
const header=string("#version 300 es\n"), body=string("void main(){}\n");
assert.equal(world.opening_shader_register(7,header),1);
assert.equal(world.opening_shader_register(8,body),1);
assert.equal(world.opening_shader_register(8,body),0);
abi.release(header);abi.release(body);
world.opening_shader_begin_concat();
world.opening_shader_append(7);world.opening_shader_append_empty();world.opening_shader_append(8);
assert.equal(world.opening_shader_concatenate(0),1);
world.opening_shader_begin_concat();world.opening_shader_append(-1);
assert.equal(world.opening_shader_concatenate(1),1);
assert.equal(read(world.opening_shader_take(1)),"#version 300 es\nvoid main(){}\n");
assert.equal(world.opening_shader_take(1),0);
for(const mode of [0,1,2]){
 world.opening_shader_begin_concat();
 if(mode===0)world.opening_shader_append(250);
 if(mode===1)world.opening_shader_begin_concat();
 if(mode===2)for(let i=0;i<65;i++)world.opening_shader_append(7);
 assert.equal(world.opening_shader_concatenate(2),0);
 assert.equal(world.opening_shader_take(2),0);
}
for(const [source,template] of [[10,"// órbita\n{{@1}}:{{@0}}:{{@1}}"],[11,"{{@2}}"],[12,"{{@xyz}}"],[13,"{{@1"]]){
 const handle=string(template);
 assert.equal(world.opening_shader_register(source,handle),1);abi.release(handle);
 world.opening_shader_begin(source);
 world.opening_shader_append(7);world.opening_shader_append(8);
 assert.equal(world.opening_shader_compose(2),source===10?1:0);
 if(source===10)assert.equal(read(world.opening_shader_take(2)),"// órbita\nvoid main(){}\n:#version 300 es\n:void main(){}\n");
 else assert.equal(world.opening_shader_take(2),0);
}
world.opening_shader_clear();
assert.equal(world.opening_shader_take(0),0);
console.log("PASS WOSY opening shader concatenation preserves order and refuses unavailable, nested and oversized transactions");
