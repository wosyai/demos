import assert from 'node:assert/strict';
import {readFile} from 'node:fs/promises';
import {pathToFileURL} from 'node:url';
const [, , bridge, product]=process.argv;
const {nativeArrayTexture,bindSceneRenderPolicy}=await import(pathToFileURL(bridge));
const wasm=await readFile(product);
const newPolicy=()=>bindSceneRenderPolicy(wasm,{location:{href:"https://example.test/"},history:{replaceState(){}}});
const dims=[[1536,1024],[1024,512],...[0,1,2,3].map(()=>[512,512])];
const imageList=()=>dims.map(([naturalWidth,naturalHeight],i)=>({i,naturalWidth,naturalHeight,decode(){return Promise.resolve();}}));
const viewport=()=>{
 const log=[];
 const doc={createElement(){return {getContext(){return {clearRect(){},drawImage(image){log.push(['canvas',image.i]);}};}};}};
 const gl={NO_ERROR:0,isContextLost:()=>false,getError:()=>0,RGBA8:1,RGBA:2,UNSIGNED_BYTE:3,TEXTURE0:4,TEXTURE_2D_ARRAY:5,TEXTURE_MIN_FILTER:6,LINEAR_MIPMAP_LINEAR:7,
  activeTexture(){},bindTexture(){},texImage3D(...args){log.push(['alloc',args[3],args[5]]);},
  texSubImage3D(target,mip,x,y,layer,w,h,depth,fmt,type,image){log.push(['tile',layer,mip,w]);},
  generateMipmap(){log.push(['mipmap']);},texParameteri(){log.push(['filter']);}};
 return {gl,document:doc,log};
};
const policy=await newPolicy(), images=imageList(), view=viewport(), committed=[];
let live=true,fault,release;
const wait=new Promise(resolve=>release=resolve);
nativeArrayTexture({...view,images,slot:4,texture:{},source(){},receipt:policy.materialTransfer,recipe:id=>policy.materialTiles(id-1),asset:id=>id,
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
assert.deepEqual(view.log.filter(([op])=>['alloc','close'].includes(op)),[['alloc',512,12],['close',1],['close',1]]);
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
nativeArrayTexture({...nextView,images:nextImages,slot:4,texture:{},source(){},receipt:next.materialTransfer,recipe:id=>next.materialTiles(id-1),asset:id=>id,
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
