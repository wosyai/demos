import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { borrowRow, presentationPair, pickCoordinates } from "../web/frame-transport.mjs";
const wasm=new WebAssembly.Module(readFileSync(process.argv[2])),imports={};
let engine,owned=new Float32Array(38),visual=new Float64Array(64),frameView,n=0;
const f=borrowRow(Float32Array,()=>engine.memory),v=borrowRow(Float64Array,()=>engine.memory);
for(const {module,name} of WebAssembly.Module.imports(wasm))(imports[module]??={})[name]=
 name==="frame"?(p,len)=>{const curr=f(p,len);if(frameView?.buffer===curr.buffer&&frameView.byteOffset===p)assert.equal(curr,frameView);frameView=curr;owned.set(curr);assert.deepEqual(owned,new Float32Array(engine.memory.buffer,p,len));n++;}:
 name==="visual"?(p,len)=>{visual.set(v(p,len));assert.deepEqual(visual,new Float64Array(engine.memory.buffer,p,len));}:()=>0;
engine=new WebAssembly.Instance(wasm,imports).exports;engine._start();engine.select_deck(1);
for(let i=0;i<1000;i++)engine.tick(.01,0,0,0);
engine.project_visual(1,390/844,2);
const db=presentationPair(()=>{}),q=db.write();q.pose.set(visual.subarray(0,38));q.equipment[8]=2;
Object.assign(q.rect,{left:5,top:8,width:390,height:844});
const shown=db.commit(),before=shown.pose.slice(),ndc=new Float64Array(2);
assert(pickCoordinates(shown,shown.rect,200,430,ndc));assert.equal(ndc[0],0);
assert(!pickCoordinates(shown,{...shown.rect,width:410},200,430,ndc));
const original=frameView;engine.memory.grow(1);assert.equal(original.byteLength,0);engine.tick(.01,0,0,0);engine.project_visual(1,410/828,2);
assert.notEqual(frameView,original);assert.deepEqual(shown.pose,before);
const next=db.write();next.pose.fill(42);assert.deepEqual(shown.pose,before);assert.equal(shown.equipment[8],2);
assert.equal(db.commit(),next);assert.equal(db.write(),shown);
const plan=[780000,390,844,0,0];assert(engine.draw_plan(...plan)>0);assert.equal(engine.draw_plan(...plan),0);
console.log("PASS",n,"real frame callbacks, stable borrowed views, memory rebind, last-drawn rect, staged isolation and unchanged idle draw");
