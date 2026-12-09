import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";
const canonical=new WebAssembly.Module(readFileSync("components/menu_presentation/.wosy/artifacts/menu/dev/main/main"));
const expected=new Set(WebAssembly.Module.imports(canonical)
 .filter(row=>row.module==="native_document").map(row=>row.name));
const source={memory:new WebAssembly.Memory({initial:1})}, attrs=new Map(), pause={marker:19,
 setAttribute(name,value){attrs.set(name,value);}};
const document={source,imports:Object.create(null),getElementById(key){return key==="pause-heading"?pause:null;}};
const box=browserPort({document,location:{href:"https://example.test/orbital/"},URL,WebAssembly,TextDecoder,String});
const input=readFileSync(process.argv[2]??".wosy/artifacts/single_browser_world/dev/main/main");
const {instance}=await WebAssembly.instantiate(input,{...box.imports,
 wasi_snapshot_preview1:{proc_exit(code){throw Error("Unexpected WASI exit "+code)}}});
const world=instance.exports;box.attach(world);world.main();
const browser=box.imports.browser,root=browser.root(0),owner=browser.root(18),encoder=new TextEncoder();
const at=world.memory.buffer.byteLength-64;
function get(target,key){const chars=encoder.encode(key);new Uint8Array(world.memory.buffer).set(chars,at);return browser.get(target,at,chars.length);}
const imports=get(root,"imports"), model=get(root,"source");
assert.equal(world.opening_menu_document_bind(imports,owner),1);
const port=document.imports.native_document;
assert.equal(Object.keys(port).length,7);
for(const key of Object.keys(port))assert(expected.has(key));
for(const key of ["keyboard_flags","event_effect","listen","focus_matches"])assert(!Object.hasOwn(port,key));
function authored(address,text){const bytes=encoder.encode(text);new Uint8Array(source.memory.buffer).set(bytes,address);return bytes.length;}
const id=64, text=128, copy=authored(text,"Pausa técnica "), size=authored(id,"pause-heading");
assert.equal(world.opening_menu_document_begin(model),1);
port.stage_text(0,0,text,copy);
port.stage_integer(0,12);
port.present_text(0,0,id,size);
port.present_text(0,1,id,size);
assert.equal(pause.textContent,"Pausa técnica 12");
assert.equal(attrs.get("aria-label"),pause.textContent);
port.hidden(id,size,1);port.disabled(id,size,1);
assert.equal(pause.hidden,true);assert.equal(pause.disabled,true);
port.select_node(id,size);
const selected=world.opening_menu_document_take(), marker=get(selected,"marker");
assert.equal(browser.numeric(marker),19);
assert.equal(world.opening_menu_document_finish(),1);
assert.equal(world.opening_menu_document_begin(model),1);
port.present_text(0,0,id,size);
assert.equal(pause.textContent,"Pausa técnica 12");
port.text(id,size,source.memory.buffer.byteLength-1,2);
assert.equal(world.opening_menu_document_finish(),0);
for(const handle of [marker,selected,imports,model,owner,root])browser.release(handle);
console.log("PASS bounded canonical Menu label, ordinary presentation and lookup callbacks in WOSY");
