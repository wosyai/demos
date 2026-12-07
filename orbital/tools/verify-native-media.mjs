import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {pathToFileURL} from "node:url";
const {nativeBoot,nativeBootExports,nativeDocument,registerNativeBootEvents}=await import(pathToFileURL(process.argv[2]));
const watches=[],received=[];
function watch(query){
 const target={query,matches:false,registration:null,addEventListener(type,accept){
  assert.equal(this.registration,null);
  this.registration={type,accept};
 }};
 watches.push(target);
 return target;
}
const document={
 defaultView:{matchMedia:watch},documentElement:{setAttribute(){},removeAttribute(){}},
 getElementById(){return null;}
};
const memory=new WebAssembly.Memory({initial:1});
const port=nativeDocument(document);port.attach(memory);
const {listen_media,media_matches}=port.imports.native_document;
const bytes=new TextEncoder().encode("screen and (min-width: 80em)");
new Uint8Array(memory.buffer,0,bytes.length).set(bytes);
assert.throws(()=>media_matches(21),ReferenceError);
assert.throws(()=>listen_media(21,32,45,0,0),RangeError);
port.registerEvents((slot,operation,event)=>received.push([slot,operation,event]),listen_media,21,32,45,0,bytes.length);
const first=watches[0];
assert.equal(first.query,"screen and (min-width: 80em)");
assert.equal(first.registration.type,"change");
assert.equal(media_matches(21),0);
first.matches=true;
const widened={type:"change",matches:true};
first.registration.accept(widened);
assert.deepEqual(received,[[32,45,widened]]);
assert.equal(media_matches(21),1);
assert.throws(()=>port.registerEvents(()=>{},listen_media,21,32,45,0,bytes.length),RangeError);
assert.equal(watches.length,1);
if(process.argv[3]){
 await nativeBoot(document,{dataset:{wosyShell:readFileSync(process.argv[3]).toString("base64"),wosyAssets:"{}"}},()=>{},"?entry=orbital");
 const wasm=nativeBootExports(document);
 assert.ok(wasm);
 assert.throws(()=>wasm.opening_desktop_matches(),ReferenceError);
 registerNativeBootEvents(document,(slot,operation,event)=>received.push([slot,operation,event]),wasm.opening_desktop_events);
 const desktop=watches[1];
 assert.equal(desktop.query,"(any-pointer: fine) and (any-hover: hover)");
 assert.equal(wasm.opening_desktop_matches(),0);
 desktop.matches=true;
 desktop.registration.accept(widened);
 assert.deepEqual(received.at(-1),[0,0,widened]);
 assert.equal(wasm.opening_desktop_matches(),1);
 assert.throws(()=>wasm.opening_coarse_pointer(),ReferenceError);
 assert.throws(()=>wasm.opening_reduced_motion(),ReferenceError);
 wasm.opening_display_facts();
 const coarse=watches[2],motion=watches[3];
 assert.deepEqual([coarse.query,motion.query],["(pointer:coarse)","(prefers-reduced-motion: reduce)"]);
 assert.equal(coarse.registration,null);
 assert.equal(motion.registration,null);
 assert.equal(wasm.opening_coarse_pointer(),0);
 assert.equal(wasm.opening_reduced_motion(),0);
 coarse.matches=true;motion.matches=true;
 assert.equal(wasm.opening_coarse_pointer(),1);
 assert.equal(wasm.opening_reduced_motion(),1);
 assert.throws(()=>wasm.opening_display_facts(),RangeError);
}
console.log("PASS unchanged media event transport for unrelated query and checked live native observations");
