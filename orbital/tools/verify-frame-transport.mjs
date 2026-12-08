import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import vm from "node:vm";
import {bindSceneRenderPolicy,nativeMemoryRecords} from "../web/browser-boundary.mjs";
import {bindSceneFixture} from "./fixtures/scene-binding.mjs";
const source=readFileSync(new URL("../web/host.mjs",import.meta.url),"utf8");
const a=source.indexOf("function pickSlot()"),b=source.indexOf("const pickSlots=",a);
assert(a>=0&&b>a);
const pickSlot=vm.runInNewContext(source.slice(a,b)+"\npickSlot",{Float32Array,Float64Array});
const slots=[null,pickSlot(),pickSlot()];
assert(!("pose" in slots[1]),"presented rig retains only the pose actually used by the occluder");
const renderer=readFileSync(process.argv[3]??new URL("../.wosy/artifacts/render_scene/dev/main/main",import.meta.url));
const scene=await bindSceneFixture(bindSceneRenderPolicy,renderer,"",globalThis,{
 render_scene_engine:{hud_record_value:lane=>lane===8?2:0}
});
const module=new WebAssembly.Module(readFileSync(process.argv[2]??new URL("../.wosy/artifacts/app/dev/main/main",import.meta.url)));
const imports={};
for(const {module:m,name:n} of WebAssembly.Module.imports(module))(imports[m]??={})[n]=()=>0;
let engine,seen=0;
const retained=nativeMemoryRecords([["frame",0,38,1],["visual",1,64,1]],()=>{
 seen++;
});
const emit={...retained.imports};
let engineFrame;
for(const key of Object.keys(emit))imports.orbital[key]=(p,n)=>{
 emit[key](p,n);
 if(key==="frame")engineFrame=new Float32Array(engine.memory.buffer,p,n);
};
engine=new WebAssembly.Instance(module,imports).exports;
retained.attach(engine.memory);engine._start();engine.select_deck(1);
for(let i=0;i<1000;i++)engine.tick(.01,0,0,0);
const frame=retained.retained(0),view=retained.retained(1);
const projected=(alpha,w,h,avatar)=>{
 engine.project_visual(alpha,w/h,avatar);
 const prior=view.slice();
 engine.project_viewport(alpha,w,h,avatar);
 assert.deepEqual(view,prior,"backing dimensions preserve all aspect-ABI lanes");
};
for(const [w,h] of [[390,844],[844,390],[1920,1080],[1,1],[0,844],[390,0],[0,0]]){
 for(const avatar of [0,1,2])for(const alpha of [0,.63,1])projected(alpha,w,h,avatar);
}
projected(1,390,844,2);
assert.equal(scene.frame(1,390,844,0),0);
const staged=slots[scene.frame(0)];
staged.suitPose.set(view.subarray(0,38));
const shown=slots[scene.frame(1,390,844,0)],before=shown.suitPose.slice();
const original=engineFrame;
engine.memory.grow(1);
assert.equal(original.byteLength,0);
engine.tick(.01,0,0,0);projected(0.82,410,828,2);
assert.equal(frame,retained.retained(0));
assert.equal(view,retained.retained(1));
assert.notEqual(engineFrame,original);
assert.deepEqual(shown.suitPose,before);
const next=slots[scene.frame(0)];
next.suitPose.fill(42);
assert.deepEqual(shown.suitPose,before);
assert.equal(scene.equipmentPresentedId(),2);
assert.equal(scene.frame(1,390,844,1),0);
assert.equal(scene.frame(1,390,844,0),0);
assert.equal(slots[scene.frame(0)],next);
assert.equal(scene.frame(1,0,844,0),0);
assert.equal(slots[scene.frame(0)],next);
assert.equal(scene.frame(1,390,0,0),0);
assert.equal(slots[scene.frame(0)],next);
assert.equal(scene.frame(17,390,844,0),0);
assert.equal(scene.backing(390,844,390,844),2);
assert.equal(scene.backing(390,844,400,845),3);
assert.equal(scene.backing(390,0,390,844),1);
assert.equal(scene.backing(0,0,0,0),0);
assert.equal(slots[scene.frame(1,390,844,0)],next);
assert.equal(scene.frame(1,390,844,0),0);
assert.equal(scene.frame(2),1);
assert.equal(scene.frame(2),0);
assert.equal(scene.equipmentPresentedId(),0);
const plan=[780000,390,844,0,0];
assert(engine.draw_plan(...plan)>0);
assert.equal(engine.draw_plan(...plan),0);
console.log("PASS",seen,"real stable engine record callbacks; Wasm growth, used occluder snapshot, rejected draw and retained equipment");
