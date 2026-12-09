import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";
const expected=WebAssembly.Module.imports(new WebAssembly.Module(readFileSync("components/menu_presentation/.wosy/artifacts/menu/dev/main/main")));
const encoder=new TextEncoder(), held=new WebAssembly.Memory({initial:1});
const target={textContent:"Fallback",hidden:false,matches(query){return query===":hover"},isSameNode(other){return other===this},
 getBoundingClientRect(){return {left:12,top:24,width:88,height:32}}};
const leaves=[];
const nodeBytes=encoder.encode("pause-heading"),textBytes=encoder.encode("Continue");
new Uint8Array(held.buffer).set(nodeBytes,24);new Uint8Array(held.buffer).set(textBytes,64);
const menu={memory:held,interface_document_node(slot){
 assert.equal(slot,1);document.menuDocument.native_document.select_node(24,nodeBytes.length);
},interface_shortcut_text_node(slot){
 assert.equal(slot,1);document.menuDocument.native_document.select_node(24,nodeBytes.length);
},menu_position(...args){leaves.push(args);}};
const document={menu,imports:Object.create(null),menuDocument:Object.create(null),activeElement:target,
 getElementById(name){return name==="pause-heading"?target:null;}};
const box=browserPort({document,location:{href:"https://example.test/orbital/"},URL,WebAssembly,TextDecoder,String,JSON});
const input=readFileSync(process.argv[2]??".wosy/artifacts/single_browser_world/dev/main/main");
const {instance}=await WebAssembly.instantiate(input,{...box.imports,
 wasi_snapshot_preview1:{proc_exit(code){throw Error("Unexpected WASI exit "+code)}}});
const world=instance.exports;box.attach(world);world.main();
const browser=box.imports.browser,root=browser.root(0),owner=browser.root(18),json=browser.root(22);
const at=world.memory.buffer.byteLength-4096, raw=new Uint8Array(world.memory.buffer);
function key(name){const chars=encoder.encode(name);raw.set(chars,at);return chars.length;}
function get(name){return browser.get(root,at,key(name));}
function unpack(handle){
 assert(handle>1);
 new Float64Array(world.memory.buffer,at+64,2).set([1,handle]);
 const text=browser.call(json,at,key("stringify"),at+64,1);
 const bytes=browser.encode(text,at+128,3072);
 const result=JSON.parse(new TextDecoder().decode(raw.subarray(at+128,at+128+bytes)));
 browser.release(text);browser.release(handle);return result;
}
const native=get("imports"), nativeMenu=get("menuDocument"), menuHandle=get("menu");
assert.equal(world.opening_menu_surface_bind(native,owner),1);
assert.equal(world.opening_menu_document_bind(nativeMenu,owner),1);
for(const group of ["menu_layout_view","menu_surface_view"])for(const name of Object.keys(document.imports[group]))
 assert(expected.some(row=>row.module===group&&row.name===name));
const {menu_layout_view:layout,menu_surface_view:surface}=document.imports;
assert(!Object.hasOwn(surface,"motion_field"));
assert.equal(world.opening_menu_layout_begin(),1);
layout.rect(0,2,4,100,32);layout.rect(1,4,5,160,144);
assert.deepEqual(unpack(world.opening_menu_layout_end()),[[0,2,4,100,32],[1,4,5,160,144]]);
assert.equal(world.opening_menu_surface_begin(menuHandle,5,10),1);
assert.equal(surface.select_row(1),1);
assert.deepEqual([0,1,2,3,4,5].map(surface.node_field),[12,24,88,32,1,1]);
surface.position(100,200,320,44);assert.deepEqual(leaves,[[5,10,100,200,320,44]]);
surface.text(0,64,textBytes.length);
surface.row(1,2,10,20,90,42,1,0,3,0,0);
assert.deepEqual(unpack(world.opening_menu_surface_finish()),[null,[[[10,20,90,42],["Continue",null,null],[1,2,1,0,3,0,0]]]]);
for(const handle of [native,nativeMenu,menuHandle,json,owner,root])browser.release(handle);
console.log("PASS canonical ordinary Menu surface and layout receipts captured in WOSY; no motion or visor operation");
