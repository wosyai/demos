import {readFileSync} from 'node:fs';
import {gunzipSync} from 'node:zlib';
import assert from 'node:assert/strict';
const root=new URL(process.argv[2]);
const r=JSON.parse(readFileSync(new URL('preview-receipt.json',root)));
const read=key=>readFileSync(new URL(r.files[key].url,root));
const bytes=gunzipSync(read('assets/star-anchors.bin'));
const data=new WebAssembly.Module(read('wasm/engine.wasm'));
const imports={};let wasm,copied=0,drew=0;
for(const {module,name} of WebAssembly.Module.imports(data))(imports[module]??={})[name]=()=>0;
Object.assign(imports.orbital,{
 star_anchor_input(ptr,n){
  assert.equal(n,bytes.length);copied++;
  new Uint8Array(wasm.memory.buffer,ptr,n).set(bytes);
 },
 star_anchor_upload(ptr,n,width,height){
  assert.equal(n,4*width*height); assert.equal(n,bytes.length);drew++;
  const expected=Uint8Array.from(bytes), stride=4*width;
  for(let i=stride;i<n;i++)expected[i]+=expected[i-stride];
  assert.deepEqual(new Uint8Array(wasm.memory.buffer,ptr,n),expected);
 }
});
wasm=new WebAssembly.Instance(data,imports).exports;
wasm._start();
for(const invalid of [-1,0,bytes.length-1,bytes.length+1])assert.equal(wasm.star_anchor_decode(invalid),0);
assert.equal(copied+drew,0);
assert.equal(wasm.star_anchor_decode(bytes.length),1);
assert.equal(copied,1);assert.equal(drew,1);
