import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";
const original=new WebAssembly.Module(readFileSync("components/menu_presentation/.wosy/artifacts/menu/dev/main/main"));
assert.deepEqual(WebAssembly.Module.imports(original).filter(x=>x.module==="menu_view").map(x=>x.name).sort(),["integer","text"]);
const source=new WebAssembly.Memory({initial:1});
const document={source:{memory:source},imports:Object.create(null),missing:Object.create(null)};
const port=browserPort({document,location:{href:"https://example.test/orbital/"},URL,WebAssembly,TextDecoder,String});
const binary=readFileSync(process.argv[2]??".wosy/artifacts/single_browser_world/dev/main/main");
const {instance}=await WebAssembly.instantiate(binary,{...port.imports,
 wasi_snapshot_preview1:{proc_exit(code){throw Error("Unexpected WASI exit "+code)}}});
const world=instance.exports;
port.attach(world);world.main();
const browser=port.imports.browser;
const root=browser.root(0), owner=browser.root(18), encoder=new TextEncoder();
const start=world.memory.buffer.byteLength-160;
function handle(key){
 const bytes=encoder.encode(key);
 new Uint8Array(world.memory.buffer).set(bytes,start);
 return browser.get(root,start,bytes.length);
}
const imports=handle("imports"), menu=handle("source"), missing=handle("missing");
assert.equal(world.opening_menu_text_bind(imports,missing),0);
assert.equal(Object.keys(document.imports).length,0);
assert.equal(world.opening_menu_text_bind(imports,owner),1);
const sink=document.imports.menu_view;
function verify(expected){
 const text=world.opening_menu_text_take();
 assert(text>1);
 assert.equal(browser.length(text),encoder.encode(expected).length);
 browser.encode(text,start,160);
 assert.equal(new TextDecoder().decode(new Uint8Array(world.memory.buffer,start,encoder.encode(expected).length)),expected);
 browser.release(text);
}
assert.equal(world.opening_menu_text_begin(missing),0);
assert.equal(world.opening_menu_text_begin(menu),1);
assert.equal(world.opening_menu_text_begin(menu),0);
const text=encoder.encode("missão ");
new Uint8Array(source.buffer).set(text,10);
sink.text(0,0,10,text.length);sink.integer(-42);
new Uint8Array(source.buffer).fill(0,10,10+text.length);
verify("missão -42");
assert.equal(world.opening_menu_text_begin(menu),1);
sink.text(0,0,65535,2);
assert.equal(world.opening_menu_text_take(),0);
assert.equal(world.opening_menu_text_begin(menu),1);
sink.integer(0);
verify("0");
for(const item of [missing,menu,imports,owner,root])browser.release(item);
console.log("PASS canonical Menu text imports bind into WOSY; UTF-8, integers, bounded spans and capture isolation pass");
