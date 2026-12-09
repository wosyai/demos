import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";
const href="https://example.test/orbital/";
const memory=new WebAssembly.Memory({initial:1});
function attributes(){
 const values=new Map();
 return {values,setAttribute(key,value){values.set(key,value);},removeAttribute(key){values.delete(key);},getAttribute(key){return values.get(key)??null;}};
}
const node={textContent:"",...attributes()}, root=attributes();
const document={URL:href,memory,documentElement:root,title:"Initial",opening_native_request(){return 0},opening_resource_count(){return 0},
 getElementById(key){return key==="status"?node:null}};
const coarse={matches:true}, motion={matches:false};
const box=browserPort({document,location:{href},URL,fetch,WebAssembly,String,TextDecoder,
 matchMedia(query){return {"(pointer:coarse)":coarse,"(prefers-reduced-motion: reduce)":motion}[query]}});
const file=readFileSync(process.argv[2]??".wosy/artifacts/single_browser_world/dev/main/main");
const {instance}=await WebAssembly.instantiate(file,{...box.imports,
 wasi_snapshot_preview1:{proc_exit(code){throw Error("Unexpected WASI exit "+code)}}});
const world=instance.exports;box.attach(world);world.main();
const abi=box.imports.browser, owner=abi.root(0);
assert.equal(world.opening_accept_selector(owner),1);
const bytes=new Uint8Array(memory.buffer), encoder=new TextEncoder();
function put(at,value){const encoded=encoder.encode(value);bytes.set(encoded,at);return encoded.length;}
assert.equal(world.opening_document_has_text(16,put(16,"status")),0);
world.opening_document_title(32,put(32,"Orbital: Abertura"));
assert.equal(document.title,"Orbital: Abertura");
world.opening_document_text(16,6,64,put(64,"<b>Órbita</b>"));
assert.equal(node.textContent,"<b>Órbita</b>");
assert.equal(world.opening_document_has_text(16,6),1);
world.opening_document_text(16,6,65530,20);
assert.equal(node.textContent,"<b>Órbita</b>");
world.opening_declare_media(1,128,put(128,"(pointer:coarse)"));
world.opening_declare_media(2,192,put(192,"(prefers-reduced-motion: reduce)"));
assert.equal(world.opening_media_matches(1),1);
assert.equal(world.opening_media_matches(2),0);
motion.matches=true;
assert.equal(world.opening_media_matches(2),1);
assert.equal(world.opening_media_matches(8),0);
const name=put(300,"wosy-opening"), value=put(350,"loading");
world.opening_write_data(300,name,350,value);
assert.equal(root.values.get("data-wosy-opening"),"loading");
assert.equal(world.opening_data_equals(300,name,350,value),1);
assert.equal(world.opening_data_equals(300,name,350,4),0);
world.opening_erase_data(300,name);
assert.equal(root.values.size,0);
world.opening_write_data(400,put(400,"x> onclick"),350,value);
assert.equal(root.values.size,0);
world.opening_set_aria(16,6,415,put(415,"label"),450,put(450,"Abrir"));
assert.equal(node.values.get("aria-label"),"Abrir");
world.opening_set_aria(16,6,470,put(470,"bad1"),450,5);
assert.equal(node.values.size,1);
abi.release(owner);
console.log("PASS WOSY opening document uses inert text, bounded source spans, and live browser media facts");
