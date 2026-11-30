import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindApolloHandPolicy} from '../web/rig-wosy-apple-cradle.mjs';
const bytes=readFileSync(new URL('../.wosy/artifacts/apollo_hand/dev/main/main',import.meta.url));
const rig=await bindApolloHandPolicy(new Proxy({}, {get:()=>()=>{throw Error('Unexpected scene callback');}}),bytes);
function legacy(joint,center,rx,ry,rz){
 const buf=[];
 const L=joint===1?24:joint===0?14:rx>=.070?20:12,S=joint===1?12:joint===0?7:rx>=.070?9:6;
 const p=(i,j)=>{
  const theta=j*2*Math.PI/L,phi=(i/S-.5)*Math.PI,c=Math.cos(phi);
  const [x,y,z]=[c*Math.cos(theta),c*Math.sin(theta),Math.sin(phi)];
  const coords=[x/rx,y/ry,z/rz],scale=1/Math.hypot(...coords);
  return [center[0]+x*rx,center[1]+y*ry,center[2]+z*rz,...coords.map(v=>v*scale)];
 };
 for(let i=0;i<S;i++)for(let j=0;j<L;j++){
  const a=p(i,j),b=p(i,j+1),c=p(i+1,j),d=p(i+1,j+1);
  if(i)buf.push(...a,...b,...c);
  if(i!==S-1)buf.push(...b,...d,...c);
 }
 return buf;
}
const snap=v=>Math.round(v*1e5)/1e5||0;
let tested=0,worst=0;
for(const j of [0,1,4,8,24])for(const rx of [.013,.047,.069999,.07,.098,.26])for(const ry of [.0047,.074,.325]){
 const center=[.1,-.38,j*.01],rz=.155,actual=[];
 rig.shellInto(actual,j,center,rx,ry,rz);
 const expected=legacy(j,center,rx,ry,rz);
 assert.equal(actual.length,expected.length);
 for(let i=0;i<actual.length;i++){assert.equal(snap(actual[i]),snap(expected[i]));worst=Math.max(worst,Math.abs(actual[i]-expected[i]));}
 tested+=actual.length/6;
}
console.log(tested+' shell vertices match the original indexed mesh precision; max raw drift '+worst);
function legacyBox(c,h,r){
 const out=[],add=(a,b)=>a.map((x,i)=>x+b[i]),sub=(a,b)=>a.map((x,i)=>x-b[i]);
 const flat=(...pts)=>{
  const a=sub(pts[1],pts[0]),b=sub(pts[2],pts[0]),n=[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]];
  const s=1/(Math.hypot(...n)||1),u=n.map(x=>x*s);
  for(let i=1;i<pts.length-1;i++)out.push(...pts[0],...u,...pts[i],...u,...pts[i+1],...u);
 };
 const b=Math.min(r,...h.map(t=>t*.8)),[w,t,d]=h;
 const ring=(v,u,z)=>[[-v+b,-u],[v-b,-u],[v,-u+b],[v,u-b],[v-b,u],[-v+b,u],[-v,u-b],[-v,-u+b]].map(([x,y])=>add(c,[x,y,z]));
 const layers=[ring(w-b*.65,t-b*.65,-d),ring(w,t,-d+b),ring(w,t,d-b),ring(w-b*.65,t-b*.65,d)];
 flat(...layers[0].slice().reverse());flat(...layers[3]);
 for(let z=0;z<3;z++)for(let i=0;i<8;i++){const k=(i+1)%8;flat(layers[z][i],layers[z][k],layers[z+1][k],layers[z+1][i]);}
 return out;
}
let boxVertices=0;
for(const w of [.007,.078,.278])for(const t of [.001,.036,.205])for(const d of [.004,.082,.142])for(const r of [.002,.014,.032]){
 const center=[.173,-1.393,.091],half=[w,t,d],result=[];
 rig.boxInto(result,center,half,r);
 const expected=legacyBox(center,half,r);
 assert.equal(result.length,expected.length);
 for(let i=0;i<result.length;i++)assert.equal(snap(result[i]),snap(expected[i]));
 boxVertices+=result.length/6;
}
console.log(boxVertices+' beveled equipment box vertices match the original indexed mesh precision');
