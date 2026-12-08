import "./fixtures/browser-shader-fetch.mjs";
import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";
import {resolve} from "node:path";
import {bindAvatarRig,loadProceduralSuit,loadApolloBody} from "../web/browser-boundary.mjs";
import {bindRelayParts,bindProductionApolloHandPolicy as bindApolloHandPolicy} from "./fixtures/component-interlink.mjs";

const project=resolve(process.argv[2]),asset=await readFile(process.argv[3]);
const fetchFile=globalThis.fetch;
globalThis.fetch=(url,options)=>url==="fixture://stock-avatar"?Promise.resolve(new Response(asset)):fetchFile(url,options);
globalThis.createImageBitmap=async blob=>{assert(blob instanceof Blob&&blob.size>0);return {close(){}};};

const compiled=await WebAssembly.compile(await readFile(resolve(project,".wosy/artifacts/app/dev/main/main")));
const imports={};
let game,frame,rigRow;
for(const {module,name} of WebAssembly.Module.imports(compiled)){
 (imports[module]??={})[name]=module!=="orbital"?()=>0:
  name==="avatar_rig"?(p,n)=>{rigRow=new Float64Array(game.memory.buffer,p,n).slice();}:
  name==="frame"?(p,n)=>{frame=new Float32Array(game.memory.buffer,p,n).slice();}:()=>0;
}
game=(await WebAssembly.instantiate(compiled,imports)).exports;
game._start();game.select_deck(1);game.tick(0,0,0,0);
assert.equal(frame.length,38);
const relay=await bindRelayParts(game,await readFile(resolve(project,".wosy/artifacts/relay_parts/dev/main/main")));
const handPath=process.argv[4]??new URL("../.wosy/artifacts/apollo_hand/dev/main/main",import.meta.url);
const hand=await bindApolloHandPolicy(game,await readFile(handPath));
const rig=bindAvatarRig(game,produce=>{rigRow=null;produce();return rigRow;},hand,relay);
const reports=[];
const solve=hand.solvePose;
hand.solvePose=(ports,...args)=>{
 assert.equal(args.at(-1),false,'The production renderer does not request evaluation probes');
 return solve({...ports,reportVector(side,...fields){
  reports.push(side);return ports.reportVector(side,...fields);
 },reportScalar(){throw Error("Unexpected proof-only scalar during native draw");}},...args);
};
const input=Array.from(frame);
for(const [yaw,pitch] of [[undefined,null],[0,-0],[1.25,-.75],[NaN,-Infinity]]){
 input[21]=yaw;input[22]=pitch;
 assert.deepEqual(hand.rigFrame(input,1),[yaw??input[3],pitch??input[4],input[3],input[4]]);
}
[input[33],input[34],input[35],input[36],input[8]]=[NaN,-0,-4.5,Infinity,2];
assert.deepEqual(hand.rigFrame(input,2),[0,0,-4.5,Infinity,2]);
for(const eva of [0,1])for(const entry of [0,1])for(const stock of [0,1])for(const stage of [0,1,5])for(const leg of [0,1]){
 [input[15],input[29],input[19],input[16]]=[eva,entry,stage,leg];
 const rail=!eva||entry?0:!stock?1:!leg&&!stage?2:leg||stage>=5?3:1;
 assert.deepEqual(hand.rigFrame(input,0,stock),[...input.slice(0,3),...input.slice(12,15),input[8],stage,rail]);
}


const events=[];
let allocated=0,culling=false;
const constants={NO_ERROR:0,TEXTURE0:33984,TEXTURE_2D:3553,ARRAY_BUFFER:34962,ELEMENT_ARRAY_BUFFER:34963,
 UNIFORM_BUFFER:35345,TRIANGLES:4,CULL_FACE:2884,FLOAT:5126,UNSIGNED_SHORT:5123,
 VERTEX_SHADER:35633,FRAGMENT_SHADER:35632,COMPILE_STATUS:35713,LINK_STATUS:35714};
