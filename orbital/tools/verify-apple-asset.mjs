import './fixtures/browser-shader-fetch.mjs';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {openApple} from '../web/browser-boundary.mjs';
import {bindRelayParts} from './fixtures/component-interlink.mjs';
const wasm=process.env.RELAY_PARTS_WASM??new URL('../.wosy/artifacts/relay_parts/dev/main/main',import.meta.url);
const module=await WebAssembly.compile(readFileSync(wasm));
const engine=Object.fromEntries(WebAssembly.Module.imports(module).filter(x=>x.module==='relay_parts_scene').map(x=>[x.name,()=>0]));
const policy=await bindRelayParts(engine,readFileSync(wasm));
const reference=(parts,size)=>{
 const min=[Infinity,Infinity,Infinity],max=[-Infinity,-Infinity,-Infinity];
 for(const {pos} of parts)for(let i=0;i<pos.length;i++){
  const a=i%3,v=pos[i];if(!Number.isFinite(v))return false;
  min[a]=Math.min(min[a],v);max[a]=Math.max(max[a],v);
 }
 const center=min.map((x,i)=>(x+max[i])/2);
 let r=0;
 for(const {pos} of parts)for(let i=0;i<pos.length;i+=3)r=Math.max(r,Math.hypot(pos[i]-center[0],pos[i+1]-center[1],pos[i+2]-center[2]));
 if(!r)return false;
 for(const {pos} of parts)for(let i=0;i<pos.length;i++)pos[i]=(pos[i]-center[i%3])*size/r;
 return true;
};
const load=process.env.APPLE_GLB??new URL('../assets/art/kenney-apple.glb',import.meta.url);
const self=readFileSync(load);
const bytes=self.buffer.slice(self.byteOffset,self.byteOffset+self.byteLength);
const old=openApple(bytes,.04,{...policy,normalizeApple:reference}),now=openApple(bytes,.04,policy);
assert.deepEqual(now.parts,old.parts);
const copy=rows=>rows.map(row=>({pos:new Float32Array(row)}));
for(const rows of [[],[[]],[[1,1,1]],[[1,1,1],[1,1,1]],[[NaN,1,2],[2,3,4]],[[1,Infinity,2],[2,3,4]],[[1,2,3],[2,3,-Infinity]]]) {
 const parts=copy(rows);
 assert.equal(policy.normalizeApple(parts,.04),false);
 assert.deepEqual(parts,copy(rows),'invalid input is not partly written');
}
const many=Array.from({length:256},(_,p)=>Array.from({length:513},(_,i)=>Math.fround(Math.sin(i*.19+p*.13)*(p+1))));
const a=copy(many),b=copy(many);
assert.ok(reference(a,.04));assert.ok(policy.normalizeApple(b,.04));assert.deepEqual(b,a);
assert.equal(policy.normalizeApple(copy([[0,0,0,1,1,1]]),0),false);
assert.equal(policy.normalizeApple(copy([[0,0,0,1,1,1]]),Infinity),false);
const head=policy.inspectApple(bytes);
assert.ok(head.length>0);assert.equal(head.offset,20);assert.equal(head.base,28+head.length);
for(const size of [0,3,12,20,27,28,31,bytes.byteLength-1]){
 assert.throws(()=>policy.inspectApple(bytes.slice(0,size)),/Invalid apple GLB/);
}
for(const offset of [0,4,8,12,16,20+head.length,24+head.length]){
 const bad=bytes.slice(0);
 new DataView(bad).setUint32(offset,0xffffffff,true);
 assert.throws(()=>policy.inspectApple(bad),/Invalid apple GLB/);
 assert.deepEqual(policy.inspectApple(bytes),head);
}
assert.equal(policy.appleAssetView(10,3,7),1);
assert.equal(policy.appleAssetView(10,3,8),0);
assert.equal(policy.appleAssetView(10,.5,8),0);
assert.equal(policy.appleAssetView(10,0,-1),0);
assert.equal(policy.appleAssetAccessor(32,2,12,16,4),1);
assert.equal(policy.appleAssetAccessor(31,2,12,16,4),0);
assert.equal(policy.appleAssetAccessor(32,2,12,4,4),0);
assert.equal(policy.appleAssetAccessor(32,1.5,12,16,0),0);
assert.equal(policy.appleAssetAccessor(Infinity,1,12,Infinity,0),0);
const emptyAttrs=new Float32Array(0);
for(const node of [
 {mesh:0},{mesh:0,rotation:[0,0,0,1],scale:[1,1,1],translation:[0,0,0],children:[]},
])assert.equal(policy.appleNode(1,node),true);
for(const node of [
 {},{mesh:-2},{mesh:0,rotation:[0,0,0]},{mesh:0,rotation:[]},{mesh:0,scale:[1,2,1]},{mesh:0,translation:[0,1,0]},
 {mesh:0,children:[1]},{mesh:0,matrix:[]},{mesh:0,translation:"ignored"},{mesh:0,translation:[0,null,0]},{mesh:0,scale:[1,"1",1]},
])assert.equal(policy.appleNode(1,node),false);
assert.equal(policy.appleNode(2,{mesh:0}),false);
assert.equal(policy.applePrimitive(4,0),1);
assert.equal(policy.applePrimitive(4.5,0),0);
assert.equal(policy.applePrimitive(4,NaN),0);
assert.equal(policy.appleAccessShape(5126,3,5,0,0),1);
assert.equal(policy.appleAccessShape(5126.5,3,5,0,0),0);
assert.equal(policy.appleAccessShape(5126,3,5,1,0),0);
assert.equal(policy.appleAccessShape(5126,3,5,0,1),0);
const p=new Float32Array(9),n=new Float32Array(9),uv=new Float32Array(6);
for(const Type of [Uint8Array,Uint16Array,Uint32Array])assert.equal(policy.appleAttributes(p,n,uv,new Type([0,1,2])),true);
for(const k of [new Uint16Array([]),new Uint16Array([0,1]),new Uint16Array([0,1,3]),new Float32Array([0,1,2])])assert.equal(policy.appleAttributes(p,n,uv,k),false);
assert.equal(policy.appleAttributes(p,n,emptyAttrs,new Uint16Array([0,1,2])),false);
console.log('PASS actual Apple GLB normalized positions bit-identical and multi-part 43776 vertices; invalid nonfinite/empty inputs are never written');

