import './fixtures/browser-shader-fetch.mjs';
import assert from 'node:assert/strict';
import {readFileSync,writeFileSync} from 'node:fs';
import {join} from 'node:path';
import {targetSurface} from '../web/browser-boundary.mjs';

const [proof,pkg]=process.argv.slice(2);
const receipt=JSON.parse(readFileSync(join(pkg,'preview-receipt.json')));
const camera=JSON.parse(readFileSync(join(proof,'camera.json')));
const old=readFileSync(join(pkg,receipt.files['assets/spacecraft-art.mesh'].url));
const next=readFileSync(join(proof,'candidate.mesh'));
assert.equal(old.length,next.length);
assert(old.subarray(0,1848).equals(next.subarray(0,1848))&&old.subarray(1848+212608).equals(next.subarray(1848+212608)));
const parts=new Map();
let relit=0;
for(let i=0;i<42;i++){
 const tab=Array.from({length:11},(_,k)=>old.readFloatLE(i*44+k*4));
 const [id,,,,,,,start,count]=tab;
 let group=[];
 for(let j=0;j<count;j++){
  const p=1848+(start+j)*32;
  assert(old.subarray(p,p+12).equals(next.subarray(p,p+12))&&old.subarray(p+24,p+32).equals(next.subarray(p+24,p+32)));
  if(!old.subarray(p+12,p+24).equals(next.subarray(p+12,p+24))){
   assert([218,222].includes(id)&&Math.abs(old.readFloatLE(p+28)-.64625)<1e-5);
   relit++;
  }
  if(![218,311].includes(id))continue;
  const read=(b,at,lanes)=>Array.from({length:lanes},(_,k)=>b.readFloatLE(at+4*k));
  group.push({pos:read(old,p,3),before:read(old,p+12,3),after:read(next,p+12,3),tag:old.readFloatLE(p+28)});
 }
 if(group.length){
  assert.equal(group.length%4,0);
  parts.set(id,{rows:Array.from({length:group.length/4},(_,j)=>{
   const q=group.slice(j*4,j*4+4);const v=q[0];
   const center=v.pos.map((_,axis)=>q.reduce((n,p)=>n+p.pos[axis],0)/4);
   const axis=v.pos.findIndex((_,a)=>q.every(p=>Math.abs(p.pos[a]-center[a])<1e-6));
   assert(axis>=0);
   return {...v,axis,center};
  }),origin:tab.slice(1,4)});
 }
}
assert.equal(relit,48,'only the RGB lanes of 12 existing Relay tray quads should change');
const frames={};
for(const [name,c] of Object.entries(camera.views)){
 const rack=parts.get(c.id);
 const face=q=>q.axis===2&&Math.sign(q.center[2]-rack.origin[2])===c.side;
 const control=rack.rows.slice(0,4).filter(q=>Math.sign(q.center[q.axis]-rack.origin[q.axis])===Math.sign(c.eye[q.axis]-rack.origin[q.axis]));
 assert(control.length);
 control.sort((a,b)=>Math.abs(c.eye[b.axis]-rack.origin[b.axis])-Math.abs(c.eye[a.axis]-rack.origin[a.axis]));
 const label=(v)=>({...v,color:v.before});
 frames[name]={camera:c,palette:{
  shell:label(control[0]),
  tray:label(rack.rows.find(q=>face(q)&&Math.abs(q.tag-.64625)<1e-5)),
  vent:label(rack.rows.filter(q=>face(q)&&Math.abs(q.tag-.652)<1e-5)[1]),
  lamp:label(rack.rows.find(q=>face(q)&&q.tag>=1.015&&q.tag<=1.055)),
 }};
}
const host=readFileSync(new URL('../web/host.mjs',import.meta.url),'utf8');
const sh=host.slice(host.indexOf('const view ='),host.indexOf('const svs='));
const make=Function('targetSurface','sun','material',sh+'\nreturn fs(sunShader(sun),material);');
writeFileSync(join(proof,'material.frag'),make(targetSurface,Float64Array.from(camera.sun),Float64Array.from(camera.material)));
writeFileSync(join(proof,'material-cases.json'),JSON.stringify(frames));
