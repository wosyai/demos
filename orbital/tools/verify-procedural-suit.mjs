import {preparedOpeningShaders} from './fixtures/opening-shader-fixture.mjs';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindAvatarRig} from '../web/browser-boundary.mjs';
import {bindApolloHandPolicy} from './fixtures/component-interlink.mjs';
import {loadProceduralSuit} from '../web/browser-boundary.mjs';
const artifact=process.env.ORBITAL_TEST_WASM??new URL('../.wosy/artifacts/app/dev/main/main',import.meta.url);
const handWasm=process.env.ORBITAL_APOLLO_HAND_WASM??new URL('../.wosy/artifacts/apollo_hand/dev/main/main',import.meta.url);
const mod=await WebAssembly.compile(readFileSync(artifact));
let engine,frame,packet,view;
const imports={};
for(const {module,name} of WebAssembly.Module.imports(mod)){
 const m=imports[module]??={};
 m[name]=name==='frame'?(p,n)=>{frame=new Float32Array(engine.memory.buffer,p,n).slice();}:
  name==='visual'?(p,n)=>{view=new Float64Array(engine.memory.buffer,p,n).slice();}:
  name==='avatar_rig'?(p,n)=>{packet=new Float64Array(engine.memory.buffer,p,n).slice();}:()=>0;
}
engine=new WebAssembly.Instance(mod,imports).exports;
engine._start();engine.select_deck(1);engine.tick(0,0,0,0);
const hand=await bindApolloHandPolicy(engine,readFileSync(handWasm));

