import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";
const canonical=new WebAssembly.Module(readFileSync("components/menu_presentation/.wosy/artifacts/menu/dev/main/main"));
const expected=new Set(WebAssembly.Module.imports(canonical)
 .filter(row=>row.module==="native_document").map(row=>row.name));
const source={memory:new WebAssembly.Memory({initial:1})}, attrs=new Map(), classes=new Map(), style=new Map(), pause={marker:19,
 setAttribute(name,value){attrs.set(name,value);},hasAttribute(name){return attrs.has(name);},removeAttribute(name){attrs.delete(name);},
 classList:{toggle(name,value){classes.set(name,value)}},
 style:{getPropertyValue(key){return style.get(key)??""},setProperty(key,value){style.set(key,value);},removeProperty(key){style.delete(key);}}};
const added=new Map();
const menuButton={addEventListener(name,fn){assert.equal(name,"click");added.set(name,fn);},
 removeEventListener(name,fn){assert.equal(added.get(name),fn);added.delete(name);}};
const document={source,imports:Object.create(null),getElementById(key){return key==="pause-heading"?pause:key==="menu"?menuButton:null;}};
const box=browserPort({document,location:{href:"https://example.test/orbital/"},URL,WebAssembly,TextDecoder,String,Number});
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
assert.equal(Object.keys(port).length,15);
for(const key of Object.keys(port))assert(expected.has(key));
for(const key of ["keyboard_flags","event_effect","listen_global","focus_matches"])assert(!Object.hasOwn(port,key));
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
const data=authored(256,"data-state");const label=authored(300,"expanded");const className=authored(330,"menu-visible");
port.set_attribute(id,size,256,data,text,copy);
assert.equal(port.has_attribute(id,size,256,data),1);
port.erase_attribute(id,size,256,data);
assert.equal(port.has_attribute(id,size,256,data),0);
port.aria(id,size,300,label,text,copy);
assert.equal(attrs.get("aria-expanded"),"Pausa técnica ");
port.class_toggle(id,size,330,className,1);assert.equal(classes.get("menu-visible"),true);
port.select_node(id,size);
const selected=world.opening_menu_document_take(), marker=get(selected,"marker");
assert.equal(browser.numeric(marker),19);
const width=authored(440,"width"), auto=authored(470,"auto");
port.style_number(id,size,440,width,12.5,2);assert.equal(style.get("width"),"12.5px");
port.style_keyword(id,size,440,width,470,auto);assert.equal(style.get("width"),"auto");
port.style_keyword(id,size,440,width,470,0);assert(!style.has("width"));
assert.equal(world.opening_menu_document_style_target(selected),1);
document.imports.native_dom.style_pixel(440,width,2.125,2);assert.equal(style.get("width"),"2.13px");
assert.equal(world.opening_menu_document_finish(),1);
assert.equal(world.opening_menu_document_begin(model),1);
port.present_text(0,0,id,size);
assert.equal(pause.textContent,"Pausa técnica 12");
port.text(id,size,source.memory.buffer.byteLength-1,2);
assert.equal(world.opening_menu_document_finish(),0);
assert.equal(world.opening_menu_document_begin(model),1);
const invalid=authored(350,"onclick");
port.set_attribute(id,size,350,invalid,text,copy);
assert(!attrs.has("onclick"));
assert.equal(world.opening_menu_document_finish(),0);
assert.equal(world.opening_menu_document_begin(model),1);
const button=authored(510,"menu"), click=authored(535,"click");
port.listen(0,7,510,button,535,click);
assert(added.has("click"));
added.get("click")({isTrusted:true});
assert.equal(world.opening_menu_document_finish(),1);
world.opening_menu_document_clear_clicks();assert.equal(added.size,0);
assert.equal(world.opening_menu_document_begin(model),1);
const keydown=authored(544,"keydown");
port.listen(0,7,510,button,544,keydown);
assert.equal(added.size,0);
assert.equal(world.opening_menu_document_finish(),0);
for(const handle of [marker,selected,imports,model,owner,root])browser.release(handle);
console.log("PASS bounded canonical Menu label, ordinary presentation and lookup callbacks in WOSY");
