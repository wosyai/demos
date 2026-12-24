import fs from 'node:fs';
import {createHash} from 'node:crypto';
import assert from 'node:assert/strict';
import {generateRelayWreck} from './relay-wreck-geometry.mjs';
function inputs(args){
 if(args[0]==='--manifest'){
  assert.equal(args.length,4,'wosy run app -- R54_BASE_ARCHIVE');
  assert.equal(args[2],'--');
  const manifest=JSON.parse(fs.readFileSync(args[1],'utf8'));
  assert.equal(manifest.identity.artifact_identity,'app:dev:Main');
  return {baseline:args[3],generator:manifest.executable};
 }
 if(args.length!==3) throw Error('Usage: node pack-relay-wreck.mjs R54_BASE_ARCHIVE MODEL_WASM OUTPUT_ARCHIVE');
 return {baseline:args[0],generator:args[1],output:args[2]};
}
const {baseline,generator,output}=inputs(process.argv.slice(2));
const raw=fs.readFileSync(baseline);
assert.equal(createHash('sha256').update(raw).digest('hex'),'54c98ae1f0fa324d7ff24aad6f98e1e23fd816141496ed3ed53a2570c520fbcd','Expected exact R54 mesh archive');
const n=raw.readInt32LE(8);assert.equal(n,7);
const counts=[raw.readInt32LE(16),raw.readInt32LE(20)];
const rest=(12+16+counts[0]*36+counts[1]*2+3)&~3;
const {vertices:verts,count}=await generateRelayWreck(fs.readFileSync(generator));
let r=0;for(let i=0;i<verts.length;i+=9){r=Math.max(r,Math.hypot(...verts.slice(i,i+3)));assert.equal(Math.hypot(...verts.slice(i+3,i+6)),1);}
assert(r<=1);
const header=Buffer.alloc(16);header.writeInt32LE(1);header.writeInt32LE(count,4);header.writeInt32LE(count,8);header.writeInt32LE(raw.readInt32LE(24),12);
const mesh=Buffer.alloc(count*38+((count*38)%4?2:0));for(let i=0;i<verts.length;i++)mesh.writeFloatLE(verts[i],i*4);
for(let i=0;i<count;i++)mesh.writeUInt16LE(i,count*36+i*2);
const archive=Buffer.concat([raw.subarray(0,12),header,mesh,raw.subarray(rest)]);
assert.equal(Buffer.compare(archive.subarray(28+mesh.length),raw.subarray(rest)),0);
if(output===undefined){
 const catalog=JSON.parse(fs.readFileSync(new URL('./browser-assets.json',import.meta.url),'utf8'));
 const canonical=fs.readFileSync(new URL('../assets/relay-debris.mesh',import.meta.url));
 assert.equal(createHash('sha256').update(canonical).digest('hex'),catalog.sha256['relay-debris.mesh']);
 assert.ok(archive.equals(canonical),'Rebuilt Relay archive differs from the catalog asset');
}else{
 fs.writeFileSync(output,archive);
}
console.log({count,radialMaximum:r,archiveBytes:archive.length,otherModels:'byte-identical'});
