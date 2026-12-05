import assert from 'node:assert/strict';
import {execFileSync} from 'node:child_process';
import {createHash} from 'node:crypto';
import {readFileSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {gunzipSync} from 'node:zlib';

export function sourceStarAnchors(packaged){
 const catalog=JSON.parse(readFileSync(new URL('../browser-assets.json',import.meta.url)));
 const asset=packaged?readFileSync(packaged):execFileSync('python3',['-c',[
  'import runpy, sys',
  'from pathlib import Path',
  'bake=runpy.run_path(sys.argv[1])',
  'sys.stdout.buffer.write(bake["bake_descriptors"](Path(sys.argv[2]).read_bytes()))',
 ].join('\n'),fileURLToPath(new URL('../bake-anchored-stars.py',import.meta.url)),
  fileURLToPath(new URL('../../assets/starfield.jpg',import.meta.url))],{maxBuffer:8*1024*1024});
 assert.equal(createHash('sha256').update(asset).digest('hex'),catalog.sha256['star-anchors.bin']);
 return asset;
}
export function starAnchorFixture(asset,engine){
 const width=1280,height=640,stride=width*4;
 const source=gunzipSync(asset);
 const maskBytes=width*height/8, count=(source.length-maskBytes)/4;
 assert(Number.isInteger(count)&&count>=0&&count<=width*height);
 const expected=new Uint8Array(stride*height);
 let used=0;
 for(let pixel=0;pixel<width*height;pixel++){
  if(!(source[pixel>>3]&(1<<(pixel&7))))continue;
  assert(used<count);
  for(let lane=0;lane<4;lane++)expected[pixel*4+lane]=source[maskBytes+lane*count+used];
  used++;
 }
 assert.equal(used,count);
 // Golden dense texture receipt from the prior column-predicted catalogue.
 assert.equal(createHash('sha256').update(expected).digest('hex'),'169c1bbfdbc927bc08cc06d1f8024c92db231998c61130c57bc52f6637908542');
 let inputs=0,outputs=0,wire=source;
 return {bindings:{
  star_anchor_input(at,n){
   assert.equal(n,wire.length);inputs++;
   new Uint8Array(engine().memory.buffer,at,n).set(wire);
  },
  star_anchor_upload(at,n,w,h){
   assert.deepEqual([n,w,h],[expected.length,width,height]);outputs++;
   assert.deepEqual(new Uint8Array(engine().memory.buffer,at,n),expected);
  },
 },validate(){
  for(const invalid of [-1,0,source.length-1,source.length+1,maskBytes+width*height*4+4])assert.equal(engine().star_anchor_decode(invalid),0);
  assert.deepEqual([inputs,outputs],[0,0]);
  for(const extra of [-4,4]){
   wire=new Uint8Array(source.length+extra);
   wire.set(source.subarray(0,wire.length));
   assert.equal(engine().star_anchor_decode(wire.length),0,'reject disagreement between occupancy and payload extent');
   assert.equal(outputs,0);
  }
  wire=source;
  assert.equal(engine().star_anchor_decode(source.length),1);
  assert.deepEqual([inputs,outputs],[3,1]);
 }};
}
