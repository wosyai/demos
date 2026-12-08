import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {nativeBoot,nativeBootExports,nativeMemoryRecords,nativeBootMemoryRecords} from "../web/browser-boundary.mjs";

const shell=readFileSync(process.argv[2]);
const attrs=new Map();
const doc={defaultView:{},getElementById:()=>null,baseURI:"https://example.invalid/demo/",documentElement:{
 setAttribute(name,value){attrs.set(name,value);},removeAttribute(name){attrs.delete(name);}
}};
await nativeBoot(doc,{dataset:{wosyShell:shell.toString("base64"),wosyAssets:"{}"}},()=>{},"?entry=orbital");
assert.ok(nativeBootExports(doc),"real compiled shell did not boot");
const seen=new Map(),records=nativeBootMemoryRecords(doc,(id,row)=>seen.set(id,row));
const memory=new WebAssembly.Memory({initial:2,maximum:4});
records.attach(memory);
const rules={
 avatar_rig:[0,Float64Array,28,false],material_art:[1,Float64Array,132,false],sky_art:[2,Float64Array,37,false],
 hud_view:[3,Float64Array,23,2],earth_tiles:[4,Float64Array,19,false],
 entry_shell:[5,Float32Array,6144,false],visual:[6,Float64Array,64,true],frame:[7,Float32Array,38,true]
};
assert.deepEqual(Object.keys(records.imports),Object.keys(rules));
for(const [name,[id,Type,count,stable]] of Object.entries(rules)){
 const p=32,a=new Type(memory.buffer,p,count);
 a.fill(id+0.25);
 records.imports[name](p,count);
 const first=seen.get(id);
 if(stable===2){
  assert.equal(first,count);
  assert.throws(()=>records.retained(id),/not retained/);
  assert.throws(()=>records.imports[name](p+1,count),/native memory span/);
  assert.throws(()=>records.imports[name](memory.buffer.byteLength-8,count),/native memory span/);
  assert.throws(()=>records.imports[name](p,count-1),/Invalid native memory record/);
  continue;
 }
 assert.ok(first instanceof Type);
 assert.equal(first.length,count);
 assert.equal(first[0],id+0.25);
 a[0]=100+id;
 assert.equal(first[0],id+0.25,"native memory leaked through synchronous record");
 records.imports[name](p,count);
 assert.equal(seen.get(id)[0],100+id);
 if(id)assert.throws(()=>records.imports[name](p,count-1),/Invalid native memory record/);
 if(stable){assert.equal(first,seen.get(id));assert.equal(first,records.retained(id));}
 else{assert.notEqual(first,seen.get(id));assert.throws(()=>records.retained(id),/not retained/);}
}
const rawView=new Float64Array(memory.buffer,32,64);
for(let index=0;index<rawView.length;index++)rawView[index]=index+0.25;
records.imports.visual(32,64);
for(const [window,[first,extent]] of [[0,38],[38,3],[44,2],[46,2],[49,4],[54,4]].entries()){
 const slice=records.view(6,window);
 assert.equal(slice.buffer,records.retained(6).buffer);
 assert.equal(slice.length,extent);assert.equal(slice[0],first+0.25);
}
assert.throws(()=>records.view(3,0),/not retained/);
assert.throws(()=>records.view(6,6),/Invalid native memory record window/);
memory.grow(1);
const newFrame=new Float32Array(memory.buffer,32,38);newFrame[0]=82.5;
records.imports.frame(32,38);
assert.equal(records.retained(7)[0],82.5);
const alternative=nativeMemoryRecords([["axis_points",0,-1,0]],(slot,array)=>{
 assert.equal(slot,0);assert.deepEqual([...array],[2,4,8]);
});
alternative.attach(memory);
new Float32Array(memory.buffer,64,3).set([2,4,8]);
alternative.imports.axis_points(64,3);
assert.throws(()=>nativeMemoryRecords([["bad",7,1,0]],()=>{}),/Unknown native memory record type/);
assert.throws(()=>nativeMemoryRecords([["same",0,1,0],["same",0,1,0]],()=>{}),/Invalid native memory record descriptor/);
console.log("PASS eight authored memory record descriptors, retained identity, memory growth, independent differently shaped record and rejection of mismatched descriptors.");

if(process.argv[3]){
 const actual=new WebAssembly.Module(readFileSync(process.argv[3]));
 const products=new Map();
 const actualPort=nativeBootMemoryRecords(doc,(id,row)=>products.set(id,row));
 const game=new WebAssembly.Instance(actual,{orbital:{indexed(){},hands(){},...actualPort.imports},wasi_snapshot_preview1:{proc_exit(status){throw Error("Native process exited: "+status);}}}).exports;
 actualPort.attach(game.memory);
 game._start();game.select_deck(1);
 game.celestial_profile();game.material_profile();game.quality_plan(800,600,1,0);game.project_viewport(1,800,600,0);game.hud_view();
 assert.deepEqual([...products.keys()],[2,1,6,3]);
 assert.deepEqual([...products.values()].map(row=>typeof row==="number"?row:row.length),[37,132,64,23]);
 assert.equal(actualPort.view(6,0).length,38);
 assert.deepEqual([0,1,2].map(game.quality_raster_value),[800,600,1]);
 console.log("PASS exact engine typed records cross the real opening receiver ABI");
}
