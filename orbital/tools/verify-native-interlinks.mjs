import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {nativeBoot,nativeBootExports,nativeBootInterlinks} from "../web/browser-boundary.mjs";
const [shellFile,engineFile,missionFile,warningFile,driftFile]=process.argv.slice(2);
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
const providers=new Map([[0,engine]]);
for(const [slot,ns,consumer] of [[1,"mission_scene",wasm(missionFile)],[8,"warning_scene",wasm(warningFile)],...(driftFile?[[13,"drift_scene",wasm(driftFile)]]:[])]){
 const imports=nativeBootInterlinks(document,consumer,slot,providers);
 const expected=WebAssembly.Module.imports(consumer).filter(x=>x.module===ns).map(x=>x.name);
 assert.deepEqual(Object.keys(imports),[ns]);
 assert.deepEqual(Object.keys(imports[ns]),expected);
 for(const key of expected)assert.equal(imports[ns][key],engine[key]);
 assert(new WebAssembly.Instance(consumer,{...makeImports(consumer),...imports}));
 assert.throws(()=>nativeBootInterlinks(document,consumer,slot,new Map),ReferenceError);
 assert.throws(()=>nativeBootInterlinks(document,consumer,slot,new Map([[0,Object.create(null)]])),WebAssembly.LinkError);
}
for(const slot of [-1,0,2,3,9,100])assert.deepEqual(Object.keys(nativeBootInterlinks(document,wasm(warningFile),slot,new Map)),[]);
console.log("PASS exact authored shell links to real imported engine function identities and rejects missing producers");
