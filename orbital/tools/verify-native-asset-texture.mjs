import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";
import {pathToFileURL} from "node:url";
const {nativeWebGLDispatch,nativeResourceTransfer}=await import(pathToFileURL(process.argv[2]));
const wasm=await WebAssembly.compile(await readFile(process.argv[3]));
const dispatch=nativeWebGLDispatch(),imports={...dispatch.imports};
for(const {module,name} of WebAssembly.Module.imports(wasm))if(!(module in imports)||module!=="native_webgl"){
 (imports[module]??={})[name]=()=>0;
}
const {exports:e}=await WebAssembly.instantiate(wasm,imports);
dispatch.attach(e.memory);e._start();
const calls=[];
const gl=new Proxy({TEXTURE0:33984,TEXTURE_2D:3553,UNSIGNED_BYTE:5121},{
 get(target,name){return name in target?target[name]:(...args)=>{calls.push([name,...args]);};}
});
const call=(texture,data,produce,...args)=>nativeResourceTransfer(gl,dispatch.withNativePort,texture,data,produce,...args);
const image={mockImage:52},white=new Uint8Array([255,255,255,255]);
call(null,null,e.asset_texture_begin,0);call("stock tex",image,e.asset_texture_image,0);
assert.deepEqual(calls.splice(0),[
 ["activeTexture",33992],["bindTexture",3553,"stock tex"],["texImage2D",3553,0,35907,6408,5121,image],
 ["texParameteri",3553,10241,9987],["generateMipmap",3553],
]);
call(null,null,e.asset_texture_begin,1);call("untextured",white,e.asset_untextured_texel);
call("apple",image,e.asset_texture_image,1);
assert.deepEqual(calls.splice(0),[
 ["activeTexture",33989],["bindTexture",3553,"untextured"],["texImage2D",3553,0,32856,1,1,0,6408,5121,white],["texParameteri",3553,10241,9729],
 ["bindTexture",3553,"apple"],["texImage2D",3553,0,32856,6408,5121,image],["generateMipmap",3553],["texParameteri",3553,10241,9987],
]);
assert.throws(()=>call("bad",null,e.asset_texture_image,0),/Invalid native WebGL opcode or slot/);
assert(!calls.some(([name])=>name==="texImage2D"));
console.log("Native texture port: WOSY-authored stock sRGB, decoded prop image and intentional untextured texel exact commands");
calls.length=0;
let source=new Float32Array([1,2,3]),indices=new Uint16Array([0,2,1]),jointIds=new Uint8Array([3,4,5]);
call("vao",null,e.asset_mesh_begin);
call("positions",source,e.asset_mesh_attribute,0,3,5126,0);
call("joint ids",jointIds,e.asset_mesh_attribute,3,1,5121,1);
call("index buffer",indices,e.asset_mesh_elements);
assert.deepEqual(calls.splice(0),[
 ["bindVertexArray","vao"],["bindBuffer",34962,"positions"],["bufferData",34962,source,35044],
 ["enableVertexAttribArray",0],["vertexAttribPointer",0,3,5126,false,0,0],
 ["bindBuffer",34962,"joint ids"],["bufferData",34962,jointIds,35044],
 ["enableVertexAttribArray",3],["vertexAttribIPointer",3,1,5121,0,0],
 ["bindBuffer",34963,"index buffer"],["bufferData",34963,indices,35044],
]);
console.log("Stock/prop geometry binding route shares native primitives with independent integer/float preparation");
