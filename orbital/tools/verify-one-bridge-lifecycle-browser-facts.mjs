import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";
const href="https://example.test/orbital/";
const canvas={clientWidth:393,clientHeight:741};
const document={hidden:false,canvas};
const matches={matches:false};let time=234.5;
const box=browserPort({document,location:{href},URL,fetch,WebAssembly,
 performance:{now:()=>time},matchMedia(name){assert.equal(name,"(prefers-reduced-motion: reduce)");return matches;}});
const binary=readFileSync(process.argv[2]??".wosy/artifacts/single_browser_world/dev/main/main");
const {instance}=await WebAssembly.instantiate(binary,{...box.imports,
 wasi_snapshot_preview1:{proc_exit(code){throw Error("WASI exit "+code)}}});
const world=instance.exports;box.attach(world);world.main();
const abi=box.imports.browser,root=abi.root(0),name=new TextEncoder().encode("canvas");
const ptr=world.memory.buffer.byteLength-32;
new Uint8Array(world.memory.buffer).set(name,ptr);
const node=abi.get(root,ptr,name.length);
const fact=lane=>world.opening_browser_lifecycle_fact(node,lane), frame=world.opening_browser_frame_fact;
assert.equal(fact(6),393);assert.equal(fact(7),741);assert.equal(fact(18),234.5);
assert.equal(fact(9),0);assert.equal(fact(10),0);assert.equal(frame(1),0);assert.equal(frame(6),0);
time=309.75;canvas.clientWidth=1920;document.hidden=true;matches.matches=true;
assert.equal(fact(6),1920);assert.equal(fact(18),309.75);
assert.equal(fact(9),1);assert.equal(fact(10),1);assert.equal(frame(1),1);assert.equal(frame(6),1);
assert.equal(fact(4),-1);assert.equal(frame(4),-1);
abi.release(node);abi.release(root);
console.log("PASS Flight Session browser facts use live viewport, time, visibility and reduced movement; unsupported facts do not masquerade as false");