const gpu=new Proxy(constants,{get(target,key){
 if(key in target)return target[key];
 return (...args)=>{
  events.push([key,...args]);
  if(key==="getError")return 0;
  if(key==="isContextLost")return false;
  if(key==="getShaderParameter"||key==="getProgramParameter")return true;
  if(key==="getUniformLocation")return args[1];
  if(key==="getUniformBlockIndex")return 11;
  if(key==="isEnabled")return culling;
  if(key==="enable"&&args[0]===2884)culling=true;
  if(key==="disable"&&args[0]===2884)culling=false;
  if(key.startsWith("create"))return [key,++allocated];
 };
}});
const source=async file=>readFile(resolve(project,"web/shaders",file),"utf8");
const v=await source("apollo-woven-suit-vertex-1.glsl"),frag=await source("apollo-woven-suit-fragment-2.glsl");
const checkCreation=()=>{
 assert(events.some(([op,prog,name])=>op==="getUniformBlockIndex"&&name==="ApolloJoints"));
 assert(events.some(([op,target,n])=>op==="bufferData"&&target===35345&&n===5696));
 assert(events.some(([op,location,cells])=>op==="uniform3uiv"&&location==="leftPressureGlove"&&cells instanceof Uint32Array&&cells.length===3));
 events.length=0;
};
const procedural=loadProceduralSuit(gpu,rig,v,frag);
checkCreation();
const stock=await loadApolloBody(gpu,"fixture://stock-avatar",rig,v,frag,relay);
checkCreation();
for(const [stockMode,body] of [[false,procedural],[true,stock]]){
 assert.equal(body.stockEyeSeat,stockMode);
 assert.equal(typeof body.drawInteriorVisor,"function");
 for(const thirdPerson of [false,true]){
  events.length=0;
  const pose=frame.slice();pose[32]=0;
  body.draw(pose,{camera:{eye:[0.2,0.1,1],yaw:0.3,pitch:0.1},optics:[1.2,1.8],thirdPerson,sunDirection:[0,0,1],roll:[1,0],stationSun:stockMode,depthClip:[0.98,0.002]});
  body.drawInteriorVisor();
  assert(events.some(([op,loc,xy])=>op==="uniform2fv"&&loc==="depthClip"&&xy[1]===0.002));
  assert(events.some(([op,target,offset,data])=>op==="bufferSubData"&&target===35345&&offset===0&&data instanceof Float32Array&&data.length===1424));
  assert(events.some(([op,mode,count])=>op==="drawElements"&&mode===4&&count>0));
  assert(events.some(([op,loc,flag])=>op==="uniform1i"&&loc==="stockEyeSeat"&&flag===Number(stockMode&&!thirdPerson)));
  assert.equal(culling,false);
 }
}
assert.deepEqual(reports,[2,2,2,2],"Every draw retains helmet direction, and only the visible draw fact crosses the ABI");
console.log("Actual pinned stock GLB and procedural avatar run stock/1P and 3P WOSY solve through native GL command transport");

function gpuStatement(events){
 return events.filter(([op])=>!["bindBuffer","bufferSubData","getError","isContextLost"].includes(op))
   .map(row=>row.map(v=>ArrayBuffer.isView(v)?Array.from(v):v));
}
function pickPalette(log){
 const line=log.find(([op,target,index])=>op==="bindBufferBase"&&target===35345&&index===3);
 assert(line,"GPU draw must have a palette bound");
 return line[3];
}
for(const [stockMode,body] of [[false,procedural],[true,stock]]){
 const pose=frame.slice();pose[32]=0;
 const choices=(yaw,thirdPerson)=>({camera:{eye:[0.2,0.1,1],yaw,pitch:0.1},optics:[1.2,1.8],thirdPerson,sunDirection:[0,0,1],
  roll:[1,0],stationSun:stockMode,depthClip:[0.98,0.002]});
 events.length=0;
 body.draw(pose,choices(.3,false),1);
 const original=events.splice(0),first=pickPalette(original);
 body.draw(pose,choices(-.6,true),2);
 const other=events.splice(0),second=pickPalette(other);
 assert.notStrictEqual(first,second,"a pending color frame cannot overwrite the accepted GPU palette");
 const solves=reports.length;
 body.drawPresented(1);
 const replay=events.splice(0);
 assert.equal(reports.length,solves,"selection must not run pose evaluation again");
 assert(!replay.some(([op])=>op==="bufferSubData"),"selection must not submit the palette again");
 assert.strictEqual(pickPalette(replay),first);
 assert.deepEqual(gpuStatement(replay),gpuStatement(original),"same captured projection, joints, geometry and plume operations");
 body.drawPresented(2);
 assert.deepEqual(gpuStatement(events.splice(0)),gpuStatement(other),"second independent retained color frame");
}
console.log("PASS procedural and stock pick passes render the accepted GPU palette and exact draw sequence without another solve or upload");
