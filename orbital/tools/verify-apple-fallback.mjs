import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindRelayParts} from '../web/relay-parts-bridge.mjs';
const artifact=process.env.RELAY_PARTS_WASM??new URL('../.wosy/artifacts/relay_parts/dev/main/main',import.meta.url);
const bytes=readFileSync(artifact),mod=await WebAssembly.compile(bytes);
const engine=Object.fromEntries(WebAssembly.Module.imports(mod).filter(x=>x.module==='relay_parts_scene').map(x=>[x.name,()=>0]));
const policy=await bindRelayParts(engine,bytes);
function old(sides,profile,shade,scale){
 const pos=[],normal=[],uv=[],indices=[];
 for(let l=0;l<profile.length;l++){
  const [y,r]=profile[l],prev=profile[Math.max(l-1,0)],next=profile[Math.min(l+1,profile.length-1)];
  const ny=prev[1]-next[1],nr=next[0]-prev[0],len=Math.hypot(ny,nr)||1;
  for(let i=0;i<sides;i++){
   const a=i*2*Math.PI/sides,x=Math.cos(a),z=Math.sin(a);
   pos.push(x*r*scale,y*scale,z*r*scale);normal.push(x*nr/len,ny/len,z*nr/len);uv.push(i/sides,l/(profile.length-1));
   if(l){const j=l*sides+i,k=l*sides+(i+1)%sides;indices.push(j-sides,j,k,j-sides,k,k-sides);}
  }
 }
 return {pos:new Float32Array(pos),normal:new Float32Array(normal),uv:new Float32Array(uv),indices:new Uint16Array(indices),shade};
}
let max=0;
for(const scale of [.012,.04,1,18]){
 const {radius,parts}=policy.fallbackApple(scale);
 assert.equal(radius,scale);assert.equal(parts.length,2);
 const ref=[
  old(12,[[-.79,.01],[-.73,.37],[-.56,.66],[-.25,.84],[.13,.91],[.43,.85],[.66,.61],[.72,.37],[.59,.14],[.59,.008]],[.87,.095,.075,1],scale),
  old(6,[[.56,.067],[.93,.049],[.945,.004]],[.35,.21,.10,1],scale),
 ];
 for(const [i,p] of parts.entries()){
  assert(p.pos instanceof Float32Array&&p.normal instanceof Float32Array&&p.uv instanceof Float32Array);
  assert(p.indices instanceof Uint16Array);
  assert.deepEqual(p.indices,ref[i].indices);assert.deepEqual(p.uv,ref[i].uv);assert.deepEqual(p.shade,ref[i].shade);
  assert.equal(p.image,null);
  assert.equal(p.pos.length,ref[i].pos.length);assert.equal(p.normal.length,ref[i].normal.length);
  for(const key of ['pos','normal'])for(let j=0;j<p[key].length;j++){
   assert(Number.isFinite(p[key][j]));
   max=Math.max(max,Math.abs(p[key][j]-ref[i][key][j]));
  }
 }
}
for(const size of [-1,0,NaN,-Infinity,Infinity])assert.throws(()=>policy.fallbackApple(size),/Invalid Wosy apple radius/);
assert.equal(policy.fallbackApple(.04).parts.length,2,'a failed generation cannot poison the next attempt');
assert(max<1e-7,`fallback changed silhouette by ${max}`);
console.log('PASS Wosy fallback Apple mesh, body and stem topology, UVs/material exact; max visual coordinate delta',max);
