import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindTurnedMesh,nativeWasmInterlinks} from '../web/browser-boundary.mjs';
export async function observeTurnedMesh(engine,artifact){
 const module=new WebAssembly.Module(readFileSync(artifact));
 const links=nativeWasmInterlinks(module,[["scene",17]],new Map([[17,engine]]));
 const turned=await bindTurnedMesh(module,links);
 let powerRows=0,cartridgeRows=0,maxAngularError=0;
 return {
  sample(){
   const phase=engine.power_part(0),actual=turned.powerPose(true);
   if(phase===2||phase===3){
    assert(actual);
    assert.deepEqual([...actual.position],[1,2,3].map(i=>Math.fround(engine.power_part(i))));
    assert.deepEqual([...actual.extent],[4,5,6].map(i=>Math.fround(engine.power_part(i))));
    assert.equal(actual.reach,Number(engine.power_part(7)===304));powerRows++;
   }else assert.equal(actual,null);
   assert.equal(turned.powerPose(false),null);
   if(engine.spare_descriptor(0)>0){
    const angle=engine.spare_descriptor(9),rot=turned.rotation(angle);
    maxAngularError=Math.max(maxAngularError,Math.abs(rot[0]-Math.fround(Math.cos(angle))),Math.abs(rot[1]-Math.fround(Math.sin(angle))));
    cartridgeRows++;
   }
  },
  finish(){
   assert(powerRows>0&&cartridgeRows>0);
   assert(maxAngularError<1e-7);
   console.log('PASS exact live repair mesh poses', {powerRows,cartridgeRows,maxAngularError});
  }
 };
}