const appleHeader=policy.inspectApple(bytes);
const appleGraph=JSON.parse(new TextDecoder().decode(new Uint8Array(bytes,appleHeader.offset,appleHeader.length)));
const applePlan=policy.appleUploadPlan(appleGraph);
assert.equal(applePlan.primitives.length,now.parts.length);
assert.deepEqual(applePlan.images,now.images);
const missingOptionals=structuredClone(appleGraph);
const sceneId=missingOptionals.scene??0,rootId=missingOptionals.scenes[sceneId].nodes[0];
const firstMesh=missingOptionals.meshes[missingOptionals.nodes[rootId].mesh];
delete firstMesh.primitives[0].attributes.TEXCOORD_0;
delete firstMesh.primitives[0].material;
const first=policy.appleUploadPlan(missingOptionals).primitives[0];
assert.equal(first.uv,-1);
assert.equal(first.texture,-1);
assert.equal(first.painted,0);
assert.deepEqual(first.shade,[1,1,1,1]);
for(const scene of [Infinity,-1,0.25,2147483648,'0']){
 const invalidScene=structuredClone(appleGraph);invalidScene.scene=scene;
 assert.throws(()=>policy.appleUploadPlan(invalidScene),/invalid/i);
}
const malformedUV=structuredClone(appleGraph);
malformedUV.meshes[missingOptionals.nodes[rootId].mesh].primitives[0].attributes.TEXCOORD_0=0.5;
assert.throws(()=>policy.appleUploadPlan(malformedUV),/invalid/i);

