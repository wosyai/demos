import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";
import {pathToFileURL} from "node:url";
const {nativeWebGLDispatch,nativeMeshStorage}=await import(pathToFileURL(process.argv[2]));
const wasm=await WebAssembly.compile(await readFile(process.argv[3]));
const port=nativeWebGLDispatch(),imports={...port.imports};
for(const {module,name} of WebAssembly.Module.imports(wasm))if(!(module in port.imports))(imports[module]??={})[name]=()=>0;
const {exports:e}=await WebAssembly.instantiate(wasm,imports);port.attach(e.memory);e._start();
let next=0;
const activated=[];
const gl=new Proxy({}, {get(_,name){return (...args)=>{
 if(name.startsWith("create"))return ++next;
 activated.push([name,...args]);
};}});
const elements=new Uint16Array([0,2,1]),vertices=new Float32Array([1,2,3]),joints=new Uint8Array([1,1,2]);
assert.equal(nativeMeshStorage(gl,[elements,vertices,joints],port.withNativePort,e.suit_geometry_upload),1);
assert.deepEqual(activated.splice(0),[
 ["bindVertexArray",1],["bindBuffer",34963,2],["bufferData",34963,elements,35044],
 ["bindBuffer",34962,3],["bufferData",34962,vertices,35044],["bindBuffer",34962,4],["bufferData",34962,joints,35044],
 ["bindBuffer",34962,3],["enableVertexAttribArray",0],["vertexAttribPointer",0,3,5126,false,40,0],
 ["bindBuffer",34962,3],["enableVertexAttribArray",1],["vertexAttribPointer",1,3,5126,false,40,12],
 ["bindBuffer",34962,3],["enableVertexAttribArray",5],["vertexAttribPointer",5,4,5126,false,40,24],
 ["bindBuffer",34962,4],["enableVertexAttribArray",3],["vertexAttribIPointer",3,1,5121,1,0],
]);
assert.equal(nativeMeshStorage(gl,[vertices],port.withNativePort,e.suit_jet_upload),5);
assert.deepEqual(activated.splice(0),[
 ["bindVertexArray",5],["bindBuffer",34962,6],["bufferData",34962,vertices,35044],
 ["enableVertexAttribArray",0],["vertexAttribPointer",0,3,5126,false,20,0],
 ["enableVertexAttribArray",2],["vertexAttribPointer",2,2,5126,false,20,12],
]);
assert.throws(()=>port.imports.native_webgl.integer_attribute(0,1,5121,0,0),/outside a submission/);
console.log("Actual WOSY procedural suit and jet uploads control native element streams and float/integer attribute formats");
