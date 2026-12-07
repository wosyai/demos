import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindRelayParts} from './fixtures/component-interlink.mjs';
const bytes=readFileSync(process.argv[2]),mod=new WebAssembly.Module(bytes);
const engine=Object.fromEntries(WebAssembly.Module.imports(mod).filter(x=>x.module==='relay_parts_scene').map(x=>[x.name,()=>0]));
const scene=await bindRelayParts(engine,bytes);
const dot=(a,b)=>a.reduce((s,v,i)=>s+v*b[i],0);
const mul=(a,k)=>a.map(x=>x*k);
const cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]];
const unit=a=>mul(a,1/(Math.hypot(...a)||1));
const basis=(a,b,c,d)=>[...a,0,...b,0,...c,0,...d,1];
const transform=(m,[x,y,z])=>[m[0]*x+m[4]*y+m[8]*z+m[12],m[1]*x+m[5]*y+m[9]*z+m[13],m[2]*x+m[6]*y+m[10]*z+m[14]];
const product=(a,b)=>Array.from({length:16},(_,i)=>{const r=i%4,c=i-r;return a[r]*b[c]+a[r+4]*b[c+1]+a[r+8]*b[c+2]+a[r+12]*b[c+3];});
function reference(palette,acc,G,controls){
 palette.set(G,84*16);
 const amount=Math.hypot(...acc);
 if(amount>.004){
  const ex=mul(acc,-1/amount);
  const up=G.slice(4,7),forward=mul(G.slice(8,11),-1);
  const guide=Math.abs(ex[1])>.94?forward:up;
  const side=unit(cross(ex,guide)),top=cross(side,ex);
  const scale=Math.min(1,Math.sqrt(amount));
  for(const [i,x] of [-.382,.382].entries())palette.set(basis(side,top,mul(ex,.19+.27*scale),transform(G,[x,-.585,.300])),(87+i)*16);
 }
 for(let i=0;i<2;i++){controls[i].mount=product(G,controls[i].pivot);palette.set(controls[i].mount,(85+i)*16);}
 return Math.min(.66,Math.sqrt(amount)*.46);
}
let seed=310991;
const rand=()=>((seed=(Math.imul(seed,1664525)+1013904223)>>>0)>>>16)/65536;
const transformPose=(theta,p)=>basis([Math.cos(theta),0,-Math.sin(theta)],[0,1,0],[Math.sin(theta),0,Math.cos(theta)],p);
const frames=new Float64Array(38),previous=new Float32Array(89*16).fill(.125),candidate=previous.slice();
let largest=0,positive=0,overlap=0;
for(let i=0;i<3200;i++){
 const G=transformPose(rand()*6-3,[rand()*4-2,rand()*2,rand()*7-5]);
 const controls=[{pivot:transformPose(.4,[.08,-.12,.1])},{pivot:transformPose(-.4,[-.08,.01,.1])}];
 const compare=controls.map(x=>({...x}));
 const f=i%5===0?.004:i%5===1?.001:i%5===2?0:4;
 const acceleration=i%4===0?[0,f,0]:i%4===1?[f,0,0]:[f*(rand()-.5),f*(rand()-.5),f*(rand()-.5)];
 frames.set(acceleration,23);
 const old=reference(previous,acceleration,G,compare);
 const next=scene.apolloEquipment(candidate,frames,G,controls).plume;
 assert(Math.abs(old-next)<1e-13);
 largest=Math.max(largest,Math.abs(old-next));
 for(let lane=0;lane<89*16;lane++)assert(Math.abs(previous[lane]-candidate[lane])<5e-7,[i,lane,previous[lane],candidate[lane]]);
 assert.deepEqual(compare.map(x=>x.mount),controls.map(x=>x.mount));
 if(next>.03)positive++;
 if(Math.hypot(...acceleration)<=.004)overlap++;
}
assert(positive&&overlap);
console.log('PASS 3200 palette/camera input combinations with same mount transforms, plume transitions and untouched other joints',{maxPlumeError:largest,positive,overlap});
