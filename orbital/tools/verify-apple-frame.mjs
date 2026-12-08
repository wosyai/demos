import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindRelayParts} from './fixtures/component-interlink.mjs';
import {nativeWebGLPort} from '../web/browser-boundary.mjs';

const artifact=process.env.RELAY_PARTS_WASM??new URL('../.wosy/artifacts/relay_parts/dev/main/main',import.meta.url);
const tests={};
let state=0, position=[0,0,0], x=[1,0,0], y=[0,1,0], ready=0, reads=0;
const real=process.env.ORBITAL_TEST_WASM?new WebAssembly.Module(readFileSync(process.env.ORBITAL_TEST_WASM)):null;
const imports={};for(const {module,name} of real?WebAssembly.Module.imports(real):[])(imports[module]??={})[name]=()=>0;
const stock=real?new WebAssembly.Instance(real,imports).exports:null;
if(stock)stock._start();
const engine={
 relay_part_descriptor:()=>0, camera_clip:()=>1, cargo_cycle:()=>0,cargo_scene:()=>0,cargo_compartment:()=>0,spare_descriptor:()=>0,cargo_guidance:()=>0,
 debris_pose:()=>0, relay_effects:()=>0,scan_value:()=>0,field_debris_count:()=>0,field_debris:()=>0,
 opening_prop:(age,k)=>{reads++;return stock?stock.opening_prop(age,k):[.1*age,.02*age,-1+.003*age,.4+1.7*age][k];},
 field_prop:(i,k)=>{reads++;assert.equal(i,12);return k===16?state:[0,...position,...x,...y][k];},
 field_ready:(id)=>{reads++;assert.equal(id,8013);return ready;},
};
const policy=await bindRelayParts(engine,readFileSync(artifact));
const uniforms=new Map();
const graphics=new Proxy({getUniformLocation(_p,name){return name;},
 uniformMatrix3fv(name,transpose,span){
  assert.equal(transpose,false);assert.equal(span.buffer,policy.exports.memory.buffer);
  uniforms.set(name,[...span]);
 },
 uniform1i(name,v){uniforms.set(name,v);},uniform2fv(name,v){uniforms.set(name,v);},uniform3fv(name,v){uniforms.set(name,v);}
},{get:(obj,key)=>obj[key]??(()=>{})});
const applePort=nativeWebGLPort(graphics,"Apple");
policy.withNativeGraphics(applePort,policy.appleDrawLocations);
function oldVisible(center,{eye,basis:[c,s,cp,sp],roll:[rc,rs],optics:[ox,oy]},r){
 if(!(ox>0&&oy>0))return false;
 const [x,y,z]=center.map((v,i)=>v-eye[i]),qx=c*x+s*z,qz=-s*x+c*z;
 const ay=cp*y+sp*qz,d=sp*y-cp*qz;
 return d+r>0&&Math.abs(rc*qx+rs*ay)*ox<=d+r*Math.hypot(1,ox)&&Math.abs(-rs*qx+rc*ay)*oy<=d+r*Math.hypot(1,oy);
}
function compare(age,cam){
 const field=state===8013, r=.04;
 const center=field?position:[0,1,2].map(i=>engine.opening_prop(age,i));
 const visible=oldVisible(center,cam,r);
 assert.equal(policy.appleFrame(true,age,r,cam),visible,JSON.stringify({age,cam,center}));
 uniforms.clear();
 policy.withNativeGraphics(applePort,policy.appleDrawFrame,.06,100,1,0,0);
 assert.deepEqual([0,1,2].map(policy.appleCenter),center);
 assert.deepEqual(uniforms.get("center"),center);
 assert.equal(uniforms.get("rigid"),Number(field));
 assert.equal(uniforms.get("reachable"),field?ready:0);
 if(field){
  assert.deepEqual(uniforms.get("worldBasis"),[...x,...y,x[1]*y[2]-x[2]*y[1],x[2]*y[0]-x[0]*y[2],x[0]*y[1]-x[1]*y[0]].map(Math.fround));
  tests.rigid=(tests.rigid??0)+1;
 }else{
  const a=engine.opening_prop(age,3);
  for(const [i,value] of [Math.cos(a),Math.sin(a)].entries())assert(Math.abs(value-uniforms.get("spin")[i])<7e-8);
  tests.opening=(tests.opening??0)+1;
 }
 tests[visible?'visible':'hidden']=(tests[visible?'visible':'hidden']??0)+1;
}
const camera={eye:[0,0,0],basis:[1,0,1,0],optics:[1,1],roll:[1,0]};
assert.equal(policy.appleFrame(false,0,.04,camera),false);assert.equal(reads,0);
for(let i=0;i<8192;i++){
 const a=i*.17,b=i*.07,c=i*.09,d=i*.51,e=i*.113,theCam={eye:[2*Math.cos(c),Math.sin(d),Math.cos(d)],
  basis:[Math.cos(a),Math.sin(a),Math.cos(b),Math.sin(b)],roll:[Math.cos(c),Math.sin(c)],
  optics:i%83?[.31+Math.abs(Math.sin(e))*3,.7+Math.abs(Math.cos(e))*3]:[0,2]};
 state=i%3===2?0:8013;ready=i%2;position=[Math.sin(b)*6,Math.cos(c)*3,Math.cos(d)*18];
 x=[Math.cos(d),0,Math.sin(d)];y=[Math.sin(d)*Math.sin(e),Math.cos(e),-Math.cos(d)*Math.sin(e)];
 compare(i/480,theCam);
}
state=8013;
for(const scale of [.31,1,1.22,4])for(const z of [-13,-.051,-.04,0,.01,.04,.041])for(const delta of [-.000001,.000001]){
 const edge=(-z+.04*Math.hypot(1,scale))/scale;
 for(const component of [0,1]){
  position=[0,0,z];position[component]=edge+delta;
  compare(0,{...camera,optics:[scale,scale]});
 }
}
console.log('PASS Apple Wosy render packet: authored opening, rigid held and free pose, offscreen/frustum sweeps and original backed shader data',tests);
