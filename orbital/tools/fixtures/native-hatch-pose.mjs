import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {join} from "node:path";
import {browserPort} from "../../platform/browser.mjs";

// Bind the real shipped pose module to the WOSY hierarchy transport used by
// the production canvas. Only the browser handle table is an isolated fixture.
export async function nativeHatchPose(engine, packaged) {
 const data=JSON.parse(readFileSync(join(packaged,"apollo-body-rig.json")));
 assert.equal(data.source,"eb11bcc9a7c4817035dddc5cb6f85e979e4ea2cce9f283761e03f6a6012c79c1");
 const port=browserPort({document:data});
 const exit=code=>{throw Error("Native Apollo fixture exited: "+code)};
 const probe=readFileSync(process.env.ORBITAL_NATIVE_RIG_WASM??
  new URL("../../.wosy/artifacts/single_browser_apollo_rig/dev/main/main",import.meta.url));
 const hierarchy=(await WebAssembly.instantiate(probe,{...port.imports,wasi_snapshot_preview1:{proc_exit:exit}})).instance.exports;
 port.attach(hierarchy);hierarchy.main();
 const root=port.imports.browser.root(0);
 assert.equal(hierarchy.rig_load(root),1);
 port.imports.browser.release(root);
 const module=new WebAssembly.Module(readFileSync(join(packaged,"apollo-pose.wasm")));
 const scene={};
 for(const {module:scope,name} of WebAssembly.Module.imports(module))if(scope==="apollo_hand_scene"){
  assert.equal(typeof engine[name],"function",name);scene[name]=engine[name];
 }
 const decoder=new TextDecoder("utf-8",{fatal:true});
 const text=(at,n)=>decoder.decode(new Uint8Array(pose.memory.buffer,at,n));
 const index=(side,name)=>{
  const id=data.names[side]?.[name];assert(Number.isInteger(id),"unavailable native rig joint "+side+":"+name);
  return id;
 };
 const solver={
  joint_index(a,an,b,bn){return index(an?text(a,an).toLowerCase():"center",text(b,bn));},
  read:hierarchy.rig_read,pose_fact:hierarchy.rig_fact,knuckle_count:()=>14,knuckle_row:hierarchy.rig_knuckle,
  write:hierarchy.rig_write,select_contact(){throw Error("Unexpected external contact provider");},
  report_scalar(){},report_vector(){},
 };
 const pose=(await WebAssembly.instantiate(module,{apollo_hand_scene:scene,apollo_solve_view:solver,apollo_hand_view:{joint(){}},wasi_snapshot_preview1:{proc_exit:exit}})).exports;
 pose.main();
 const joints={wrist:"HandWrist",elbow:"ArmLower",ankle:"FootAnkle",knee:"LowerLeg",hip:"UpperLeg",palm:"HandPalm"};
 const parts=Object.fromEntries(["left","right"].map(side=>[side,Object.fromEntries(Object.entries(joints).map(([label,name])=>[label,index(side,name)]))]));
 return ()=>{
  engine.avatar_station_grip(1);
  pose.suit_solve_observed(1,0);
  return Object.fromEntries(Object.entries(parts).map(([side,items])=>[side,Object.fromEntries(
   Object.entries(items).map(([label,id])=>[label,[12,13,14].map(lane=>hierarchy.rig_read(8,id,lane))]))]));
 };
}
