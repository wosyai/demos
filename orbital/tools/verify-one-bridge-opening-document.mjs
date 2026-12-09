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
const events=Object.fromEntries(["listen","listen_media","listen_options","listen_global_options","broadcast_pairs"]
 .map(name=>[name,()=>{throw Error("Event callback should never run in this fixture")}]));
const incomplete={...events};delete incomplete.broadcast_pairs;
const document={URL:href,memory,documentElement:root,title:"Initial",imports:{},events,incomplete,opening_native_request(){return 0},opening_resource_count(){return 0},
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
world.opening_document_stage(0,0,500,put(500,"Pronto"));
world.opening_document_stage(0,1,520,put(520,", capitão"));
world.opening_document_present(0,0,16,6);
assert.equal(node.textContent,"Pronto, capitão");
world.opening_document_present(0,1,16,6);
assert.equal(node.values.get("aria-label"),"Pronto, capitão");
world.opening_document_stage(0,1,65535,3);
node.textContent="reset";
world.opening_document_present(0,0,16,6);
assert.equal(node.textContent,"reset");
world.opening_document_stage(1024,0,500,6);
world.opening_document_present(1024,0,16,6);
assert.equal(node.textContent,"reset");
const host=abi.root(18);
function object(key){
 const address=world.memory.buffer.byteLength-64, encoded=encoder.encode(key);
 new Uint8Array(world.memory.buffer).set(encoded,address);return abi.get(owner,address,encoded.length);
}
const imports=object("imports"), broken=object("incomplete"), provider=object("events");
assert.equal(world.opening_document_namespace(imports,host,broken),0);
assert.equal(Object.keys(document.imports).length,0);
assert.equal(world.opening_document_namespace(imports,host,provider),1);
const selector=new WebAssembly.Module(readFileSync("components/flight_session/.wosy/artifacts/shell/dev/main/main"));
const expected=WebAssembly.Module.imports(selector).filter(x=>x.module==="native_document").map(x=>x.name).sort();
assert.deepEqual(Object.keys(document.imports.native_document).sort(),expected);
for(const name of Object.keys(events))assert.equal(document.imports.native_document[name],events[name]);
assert.equal(world.opening_selector_state(),0);
assert.equal(world.opening_selector_route(),-1);
assert.equal(world.opening_begin_selector(0,host,provider),-1);
assert.equal(world.opening_selector_state(),-1);
assert.equal(world.opening_selector_route(),-1);
for(const handle of [provider,broken,imports,host,owner])abi.release(handle);
console.log("PASS WOSY opening document uses inert text, bounded source spans, and live browser media facts");
