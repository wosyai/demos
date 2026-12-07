// Node-only native-fetch test port, not included in the browser asset graph.
import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";
const originalFetch=globalThis.fetch;
const sourceDirectory=new URL("../../web/shaders/",import.meta.url);
globalThis.fetch=function(input,init){
 const url=input instanceof URL?input:null;
 if(url?.protocol==="file:"&&url.href.startsWith(sourceDirectory.href)&&url.pathname.endsWith(".glsl")){
  return readFile(url).then(bytes=>new Response(bytes));
 }
 return originalFetch(input,init);
};

const source=await readFile(new URL("../../components/flight_session/src/opening_shell.w",import.meta.url),"utf8");
const declared=new Map(Array.from(source.matchAll(/slot==(\d+)\)\{opening_publish_asset_name\("((?:web|assets)\/[^"]+)"\)/g),
 ([,slot,path])=>[Number(slot),path]));
export const shaderResource=slot=>{
 const path=declared.get(slot);
 if(!path)throw new ReferenceError("Missing source-declared shader "+slot);
 return new URL("../../"+path,import.meta.url);
};
const {initializeNativePrograms,loadNativeResources,composeShader,bindShader}=await import("../../web/browser-boundary.mjs");
// Base fixture transport reads the authored WOSY tables for tests that supply
// only one isolated module. Packaged-opening tests run the real WASM export.
function groupTable(name){
 const values=source.match(new RegExp("i32\\[\\d+\\] "+name+"=\\[([^]+?)\\];"))[1];
 return values.split(",").map(Number);
}
const first=groupTable("shader_group_first"),count=groupTable("shader_group_count"),after=groupTable("shader_group_after");
const station=await initializeNativePrograms(shaderResource,(group,slot)=>group<0?first.length:slot===-2?after[group]:slot===-1?count[group]:first[group]+slot);
const expectedStation=Array.from({length:14},(_,i)=>readFile(shaderResource(18+i),"utf8"));
assert.deepEqual(station,await Promise.all(expectedStation));

// A chart can share this port without names known to the transport.
const chartGroups=[[3],[8],[5,1]],dependencies=[-1,0,-1],requested=[];
const chartPlan=(group,slot)=>group<0?chartGroups.length:
 slot===-2?dependencies[group]:slot===-1?chartGroups[group].length:chartGroups[group][slot];
let resolveAxis;
const axis=new Promise(resolve=>{resolveAxis=resolve;});
const chart=loadNativeResources(slot=>slot,chartPlan,slot=>{
 requested.push(slot);return slot===3?axis:Promise.resolve("chart:"+slot);
});
assert.deepEqual(requested,[3,5,1]);
resolveAxis("chart:3");
assert.deepEqual(await chart,[["chart:3"],["chart:8"],["chart:5","chart:1"]]);
assert.deepEqual(requested,[3,5,1,8]);
const plotTemplate=bindShader("plot {{@0}} {{series:0:2:1}}",{series:Float32Array.of(1,2)});
assert.equal(composeShader(plotTemplate,"curve"),"plot curve 1.0,2.0");
assert.throws(()=>composeShader("plot {{@1}}","curve"),/Missing shader source slot/);
