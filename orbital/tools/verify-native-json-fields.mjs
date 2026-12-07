import assert from "node:assert/strict";
import { pathToFileURL } from "node:url";
const boundary=process.argv[2]?pathToFileURL(process.argv[2]):new URL("../web/browser-boundary.mjs",import.meta.url);
const {nativeJsonFields}=await import(boundary);
const bridge=nativeJsonFields(),memory=new WebAssembly.Memory({initial:1});
bridge.attach(memory);
const encode=new TextEncoder(),read=bridge.imports.native_json_fields.read;
function fact(path,mode=0,index=0,slot=0,lane=0){
 const utf8=encode.encode(path);new Uint8Array(memory.buffer,12,utf8.length).set(utf8);
 return read(12,utf8.length,index,slot,lane,mode);
}
// An unrelated observational document: route-like data, no glTF/presentation names.
const doc={observations:[{samples:[{readings:[0,-9,17]},null,{readings:["--"]}]},{samples:[]}],"flux/alpha":{"~unit":"µW 🌌"}};
assert.throws(()=>fact("/observations"),ReferenceError);
bridge.withSource(doc,()=>{
 assert.equal(fact("/observations/$0/samples/$1/readings/$2",1,0,0,1),-9);
 assert.equal(fact("/observations/$0/samples/$1",0,0,1),3);
 assert.equal(fact("/observations/$0/samples/$1/readings/$2",0,0,2,0),2);
 assert.equal(fact("/observations/$0/samples/$1",4,0,1),0);
 assert.equal(fact("/observations/$0/samples",2,1),0);
 assert.equal(fact("/observations/not-an-index",0),0);
 assert.equal(fact("/__proto__",0),0);
 assert.throws(()=>fact("/flux~2alpha"),RangeError);
 const length=fact("/flux~1alpha/~0unit",5);
 const text=()=>String.fromCharCode(...Array.from({length},(_,i)=>bridge.unit(i)));
 assert.equal(text(),"µW 🌌");
 assert.throws(()=>bridge.withSource({v:"different"},()=>{fact("/v",5);throw new Error("nested observation");}),/nested observation/);
 assert.equal(text(),"µW 🌌");
});
assert.throws(()=>fact("/observations"),ReferenceError);
console.log("Generic qualified JSON observations: nested index, missing/null/bad number, escaped keys, UTF-16 and restored synchronous borrow");
