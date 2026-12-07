import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindRelayParts} from './fixtures/component-interlink.mjs';

const bytes=readFileSync(process.env.RELAY_PARTS_WASM??new URL('../.wosy/artifacts/relay_parts/dev/main/main',import.meta.url));
export async function verifyCargo(engine){
 const adapter=await bindRelayParts(engine,bytes);
 let previous=null, count=0;
 const observed={phases:new Set(),located:0,glow:0,hiddenScan:0};
 function compare(station,asset,playing,eye){
  const spare=station&&asset?engine.spare_descriptor(0):0;
  const phase=engine.cargo_cycle(0),ready=playing?engine.cargo_guidance(4):0;
  const dist=read=>Math.hypot(...[0,1,2].map(i=>eye[i]-read(i)));
  const near=Number(station&&engine.cargo_cycle(3)===1&&Math.min(dist(engine.cargo_compartment),dist(engine.cargo_scene))<16);
  const located=Number(engine.cargo_cycle(8)===1&&(spare!==0||near!==0));
  const read=indices=>located?indices.map(engine.spare_descriptor):indices.map(()=>0);
  const position=read([2,3,4]),axis=read([5,6,7]),spin=read([9])[0];
  const glow=Number(spare===1&&engine.spare_descriptor(8)===1&&located!==0&&engine.camera_clip(...eye,...position)>=.97);
  const scan=Number(!(phase>0&&spare<3));
  const fill=engine.cargo_cycle(1),door=engine.cargo_cycle(2);
  const key=JSON.stringify([near,phase,located,position,axis,spin,glow,scan,fill,door,ready,spare]);
  const want={near,phase,located,position,axis,spin,glow,scan,fill,door,ready};
  const changed=adapter.prepareCargo(station,asset,playing,eye);
  const got={...adapter.cargo,position:[...adapter.cargo.position],axis:[...adapter.cargo.axis]};
  // ABI -0 compares as 0 for both layout/GL; dirty accounting considers them equal.
  const canonical=o=>JSON.parse(JSON.stringify(o));
  assert.deepEqual(canonical(got),canonical(want));
  assert.equal(changed,Number(key!==previous));
  assert.equal(adapter.prepareCargo(station,asset,playing,eye),0);
  previous=key;count++;observed.phases.add(phase);observed.located+=located;
  observed.glow+=glow;observed.hiddenScan+=1-scan;
  return {changed,got};
 }
 compare.summary=()=>({count,phases:[...observed.phases],located:observed.located,glow:observed.glow,hiddenScan:observed.hiddenScan});
 return compare;
}
if (process.argv[1]===new URL(import.meta.url).pathname){
 let clip=1,ready=4202,cycle=[0,0,0,1,0,0,0,0,1],seat=[0,0,0],port=[100,100,100],part=[0,0,1,2,3,.1,.2,.3,1,.4];
 const engine={cargo_cycle:i=>Math.fround(cycle[i]),cargo_compartment:i=>Math.fround(seat[i]),cargo_scene:i=>Math.fround(port[i]),
  cargo_guidance:()=>ready,spare_descriptor:i=>Math.fround(part[i]),camera_clip:()=>Math.fround(clip),
  relay_part_descriptor:()=>0,opening_prop:()=>0,field_prop:()=>0,debris_pose:()=>0,relay_effects:()=>0,scan_value:()=>0,field_debris_count:()=>0,field_debris:()=>0,field_ready:()=>0};
 const compare=await verifyCargo(engine);
 for(const eye of [[0,0,0],[15.99999,0,0],[16,0,0],[16.000001,0,0],[100,100,100],[2,3,4],[3e6,4e6,5e6]]){
  for(let phase=0;phase<=5;phase++){cycle[0]=phase;cycle[1]=phase/5;cycle[2]=1-phase/5;
   for(let form=0;form<=4;form++){part[0]=form;
    for(const value of [.9699998,Math.fround(.97),.98]){clip=value;
     for(const mask of [0,1,2,3,4,5,6,7]){
      const args=[!!(mask&1),!!(mask&2),!!(mask&4),eye];compare(...args);compare(...args);
     }
    }
   }
  }
 }
 compare(true,true,true,[0,0,0]); assert.equal(compare(true,true,true,[0,0,0]).changed,0);
 part[5]=.7;assert.equal(compare(true,true,true,[0,0,0]).changed,1);
 part[9]=.65;assert.equal(compare(true,true,true,[0,0,0]).changed,1);
 cycle[8]=0;assert.equal(compare(true,true,true,[0,0,0]).got.located,0);
 console.log('PASS Cargo Wosy state, safe position, glow, scan suppression and exact dirty packet',compare.summary());
}
