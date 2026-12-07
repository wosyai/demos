import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindRelayParts} from './fixtures/component-interlink.mjs';
const wasm=process.env.RELAY_PARTS_WASM??new URL('../.wosy/artifacts/relay_parts/dev/main/main',import.meta.url);
const module=await WebAssembly.compile(readFileSync(wasm));
const engine=Object.fromEntries(WebAssembly.Module.imports(module).filter(x=>x.module==='relay_parts_scene').map(x=>[x.name,()=>0]));
const policy=await bindRelayParts(engine,readFileSync(wasm));
const raw=readFileSync(process.env.DEBRIS_MESH??new URL('../assets/relay-debris.mesh',import.meta.url));
const bytes=raw.buffer.slice(raw.byteOffset,raw.byteOffset+raw.byteLength);
function expected(blob) {
 const h=new DataView(blob),meta=[],answer=new Map(),n=h.getUint32(8,true);
 let at=12;
 for(let i=0;i<n;i++){
  const id=h.getUint32(at,true),v=h.getUint32(at+4,true)*9,k=h.getUint32(at+8,true),start=at+16,ix=start+v*4;
  answer.set(id,{verts:new Float32Array(blob,start,v),indices:new Uint16Array(blob,ix,k)});
  meta.push({at,id,v,k,start,ix});at=Math.ceil((ix+k*2)/4)*4;
 }
 assert.equal(at,blob.byteLength);
 return {meta,answer};
}
const {meta,answer}=expected(bytes),parsed=policy.decodeDebris(bytes);
assert.deepEqual(parsed,answer);
for(const p of parsed.values())assert.equal(p.verts.buffer,bytes);
function change(edit) {
 const next=bytes.slice(0);edit(new DataView(next));return next;
}
function reject(blob) {
 assert.throws(()=>policy.decodeDebris(blob),/Invalid relay debris asset/);
 assert.deepEqual(policy.decodeDebris(bytes),answer);
}
for(const off of [0,4,8])reject(change(h=>h.setUint32(off,0,true)));
for(const {at,start,ix} of meta){
 for(const i of [at,at+1,at+4,at+8,at+16,ix,ix+1])reject(bytes.slice(0,i));
 for(const count of [0,2049,0xffffffff])reject(change(h=>h.setUint32(at+4,count,true)));
 for(const count of [0,1,4097,0xffffffff])reject(change(h=>h.setUint32(at+8,count,true)));
 reject(change(h=>h.setUint32(at,1000,true)));
 for(const invalid of [Infinity,-Infinity,NaN])reject(change(h=>h.setFloat32(start,invalid,true)));
 reject(change(h=>h.setUint16(ix,65535,true)));
}
const grown=new Uint8Array(bytes.byteLength+4);grown.set(new Uint8Array(bytes));reject(grown.buffer);
const two=bytes.slice(0,meta[2].at);new DataView(two).setUint32(8,2,true);
assert.deepEqual(policy.decodeDebris(two),expected(two).answer,'declared archive legacy two-mesh route remains valid');
console.log('PASS Wosy debris decoder: actual byte-equivalent payloads, two/seven mesh archives, malformed header/count/index, nonfinite coordinate and truncation');
