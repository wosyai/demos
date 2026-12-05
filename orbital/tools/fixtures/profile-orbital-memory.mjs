import assert from 'node:assert/strict';
import {createHash} from 'node:crypto';
import {readFileSync} from 'node:fs';
import {resolve} from 'node:path';
import {gunzipSync} from 'node:zlib';

const sha=bytes=>createHash('sha256').update(bytes).digest('hex');

// Optional Node-only telemetry for the existing real mission route. RSS is
// sampled process memory, not browser or GPU memory.
export function profileOrbitalMemory(root,engineBytes,getEngine){
 if(!root)return null;
 const receipt=JSON.parse(readFileSync(resolve(root,'preview-receipt.json')));
 assert.equal(sha(engineBytes),receipt.files['wasm/engine.wasm'].sha256,'measure the engine selected by the receipt');
 const star=receipt.files['assets/star-anchors.bin'];
 let raw,textureSha,decodedBytes,uploadCount=0;
 const entries=[];
 const sample=(stage,tick)=>{
  const m=process.memoryUsage();
  entries.push({stage,tick,rss:m.rss,heap:m.heapUsed,external:m.external,arrayBuffers:m.arrayBuffers,wasm:getEngine().memory.buffer.byteLength});
 };
 return {
  view:{
   star_anchor_input(address,length){
    assert.equal(length,raw.length);
    new Uint8Array(getEngine().memory.buffer,address,length).set(raw);
   },
   star_anchor_upload(address,length,w,h){
    assert.equal(length,w*h*4);
    decodedBytes=length;uploadCount++;
    textureSha=sha(new Uint8Array(getEngine().memory.buffer,address,length));
   }
  },
  start(){
   sample('init',0);
   const data=readFileSync(resolve(root,star.url));
   assert.equal(sha(data),star.sha256);
   raw=gunzipSync(data);sample('gunzip',0);
   assert.equal(getEngine().star_anchor_decode(raw.length),1);
   assert.equal(uploadCount,1);
   sample('catalog',0);
   raw=null;
  },
  tick(tick){if(tick%240===0)sample('replay',tick);},
  summary(){
   assert(entries.some(row=>row.stage==='replay'));
   const peak=Object.fromEntries(['rss','heap','external','arrayBuffers','wasm'].map(key=>[key,Math.max(...entries.map(row=>row[key]))]));
   console.log('ORBITAL_MEMORY',JSON.stringify({source:receipt.source_wosy,starBytes:star.bytes,decodedBytes,textureSha,
    sampleEveryTicks:240,peak,init:entries.slice(0,3),last:entries.at(-1)}));
  }
 };
}
