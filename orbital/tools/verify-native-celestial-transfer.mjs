import assert from 'node:assert/strict';
import {readFile} from 'node:fs/promises';
import {pathToFileURL} from 'node:url';
const [, , bridge, artifact]=process.argv;
const {nativeImageTextures,bindSceneRenderPolicy}=await import(pathToFileURL(bridge));
import {bindSceneFixture} from "./fixtures/scene-binding.mjs";
const bindFixture=(...args)=>bindSceneFixture(bindSceneRenderPolicy,...args);
const calls=[],images=[],publications=[],failures=[];
const gl={
 NO_ERROR:0,TEXTURE0:33984,TEXTURE_2D:3553,UNSIGNED_BYTE:5121,
 isContextLost:()=>false,getError:()=>0,
 createTexture:()=>({}),activeTexture:(...a)=>calls.push(['active',...a]),bindTexture:(...a)=>calls.push(['bind',...a]),
 texImage2D:(...a)=>calls.push(['image',...a]),texParameteri:(...a)=>calls.push(['parameter',...a]),
 generateMipmap:(...a)=>calls.push(['generate',...a])
};
const document={createElement(name){
 assert.equal(name,'canvas');
 return {getContext:()=>({drawImage:(_,...size)=>calls.push(['resize',...size])})};
}};
const effects=3;
let quality=0;
const stub={
 celestialLoad:(row,lane,effect)=>row<0?2+lane:[[effect&1,0,-1,11,1],[1,0,39,11,2],[effect>>1&1,1,40,13,0]][row][lane],
 celestialSeed:(slot,lane)=>lane<0?3+slot:slot?[150,128,128,255][lane]:0,
 withNativePort(port,produce,...args){produce(port,...args);},
 celestialTransfer(port,slot,operation){
  const format=slot?6408:6407;
  port.execute(5,0,slot?9:1);
  if(!operation){port.execute(50,1,format,format,1,1);port.execute(26,0,10241,9729);}
  else{
   port.execute(48,1,format,format,5121);
   if(!slot)port.execute(49,0);
  }
 }
};
const policy=artifact?await bindFixture(await readFile(artifact),''):stub;
assert.equal(policy.celestialLoad(0,0,2),0);
assert.equal(policy.celestialLoad(1,0,0),1);
assert.equal(policy.celestialLoad(2,0,1),0);
nativeImageTextures({
 gl,document,describe:(row,lane)=>policy.celestialLoad(row,lane,effects),
 seed:policy.celestialSeed,transfer:policy.celestialTransfer,withPort:policy.withNativePort,
 url:id=>id<0?'fallback':String(id),makeImage:()=>{const image={};images.push(image);return image;},
 weight:(op,requested)=>requested<=quality?0:[2,2048,1024,-1,2][op],
 published:(slot,requested,dimensions)=>{if(requested)quality=requested;publications.push([slot,requested,...dimensions]);},
 failed:(...args)=>failures.push(args),alive:()=>true
});
assert.deepEqual(images.map(i=>i.src),['fallback','39','40']);
assert.deepEqual(calls.filter(c=>c[0]==='image').map(c=>[c[3],[...c[9]]]),[[6407,[0,0,0]],[6408,[150,128,128,255]]]);
for(const image of images)Object.assign(image,{width:4096,height:2048});
images[1].onload();
images[0].onload();
images[2].onload();
assert.deepEqual(publications,[[0,2,4096,2048],[1,0,4096,2048]]);
assert.deepEqual(calls.filter(c=>c[0]==='resize'),[['resize',0,0,2048,1024]]);
assert.deepEqual(calls.filter(c=>c[0]==='active').map(x=>x[1]),[33985,33993,33985,33993]);
assert.deepEqual(calls.filter(c=>c[0]==='image').slice(2).map(c=>c[3]),[6407,6408]);
assert.equal(calls.filter(c=>c[0]==='generate').length,1);
const error=Error('native decode failed');
images[2].onerror(error);
assert.deepEqual(failures,[[13,error]]);
console.log(artifact?'PASS exact WOSY celestial commands and native image routing':'PASS generic native image transport and scoped GL port');
