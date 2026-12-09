import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";
const canonical=new WebAssembly.Module(readFileSync("components/menu_presentation/.wosy/artifacts/menu/dev/main/main"));
assert.deepEqual(WebAssembly.Module.imports(canonical).filter(row=>row.module==="menu_observation_view").map(row=>row.name).sort(),
 ["lane","length"]);
const document={records:[null,false,true,7,"🎮",[undefined,false],{labels:[12,undefined,"A"],enabled:true},NaN,()=>{}],imports:Object.create(null)};
const box=browserPort({document,location:{href:"https://example.test/orbital/"},URL,WebAssembly,TextDecoder,String,Number,JSON});
const input=readFileSync(process.argv[2]??".wosy/artifacts/single_browser_world/dev/main/main");
const {instance}=await WebAssembly.instantiate(input,{...box.imports,
 wasi_snapshot_preview1:{proc_exit(code){throw Error("Unexpected WASI exit "+code)}}});
const world=instance.exports;box.attach(world);world.main();
const browser=box.imports.browser,root=browser.root(0),owner=browser.root(18),encoder=new TextEncoder();
const at=world.memory.buffer.byteLength-64;
function get(key){const chars=encoder.encode(key);new Uint8Array(world.memory.buffer).set(chars,at);return browser.get(root,at,chars.length);}
const [records,imports]=["records","imports"].map(get);
assert.equal(world.opening_menu_observation_bind(imports,owner),1);
assert.equal(world.opening_menu_observation_begin(records),1);
assert.equal(world.opening_menu_observation_begin(records),0);
const port=document.imports.menu_observation_view;
const text=value=>[5,value.length,...value.split("").map(unit=>unit.charCodeAt(0))];
const expected=[[1],[2],[3],[4,7],text("🎮"),[6,2,0,2],[7,2,...text("labels"),6,3,4,12,0,...text("A"),...text("enabled"),3],[4,NaN],[0]];
for(const [i,record] of expected.entries())assert.deepEqual(Array.from({length:port.length(i)},(_,j)=>port.lane(i,j)),record);
world.opening_menu_observation_end();
assert.equal(port.length(0),-1);
for(const handle of [records,imports,owner,root])browser.release(handle);
console.log("PASS exact canonical Menu observation wire preserves nested values and UTF-16 in WOSY");
