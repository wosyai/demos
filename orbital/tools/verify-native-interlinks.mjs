import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {nativeBoot,nativeBootExports,nativeBootInterlinks} from "../web/browser-boundary.mjs";
const [shellFile,engineFile,...consumerFiles]=process.argv.slice(2);
const wasm=path=>new WebAssembly.Module(readFileSync(path));
const shellBytes=readFileSync(shellFile);
const attrs=new Map(),nodes=new Map();
const element=()=>({setAttribute(){},textContent:""});
const document={documentElement:{setAttribute:(k,v)=>attrs.set(k,v),removeAttribute:k=>attrs.delete(k),getAttribute:k=>attrs.get(k)??null},
 baseURI:"https://example.invalid/",title:"Test",getElementById(id){
  if(!nodes.has(id))nodes.set(id,element());return nodes.get(id);
 }};
await nativeBoot(document,{dataset:{wosyShell:shellBytes.toString("base64"),wosyAssets:"{}"}},()=>{},"?entry=orbital");
const plan=nativeBootExports(document);
assert(plan);
const makeImports=module=>Object.fromEntries(WebAssembly.Module.imports(module).map(({module:m})=>[m,
 Object.fromEntries(WebAssembly.Module.imports(module).filter(d=>d.module===m).map(d=>[d.name,()=>0]))]));
const engineModule=wasm(engineFile);
const engine=new WebAssembly.Instance(engineModule,makeImports(engineModule)).exports;
const nativeMission=wasm(consumerFiles[0]);
const mission=new WebAssembly.Instance(nativeMission,{...makeImports(nativeMission),
 ...nativeBootInterlinks(document,nativeMission,1,new Map([[0,engine]]))}).exports;
const providers=new Map([[0,engine],[1,mission]]);
const expectedPlan=[
 [1,["mission_scene"]],[4,["scene"]],[8,["warning_scene","warning_mission"]],[9,["ship_scene"]],[11,["relay_parts_scene","earth_residency_scene"]],
 [12,["contact_engine"]],[13,["drift_scene"]],[14,["apollo_hand_scene"]],[15,["scene"]],
 ...(consumerFiles[9]?[[2,["flight_runtime"]]]:[]),
 ...(consumerFiles[10]?[[6,["flight_hud_engine"]]]:[])
];
for(const [[slot,names],file] of expectedPlan.map((pair,i)=>[pair,consumerFiles[i]])){
 const consumer=wasm(file);
 const imports=nativeBootInterlinks(document,consumer,slot,providers);
 assert.deepEqual(Object.keys(imports),names);
 for(const ns of names){
  const expected=WebAssembly.Module.imports(consumer).filter(x=>x.module===ns).map(x=>x.name);
  assert(expected.length>0,`Missing expected imports ${ns}`);
  assert.deepEqual(Object.keys(imports[ns]),expected);
  for(const key of expected)assert.equal(imports[ns][key],(ns==="warning_mission"?mission:engine)[key]);
 }
 assert(new WebAssembly.Instance(consumer,{...makeImports(consumer),...imports}));
 assert.throws(()=>nativeBootInterlinks(document,consumer,slot,new Map),ReferenceError);
 assert.throws(()=>nativeBootInterlinks(document,consumer,slot,new Map([[0,Object.create(null)]])),WebAssembly.LinkError);
}
for(const slot of [-1,0,3,100])assert.deepEqual(Object.keys(nativeBootInterlinks(document,wasm(consumerFiles[0]),slot,new Map)),[]);
console.log(`PASS ${expectedPlan.length} components, ${expectedPlan.reduce((n,[,names])=>n+names.length,0)} exact WOSY-authored namespaces, missing provider/export rejected`);
