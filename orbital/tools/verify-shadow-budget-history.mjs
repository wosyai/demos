import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
// Bridge records the exact output of the shipped WOSY budget.
const binary=new WebAssembly.Module(readFileSync(process.argv[2])), imports={};
let engine, budget;
for(const {module,name} of WebAssembly.Module.imports(binary)) (imports[module]??={})[name]=()=>0;
imports.orbital.render_budget=(p,n)=>budget=Array.from(new Float64Array(engine.memory.buffer,p,n));
engine=new WebAssembly.Instance(binary,imports).exports;
engine._start();engine.select_deck(1);engine.tick(0,0,0,0);
const sample=(ms,software=1)=>{
 engine.quality_adapt(ms,1,0,software);engine.quality_plan(1280,720,1,0);
 return budget[2];
};
const limit=.69;
const first=sample(45);
for(let i=0;i<20;i++)sample(45);
const settled=sample(45);
engine.input_key(4,1);engine.input_advance(16.7,1);
const moving=sample(60);
engine.input_key(4,0);
engine.select_deck(1);engine.tick(0,0,0,0);
const later=[];
for(let i=0;i<24;i++)later.push(sample(75));
assert(first<limit&&moving<limit&&settled>limit);
assert(later.at(-1)>limit);
assert.equal(engine.quality_shadow(0,1,0,4096),1536*2);
console.log(JSON.stringify({first,moving,settled,settleFrame:later.findIndex(x=>x>limit)+1,shadowMapProfile:1536,shadowMapChanged:false}));