function compareCatalog(emit,controls){
 const expected=[],declared=[];
 function row(joint,color,first,detail,actual){
  let index=expected.findIndex(g=>g.joint===joint&&g.color===color&&g.first===first&&g.detail===detail);
  if(index<0){index=expected.length;expected.push({joint,color,first,detail});}
  assert.equal(actual,index);
 }
 emit({
  group(index,joint,first,detail,color){assert.equal(index,declared.length);declared.push({joint,color,first,detail});},
  shell(j,_c,_a,_b,_d,m,f,l,g){row(j,m,f,l,g);},
  box(j,_c,_h,m,f,_r,g){row(j,m,f,0,g);},
  tube(j,_p,_r,m,f,_n,_c,g){row(j,m,f,0,g);}
 },controls);
 assert(expected.length>0);
 assert.deepEqual(declared,expected);
}
compareCatalog(hand.bodyCatalog);
compareCatalog(hand.equipmentCatalog,[
 {stem:[-.32,-.45,.22],handle:[-.41,-.49,.27]},
 {stem:[.32,-.45,.22],handle:[.41,-.49,.27]}
]);
const channels=[[.15,.2,.25,.3,.35],[.51,.52,.53,.54,.55,.56,.57,.58,.59],[.91,.92,.93,.94,.95,.96,.97,.98,.99]];
for(const side of [1,2])for(let joint=1;joint<=5;joint++)for(let bend=0;bend<=9;bend++)for(let held=0;held<=9;held++){
 const tag=side+4*joint+32*bend+512*held;
 for(const mounted of [false,true])assert.equal(hand.arm.digit(tag,mounted,.37,.67,channels),
  hand.arm.finger(channels[0][joint-1],held?channels[1][held-1]:0,.37,mounted&&bend?channels[2][bend-1]:0,.67));
}
for(const a of [-Math.PI,-Math.PI/2,-.31,-0,0,.17,Math.PI/2,Math.PI])for(const b of [-1.5,-0,0,1.5]){
 assert.deepEqual(Array.from(hand.cameraBasis(a,b)),[Math.cos(a),Math.sin(a),Math.cos(b),Math.sin(b)]);
}
for(const side of [0,1]){
 assert.equal(hand.poseBinding(1,side,0),side===0?-1:1);
 assert.equal(hand.poseBinding(2,0,side),side*16);
 for(const op of [1,2,3])assert.equal(hand.poseBinding(3,side,op),(4+3*side+op-1)*16);
}
const target=[.42,-.18,1.42],shoulder=[.11,.14,.57],elbow=[.16,.18,.68],wrist=[.24,.11,.84];
assert.equal(hand.arm.spanError(false,target,shoulder,elbow,wrist),0);
assert.equal(hand.arm.spanError(true,target,shoulder,elbow,wrist),hand.arm.distance(target,shoulder)-hand.arm.chain(shoulder,elbow,wrist));
for(const explicit of [false,true])assert.equal(hand.poseBinding(0,0,explicit),Number(explicit));
for(const contact of [false,true])for(const custom of [false,true])assert.equal(hand.poseBinding(4,contact,custom),contact?0:custom?1:2);
let cases=0;
for(const stock of [0,1])for(const option of [0,1,2])for(const grip of [0,.1,1,NaN])for(const deck of [0,1]){
 const expected=stock&&grip>0&&deck===1&&option!==1?2:option===0?1:0;
 assert.equal(hand.arm.contact(stock,option,grip,deck),expected);cases++;
}
for(const route of [0,1,2,4,8,16,24])for(let m=0;m<8;m++)for(const fit of [-1,0,.5,1,NaN]){
 const ambient=m&1,debris=m>>1&1,mounted=m>>2&1;
 const obj=!!(route&16)&&!ambient&&!debris;
 assert.equal(hand.arm.grip(route,ambient,debris,mounted,fit),+obj+2*(mounted&&fit>0)+4*ambient);
 cases++;
}
for(const contact of [0,1])for(const side of [0,1])for(const reach of [0,.5,1,NaN])for(const stage of [0,3,5]){
 assert.equal(hand.arm.rail(contact,side,reach,stage),+(!!(contact&&reach))+2*(contact&&side===0)+4*(stage===3));cases++;
}
console.log(cases+' exact Apollo/procedural contact, carrying, controller and rail routing cases');
const {bindRelayParts}=await import('./fixtures/component-interlink.mjs');
const scene=await bindRelayParts(engine,readFileSync(process.env.RELAY_PARTS_WASM??new URL('../.wosy/artifacts/relay_parts/dev/main/main',import.meta.url)));
const rig=bindAvatarRig(engine,produce=>{packet=null;produce();return packet;},hand,scene);
assert.deepEqual(hand.proceduralDigits().map(p=>p[0]),[.047,.041,.032,.050,.044,.034,.047,.042,.033,.041,.038,.029]);
assert.equal(hand.proceduralDigits().length,12);
const poses=[],uploads=[],draws=[],constants=new Map();
const gl=new Proxy({},{
 get(_,k){
  if(k==="NO_ERROR")return 0;
  if(k==="isContextLost")return ()=>false;
  if(/^[_A-Z]+$/.test(k)){if(!constants.has(k))constants.set(k,constants.size+1);return constants.get(k);}
  if(k==='bufferData')return (target,payload)=>{if(ArrayBuffer.isView(payload))uploads.push([target,payload.slice()]);};
  if(k==='bufferSubData')return (_,__,data)=>{poses.push(data);};
  if(k==='drawArrays'||k==='drawElements')return (...args)=>{draws.push(args);};
  if(k==='getShaderParameter'||k==='getProgramParameter')return ()=>true;
  if(k==='getUniformLocation')return (_,name)=>name;
  if(k.startsWith('create'))return ()=>({});
  return ()=>0;
 }
});
const shaderRecipe=await preparedOpeningShaders();
const sources=shaderRecipe('opening_avatar_sources',new Map(),2);
const body=loadProceduralSuit(gl,rig,sources.get(12),sources.get(11));
assert.equal(body.stockEyeSeat,false);
const [[elementTarget,elementBytes],[vertexTarget,vertexBytes],[jointTarget,joints]]=uploads;
assert.deepEqual([elementTarget,vertexTarget,jointTarget],[34963,34962,34962]);
assert.equal(vertexBytes.byteLength,joints.length*40);
const indices=new Uint16Array(elementBytes.buffer,elementBytes.byteOffset,elementBytes.byteLength/2);
assert(indices.length>1000&&indices.every(i=>i<joints.length),'native byte upload preserves valid 16-bit vertex references');
assert(joints instanceof Uint8Array&&Array.from({length:12},(_,i)=>i+12).every(j=>joints.includes(j)),'all articulated Wosy digits are uploaded');
engine.project_visual(1,1,1);
body.draw(frame,{camera:{eye:view.subarray(38,41),yaw:view[41],pitch:view[42]},optics:[1,1],thirdPerson:true});
assert(draws.length>0,'procedural body rendered rather than backing off to a baked arm');
assert(poses.length>0&&poses[0].every(Number.isFinite));
console.log('PASS actual Wosy rig builds and draws the full explicitly selected procedural EVA suit, including all 12 articulated digit joints');
