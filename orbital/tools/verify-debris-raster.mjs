// Offscreen QA, not a browser or a gameplay renderer. Pass the standalone decoder WASM
// and the archived pre-replacement R54 mesh. Use the R55 mesh from this checkout.
import assert from 'node:assert/strict';
import {createHash} from 'node:crypto';
import {readFileSync} from 'node:fs';
import {spawnSync} from 'node:child_process';
import {fileURLToPath} from 'node:url';
import {composeShader} from '../web/browser-boundary.mjs';

const [wasm,r54]=process.argv.slice(2);
const local=path=>new URL(path,import.meta.url);
const hashes=['54c98ae1f0fa324d7ff24aad6f98e1e23fd816141496ed3ed53a2570c520fbcd',
 'd177323c7df79a7801dd007e1377ed026394629716fa24070aa3f28f8934891d'];
let packet,rows;
const {instance}=await WebAssembly.instantiate(readFileSync(wasm),{debris_asset_buffer:{
 word:i=>packet.readInt32LE(i),coordinate:i=>packet.readFloatLE(i),index:i=>packet.readUInt16LE(i),
 mesh:(id,v,nv,k,nk)=>rows.push([id,packet.subarray(v,v+4*nv).toString('base64'),
    packet.subarray(k,k+2*nk).toString('base64')])
}});
instance.exports.main();
const archives=[r54,local('../assets/relay-debris.mesh')].map((path,i)=>{
 packet=readFileSync(path);
 assert.equal(createHash('sha256').update(packet).digest('hex'),hashes[i]);
 rows=[];
 assert.equal(instance.exports.decode(packet.length),1);
 assert.deepEqual(rows.map(row=>row[0]),[1,2,3,4,5,6,7]);
 return rows;
});
const glsl=name=>readFileSync(local('../web/shaders/'+name+'.glsl'),'utf8');
const shader=(stage,hole)=>composeShader(glsl('field-debris-drawing-'+stage),glsl(hole));
const run=spawnSync('python3',[fileURLToPath(local('./verify-debris-raster-egl.py'))],{
 input:JSON.stringify({archives,vertex:shader('vertex-1','host-view-1'),
 fragment:shader('fragment-2','cargo-interaction-mix-interactionMix-1')}),
 stdio:['pipe','inherit','inherit']
});
if(run.error)throw run.error;
assert.equal(run.status,0,'EGL raster verification failed');
