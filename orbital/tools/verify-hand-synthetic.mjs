import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {fitDigits,clearanceShift} from './fixtures/apollo-hand-before.mjs';
import {bindApolloHandPolicy} from './fixtures/component-interlink.mjs';
const row=[1,100.5,20.6,30.7,.11,.72,-.15,.96,0];
let prop=8009;
const policy=await bindApolloHandPolicy({field_grip(side,lane){return side===2?prop:side===1?row[lane]:0;}},readFileSync(process.env.ORBITAL_APOLLO_HAND_WASM??new URL('../.wosy/artifacts/apollo_hand/dev/main/main',import.meta.url)));
assert.equal(policy.ambient(0,.078),null);
const prev=policy.ambient(1,.078);
assert.deepEqual(prev.wrist,prev.handle.map((h,i)=>h+.052*row[i+4]));
prop=8013;
const calibrated=policy.ambient(1,.078);
assert.deepEqual(calibrated.wrist,calibrated.handle.map((h,i)=>h+.078*row[i+4]));
const palette=()=>new Float32Array(89*16);
const pack=(x,y,z,p)=>[...x,0,...y,0,...z,0,...p,1];
const norm=v=>Math.hypot(...v),sub=(a,b)=>a.map((x,i)=>x-b[i]),unit=v=>{const n=norm(v)||1;return v.map(a=>a/n);};
const base=[-.18,-.57,-1.59],normal=[0,1,0];
let maxMatrix=0,maxShift=0,shifts=0,fits=0,free=0;
for(const known of [false,true])for(const move of [0,.03,.13,.80])for(const theta of [0,.37,.6,1.54])for(let n=0;n<40;n++){
 const signal=n%4*.25,reach=.69;
 const wrist=base.map((x,i)=>x+(i===1?.12:0));
 const center=base,eye=[-.18,-.25,-1.52],c=known?{center,wrist,theta,radius:.087,progress:signal,direction:[0,Math.sin(theta),-Math.cos(theta)],up:[0,Math.cos(theta),Math.sin(theta)]}:null;
 if(c)c.basis=pack([-1,0,0],c.up,c.direction,wrist);
 const palm=pack([1,0,0],[0,1,0],[0,0,1],[-.18+move,-.57+(n-3)*.005,-1.68]);
 const a=palette(),b=palette();
 if(c)fitDigits(a,palm,c);
 const delta=sub(palm.slice(12,15),center);
 let exp=null;
 if(Math.abs(delta[0])<.55&&Math.hypot(delta[1],delta[2])<.31){
  if(!c)fitDigits(a,palm,null);
  const v=unit([0,(c?wrist:eye)[1]-center[1],(c?wrist:eye)[2]-center[2]]);
  const output=clearanceShift(a,{center,radius:.087},v);
  if(output){exp=v.map(x=>x*output);shifts++;}else free++;
 }
 const got=policy.hand(b,palm,c,eye,1,reach);
 assert.equal(!!got,!!exp);
 if(got)maxShift=Math.max(maxShift,norm(sub(got,exp)));
 for(let z=12*16;z<26*16;z++)maxMatrix=Math.max(maxMatrix,Math.abs(a[z]-b[z]));
 if(known){
  fits++;fitDigits(a,palm,c);policy.hand(b,palm,c,eye,1,reach,true);
  for(let z=12*16;z<26*16;z++)maxMatrix=Math.max(maxMatrix,Math.abs(a[z]-b[z]));
 }
}
const report={maxMatrix,maxShift,shifts,fits,free};
assert(shifts>0&&fits>0&&free>0,JSON.stringify(report));
assert(maxMatrix<2e-7&&maxShift<1e-12,JSON.stringify(report));
console.log('APOLLO SYNTHETIC CLEARANCE',JSON.stringify(report));
