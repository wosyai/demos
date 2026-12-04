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
 assert.equal(source.length,stride*height);
 const expected=Uint8Array.from(source);
 for(let i=stride;i<expected.length;i++)expected[i]+=expected[i-stride];
 let inputs=0,outputs=0;
 return {bindings:{
  star_anchor_input(at,n){
   assert.equal(n,source.length);assert.equal(inputs,outputs);inputs++;
   new Uint8Array(engine().memory.buffer,at,n).set(source);
  },
  star_anchor_upload(at,n,w,h){
   assert.deepEqual([n,w,h],[expected.length,width,height]);assert.equal(inputs,outputs+1);outputs++;
   assert.deepEqual(new Uint8Array(engine().memory.buffer,at,n),expected);
  },
 },validate(){
  for(const invalid of [-1,0,source.length-1,source.length+1])assert.equal(engine().star_anchor_decode(invalid),0);
  assert.deepEqual([inputs,outputs],[0,0]);
  assert.equal(engine().star_anchor_decode(source.length),1);
  assert.deepEqual([inputs,outputs],[1,1]);
 }};
}
