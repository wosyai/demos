import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";
import {resolve} from "node:path";
import {runBrowserModule} from "../platform/browser.mjs";

const path=resolve(process.argv[2]),source=Object.fromEntries(await Promise.all(
 ["vertex","fragment"].map(async role=>[role,await readFile(resolve(path,`sky-${role}.glsl`),"utf8")])));
const documentHtml=await readFile(resolve(path,"index.html"),"utf8");
const wasmName=documentHtml.match(/data-wasm="\.\/(main\.[0-9a-f]{16}\.wasm)"/)?.[1];
assert(wasmName,"test the WOSY entry actually referenced by the package");
const wasm=new WebAssembly.Module(await readFile(resolve(path,wasmName)));
function environment(ok=true) {
 const effects=[],requests=new Map();
 const gl={
  drawingBufferWidth:384,drawingBufferHeight:720,
  createShader:kind=>({kind}),shaderSource:(shader,s)=>{shader.source=s;},compileShader:shader=>effects.push(["compile",shader.kind,shader.source]),
  getShaderParameter:(_shader,parameter)=>parameter===35713,
  createProgram:()=>({objects:[]}),attachShader:(program,shader)=>program.objects.push(shader),linkProgram:program=>effects.push(["link",program.objects.length]),
  getProgramParameter:(_program,parameter)=>parameter===35714,deleteShader:()=>{},deleteProgram:()=>{},
  createVertexArray:()=>({}),deleteVertexArray:()=>{},bindVertexArray:()=>{},getUniformLocation:(_program,field)=>({field}),useProgram:()=>{},
  uniform2f:(loc,...args)=>effects.push([loc.field,...args]),uniform3f:(loc,...args)=>effects.push([loc.field,...args]),
  viewport:(...args)=>effects.push(["viewport",...args]),drawArrays:(...args)=>effects.push(["draw",...args]),
 };
 const document={title:"waiting",getElementById(id){assert.equal(id,"view");return {getContext(kind){assert.equal(kind,"webgl2");return gl;}};}};
 const api={document,location:{href:"https://test.invalid/local/index.html"},fetch(url){
  const role=url.endsWith("sky-vertex.glsl")?"vertex":"fragment";
  return new Promise(resolve=>requests.set(role,()=>resolve({ok,text:()=>Promise.resolve(source[role])})));
 }};
 return {gl,api,effects,requests};
}
const advance=()=>new Promise(resolve=>setImmediate(resolve));
const live=environment(),app=await runBrowserModule(wasm,live.api);
assert.equal(app.sky_status(),1);
assert.equal(app.sky_draw(0,0,1),0);
live.requests.get("fragment")();await advance();
assert.deepEqual(live.effects,[]);
live.requests.get("vertex")();await advance();
assert.equal(app.sky_status(),2);
assert.deepEqual(live.effects.filter(([tag])=>tag==="compile"),[["compile",35633,source.vertex],["compile",35632,source.fragment]]);
assert.deepEqual(live.effects.slice(-4),[["viewport",0,0,384,720],["rasterSize",384,720],["camera",1.18,.605,.82],["draw",4,0,3]]);
live.gl.drawingBufferWidth=768;
assert.equal(app.sky_draw(4.1,.605,.29),1);
assert.deepEqual(live.effects.slice(-4),[["viewport",0,0,768,720],["rasterSize",768,720],["camera",4.1,.605,.29],["draw",4,0,3]]);
const failed=environment(false),rejected=await runBrowserModule(wasm,failed.api);
failed.requests.get("vertex")();await advance();
failed.requests.get("fragment")();await advance();
assert.equal(rejected.sky_status(),-1);
assert.equal(rejected.sky_draw(0,0,1),0);
assert.deepEqual(failed.effects,[]);
console.log("PASS WOSY owns actual procedural shader sources, asynchronous loading, resize/camera and draw; no shader fallback");
