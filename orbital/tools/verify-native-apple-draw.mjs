import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";
import {pathToFileURL} from "node:url";
const {nativeWebGLDispatch,nativeWebGLPort}=await import(pathToFileURL(process.argv[2]));
const module=await WebAssembly.compile(await readFile(process.argv[3]));
const deps={};
const active=nativeWebGLDispatch();
Object.assign(deps,active.imports);
for(const signature of WebAssembly.Module.imports(module)){
 if(signature.module==="native_webgl")continue;
 (deps[signature.module]??={})[signature.name]=()=>0;
}
const {exports:e}=await WebAssembly.instantiate(module,deps);
active.attach(e.memory); e._start();
const events=[],gl=new Proxy({TEXTURE0:33984,TEXTURE_2D:3553},{
 get(target,name){return name in target?target[name]:(...args)=>{
  events.push([name,...args]);return name==="getUniformLocation"?args[1]:undefined;
 };}
});
const matrix=new Float32Array([1,0,0,0,1,0,0,0,1]);
const port=nativeWebGLPort(gl,"p",[],["vao","texture",matrix]);
const run=(fn,...args)=>active.withNativePort(port,fn,...args);
run(e.apple_draw_locations);
assert.deepEqual(events.splice(0).map(event=>event[2]),["depthClip","center","rigid","reachable","worldBasis","spin","sun","map","shade","painted"]);
for(const rigid of [0,1]){
 run(e.apple_draw_frame,rigid,1,0.98,0.004,1,2,3,0,0,1,0.7,0.3);
 const actual=events.splice(0);
 assert.deepEqual(actual,[
  ["uniform2fv","depthClip",[0.98,0.004]],["uniform3fv","center",[1,2,3]],["uniform1i","rigid",rigid],["uniform1i","reachable",1],
  rigid?["uniformMatrix3fv","worldBasis",false,matrix]:["uniform2fv","spin",[0.7,0.3]],
  ["uniform3fv","sun",[0,0,1]],["uniform1i","map",5]
 ]);
}
run(e.apple_draw_part,1,24,5123,0.3,0.2,0.1,1);
assert.deepEqual(events.splice(0),[
 ["uniform4fv","shade",[0.3,0.2,0.1,1]],["uniform1i","painted",1],
 ["activeTexture",33989],["bindTexture",3553,"texture"],["bindVertexArray","vao"],["drawElements",4,24,5123,0],
]);
console.log("Actual WOSY apple GL uniform, exact clipping, held matrix vs free spin, texture and indexed draw order pass");
