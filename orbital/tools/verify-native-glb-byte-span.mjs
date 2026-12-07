import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindRelayParts} from './fixtures/component-interlink.mjs';

const [wasmPath,stockPath,applePath]=process.argv.slice(2);
assert.ok(wasmPath&&stockPath&&applePath);
const wasm=readFileSync(wasmPath),mod=await WebAssembly.compile(wasm);
const engine=Object.fromEntries(WebAssembly.Module.imports(mod).filter(x=>x.module==='relay_parts_scene').map(x=>[x.name,()=>0]));
const policy=await bindRelayParts(engine,wasm);
for(const [path,isPacked] of [[stockPath,0],[applePath,1]]){
 const file=readFileSync(path),bytes=file.buffer.slice(file.byteOffset,file.byteOffset+file.byteLength);
 const frame=isPacked?policy.inspectApple(bytes):policy.apolloContainer(bytes);
 const json=JSON.parse(new TextDecoder().decode(new Uint8Array(bytes,frame.offset,isPacked?frame.length:frame.json)));
 const {base,bin}=frame;
 if(!isPacked){
  const expected=[[json.skins[0].inverseBindMatrices],json.skins[0].joints,json.scenes[json.scene??0].nodes];
  assert.deepEqual(policy.documentStockSkin(json),expected);
  const absent=structuredClone(json);delete absent.scene;
  assert.deepEqual(policy.documentStockSkin(absent)[2],json.scenes[0].nodes);
  const bad=structuredClone(json);bad.skins[0].joints[0]=null;
  assert.throws(()=>policy.documentStockSkin(bad),/invalid/i);
  const badRoots=structuredClone(json);badRoots.scenes[json.scene??0].nodes=[-1];
  assert.throws(()=>policy.documentStockSkin(badRoots),/invalid/i);
  assert.deepEqual(policy.documentStockSkin(json),expected,'invalid stock skin did not leak its partial lanes');
 }
 const inspect=(state,i)=>policy.documentAssetAccessor(state,bytes,isPacked,base,bin,i);
 const sample=inspect(json,0);
 assert.ok(ArrayBuffer.isView(sample)&&sample.length>0);
 if(!isPacked)assert.equal(sample.buffer,bytes,'borrowed stock span uses the original byte store');
 const invalid=structuredClone(json);invalid.accessors[0].type='ZEC3';
 assert.throws(()=>inspect(invalid,0),/invalid/i);
 assert.throws(()=>inspect(json,-1),/invalid/i);
 const range=structuredClone(json);
 range.bufferViews[range.accessors[0].bufferView].byteOffset=bin;
 assert.throws(()=>inspect(range,0),/invalid/i);
 assert.deepEqual(inspect(json,0),sample,'failed requests restore the previous scoped borrow');
 if(json.images?.length>0){
  const picture=policy.documentAssetImage(json,bytes,isPacked,base,bin,0);
  assert.equal(picture.type,json.images[0].mimeType);
  assert.equal(picture.size,json.bufferViews[json.images[0].bufferView].byteLength);
  const invalidImage=structuredClone(json);invalidImage.images[0].mimeType={};
  assert.throws(()=>policy.documentAssetImage(invalidImage,bytes,isPacked,base,bin,0),/invalid/i);
 }
}
console.log("PASS actual stock and prop asset byte spans, borrowed stock storage, authored image metadata and failure custody");
