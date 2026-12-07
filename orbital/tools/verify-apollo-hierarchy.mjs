import './fixtures/browser-shader-fetch.mjs';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {performance} from 'node:perf_hooks';
import {openApolloGLB} from '../web/browser-boundary.mjs';
import {bindRelayParts} from './fixtures/component-interlink.mjs';
const b=readFileSync(process.argv[2]);
const mod=new WebAssembly.Module(b);
const engine=Object.fromEntries(WebAssembly.Module.imports(mod).filter(x=>x.module==='relay_parts_scene').map(x=>[x.name,()=>0]));
const policy=await bindRelayParts(engine,b);
assert.equal(policy.glbScene(false,77),0);
assert.equal(policy.glbScene(true,2),2);
assert.equal(policy.apolloLocalSource(false),0);
assert.equal(policy.apolloLocalSource(true),1);
const bytes=readFileSync(process.argv[3]);
const asset=openApolloGLB(bytes.buffer.slice(bytes.byteOffset,bytes.byteOffset+bytes.byteLength),policy);
const product=(a,b)=>Array.from({length:16},(_,i)=>{const r=i%4,c=i-r;return a[r]*b[c]+a[r+4]*b[c+1]+a[r+8]*b[c+2]+a[r+12]*b[c+3];});
const identity=[1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1];
const matrix=(t=[0,0,0],[x,y,z,w]=[0,0,0,1],[a,b,c]=[1,1,1])=>[
 a*(1-2*(y*y+z*z)),a*2*(x*y+z*w),a*2*(x*z-y*w),0,
 b*2*(x*y-z*w),b*(1-2*(x*x+z*z)),b*2*(y*z+x*w),0,
 c*2*(x*z+y*w),c*2*(y*z-x*w),c*(1-2*(x*x+y*y)),0,...t,1
];
const nodes=asset.json.nodes, roots=asset.json.scenes[asset.json.scene??0].nodes;
const locals=nodes.map(n=>n.matrix??matrix(n.translation,n.rotation,n.scale));
const required=asset.json.skins[0].joints;
const actual=policy.apolloHierarchy(nodes,roots,locals,required);
const original=nodes.map(()=>Array(16).fill(0));
function propagate(n,p){original[n]=product(p,locals[n]);for(const c of nodes[n].children??[])propagate(c,original[n]);}
function solve(m){for(const r of roots)propagate(r,m);}
function install(n,m){original[n]=m;for(const c of nodes[n].children??[])propagate(c,m);}
for(let sample=0;sample<165;sample++){
 const theta=(sample%31)/10,rot=[0,Math.sin(theta/2),0,Math.cos(theta/2)];
 const base=matrix([sample%19,-sample/100,1.7],rot);
 actual.solve(base);solve(base);
 assert.deepEqual(actual.world,original);
 for(const n of [21,66,0,118,45]){
  const m=product(original[n],matrix([.05,.15,-.4],rot));
  actual.install(n,m);install(n,m);
  assert.deepEqual(actual.world,original,'exact in-place subtree composition, siblings preserved');
 }
}
for(const [tree,roots,required] of [
 [[{children:[0]}],[0],[0]],
 [[{children:[1]},{children:[0]}],[0],[1]],
 [[{children:[1,1]},{}],[0],[1]],
 [[{children:[2]},{}],[0],[1]],
 [[{},{}],[0],[1]],
 [[{children:[1]},{}],[0,1],[1]],
 [[{children:"1"},{}],[0],[0]],
 [[{children:[NaN]},{}],[0],[0]],
])assert.throws(()=>policy.apolloHierarchy(tree,roots,tree.map(()=>identity),required),/Invalid Apollo hierarchy/);
const count=23000;
const chain=Array.from({length:count},(_,i)=>i+1<count?{children:[i+1]}:{});
const deep=policy.apolloHierarchy(chain,[0],chain.map(()=>identity),[count-1]);
deep.solve(identity);
assert.deepEqual(deep.world[count-1],identity);
const body=[...identity];body[12]=3;deep.install(8,body);
assert.deepEqual(deep.world[count-1],body);
assert.deepEqual(deep.world[7],identity);
function sample(fn){
 let out=[];
 for(let i=0;i<230;i++){const a=performance.now();fn();if(i>=30)out.push(performance.now()-a);}
 return out.sort((a,b)=>a-b)[out.length/2];
}
console.log('PASS 119 real nodes: 165 root + 825 subtree solves exact; malformed forests rejected; 23,000-node deep traversal retained');
console.log('Node illustration including native crossings; full hierarchy median ms',{old:sample(()=>solve(identity)),wosy:sample(()=>actual.solve(identity))});
