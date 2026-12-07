import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";
import {pathToFileURL} from "node:url";
const {nativeWebGLDispatch,nativeWebGLPort}=await import(pathToFileURL(process.argv[2]));
const module=await WebAssembly.compile(await readFile(process.argv[3]));
const native=nativeWebGLDispatch(),links={...native.imports};
for(const entry of WebAssembly.Module.imports(module)){
 if(entry.module==="native_webgl")continue;
 (links[entry.module]??={})[entry.name]=()=>0;
}
let batchInput,batchHandles;
const bindBatchMesh=index=>{
 const row=batchInput[index];[batchHandles[0],batchHandles[1],batchHandles[3],batchHandles[4]]=row.handles;
};
links.suit_mesh_view={
 integer:(i,lane)=>batchInput[i].values[lane],
 range:(i,slot,lane)=>batchInput[i].ranges?.[slot]?.[lane]??(lane?0:-1),
 color:(i,lane)=>batchInput[i].rgba[lane],
 bind:bindBatchMesh,
};
const paletteFacts=new Float32Array(96);
const reads=[];
links.native_suit_palette={read(i){reads.push(i);return paletteFacts[i];}};
const {exports:e}=await WebAssembly.instantiate(module,links);
native.attach(e.memory);e._start();
const calls=[];let cull=false;
const gl=new Proxy({TEXTURE0:33984,TEXTURE_2D:3553,CULL_FACE:2884}, {get(target,name){if(name in target)return target[name];return (...args)=>{
 calls.push([name,...args]);
 if(name==="getUniformLocation")return args[1];
 if(name==="getUniformBlockIndex")return 6;
 if(name==="isEnabled")return cull;
 if(name==="enable"&&args[0]===2884)cull=true;
 if(name==="disable"&&args[0]===2884)cull=false;
 return undefined;
};}});
for(const stock of [0,1]){
 const port=nativeWebGLPort(gl,"avatar program",[],["visor vao","visor index",null]);
 const run=(fn,...args)=>native.withNativePort(port,fn,...args);
 run(e.suit_view_locations,stock);
 assert.deepEqual(calls.splice(0).map(c=>c[2]),["eye","basis","optics","roll","depthClip","sunDirection","activeGrip","baked","plume","interiorOptic","baseColor","mapped","pressureFabric","helmetInteriorPart","albedo","firstPerson","stockEyeSeat","helmetForward","stockVisorCenter","leftPressureGlove","rightPressureGlove",...(stock?["stationSun","sunMap","detailedShadow","earthLighting"]:[])]);
 for(const station of [0,1])for(const earth of [0,1])for(const mode of [0,2]){
  run(e.suit_view_submit,mode,stock,station,1,earth,1,2,3,0,0,4,5,0.4,0.6,0.97,0.001,0,0,1,0.25,0.75,0.6,0.8,1,2);
  assert.deepEqual(calls.splice(0),[
   ["useProgram","avatar program"],["uniform3fv","eye",[1,2,3]],
   ["uniform2f","activeGrip",mode?0.25:0,mode?0.75:0],
   ...(stock?[["uniform1i","sunMap",2],["uniform1i","stationSun",station],
    ...(station?[["uniform1i","detailedShadow",1],["uniform4fv","earthLighting",earth?[0.6,0.8,1,2]:[0,0,0,0]]]:[])]:[]),
   ["uniform4f","basis",1,0,1,0],["uniform2fv","depthClip",[0.97,0.001]],
   ["uniform2fv","optics",[4,5]],["uniform2fv","roll",[0.4,0.6]],["uniform3fv","sunDirection",[0,0,1]],
  ]);
 }
}
const port=nativeWebGLPort(gl,"avatar program",[],["visor vao","visor index",null]);
const lens=(fn,...args)=>native.withNativePort(port,fn,...args);
lens(e.suit_view_locations,1);calls.length=0;
lens(e.suit_view_lens,0,0,0,0,0,0,0);
assert.deepEqual(calls.splice(0),[]);
lens(e.suit_view_lens,1,45,5123,0.13,0.2,0.31,0.4);
assert.deepEqual(calls.splice(0),[
 ["useProgram","avatar program"],["uniform1i","baked",0],["uniform1f","plume",0],
 ["depthMask",false],["enable",3042],["blendFunc",770,771],["bindVertexArray","visor vao"],
 ["bindBuffer",34963,"visor index"],["uniform1i","interiorOptic",1],["uniform4fv","baseColor",[0.13,0.2,0.31,0.4]],
 ["drawElements",4,45,5123,0],["disable",3042],["depthMask",true],["uniform1i","interiorOptic",0],["bindVertexArray",null],
]);
console.log("16 actual WOSY suit camera/light/grip combinations and hidden/visible interior visor, original WebGL command order");

