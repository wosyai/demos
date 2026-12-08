import assert from "node:assert/strict";
import {readFileSync,writeFileSync} from "node:fs";

const entry=process.argv[2]??new URL("../.wosy/artifacts/app/dev/main/main",import.meta.url);
const module=new WebAssembly.Module(readFileSync(entry));
const imports={};
for(const {module:space,name,kind} of WebAssembly.Module.imports(module)){
  assert.equal(kind,"function");
  (imports[space]??={})[name]=()=>{};
}
const centers=[[44,18,-35],[-36,-18,-43],[-10,39,31]];
let engine, batches=0;
imports.orbital.indexed=(p,words,q,count,kind,base,first)=>{
  if(kind!==7)return;
  assert.deepEqual([base,first],[0,0]);
  assert.equal(words%8,0);
  assert.equal(count%3,0);
  const v=new Float32Array(engine.memory.buffer,p,words);
  const ix=new Uint16Array(engine.memory.buffer,q,count);
  const tags=centers.map(()=>new Map());
  const geometry=centers.map(()=>[]);
  function site(x){
    const index=centers.findIndex(row=>Math.abs(x-row[0])<10);
    assert.notEqual(index,-1,"the authored indexed mesh belongs to an actual satellite");
    return index;
  }
  for(let i=0;i<words;i+=8){
    const row=tags[site(v[i])],tag=v[i+7].toFixed(2);
    row.set(tag,(row.get(tag)??0)+1);
  }
  const expected=[["0.12","1.31","1.32","1.33"],["0.12","1.31","1.32","1.37","1.39"],["0.12","1.31","1.32","1.38"]];
  assert.deepEqual(tags.map(row=>[...row.keys()].sort()),expected);
  assert.deepEqual(tags.map(row=>row.get("0.12")),[72,72,72],"all nine existing physical fixture cues retain their tag");
  for(const index of ix){
    assert(index<words/8);
    const start=index*8;
    geometry[site(v[start])].push(...v.subarray(start,start+8));
  }
  if(process.argv[3])writeFileSync(process.argv[3],JSON.stringify({centers,geometry}));
  batches++;
};
engine=new WebAssembly.Instance(module,imports).exports;
engine._start();engine.reset();engine.select_deck(1);engine.tick(0,0,0,0);
assert.equal(batches,1);
console.log("PASS exact WOSY geometry: radiator, dish, rack and photovoltaic finishes, with nine original control fixtures unchanged");
