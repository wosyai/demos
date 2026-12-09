import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";

const ids=["network-touch-primary","network-touch-secondary","network-touch"];
const nodes=ids.map(()=>({hidden:false,textContent:"untouched",isSameNode(other){return this===other;}}));
const api={document:{getElementById(id){return nodes[ids.indexOf(id)]??null;}},
 location:{href:"https://example.test/orbital/"}, TextDecoder, Uint8Array, String, ArrayBuffer};
const {attach,imports}=browserPort(api);
const bytes=readFileSync(process.argv[2]??".wosy/artifacts/single_browser_world/dev/main/main");
const {instance}=await WebAssembly.instantiate(bytes,{...imports,wasi_snapshot_preview1:{proc_exit(code){throw Error("Orbital exited: "+code);}}});
const world=instance.exports;attach(world);world.main();
const owner=imports.browser.root(18);
const names=ids.map((id,i)=>{
 const data=new TextEncoder().encode(id), at=world.memory.buffer.byteLength-400+i*64;
 new Uint8Array(world.memory.buffer).set(data,at);return [at,data.length];
});
const title=new TextEncoder().encode("\nInstalar antena");
const at=world.memory.buffer.byteLength-80;new Uint8Array(world.memory.buffer).set(title,at);
function update(state,spoof=false){
 assert.equal(world.opening_mission_touch_begin(owner),1);
 world.opening_mission_hidden(...names[0],1-state);
 if(state){
  world.opening_mission_chunk(at,title.length-1,1);
  world.opening_mission_text_slice(...names[0],at,title.length-1,spoof?0:1);
 }
 world.opening_mission_hidden(...names[1],1);
 world.opening_mission_hidden(...names[2],1-state);
 return world.opening_mission_touch_finish(state);
}
assert.equal(update(1,true),0);
assert.deepEqual(nodes.map(n=>[n.hidden,n.textContent]),Array(3).fill([false,"untouched"]));
assert.equal(update(1),1);
assert.deepEqual(nodes.map(n=>n.hidden),[false,true,false]);
assert.equal(nodes[0].textContent,"Instalar antena");
assert.equal(update(0),1);
assert.deepEqual(nodes.map(n=>n.hidden),[true,true,true]);
imports.browser.release(owner);
console.log("PASS mission touch DOM transaction accepts exact paired spans, rejects mismatch and hides coherently");