const meshPort=nativeWebGLPort(gl,"avatar program",[],["body vao","material texture",null,"near subset","full mesh"]);
const render=(fn,...args)=>native.withNativePort(meshPort,fn,...args);
render(e.suit_view_locations,1);calls.length=0;
render(e.suit_mesh_epoch,0,0);
assert.deepEqual(calls.splice(0),[["uniform1i","pressureFabric",0]]);
const first=render(e.suit_mesh_submit,0,0,30,0,1,0,120,33,60,-1,0,5125,0.1,0.2,0.3,0.4);
assert.equal(first,3);
assert.deepEqual(calls.splice(0),[
 ["uniform1i","helmetInteriorPart",1],["uniform1i","pressureFabric",1],["bindVertexArray","body vao"],
 ["bindTexture",3553,"material texture"],["uniform1i","mapped",1],["uniform1i","baked",0],
 ["uniform4fv","baseColor",[0.1,0.2,0.3,0.4]],["bindBuffer",34963,"near subset"],["drawElements",4,33,5125,0],
]);
const repeat=render(e.suit_mesh_submit,first,0,30,0,0,0,120,33,60,-1,0,5123,1,1,1,1);
assert.equal(repeat,first);
assert.deepEqual(calls.splice(0),[
 ["bindVertexArray","body vao"],["uniform1i","mapped",0],["uniform1i","baked",0],
 ["uniform4fv","baseColor",[1,1,1,1]],["bindBuffer",34963,"near subset"],["drawElements",4,33,5123,0],
]);
render(e.suit_mesh_epoch,1,repeat);
assert.deepEqual(calls.splice(0),[["uniform1i","helmetInteriorPart",0]]);
const baked=[1,120,33,60,6,21];
const bakedCount=e.suit_baked_span(0,...baked),bakedOffset=e.suit_baked_bytes(...baked);
assert.equal(render(e.suit_mesh_submit,0,2,2,1,0,...baked,0,0,0,0,0),0);
assert.deepEqual(calls.splice(0),[
 ["bindVertexArray","body vao"],["uniform1i","mapped",0],["uniform1i","baked",1],
 ["vertexAttrib4f",4,1,0,0,0],["isEnabled",2884],["enable",2884],
 ["drawElements",4,bakedCount,5123,bakedOffset],["disable",2884],
]);
assert.equal(cull,false);
cull=true;
render(e.suit_mesh_submit,0,2,2,1,0,...baked,0,0,0,0,0);
assert.equal(cull,true);
assert(!calls.some(([name])=>name==="enable"||name==="disable"));
console.log("Native suit mesh: exact material switches, near elements, subrange bytes and temporary culling restore");

calls.length=0;
const sample=new Float32Array([9,8,7,6]);
const paletteHandles=[null,null,null,null,null,"palette buffer",sample];
const gpu=nativeWebGLPort(gl,"avatar program",[],paletteHandles);
const palette=(fn,...args)=>native.withNativePort(gpu,fn,...args);
palette(e.suit_palette_prepare,5696);
assert.deepEqual(calls.splice(0),[
 ["getUniformBlockIndex","avatar program","ApolloJoints"],["uniformBlockBinding","avatar program",6,3],
 ["bindBuffer",35345,"palette buffer"],["bufferData",35345,5696,35048],
]);
palette(e.suit_palette_update);
assert.deepEqual(calls.splice(0),[
 ["bindBuffer",35345,"palette buffer"],["bufferSubData",35345,0,sample],
 ["bindBufferBase",35345,3,"palette buffer"],["activeTexture",33992],
]);
paletteHandles[6]={not:"native bytes"};
assert.throws(()=>palette(e.suit_palette_update),/Invalid native WebGL opcode or slot/);
assert(!calls.some(([name])=>name==="bufferSubData"));
console.log("WOSY owns palette group, byte extent, buffer update, binding and texture unit; no retained view");

calls.length=0;
const left=new Uint32Array([123,456,17]),right=new Uint32Array([19,357,85]);
const view=nativeWebGLPort(gl,"avatar program",[],["plume vao",null,null,null,null,null,null,left,right]);
const phase=(fn,...args)=>native.withNativePort(view,fn,...args);
phase(e.suit_view_locations,1);calls.length=0;
phase(e.suit_glove_submit);
assert.deepEqual(calls.splice(0),[
 ["useProgram","avatar program"],["uniform3uiv","leftPressureGlove",left],["uniform3uiv","rightPressureGlove",right],
]);
assert.equal(phase(e.suit_frame_shader,0,1),0);
assert.equal(phase(e.suit_frame_shader,1,1),1);
phase(e.suit_helmet_shader,0,0,1,1,2,3);
assert.deepEqual(calls.splice(0),[
 ["uniform1i","albedo",8],["uniform1f","plume",0],["uniform1i","firstPerson",1],["uniform1i","stockEyeSeat",1],
 ["uniform1i","interiorOptic",0],["uniform1i","helmetInteriorPart",0],
 ["uniform3fv","helmetForward",[0,0,1]],["uniform3fv","stockVisorCenter",[1,2,3]],
]);
paletteFacts.set([2,0,0,0,0,3,0,0,0,0,4,0,1,2,3,1],80);
phase(e.suit_helmet_pass,1,0,0,1);
assert.deepEqual(calls.splice(0),[["uniform1i","stockEyeSeat",1],["uniform1i","interiorOptic",0],
 ["uniform1i","helmetInteriorPart",0],["uniform3fv","helmetForward",[0,0,1]],
 ["uniform3fv","stockVisorCenter",[1+2*.215,2+3*1.675,3]]]);
