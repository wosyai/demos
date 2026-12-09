import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";
const module=new WebAssembly.Module(readFileSync("components/menu_presentation/.wosy/artifacts/menu/dev/main/main"));
const canonical=WebAssembly.Module.imports(module).filter(row=>row.module==="menu_ink_view").map(row=>row.name).sort();
const events=[], gradient={addColorStop(...args){events.push(["stop",...args]);}};
const ctx=Object.fromEntries(["beginPath","closePath","fill","save","restore","moveTo","lineTo","arc","stroke","fillText"]
 .map(key=>[key,(...args)=>events.push([key,...args])]));
ctx.createLinearGradient=(...args)=>{events.push(["gradient",...args]);return gradient;};
const menu={memory:new WebAssembly.Memory({initial:1})};
const encoder=new TextEncoder(), glyph=encoder.encode("monospace");
new Uint8Array(menu.memory.buffer).set(glyph,64);
const document={menu,ctx,labels:["Continue"],imports:Object.create(null)};
const box=browserPort({document,location:{href:"https://example.test/orbital/"},URL,WebAssembly,TextDecoder,String});
const input=readFileSync(process.argv[2]??".wosy/artifacts/single_browser_world/dev/main/main");
const {instance}=await WebAssembly.instantiate(input,{...box.imports,
 wasi_snapshot_preview1:{proc_exit(code){throw Error("Unexpected WASI exit "+code)}}});
const world=instance.exports;box.attach(world);world.main();
const browser=box.imports.browser,root=browser.root(0),owner=browser.root(18);
const at=world.memory.buffer.byteLength-64;
function get(key){const chars=encoder.encode(key);new Uint8Array(world.memory.buffer).set(chars,at);return browser.get(root,at,chars.length);}
const [imports,program,context,labels]=["imports","menu","ctx","labels"].map(get);
assert.equal(world.opening_menu_ink_bind(imports,owner),1);
const ink=document.imports.menu_ink_view;
assert.deepEqual(Object.keys(ink).sort(),canonical.filter(x=>x!=="thumb"));
assert.equal(world.opening_menu_ink_begin(program,context,labels),1);
ink.op(3);ink.op(0);ink.point(0,1,2);ink.point(1,3,4);ink.arc(3,4,2,0,1);ink.op(1);
ink.color(1,130,231,222,0.5);ink.line_cap(1);ink.stroke(1.5);
assert.equal(ctx.strokeStyle,"rgba(130,231,222,0.5)");assert.equal(ctx.lineCap,"round");assert.equal(ctx.lineWidth,1.5);
ink.gradient(1,0,9,2);ink.stop(0.5,10,20,30,1);ink.op(5);ink.op(2);
assert.equal(ctx.fillStyle,gradient);
ink.text(0,7,5,16,85,600,1,64,glyph.length);ink.op(4);
assert.equal(ctx.font,"600 16px monospace");assert.equal(ctx.textAlign,"center");
assert.equal(world.opening_menu_ink_finish(),1);
assert.deepEqual(events,[["save"],["beginPath"],["moveTo",1,2],["lineTo",3,4],["arc",3,4,2,0,1],
 ["closePath"],["stroke"],["gradient",1,0,9,2],["stop",0.5,"rgba(10,20,30,1)"],["fill"],["fillText","Continue",7,5,85],["restore"]]);
assert.equal(world.opening_menu_ink_begin(program,context,labels),1);
ink.text(0,7,5,16,85,600,1,65535,8);
assert.equal(world.opening_menu_ink_finish(),0);
for(const handle of [imports,program,context,labels,owner,root])browser.release(handle);
console.log("PASS canonical ordinary Menu Canvas paint commands in WOSY, without gesture or visor handlers");
