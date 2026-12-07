import "./fixtures/browser-shader-fetch.mjs";
import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";
import {bindRelayParts} from "./fixtures/component-interlink.mjs";
import {initApple} from "../web/browser-boundary.mjs";
const bytes=await readFile(new URL("../.wosy/artifacts/relay_parts/dev/main/main",import.meta.url));
const imports=WebAssembly.Module.imports(await WebAssembly.compile(bytes));
const upstream=Object.fromEntries(imports.filter(({module})=>module==="relay_parts_scene").map(({name})=>[name,()=>0]));
const policy=await bindRelayParts(upstream,bytes);
const asset=await readFile(process.argv[2]);
const events=[];
const fakeTexture=()=>({close(){events.push(["imageClosed"]);}});
globalThis.createImageBitmap=async(blob,options)=>{
 assert(blob instanceof Blob&&blob.size>0);
 assert.deepEqual(options,{colorSpaceConversion:"none"});
 return fakeTexture();
};
const fetchSource=globalThis.fetch;
globalThis.fetch=(url,options)=>url==="fixture://apple"?Promise.resolve(new Response(asset)):fetchSource(url,options);
const keys={NO_ERROR:0,TEXTURE0:33984,TEXTURE5:33989,TEXTURE_2D:3553,ARRAY_BUFFER:34962,ELEMENT_ARRAY_BUFFER:34963,TRIANGLES:4};
let allocation=0;
const gl=new Proxy(keys,{get(target,name){
 if(name in target)return target[name];
 return (...args)=>{
  events.push([name,...args]);
  if(name==="getError")return 0;
  if(name==="getUniformLocation")return args[1];
  if(name.startsWith("create"))return [name,++allocation];
 };
}});
const renderer=await initApple(gl,(v,f)=>({p:"apple program"}),"source v","source f",0.04,policy,"fixture://apple");
assert(events.some(([name,key,id])=>name==="getUniformLocation"&&key==="apple program"&&id==="depthClip"));
assert(events.some(([name])=>name==="imageClosed"),"decoded bitmaps have been released after native upload");
for(const rigid of [0,1]){
 events.length=0;
 const pose={center:[1,2,3],axes:new Float32Array([1,0,0,0,1,0,0,0,1]),spin:[0.9,0.1],rigid,reachable:true};
 renderer(({p})=>gl.useProgram(p),[0.97,0.004],[0,0,1],pose);
 assert.deepEqual(events[0],["useProgram","apple program"]);
 assert.deepEqual(events[1],["uniform2fv","depthClip",[0.97,0.004]]);
 assert(events.some(call=>call[1]===(rigid?"worldBasis":"spin")));
 assert(events.filter(([name])=>name==="drawElements").every(([,mode,count])=>mode===4&&count>0));
 assert(events.some(([name])=>name==="drawElements"));
}
console.log("Real GLB loads through staged browser renderer; bitmap cleanup, clipped and held/free indexed output passed");
