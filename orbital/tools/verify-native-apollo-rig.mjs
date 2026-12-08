import {mkdirSync,readFileSync,writeFileSync} from "node:fs";
import {join} from "node:path";
import {createHash} from "node:crypto";
import assert from "node:assert/strict";
import {browserPort} from "../platform/browser.mjs";

const [rigPath,posePath,enginePath,dataPath,output]=process.argv.slice(2);
const moduleAt=file=>new WebAssembly.Module(readFileSync(file));
const rigData=JSON.parse(readFileSync(join(dataPath,"apollo-body-rig.json")));
assert.equal(rigData.source,"eb11bcc9a7c4817035dddc5cb6f85e979e4ea2cce9f283761e03f6a6012c79c1");
const modules=[rigPath,posePath,enginePath].map(moduleAt);
const globals={};
let engine, rig, pose, state;
const exit=code=>{throw Error("WOSY exit "+code);};
const zeroed=wasm=>{
 const imports={};
 for(const {module,name,kind} of WebAssembly.Module.imports(wasm)){
  assert.equal(kind,"function");
  (imports[module]??={})[name]=()=>{};
 }
 if(imports.wasi_snapshot_preview1)imports.wasi_snapshot_preview1.proc_exit=exit;
 return imports;
};
const rigPort=browserPort(globals);
let palette;
const gl={bindBuffer(target,buffer){assert.equal(target,35345);assert(buffer);},
 bufferData(target,data,kind){assert.equal(target,35345);assert.equal(kind,35048);palette=Float32Array.from(data);},
 bufferSubData(target,offset,data){assert.equal(target,35345);assert.equal(offset,0);palette=Float32Array.from(data);}};
const mainPort=rigPort.imports.browser;
const passed={0:rigData,1:gl,2:{}};
const forwarded={...mainPort,callback(id){return mainPort.callback(id);}};
rig=new WebAssembly.Instance(modules[0],{browser:forwarded,wasi_snapshot_preview1:{proc_exit:exit}}).exports;
rigPort.attach(rig);rig.main();
const keepForTest=(value)=>{
 // The bridge already exposes generic values through indexed capability roots.
 const keys=["document","performance","history"];
 const key=keys.find(k=>globals[k]===value);
 return mainPort.root([0,2,3][keys.indexOf(key)]);
};
globals.document=passed[0];globals.performance=passed[1];globals.history=passed[2];
const load=keepForTest(rigData),device=keepForTest(gl),buffer=keepForTest(passed[2]);
assert.equal(rig.rig_load(load),1);
mainPort.release(load);
const engImports=zeroed(modules[2]);
engImports.orbital.frame=(address,count)=>state=Array.from(new Float32Array(engine.memory.buffer,address,count));
engine=new WebAssembly.Instance(modules[2],engImports).exports;
const scene={};
for(const {module,name} of WebAssembly.Module.imports(modules[1])){
 if(module==="apollo_hand_scene"){assert.equal(typeof engine[name],"function",name);scene[name]=engine[name];}
}
const decoder=new TextDecoder("utf-8",{fatal:true});
const text=(o,n)=>decoder.decode(new Uint8Array(pose.memory.buffer,o,n));
const indexes=new Set();
const solveView={
 joint_index(a,an,b,bn){
  const prefix=an?text(a,an).toLowerCase():"center";
  const key=text(b,bn);const id=rigData.names[prefix]?.[key];
  assert(Number.isInteger(id),key);
  indexes.add(prefix+":"+key);return id;
 },
 read:rig.rig_read,pose_fact:rig.rig_fact,knuckle_count:()=>14,knuckle_row:rig.rig_knuckle,
 write:rig.rig_write,select_contact(){throw Error("Unexpected external contact provider");},
 report_vector(){},report_scalar(){}
};
pose=new WebAssembly.Instance(modules[1],{apollo_hand_scene:scene,apollo_solve_view:solveView,
 apollo_hand_view:{joint(){}},wasi_snapshot_preview1:{proc_exit:exit}}).exports;
pose.main();engine._start();engine.select_deck(1);
let time=0;
const tick=()=>engine.frame_input_alpha(1000/60,1,time+=1000/60);
const until=(predicate,n)=>{for(let i=0;i<n&&!predicate();i++)tick();assert(predicate(),String(state?.slice(0,17)));};
tick();tick();engine.input_key(5,1);engine.input_key(10,1);
until(()=>state[10]===1,400);
engine.input_key(5,0);engine.input_key(10,0);
engine.context_action();until(()=>state[9]===2,72);for(let i=0;i<25;i++)tick();
mkdirSync(output);
const frames=[];
for(const [name,action] of [
 ["anchored",()=>{}],
 ["thrust",()=>{engine.input_action(3);until(()=>state[9]===0,160);engine.input_key(2,1);engine.input_key(5,1);
   for(let i=0;i<23;i++){engine.input_pointer(3,-2,0);tick();}}],
 ["countersteer",()=>{engine.input_key(2,0);engine.input_key(5,0);engine.input_key(0,1);engine.input_key(7,1);
   for(let i=0;i<27;i++){engine.input_pointer(-3,2,0);tick();}}]]){
 action();engine.project_visual(1,16/9,2);engine.avatar_station_grip(1);
 pose.suit_solve_observed(1,0);
 assert.equal(rig.rig_upload(device,buffer,frames.length?1:0),1);
 assert.equal(palette.length,1424);assert(palette.every(Number.isFinite));
 const origin=[0,1,2].map(engine.visual_record_value);
 const target=join(output,name+".f32");
 const packed=Buffer.from(palette.buffer);
 writeFileSync(target,packed);
 frames.push({name,origin,angles:[21,22].map(engine.visual_record_value),sha:createHash("sha256").update(packed).digest("hex")});
}
assert.equal(new Set(frames.map(f=>f.sha)).size,3);
assert(indexes.size>=20,"original solver requested both arm and leg chains");
writeFileSync(join(output,"native-motion.json"),JSON.stringify(frames));
console.log("PASS native WOSY Apollo hierarchy + original solver supplied all three distinct GPU palettes");
