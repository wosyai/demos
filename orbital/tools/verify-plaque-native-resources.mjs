import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const [plaque,shell]=process.argv.slice(2);
const load=(path,callbacks,signal)=>{
 const module=new WebAssembly.Module(readFileSync(path));
 const imports=Object.create(null);
 for(const entry of WebAssembly.Module.imports(module)){
  const name=entry.module+"."+entry.name;
  (imports[entry.module]??=Object.create(null))[entry.name]=callbacks[name]??(()=>{
   throw new Error(signal+": unexpected native callback "+name);
  });
 }
 return new WebAssembly.Instance(module,imports).exports;
};
const decoder=new TextDecoder('utf-8',{fatal:true}),words=[];
const plaquePolicy=load(plaque,{
 "plaque_view.copy":(slot,p,n)=>{words[slot]=decoder.decode(new Uint8Array(plaquePolicy.memory.buffer,p,n));}
},"plaque");
plaquePolicy._start();plaquePolicy.plaque_copy(0);
let path;
const opening=load(shell,{
 "native_boot_resource.resource_name":(p,n)=>{path=decoder.decode(new Uint8Array(opening.memory.buffer,p,n));}
},"opening");
const resource=slot=>{path=null;opening.opening_asset_name(slot);assert(path);return path;};
const get=plaquePolicy.plaque_native_resource;
const fonts=Array.from({length:get(0,0)},(_,slot)=>({
 family:words[get(4,slot)],asset:resource(get(1,slot)),weight:plaquePolicy.plaque_binding(2,slot),
}));
assert.deepEqual(fonts,[
 {family:"Plaque Wosy Sans",asset:"assets/wosy-original-semibold.woff2",weight:600},
 {family:"Plaque Wosy Annotation",asset:"assets/wosy-original-annotation.woff2",weight:400},
]);
assert.equal(resource(get(2,0)),"assets/woby-original-chalk.webp");
assert.equal(resource(get(3,0)),"web/shaders/wosy-wall-plaque-wosy-vertex-1.glsl");
assert.equal(resource(get(3,1)),"web/shaders/wosy-wall-plaque-wosy-fragment-2.glsl");
assert.equal(words[get(5,0)],"The Wosy chalkboard art did not finish loading.");
const layout=plaquePolicy.plaque_native_layout;
assert.deepEqual(Array.from({length:layout(0,0)},(_,i)=>words[layout(1,i)]),["link","start","controls"]);
assert.equal(layout(2,0),3);
assert.deepEqual(Array.from({length:layout(0,0)},(_,i)=>layout(3,i)),[3,3,3]);
console.log("PASS exact WOSY-declared plaque resources, families, weights, timeout and action layout");