assert.deepEqual(reads.splice(0).sort((a,b)=>a-b),[80,81,82,84,85,86,88,89,90,92,93,94]);
phase(e.suit_helmet_pass,2,0,0,1);
assert.deepEqual(reads,[]);
assert.deepEqual(calls.splice(0),[["uniform1i","stockEyeSeat",0],["uniform1i","interiorOptic",0],["uniform1i","helmetInteriorPart",0]]);
assert.equal(phase(e.suit_plume_shader,0,0.03),0);
assert.deepEqual(calls.splice(0),[]);
assert.equal(phase(e.suit_plume_shader,0,0.042),1);
phase(e.suit_plume_draw,87,12);phase(e.suit_plume_shader,1,0);phase(e.suit_plume_shader,2,0);
assert.deepEqual(calls.splice(0),[
 ["depthMask",false],["enable",3042],["blendFunc",770,1],["uniform1f","plume",0.042],["uniform1i","baked",0],["vertexAttrib4f",4,1,0,0,0],
 ["bindVertexArray","plume vao"],["vertexAttribI4ui",3,87,0,0,0],["drawArrays",4,0,12],
 ["disable",3042],["depthMask",true],["bindVertexArray",null],["vertexAttrib4f",3,0,0,0,1],
]);
console.log("Native pressure masks, WOSY visor visibility and focus pose, conditional additive jet draw, and restored graphics modes pass");

for(const strength of [0,.03,.042,.3]) {
 if(phase(e.suit_plume_shader,0,strength)){
  for(const joint of [87,88])phase(e.suit_plume_draw,joint,12);
  phase(e.suit_plume_shader,1,0);
 }
 phase(e.suit_plume_shader,2,0);
 const expected=calls.splice(0);
 phase(e.suit_plume_pass,strength,12);
 assert.deepEqual(calls.splice(0),expected);
}
console.log("PASS WOSY plume pass owns nozzle sequence, emission threshold and blend cleanup");

const nativeMeshRows=[
 {values:[1,4,0,0,1,120,30,0,5125],rgba:[.2,.3,.4,.5],handles:["fabric","fabric tex",null,"fabric elements"]},
 {values:[1,8,0,0,0,90,0,0,5123],rgba:[1,1,1,.5],handles:["lens",null,null,"lens elements"]},
 {values:[0,0,1,1,0,60,18,6,5123],rgba:[0,0,0,0],ranges:[[1,7],[2,8],[3,9],[4,10]],handles:["shell",null,"near","far"]},
 {values:[1,16,0,0,0,120,0,0,5123],rgba:[1,.5,.3,1],handles:["helmet",null,null,"helmet elements"]},
 {values:[1,8,0,0,0,21,0,0,5123],rgba:[1,1,1,.5],handles:["last lens",null,null,"last lens elements"]}
];
batchInput=nativeMeshRows;batchHandles=new Array(9).fill(null);
const batchPort=nativeWebGLPort(gl,"batch avatar",[],batchHandles);
const avatar=(fn,...args)=>native.withNativePort(batchPort,fn,...args);
avatar(e.suit_view_locations,1);calls.length=0;
for(const mode of [0,1,2])for(const hand of [0,1]){
 const third=+(mode===2),range=e.suit_detail_range(mode,hand);
 const old=()=>{
  let state=0,lens=-1;avatar(e.suit_mesh_epoch,0,0);
  for(const [i,row] of nativeMeshRows.entries()){
   const [first,flags,near,baked,tex,count,nearCount,closeCount,kind]=row.values;
   const command=e.suit_pass_mesh(mode,first,flags,near);
   if(command===1){lens=i;continue;}
   if(!command)continue;
   bindBatchMesh(i);
   state=avatar(e.suit_mesh_submit,state,mode,command,baked,tex,third,count,nearCount,closeCount,
     ...(row.ranges?.[range]??[-1,0]),kind,...row.rgba);
  }
  avatar(e.suit_mesh_epoch,1,state);
  return lens;
 };
 const lens=old(),expected=calls.splice(0);
 assert.equal(avatar(e.suit_mesh_batch,nativeMeshRows.length,mode,third,hand),lens);
 assert.deepEqual(calls.splice(0),expected);
}
assert.equal(avatar(e.suit_mesh_batch,0,1,0,0),-1);
console.log("PASS WOSY avatar mesh batch: exact GPU order, materials, detail ranges and deferred lens for all view modes");
