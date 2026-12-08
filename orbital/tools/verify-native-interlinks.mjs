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
const menuModule=consumerFiles[12]?wasm(consumerFiles[12]):null;
const menu=menuModule?new WebAssembly.Instance(menuModule,{...makeImports(menuModule),...nativeBootInterlinks(document,menuModule,3,new Map([[0,engine]]))}).exports:{coast_command(){return 0;}};
const providers=new Map([[0,engine],[1,mission],[3,menu]]);
const expectedPlan=[
 [1,["mission_scene"]],[4,["scene"]],[8,["warning_scene","warning_mission"]],[9,["ship_scene"]],[11,["relay_parts_scene","earth_residency_scene"]],
 [12,["contact_engine","contact_cargo"]],[13,["drift_scene"]],[14,["apollo_hand_scene"]],[15,["scene"]],
 ...(consumerFiles[9]?[[2,["flight_runtime","flight_menu"]]]:[]),
 ...(consumerFiles[10]?[[6,["flight_hud_engine"]]]:[]),
 ...(consumerFiles[11]?[[7,["pointer_runtime"]]]:[]),
 ...(consumerFiles[13]?[[17,["render_scene_engine","render_scene_cargo","render_scene_parts","render_scene_pointer","render_scene_menu"]]]:[]),
 ...(consumerFiles[12]?[[3,["menu_flight_engine"]]]:[])
];
for(const [[slot,names],file] of expectedPlan.map((pair,i)=>[pair,consumerFiles[pair[0]===17?13:pair[0]===3?12:i]])){
 const consumer=wasm(file);
 const imports=nativeBootInterlinks(document,consumer,slot,providers);
 assert.deepEqual(Object.keys(imports),names);
 for(const ns of names){
  const expected=WebAssembly.Module.imports(consumer).filter(x=>x.module===ns).map(x=>x.name);
  assert(expected.length>0,`Missing expected imports ${ns}`);
  assert.deepEqual(Object.keys(imports[ns]),expected);
  const provider=ns==="warning_mission"?mission:ns==="flight_menu"?menu:(ns==="render_scene_cargo"||ns==="contact_cargo")?providers.get(11):ns==="render_scene_parts"?providers.get(15):ns==="render_scene_pointer"?providers.get(7):ns==="render_scene_menu"?menu:engine;
  for(const key of expected)assert.equal(imports[ns][key],provider[key]);
 }
 const linked=new WebAssembly.Instance(consumer,{...makeImports(consumer),...imports});
 if(slot===7||slot===11||slot===15)providers.set(slot,linked.exports);
 assert.throws(()=>nativeBootInterlinks(document,consumer,slot,new Map),ReferenceError);
 assert.throws(()=>nativeBootInterlinks(document,consumer,slot,new Map([[0,Object.create(null)]])),WebAssembly.LinkError);
}
if(consumerFiles[11]){
 const input=wasm(consumerFiles[11]), sink=makeImports(input),platform=[];
 sink.pointer_view.event_output=(...args)=>platform.push(args);
 const pointer=new WebAssembly.Instance(input,{...sink,...nativeBootInterlinks(document,input,7,providers)}).exports;
 engine._start();engine.select_deck(1);engine.input_clear();engine.input_action(1);pointer._start();
 assert.equal(engine.input_status()&2,2);
 pointer.keyboard_route(257,1,2,0,10);
 assert.deepEqual(platform,[[0,1,0,10]],"keyboard delivery must not return a simulation command to JS");
 engine.frame_input_alpha(20,1,20);
 assert.equal(engine.input_status()&2,2,"now is still earlier than the native key's effective tick");
 engine.frame_input_alpha(20,1,40);
 assert.equal(engine.input_status()&2,0,"the direct WOSY key export reached the real engine");
}
for(const slot of [-1,0,100])assert.deepEqual(Object.keys(nativeBootInterlinks(document,wasm(consumerFiles[0]),slot,new Map)),[]);
console.log(`PASS ${expectedPlan.length} components, ${expectedPlan.reduce((n,[,names])=>n+names.length,0)} exact WOSY-authored namespaces, missing provider/export rejected`);
