import fs from "node:fs";
import assert from "node:assert/strict";
import vm from "node:vm";
const s=fs.readFileSync(process.argv[2],"utf8");
const get=(a,b)=>{const i=s.indexOf(a);assert(i>=0);const j=s.indexOf(b,i+1);assert(j>i);return s.slice(i,j);};
let actions=[],notices=[];
const scope={
 performance,active:true,canPlay:()=>true,worldVersion:0,skyDetailEpoch:0,visorZoom:1,
 bounds:{left:0,top:0,width:390,height:840,right:390,bottom:840},
 engine:{world_use_ray(...a){actions.push(a);return 4202;}},
 screenRay(x,y,c){return [x/c.optics[0],y,-1];},
 syncZoomReadout(){},hideZoom(){},clearTimeout(){},setTimeout(){},
 zoomHud:{hidden:true},missionPolicy:{mission_hud_notice(v){notices.push(v);return 0;}},
};
vm.createContext(scope);
vm.runInContext(`
const canvas={getBoundingClientRect:()=>bounds};
let lastPickCamera=null,pickFrame=null,pickEquipment=null;
${get("function invalidatePresentedPick","const equipmentRow")}
${get("function receiveFixtureAction","function useNearbyEquipment")}
${get("function tryEquipment","function suppressMultiContactTap")}
function show(value){lastPickCamera={bounds:{...bounds},optics:[value],eye:[0,0,0]};pickFrame=[];}
`,scope);
const run=(js)=>vm.runInContext(js,scope);
run("show(1);tryEquipment(300,400)");
assert.equal(actions.length,1);
const old=actions[0][3];
run("invalidatePresentedPick();tryEquipment(300,400)");
assert.equal(actions.length,1);
run("show(2);tryEquipment(300,400)");
assert.equal(actions.length,2);
assert.equal(actions[1][3],old/2);
run("bounds={...bounds,width:400,right:400};tryEquipment(300,400)");
assert.equal(actions.length,2);
assert.equal(scope.worldVersion,2);
run("receiveFixtureAction(0)");
assert.deepEqual(notices,[4202,4202]);
console.log("PASS exact-host presented camera invalidation, CSS resize and no-op HUD receipts");
