import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindApolloHandPolicy} from './fixtures/component-interlink.mjs';
import {emitLegacyBody,emitLegacyEquipment} from './fixtures/suit-catalog-before.mjs';
const bytes=readFileSync(new URL('../.wosy/artifacts/apollo_hand/dev/main/main',import.meta.url));
const hand=await bindApolloHandPolicy(new Proxy({}, {get:()=>()=>{throw Error('Unexpected scene callback');}}),bytes);
function capture(emit,controls){
 const rows=[], first=f=>typeof f==='number'?['close',true,false][f]:f==='close'?'close':Boolean(f), sink={
  shell:(j,c,a,b,d,m,f=j>=4,l='all')=>rows.push(['shell',j,c,a,b,d,m,first(f),typeof l==='number'?['all','rest','grip'][l]:l]),
  box:(j,c,h,m,f=true,r=.007)=>rows.push(['box',j,c,h,m,first(f),r]),
  tube:(j,p,r,m,f=true,n=12,c=false)=>rows.push(['tube',j,p,Array.isArray(r)?r:p.map(()=>r),m,first(f),n,Boolean(c)])
 };
 emit(sink,controls);
 return rows;
}
const expected= capture(sink=>emitLegacyBody({...sink,rig:{handPolicy:hand}}));
const normalized=x=>JSON.parse(JSON.stringify(x));
assert.deepEqual(normalized(capture(hand.bodyCatalog)),normalized(expected));
let n=0;
for(let i=0;i<41;i++){
 const controls=[-1,1].map((x,j)=>({stem:[x*(.3+i*.007),-.48+i*.002,.27-j*.015],handle:[x*(.4+i*.009),-.49+i*.001,.29+j*.016]}));
 const prior=capture(sink=>emitLegacyEquipment({...sink,neutralControls:controls}));
 assert.deepEqual(normalized(capture(hand.equipmentCatalog,controls)),normalized(prior));
 n=prior.length;
}
console.log(expected.length+' body part recipes and '+n+' equipment parts × 41 controller calibrations matched exactly');
