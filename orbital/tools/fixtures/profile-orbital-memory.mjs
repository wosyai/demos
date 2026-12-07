import assert from 'node:assert/strict';
import {createHash} from 'node:crypto';
import {readFileSync} from 'node:fs';
import {resolve} from 'node:path';

const sha=bytes=>createHash('sha256').update(bytes).digest('hex');

// Optional Node-only telemetry for the existing real mission route. RSS is
// sampled process memory, not browser or GPU memory.
export function profileOrbitalMemory(root,engineBytes,getEngine){
 if(!root)return null;
 const receipt=JSON.parse(readFileSync(resolve(root,'preview-receipt.json')));
 assert.equal(sha(engineBytes),receipt.files['wasm/engine.wasm'].sha256,'measure the engine selected by the receipt');
 assert.ok(!receipt.files['assets/star-anchors.bin'],'procedural sky does not allocate a star catalogue');
 const entries=[];
 const sample=(stage,tick)=>{
  const m=process.memoryUsage();
  entries.push({stage,tick,rss:m.rss,heap:m.heapUsed,external:m.external,arrayBuffers:m.arrayBuffers,wasm:getEngine().memory.buffer.byteLength});
 };
 return {
  view:{},
  start(){sample('init',0);},
  tick(tick){if(tick%240===0)sample('replay',tick);},
  summary(){
   assert(entries.some(row=>row.stage==='replay'));
   const peak=Object.fromEntries(['rss','heap','external','arrayBuffers','wasm'].map(key=>[key,Math.max(...entries.map(row=>row[key]))]));
   console.log('ORBITAL_MEMORY',JSON.stringify({source:receipt.source_wosy,
    sampleEveryTicks:240,peak,init:entries.slice(0,3),last:entries.at(-1)}));
  }
 };
}
