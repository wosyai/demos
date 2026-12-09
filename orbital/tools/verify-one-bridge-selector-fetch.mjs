import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";
const href="https://example.test/orbital/";
const file=readFileSync(process.argv[2]??".wosy/artifacts/single_browser_world/dev/main/main");
const artifact="selector.0123456789abcdef.wasm";
const emptyModule=new Uint8Array([0,97,115,109,1,0,0,0]);
for(const kind of ["missing","unavailable","invalid","without-providers"]){
 const urls=[];
 const document={querySelector(selector){
  assert.equal(selector,"meta[data-wosy-select-opening]");
  return kind==="missing"?null:{getAttribute(name){assert.equal(name,"data-wosy-select-opening");return "./"+artifact}};
 }};
 const api={document,location:{href},URL,WebAssembly,fetch(url){
  urls.push(url);
  if(kind==="unavailable")return Promise.resolve({ok:false});
  const bytes=kind==="invalid"?new Uint8Array([1,2]):emptyModule;
  return Promise.resolve({ok:true,arrayBuffer(){return Promise.resolve(bytes.buffer)}});
 }};
 const box=browserPort(api);
 const {instance}=await WebAssembly.instantiate(file,{...box.imports,
  wasi_snapshot_preview1:{proc_exit(code){throw Error("Unexpected WASI exit "+code)}}});
 const world=instance.exports;box.attach(world);world.main();
 const abi=box.imports.browser, owner=abi.root(18), events=abi.object();
 assert.equal(world.opening_load_selector(owner,events),kind==="missing"?-1:1);
 for(let attempt=0;world.opening_selector_state()!==-1&&attempt<100;attempt++)
  await new Promise(resolve=>setImmediate(resolve));
 assert.equal(world.opening_selector_state(),-1,kind);
 assert.equal(world.opening_selector_route(),-1,kind);
 assert.deepEqual(urls,kind==="missing"?[]:[href+artifact]);
 abi.release(events);abi.release(owner);
}
console.log("PASS WOSY selector loads the declared local artifact and never starts when fetch, compile, or required providers fail");
