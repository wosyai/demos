import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";
import {pathToFileURL} from "node:url";
const {bindSceneRenderPolicy,nativeWebGLPort}=await import(pathToFileURL(process.argv[2]));
import {bindSceneFixture} from "./fixtures/scene-binding.mjs";
const bindFixture=(...args)=>bindSceneFixture(bindSceneRenderPolicy,...args);
const scene=await bindFixture(await readFile(process.argv[3]));
const events=[];
const gl=new Proxy({}, {get(_,n){
 return (...args)=>{events.push([n,...args]);if(n==="createBuffer")return "element buffer";};
}});
const verts=new Float32Array([12,7,9]),indices=new Uint16Array([0,2,1]);
const registry=["vao","vertices buffer",null,verts,indices];
const bridge=nativeWebGLPort(gl,null,[],registry);
const invoke=(fn,...args)=>scene.withNativePort(bridge,fn,...args);
invoke(scene.bufferTransfer,1,0,0);
assert.deepEqual(events.splice(0),[
 ["bindVertexArray","vao"],["bindBuffer",34962,"vertices buffer"],["bufferData",34962,verts,35044],
 ["createBuffer"],["bindBuffer",34963,"element buffer"],["bufferData",34963,indices,35044],
]);
assert.equal(registry[2],"element buffer");
invoke(scene.bufferTransfer,1,0,0);
assert.equal(events.splice(0).some(([name])=>name==="createBuffer"),false);
invoke(scene.bufferTransfer,2,37,21);
assert.deepEqual(events.splice(0),[
 ["bindVertexArray","vao"],["bindBuffer",34962,"vertices buffer"],["bufferSubData",34962,37*32,verts],
 ["bindBuffer",34963,"element buffer"],["bufferSubData",34963,21*2,indices]
]);
invoke(scene.bufferTransfer,0,0,0);
assert.deepEqual(events.splice(0),[]);
invoke(scene.mainViewport,401,891);invoke(scene.mainDepth);
assert.deepEqual(events.splice(0),[["viewport",0,0,401,891],["clear",256],["enable",2929]]);
registry[3]=null;
assert.throws(()=>invoke(scene.bufferTransfer,2,0,0),/Invalid native WebGL opcode or slot/);
assert(!events.some(([name])=>name==="bufferSubData"));
console.log("WOSY-owned full store, retained browser handle, subrange byte offsets, sized viewport, depth state and invalid synchronous data guard pass");
