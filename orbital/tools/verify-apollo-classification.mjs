import './fixtures/browser-shader-fetch.mjs';
import assert from 'node:assert/strict';
import {createHash} from 'node:crypto';
import {readFileSync} from 'node:fs';
import {bindRelayParts} from './fixtures/component-interlink.mjs';
import {openApolloGLB} from '../web/browser-boundary.mjs';
const bytes=readFileSync(process.argv[2]),authored=readFileSync(process.argv[3]);
const mod=new WebAssembly.Module(bytes);
const engine=Object.fromEntries(WebAssembly.Module.imports(mod).filter(x=>x.module==='relay_parts_scene').map(x=>[x.name,()=>0]));
const policy=await bindRelayParts(engine,bytes);
const raw=authored.buffer.slice(authored.byteOffset,authored.byteOffset+authored.byteLength);
const asset=openApolloGLB(raw,policy);
const meshFlags=n=>{
 const sleeve=['forearm_gauge_body','forearm_gauge_face','forearm_gauge_glass','forearm_gauge_ticks','glove_fingertips','gloves','wrist_rings','wristwatch','wristwatch_glass','suit_torso_arms'];
 const fabric=['suit_torso_arms','suit_legs','thigh_pockets','thigh_pocket_flap'];
 const opaque={helmet_shell:1,helmet_neck_ring:2,helmet_visor_assembly:3};
 return +sleeve.includes(n)+2*(n==='suit_torso_arms')+4*fabric.includes(n)+8*(n==='helmet_visor')+16*(opaque[n]??0);
};
const good=Uint8Array.from(createHash('sha256').update(authored).digest());
assert.equal(policy.apolloStock(good.buffer),true);
assert.equal(policy.apolloStock(null),false);
assert.equal(policy.apolloStock(good.slice(0,31).buffer),false);
for(let i=0;i<good.length;i++){
 const bad=good.slice();bad[i]^=1;
 assert.equal(policy.apolloStock(bad.buffer),false);
}
let comparisons=0,poses=new Set();
for(const node of asset.json.nodes){
 poses.add(policy.apolloMesh(node.name));
 for(const name of [node.name,node.name+'s',node.name.toUpperCase(),node.name+'🧤',' '+node.name,undefined]){
  assert.equal(policy.apolloMesh(name),meshFlags(name));comparisons++;
 }
}
for(const name of ['helmet_shell','helmet_visor_assembly','helmet_neck_ring','helmet_visor','suit_torso_arms','thigh_pockets','left_hand']){
 assert.equal(policy.apolloMesh(name),meshFlags(name));comparisons++;
}
assert(poses.has(0)&&poses.has(1)&&poses.has(7)&&poses.has(8));
console.log('PASS authored astronaut digest and every one-bit mutation position, plus '+comparisons+' exact stock/synthetic mesh classifications');

const planned=policy.stockUploadPlan(asset.json);
const props=["POSITION","NORMAL","TEXCOORD_0","JOINTS_0","WEIGHTS_0"],widths=[3,3,2,4,4];
const expected=[];
for(const node of asset.json.nodes){
 if(node.mesh===undefined||node.skin!==0)continue;
 for(const part of asset.json.meshes[node.mesh].primitives){
  const mat=asset.json.materials[part.material].pbrMetallicRoughness;
  const image=mat.baseColorTexture?asset.json.textures[mat.baseColorTexture.index].source:-1;
  const flags=meshFlags(node.name);
  expected.push({flags,image,accessor:part.indices,format:asset.json.accessors[part.indices].componentType,
   sleeveJoints:flags&2?part.attributes.JOINTS_0:-1,sleeveWeights:flags&2?part.attributes.WEIGHTS_0:-1,
   color:mat.baseColorFactor??[1,1,1,1],
   attributes:props.map((key,slot)=>({slot,accessor:part.attributes[key],width:widths[slot],format:asset.json.accessors[part.attributes[key]].componentType,integer:Number(slot===3)}))
  });
 }
}
assert.deepEqual(planned.primitives,expected);
assert.deepEqual(planned.images,[...new Set(expected.map(p=>p.image).filter(i=>i>=0))]);

const missingOptional=structuredClone(asset.json);
missingOptional.nodes.push({name:"fixture meshless node"});
assert.deepEqual(policy.stockUploadPlan(missingOptional),planned);
for(const mesh of [Infinity,-1,1.125,2147483648,'0',null]){
 const invalidOptional=structuredClone(asset.json);
 invalidOptional.nodes.push({name:"fixture invalid mesh",mesh,skin:0});
 assert.throws(()=>policy.stockUploadPlan(invalidOptional),/invalid/i);
}
for(const skin of [-1,0.25,2147483648]){
 const invalidSkin=structuredClone(asset.json);
 invalidSkin.nodes.push({mesh:0,skin});
 assert.throws(()=>policy.stockUploadPlan(invalidSkin),/invalid/i);
}
const implicitColor=structuredClone(asset.json);
for(const material of implicitColor.materials)delete material.pbrMetallicRoughness?.baseColorFactor;
assert.deepEqual(policy.stockUploadPlan(implicitColor).primitives.map(p=>p.color),expected.map(()=>[1,1,1,1]));
const invalidColor=structuredClone(asset.json);
for(const material of invalidColor.materials)if(material.pbrMetallicRoughness)material.pbrMetallicRoughness.baseColorFactor=[1,Infinity,1,1];
assert.throws(()=>policy.stockUploadPlan(invalidColor),/invalid/i);
