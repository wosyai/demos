import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";
const [fixturePath,audioPath]=process.argv.slice(2);
const toggles=new Map();
const attributes=new Map();
const preference=new Map();
function control(name){
 return {
  isSameNode(other){return this===other;},
  addEventListener(type,handler){
   assert.equal(type,"click");
   assert.equal(toggles.has(name),false);
   toggles.set(name,handler);
  },
  setAttribute(key,value){assert.equal(key,"aria-pressed");attributes.set(name,value);}
 };
}
const hud=control("flight"),pause=control("pause"),foreign=control("foreign");
const scalarMap={"sound-toggle":hud,"pause-suit-audio":pause};
let enabled=0;
class AudioContext {
 destination={};
 state="suspended";
 createGain(){return {gain:{value:0},connect(){}};}
 resume(){enabled++;this.state="running";return Promise.resolve();}
}
const api={location:{href:"https://orbital.invalid/"},document:{getElementById:id=>scalarMap[id]},AudioContext,
 WebAssembly,TextDecoder,String,Number,Uint8Array,Float32Array,Uint16Array,ArrayBuffer,DataView,JSON,
 localStorage:{getItem:key=>preference.get(key)??null,setItem:(key,value)=>preference.set(key,value)},
 fetch:async url=>{assert.equal(url,"https://orbital.invalid/suit-audio.wasm");return {ok:true,
  async arrayBuffer(){return Uint8Array.from(readFileSync(audioPath)).buffer;}};}
};
const port=browserPort(api);
const {instance:{exports:fixture}}=await WebAssembly.instantiate(readFileSync(fixturePath),{
 ...port.imports,wasi_snapshot_preview1:{proc_exit(code){throw Error("Unexpected WASI exit "+code);}}});
port.attach(fixture);fixture.main();
const key="wosy.orbital.soundMuted",b=port.imports.browser;
const scene=b.object(), name=new TextEncoder();
const pointer=fixture.memory.grow(1)*65536;
for(const field of ["cargo_event","suit_event","power_part","relay_effects","field_event","field_event_strength","network_route"]){
 const bytes=name.encode(field);
 new Uint8Array(fixture.memory.buffer).set(bytes,pointer);
 const probe=b.callback(9876);
 b.set(scene,pointer,bytes.length,probe);b.release(probe);
}
fixture.start_audio(scene);b.release(scene);
for(let tries=0;tries<100&&fixture.audio_status()===1;tries++)await new Promise(resolve=>setImmediate(resolve));
assert.equal(fixture.audio_status(),2);
assert.deepEqual([...toggles.keys()],["flight","pause"]);
function pressed(expected){assert.equal(attributes.get("flight"),expected);assert.equal(attributes.get("pause"),expected);}
pressed("true");
toggles.get("pause")({isTrusted:false,currentTarget:pause});pressed("true");assert.equal(preference.size,0);
toggles.get("pause")({isTrusted:true,currentTarget:foreign});pressed("true");assert.equal(preference.size,0);
toggles.get("pause")({isTrusted:true,currentTarget:pause});pressed("false");assert.equal(preference.get(key),"1");
toggles.get("flight")({isTrusted:true,currentTarget:hud});pressed("true");assert.equal(preference.get(key),"0");
assert.equal(enabled,1,"restoring audio follows the same WOSY preference and authorized activation");
console.log("PASS the real WOSY audio controller keeps both controls and persisted mute state synchronized, rejecting untrusted or unrelated receipts");
