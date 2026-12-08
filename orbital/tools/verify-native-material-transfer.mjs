import assert from 'node:assert/strict';
import {readFile} from 'node:fs/promises';
import {pathToFileURL} from 'node:url';
const [, , bridge, product]=process.argv;
const {nativeArrayTexture,bindSceneRenderPolicy}=await import(pathToFileURL(bridge));
import {bindSceneFixture} from "./fixtures/scene-binding.mjs";
const bindFixture=(...args)=>bindSceneFixture(bindSceneRenderPolicy,...args);
const wasm=await readFile(product);
const newPolicy=()=>bindFixture(wasm,{location:{href:"https://example.test/"},history:{replaceState(){}}});
const dims=[[1536,1024],[1024,512],...[0,1,2,3].map(()=>[512,512])];
const imageList=()=>dims.map(([naturalWidth,naturalHeight],i)=>({i,naturalWidth,naturalHeight,decode(){return Promise.resolve();}}));
const viewport=()=>{
 const log=[];
 const doc={createElement(){return {getContext(){return {clearRect(){},drawImage(image){log.push(['canvas',image.i]);}};}};}};
 const gl={NO_ERROR:0,isContextLost:()=>false,getError:()=>0,RGBA8:32856,RGBA:6408,UNSIGNED_BYTE:5121,TEXTURE0:33984,TEXTURE_2D_ARRAY:35866,TEXTURE_MIN_FILTER:10241,LINEAR_MIPMAP_LINEAR:9987,
  activeTexture(slot){assert.equal(slot,33988);},bindTexture(target){assert.equal(target,35866);},texImage3D(...args){log.push(['alloc',args[3],args[5],args.at(-1)?.length??0]);},
  texSubImage3D(target,mip,x,y,layer,w,h,depth,fmt,type,image){log.push(['tile',layer,mip,w]);},
  generateMipmap(target){assert.equal(target,35866);log.push(['mipmap']);},texParameteri(target,name,value){assert.equal(target,35866);assert.equal(name,10241);log.push(['filter',value]);}};
 return {gl,document:doc,log};
};
const storageOptions=policy=>({storage:policy.materialStorage,withPort:policy.withNativePort,
 seeds:Uint8Array.from({length:policy.materialSeedSize()},(_,i)=>policy.material(5,i))});
const policy=await newPolicy(), images=imageList(), view=viewport(), committed=[];
let live=true,fault,release;
const wait=new Promise(resolve=>release=resolve);
nativeArrayTexture({...view,images,...storageOptions(policy),texture:{},source(){},receipt:policy.materialTransfer,recipe:policy.materialTiles,asset:id=>id,
 done(){committed.push(policy.material(4));},failed(id,err){fault={id,err};live=false;},alive:()=>live,
 bitmap:async image=>{await wait;return {close:()=>view.log.push(['close',image.i])};}
});
images[5].onload();
images[4].onload();
images[1].onload();
images[0].onload();
assert.equal(policy.material(4),0);
assert.equal(view.log.filter(([op])=>op==='mipmap').length,1);
images[3].onload();
images[2].onload();
release();
await new Promise(resolve=>setImmediate(resolve));
assert.equal(fault,undefined);
assert.deepEqual(committed,[0,1,3,7,15,31]);
assert.deepEqual(view.log.filter(([op])=>['alloc','close'].includes(op)),[['alloc',1,11,44],['alloc',512,12,0],['close',1],['close',1]]);
assert.deepEqual(view.log.filter(([op])=>op==='filter'),[['filter',9729],['filter',9987]]);
const firstAuthored=view.log.findIndex(([op,layer])=>op==='tile'&&layer===10);
assert.ok(firstAuthored>0);
assert.equal(view.log.slice(0,firstAuthored).filter(([op])=>op==='mipmap').length,4);
assert.equal(view.log.slice(firstAuthored).filter(([op])=>op==='mipmap').length,0);
for(const layer of [10,11])assert.deepEqual(view.log.filter(([op,id])=>op==='tile'&&id===layer).map(([, , mip,w])=>[mip,w]),Array.from({length:10},(_,i)=>[i,512>>i]));
const prev=view.log.length;
for(const image of images)image.onload();
assert.equal(view.log.length,prev);
images[5].naturalWidth=511;
images[5].onload();
assert.equal(fault.id,5);
assert.equal(policy.material(4),31);

const next=await newPolicy(), nextView=viewport(), nextImages=imageList();
let clean=0,published=0, rejected;
nativeArrayTexture({...nextView,images:nextImages,...storageOptions(next),texture:{},source(){},receipt:next.materialTransfer,recipe:next.materialTiles,asset:id=>id,
 done(){published++;},failed(id,err){rejected={id,err};},alive:()=>!rejected,
 bitmap:async (image,x)=>{if(x)throw Error('decode fixture');return {close:()=>clean++};}
});
nextImages[0].onload();nextImages[1].onload();
await new Promise(resolve=>setImmediate(resolve));
assert.equal(rejected.id,1);
assert.equal(clean,1);
assert.equal(published,1);
assert.equal(next.material(4),0);
console.log('PASS WOSY atlas receipts: early raced uploads, commits, all 20 authored mip levels, duplicate/invalid size and partial decode cleanup');
