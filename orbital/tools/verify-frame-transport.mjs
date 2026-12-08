import './fixtures/browser-shader-fetch.mjs';
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import vm from 'node:vm';
import {bindSceneRenderPolicy} from '../web/browser-boundary.mjs';
import {bindSceneFixture} from "./fixtures/scene-binding.mjs";
const bindFixture=(...args)=>bindSceneFixture(bindSceneRenderPolicy,...args);
const source=readFileSync(new URL('../web/host.mjs',import.meta.url),'utf8');
const body=source.slice(source.indexOf('function borrow('),source.indexOf('const pickSlots='));
const io={Float32Array,Float64Array,drawFallbackArm:()=>{}};
const {borrow,pickSlot}=vm.runInNewContext(body+'\n({borrow,pickSlot})',io);
const scene=await bindFixture(readFileSync(process.argv[3]??new URL('../.wosy/artifacts/render_scene/dev/main/main',import.meta.url)));
const slots=[null,pickSlot(),pickSlot()];

const wasm=new WebAssembly.Module(readFileSync(process.argv[2])),imports={};
let engine,owned=new Float32Array(38),visual=new Float64Array(64),frameView,n=0;
const f=borrow(Float32Array),v=borrow(Float64Array);
for(const {module,name} of WebAssembly.Module.imports(wasm))(imports[module]??={})[name]=
 name==="frame"?(p,len)=>{const curr=f(p,len);if(frameView?.buffer===curr.buffer&&frameView.byteOffset===p)assert.equal(curr,frameView);frameView=curr;owned.set(curr);assert.deepEqual(owned,new Float32Array(engine.memory.buffer,p,len));n++;}:
 name==="visual"?(p,len)=>{visual.set(v(p,len));assert.deepEqual(visual,new Float64Array(engine.memory.buffer,p,len));}:()=>0;
engine=new WebAssembly.Instance(wasm,imports).exports;io.engine=engine;engine._start();engine.select_deck(1);
for(let i=0;i<1000;i++)engine.tick(.01,0,0,0);
const projectPair=(alpha,w,h,avatar)=>{
 engine.project_visual(alpha,w/h,avatar);
 const expected=visual.slice();
 engine.project_viewport(alpha,w,h,avatar);
 assert.deepEqual(visual,expected,'raw backing projection retains all 64 aspect-ABI lanes');
};
for(const [w,h] of [[390,844],[844,390],[1920,1080],[1,1],[0,844],[390,0],[0,0]]){
 for(const avatar of [0,1,2])for(const alpha of [0,.63,1])projectPair(alpha,w,h,avatar);
}
projectPair(1,390,844,2);
assert.equal(scene.frame(1,390,844,0),0);
const q=slots[scene.frame(0)];q.pose.set(visual.subarray(0,38));q.equipment[8]=2;
Object.assign(q.rect,{left:5,top:8,width:390,height:844});
const shown=slots[scene.frame(1,390,844,0)],before=shown.pose.slice();
const original=frameView;engine.memory.grow(1);assert.equal(original.byteLength,0);engine.tick(.01,0,0,0);projectPair(1,410,828,2);
assert.notEqual(frameView,original);assert.deepEqual(shown.pose,before);
const next=slots[scene.frame(0)];next.pose.fill(42);assert.deepEqual(shown.pose,before);assert.equal(shown.equipment[8],2);
assert.equal(slots[scene.frame(1,390,844,0)],next);assert.equal(slots[scene.frame(0)],shown);
assert.equal(scene.frame(1,390,844,1),0);
assert.equal(scene.frame(1,390,844,0),0);
assert.equal(slots[scene.frame(0)],shown);
assert.equal(scene.frame(1,0,844,0),0);
assert.equal(slots[scene.frame(0)],shown);
assert.equal(scene.frame(1,390,0,0),0);
assert.equal(slots[scene.frame(0)],shown);
assert.equal(scene.frame(17,390,844,0),0);
assert.equal(scene.backing(390,844,390,844),2);
assert.equal(scene.backing(390,844,400,845),3);
assert.equal(scene.backing(390,0,390,844),1);
assert.equal(scene.backing(0,0,0,0),0);
assert.equal(slots[scene.frame(1,390,844,0)],shown);
assert.equal(scene.frame(1,390,844,0),0);
assert.equal(scene.frame(2),1);assert.equal(scene.frame(2),0);
const plan=[780000,390,844,0,0];assert(engine.draw_plan(...plan)>0);assert.equal(engine.draw_plan(...plan),0);
console.log("PASS",n,"real frame callbacks, stable borrowed views, memory rebind, last-drawn rect, staged isolation and unchanged idle draw");
