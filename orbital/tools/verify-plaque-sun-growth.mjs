import './fixtures/browser-shader-fetch.mjs';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import vm from 'node:vm';
import {createHash} from 'node:crypto';
import {gunzipSync} from 'node:zlib';
import {bindPlaquePolicy,initWosyWall} from '../web/wosy-wall-plaque-wosy.mjs';

const root=new URL(process.argv[2]);
const manifest=JSON.parse(readFileSync(new URL('preview-receipt.json',root)));
const asset=key=>{
 const receipt=manifest.files[key],bytes=readFileSync(new URL(receipt.url,root));
 assert.equal(createHash('sha256').update(bytes).digest('hex'),receipt.sha256);
 return bytes;
};
const host=readFileSync(process.argv[3]??new URL('../web/host.mjs',import.meta.url),'utf8');
const receiver=host.match(/^\s*(sky_art\(p,n\)\{[^\n]+\}),$/m);
const sunBinding=host.match(/^\s*(orbitalSun=skyArt\.subarray\(0,3\));$/m);
assert.ok(receiver&&sunBinding,'exercise the actual bridge and stable light view');
const ctx={Float64Array,engine:null,orbitalSun:null,skyArt:null};
const sky=vm.runInNewContext('({'+receiver[1]+'}).sky_art',ctx);
const mod=new WebAssembly.Module(asset('wasm/engine.wasm'));
const raw=gunzipSync(asset('assets/star-anchors.bin'));
const imports={};
for(const {module,name} of WebAssembly.Module.imports(mod))(imports[module]??={})[name]=()=>0;
let tiles=0, sourceBuffer;
Object.assign(imports.orbital,{sky_art(at,n){sourceBuffer=ctx.engine.memory.buffer;sky(at,n);},
 star_anchor_input(at,n){assert.equal(n,raw.length);new Uint8Array(ctx.engine.memory.buffer,at,n).set(raw);},
 star_anchor_upload(at,n,w,h){assert.deepEqual([n,w,h],[raw.length,1280,640]);tiles++;}
});
ctx.engine=new WebAssembly.Instance(mod,imports).exports;
ctx.engine._start();ctx.engine.celestial_profile();ctx.engine.material_profile();
vm.runInNewContext(sunBinding[1],ctx);
const expected=Array.from(ctx.orbitalSun);
assert.equal(expected.length,3);assert(expected.every(Number.isFinite));
const before=sourceBuffer.byteLength;
assert.equal(ctx.engine.star_anchor_decode(raw.length),1);
assert.equal(tiles,1);
assert.notEqual(ctx.engine.memory.buffer,sourceBuffer,'the real atlas allocator grows normal linear memory');
assert.equal(sourceBuffer.byteLength,0,'the original exported buffer actually detached');

const node=()=>({style:{},setAttribute(){},append(){},remove(){},decode(){},cloneNode:node});
globalThis.document={createElement:node,fonts:{add(){}}};
globalThis.FontFace=class{async load(){}};
const width=1280,height=720;
const canvas={clientWidth:width,clientHeight:height,setAttribute(){},append(){},
 requestPaint(){this.listener();},addEventListener(_,fn){this.listener=fn;},removeEventListener(){},
 getElementImageDefaultSize(){return {width:640,height:480};},getBoundingClientRect(){return {left:0,top:0,width,height};}};
let rgb,drawn=0;
const gl=new Proxy({NO_ERROR:0,isContextLost:()=>false,getError:()=>0,
 uniform3fv(_,values){rgb=Array.from(values);},
 drawArrays(_,start,count){assert.equal(start,0);assert(count>0);drawn++;}
},{get:(target,key)=>target[key]??(()=>null)});
const policy=await bindPlaquePolicy(asset('wasm/plaque.wasm'),false);
const wall=await initWosyWall(canvas,gl,()=>({}),"",()=>{},{policy});
const links=Object.fromEntries(['link','start','controls'].map(name=>[name,node()]));
wall(()=>{},new Float64Array([1,1]),ctx.orbitalSun,{eye:[0,0,0],basis:[1,0,1,0],optics:[height/width,1],roll:[1,0]},links,true,0);
assert.equal(drawn,1);
assert.deepEqual(rgb,expected);
console.log(JSON.stringify({before,after:ctx.engine.memory.buffer.byteLength,tiles,drawn,solarUniform:rgb}));
