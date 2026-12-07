import {readFileSync} from 'node:fs';
import {performance} from 'node:perf_hooks';
import assert from 'node:assert/strict';
import {bindRelayParts} from './fixtures/component-interlink.mjs';
const bytes=readFileSync(process.argv[2]);
const mod=new WebAssembly.Module(bytes);
const shell=Object.fromEntries(WebAssembly.Module.imports(mod).filter(x=>x.module==='relay_parts_scene').map(x=>[x.name,()=>0]));
const policy=await bindRelayParts(shell,bytes);
let seed=32817;
const rand=()=>((seed=(Math.imul(seed,1664525)+1013904223)>>>0)>>>12)/1048576;
const shape=(ArrayType,n)=>Array.from({length:n},()=>ArrayType.from({length:16},(_,j)=>j%11===0?0:(rand()-.5)*40));
const assets=[shape(Float32Array,84),shape(Float32Array,84)];
const skins=assets.map(a=>policy.apolloSkin(a));
const order=Array.from({length:84},(_,i)=>(i*5+13)%84);
const expected=new Float32Array(89*16).fill(.125),actual=expected.slice();
function standard(joints,bind,output){
 for(let j=0;j<84;j++){
  const a=joints[order[j]],b=bind[j];
  output.set(Array.from({length:16},(_,i)=>{const r=i%4,c=i-r;return a[r]*b[c]+a[r+4]*b[c+1]+a[r+8]*b[c+2]+a[r+12]*b[c+3];}),j*16);
 }
}
for(let i=0;i<603;i++){
 const pos=shape(Float64Array,84),a=i%2;
 standard(pos,assets[a],expected);
 skins[a](pos,order,actual);
 assert.deepEqual(actual,expected,'all 84 matrices and other 5 blocks retain exact f32 bit patterns');
}
const pos=shape(Float64Array,84);
function bench(fn){
 const result=[];
 for(let i=0;i<330;i++){
  const t=performance.now();fn();
  if(i>29)result.push(performance.now()-t);
 }
 return result.sort((a,b)=>a-b)[Math.floor(result.length/2)];
}
const js=bench(()=>standard(pos,assets[0],expected)),wosy=bench(()=>skins[0](pos,order,actual));
console.log('PASS 603 interleaved exact mixed-precision palette frames');
console.log('Node per palette incl transfer, median (ms)',{js,wosy});
