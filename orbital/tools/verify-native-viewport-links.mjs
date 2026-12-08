import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {bindRelayParts as bindLive,bindSceneRenderPolicy,bindTurnedMesh,nativeWebGLPort,nativeWasmInterlinks} from "../web/browser-boundary.mjs";
import {bindRelayParts as bindExplicit,cargoFixture,namedDebrisFixture} from "./fixtures/component-interlink.mjs";

const [engineFile,relayFile,pointerFile,renderFile,meshFile,menuFile]=process.argv.slice(2);
const game=new WebAssembly.Module(readFileSync(engineFile)), parts=new WebAssembly.Module(readFileSync(relayFile));
const make=()=>{
 const imports={};let state,visual,rigPacket,rigReceipts=0,wasm;
 for(const {module,name} of WebAssembly.Module.imports(game)){
  (imports[module]??={})[name]=name==="visual"?(p,n)=>{visual=new Float64Array(wasm.memory.buffer,p,n).slice();}:
   name==="frame"?(p,n)=>{state=new Float32Array(wasm.memory.buffer,p,n).slice();}:
   name==="avatar_rig"?(p,n)=>{rigPacket=new Float64Array(wasm.memory.buffer,p,n).slice();rigReceipts++;}:()=>0;
 }
 wasm=new WebAssembly.Instance(game,imports).exports;
 wasm._start();wasm.select_deck(1);
 return {wasm,row:()=>visual,rig:()=>[rigPacket,rigReceipts],state:()=>state};
};
const observed=make(),explicit=make();
const provider=new Map([[0,observed.wasm]]);
const menuSource=new WebAssembly.Module(readFileSync(menuFile));
const makeMenu=engine=>{
 const globals={};const sent=[];let wasm;
 for(const {module,name} of WebAssembly.Module.imports(menuSource)){
  (globals[module]??={})[name]=(...args)=>{
   if(module==="menu_view"&&name==="text"){
    const [slot,lane,p,n]=args;
    sent.push([slot,lane,new TextDecoder().decode(new Uint8Array(wasm.memory.buffer,p,n))]);
   }else if(module==="native_document")sent.push([name,...args]);
   return 0;
  };
 }
 Object.assign(globals,nativeWasmInterlinks(menuSource,[["menu_flight_engine",0]],new Map([[0,engine]])));
 wasm=new WebAssembly.Instance(menuSource,globals).exports;
 wasm._start();return {wasm,sent};
};
const uiNative=makeMenu(observed.wasm),uiPrior=makeMenu(explicit.wasm);
provider.set(3,uiNative.wasm);
const receiver=await bindLive(parts,nativeWasmInterlinks(parts,[["relay_parts_scene",0],["earth_residency_scene",0]],provider));
const oracle=await bindExplicit(explicit.wasm,parts);
const pointerSource=new WebAssembly.Module(readFileSync(pointerFile)),pointerImports={};
for(const {module,name} of WebAssembly.Module.imports(pointerSource))(pointerImports[module]??={})[name]=()=>0;
const pointer=new WebAssembly.Instance(pointerSource,{...pointerImports,
 ...nativeWasmInterlinks(pointerSource,[["pointer_runtime",0]],provider)}).exports;
pointer._start();
const rendererSource=new WebAssembly.Module(readFileSync(renderFile));
let powerRow=[2,1.234567,-2.345678,3.456789,.031237,.063472,.099856,304];
const meshSource=new WebAssembly.Module(readFileSync(meshFile));
const mesh=await bindTurnedMesh(meshSource,nativeWasmInterlinks(meshSource,[["scene",0]],new Map([[0,{power_part:i=>powerRow[i]}]])));
provider.set(11,receiver.exports);provider.set(15,mesh.exports);provider.set(7,pointer);
const render=await bindSceneRenderPolicy(rendererSource,"",globalThis,nativeWasmInterlinks(rendererSource,
 [["render_scene_engine",0],["render_scene_cargo",11],["render_scene_parts",15],["render_scene_pointer",7],["render_scene_menu",3]],provider));
const events=[];
const gl=new Proxy({TEXTURE0:33984,TEXTURE_2D:3553,CULL_FACE:2884,DEPTH_WRITEMASK:2930}, {get(target,name){return name in target?target[name]: (...args)=>{events.push([name,...args]);if(name==="getUniformLocation")return args[1];if(name==="isEnabled"||name==="getParameter")return 1;};}});
const cameraPort=nativeWebGLPort(gl,"p"),orbitPort=nativeWebGLPort(gl,"p",[],["earth","moon"]);
const emit=(produce,...args)=>render.withNativePort(cameraPort,produce,...args);
const orbit=(produce,...args)=>render.withNativePort(orbitPort,produce,...args);
emit(render.cameraLocations);orbit(render.orbitLocations);
const fxPort=[1,2].map(i=>nativeWebGLPort(gl,"fx"+i,[],["vao"+i]));
fxPort.forEach((port,i)=>render.withNativePort(port,render.effectLocations,i+1));
events.length=0;
const light=[.48,.35,.8],clip=[1.002,.10];
// A controlled input presents distinct equipment across adjacent render and
// physics ticks, including a failed context submission and explicit invalidation.
const snapshotHud=(id,offset)=>[id,-1.128311+offset,-2.1831251,2.37,9.343337,3.55,5.63+offset];
let currentEquipment=snapshotHud(2,0);
const mountedPickProvider=new Map(provider);
mountedPickProvider.set(0,{...observed.wasm,hud_record_value:i=>currentEquipment[i-8]??0});
const pickRender=await bindSceneRenderPolicy(rendererSource,"",globalThis,nativeWasmInterlinks(rendererSource,
 [["render_scene_engine",0],["render_scene_cargo",11],["render_scene_parts",15],["render_scene_pointer",7],["render_scene_menu",3]],mountedPickProvider));
const pickPort=nativeWebGLPort(gl,"pick"),emitPick=(produce,...args)=>pickRender.withNativePort(pickPort,produce,...args);
emitPick(pickRender.equipmentLocations);events.length=0;
function matchShown(row){
 const expected=Float32Array.from([...Array(8).fill(0),...row]);
 pickRender.withNumericRecord(expected,emitPick,pickRender.equipmentRecord,1);
 const baseline=events.splice(0);
 assert.equal(emitPick(pickRender.equipmentPresented,1),row[0]);
 assert.deepEqual(events.splice(0),baseline);
}
assert.equal(pickRender.equipmentPresentedId(),0);
const first=currentEquipment,s1=pickRender.frame(0);
assert.equal(pickRender.frame(1,390,844,0),s1);
currentEquipment=snapshotHud(4,.471);
matchShown(first);
const next=currentEquipment,s2=pickRender.frame(0);
assert.notEqual(s1,s2);
matchShown(first);
assert.equal(pickRender.frame(1,390,844,1),0);
matchShown(first);
assert.equal(pickRender.frame(0),s2);
currentEquipment=snapshotHud(1,.923);
assert.equal(pickRender.frame(1,390,844,0),s2);
matchShown(next);
assert.equal(pickRender.frame(2),1);
assert.equal(pickRender.equipmentPresentedId(),0);
console.log("PASS current simulation cannot retarget rendered equipment; staging/loss/publish match exact GPU bounds");
let observedEquipment=0;
for(const deck of [0,1,2])for(const alpha of [0,.15,.85,1]){
 observed.wasm.select_deck(deck);
 observed.wasm.project_viewport(alpha,629,347,1);
 observed.wasm.hud_view();
 const hud=Float32Array.from({length:15},(_,lane)=>observed.wasm.hud_record_value(lane));
 for(const visible of [0,1]){
  const old=render.withNumericRecord(hud,emit,render.equipmentRecord,visible);
  const baseline=events.splice(0);
  assert.equal(emit(render.equipmentObserved,visible),old);
  assert.deepEqual(events.splice(0),baseline);
  for(const world of [0,1]){
   const established=render.withNumericRecord(hud,render.pickRecord,visible,world);
   assert.equal(render.pickObserved(visible,world),established);
  }
  observedEquipment++;
 }
}
observed.wasm.select_deck(1);
console.log(`PASS ${observedEquipment} exact current equipment, GPU highlight and input admission states from native HUD`);

// An actual lens change wakes both the scene and the procedural sky.
// The scene must not scale an old sky texture at the new magnification.
observed.wasm.project_viewport(0,629,347,1);
render.lensApply(1);
const planSky=()=>observed.wasm.sky_plan(629,347,1,1,1,render.epoch(2));
function readySky(){
 assert.equal(planSky(),-1);
 assert.equal(planSky(),1);
 assert.equal(planSky(),0);
}
readySky();
for(const zoom of [1.7,2.6,4,1]){
 const skyBefore=render.epoch(2),worldBefore=render.epoch(0);
 assert.equal(render.lensApply(zoom),1);
 assert.equal(render.epoch(2),skyBefore+1);
 assert.equal(render.epoch(0),worldBefore+1);
 readySky();
 assert.equal(render.lensApply(zoom),0);
 assert.equal(planSky(),0);
}
console.log("PASS four native lens changes rebake the true sky at the new magnification; unchanged requests reuse");
function compareEffect(role,record,observe){
 const send=(fn,...args)=>render.withNativePort(fxPort[role-1],fn,...args);
 render.withNumericRecord(Float64Array.from(record),send,render.effectFrame,role,36,record.length);
 const expected=events.splice(0);assert(expected.some(event=>event[0]==="drawArrays"));
 send(observe,36,...light,...clip);assert.deepEqual(events.splice(0),expected);
}
let repairs=0;
for(const phase of [0,1,2,3,4])for(const reachable of [false,true]){
 powerRow=[phase,1.234567,-2.345678,3.456789,.031237,.063472,.099856,reachable?304:0];
 assert.equal(mesh.exports.power_pose(0),0);
 assert.equal(mesh.exports.power_pose(1),Number(phase===2||phase===3));
 if(phase===2||phase===3){
  compareEffect(1,[...powerRow.slice(1,7).map(Math.fround),...light,Number(reachable),...clip],render.powerObserved);repairs++;
 }
}
let surfaces=0,previousFraction=-1;
for(const frame of [10,16.7,44,92])for(const full of [0,1])for(const software of [0,1]){
 observed.wasm.quality_adapt(frame,1,full,software);
 explicit.wasm.quality_adapt(frame,1,full,software);
 for(const dimensions of [[0,0],[390,844],[1920,1080],[6400,2400]])for(const ratio of [1,2,4]){
  const input=[...dimensions,ratio,4096,2048,8192,4096],bounds=[900,500];
  explicit.wasm.quality_plan(...dimensions,pointer.viewport_density(...input),full);
  const [w,h,shade]=[0,1,2].map(explicit.wasm.quality_raster_value);
  const old=render.backing(w,h,...bounds)+4*Number(previousFraction!==shade);
  previousFraction=shade;
  assert.equal(render.prepareSurface(...input,full,...bounds),old);
  assert.deepEqual([render.rasterValue(0),render.rasterValue(1)],[w,h]);
  surfaces++;
 }
}
console.log("PASS "+surfaces+" native screen-density/cap/adaptive transitions with no JS quality record");
let compared=0;
for(const size of [[390,820],[1280,720],[2560,1440]])for(const zoom of [1,1.5,2.75]){
 for(const look of [[0,0],[.3,-.08],[-.53,.23],[1.44,-.32]]){
  for(const machine of [observed.wasm,explicit.wasm]){
   machine.tick(0,0,...look);machine.interface_lens(1,zoom);machine.project_viewport(1,...size,0);
   machine.scan_contacts(1.0,3,zoom);
  }
  const record=observed.row();
  const oldEngine=explicit.wasm;
  assert.deepEqual([0,1].map(render.cameraOrientation),[record[41],record[42]]);
  const inputSuit=record.subarray(0,38),inputEye=record.subarray(38,41);
  for(const viewport of [16,18,20,22]){
   const pose=render.suit(viewport,inputSuit,inputEye);
   assert.equal(pose.flags,render.suitPacket(viewport,record[53]));
   if(pose.flags&1){
    assert.deepEqual([...pose.pose],[0,0,0,...inputSuit.subarray(3)]);
    assert.deepEqual([...pose.eye],[inputEye[0]-inputSuit[0],inputEye[1]-inputSuit[1],inputEye[2]-inputSuit[2]]);
   }else{
    assert.equal(pose.pose,inputSuit);assert.equal(pose.eye,inputEye);
   }
  }
  for(const [active,foreground,playing,coarse,quality,audio] of [[0,0,0,0,1,0],[1,0,1,1,0,1],[1,1,1,1,1,1],[1,1,0,0,0,0]]){
   const earlier=uiPrior.wasm.interface_document_packet(oldEngine.interface_command(0),foreground,playing,coarse,
    oldEngine.camera_mode(0),quality,audio,active);
   assert.equal(render.menuObserved(foreground,playing,coarse,quality,audio,active),earlier);
   assert.deepEqual(uiNative.sent.splice(0),uiPrior.sent.splice(0));
   const visor=uiPrior.wasm.visor_display(active,playing,1,oldEngine.mission_message(),coarse,oldEngine.camera_mode(0),
    oldEngine.field_grip(2,0),oldEngine.field_grip(0,0),oldEngine.field_grip(1,0),...size,
    oldEngine.interception_guidance(0),oldEngine.debris_pose(0));
   assert.equal(render.visorObserved(active,playing,1,coarse,...size),visor);
   assert.equal(render.visibilityObserved(active,playing,1,foreground,0,1,1,1),
    receiver.sceneVisibility(active,playing,1,foreground,0,1,1,1,oldEngine.camera_mode(0)));
  }
  for(const [active,playing,body,display,flags,far] of [[0,0,0,0,0,0],[1,1,1,1,64,0],[1,0,0,2,32,1]]){
   const f=i=>oldEngine.flight_record_value(i),h=i=>oldEngine.hud_record_value(i);
   assert.equal(uiNative.wasm.flight_document_observed(active,playing,body,display,flags),
    uiPrior.wasm.flight_document_update(active,playing,h(3),f(29),Number(f(15)===1),body,oldEngine.camera_mode(0),h(22),oldEngine.kit_status(),oldEngine.input_status(),display,flags));
   assert.deepEqual(uiNative.sent.splice(0),uiPrior.sent.splice(0));
   uiNative.wasm.telemetry_observed(active,far);
   uiPrior.wasm.telemetry_world(active,Number(h(3)===1),Number(f(15)===1),far,h(7),h(0),f(31),
    oldEngine.network_status(4),oldEngine.network_status(0),f(28),oldEngine.entry_flow(5),f(30));
   assert.deepEqual(uiNative.sent.splice(0),uiPrior.sent.splice(0));
  }
  assert.equal(render.scannerObserved(0,1,1,1),0);
  render.lensApply(zoom);
  assert.equal(render.scannerObserved(1,1,1,1),oldEngine.scan_contacts(1,oracle.sceneContactMask(1,1),zoom));
  assert.deepEqual(record,explicit.row());
  assert.deepEqual(record,Float64Array.from({length:64},(_,i)=>observed.wasm.visual_record_value(i)));
  for(const avatar of [0,1])for(const stock of [0,1]){
   assert.equal(pointer.render_view_observed(zoom,avatar,stock),
    pointer.render_view(...[15,32,43,44,45].map(lane=>record[lane]),zoom,avatar,stock));
  }
  const camera={eye:record.slice(38,41),optics:record.slice(44,46).map(value=>value*zoom),roll:record.slice(46,48),basis:record.slice(54,58)};
  render.lensApply(zoom);
  for(const eva of [0,1]){
   render.withNumericRecord(record,emit,render.cameraRecord,...camera.optics,eva);
   const expected=events.splice(0);
   emit(render.cameraObserved,eva);
   assert(expected.length>0);assert.deepEqual(events.splice(0),expected);
  }
  for(const photos of [0,1,4,5])for(const upgraded of [0,1]){
   render.withNumericRecord(record,orbit,render.orbitRecord,photos,upgraded);
   const expected=events.splice(0);
   orbit(render.orbitObserved,photos,upgraded);
   assert(expected.length>0);assert.deepEqual(events.splice(0),expected);
  }
  for(const age of [0,.4,1.4]){
   assert.equal(!!receiver.appleFrame(1,age,.04,zoom),oracle.appleFrame(1,age,.04,camera));
   assert.deepEqual([0,1,2].map(receiver.appleCenter),[0,1,2].map(oracle.appleCenter));
  }
  for(const station of [0,1])for(const playing of [0,1]){
   assert.equal(receiver.prepareCargo(station,1,playing),oracle.prepareCargo(station,1,playing,camera.eye));
   assert.deepEqual(cargoFixture(receiver),oracle.cargo);
   const facts=[8,4,1,1,1,0,1,1,1,1];
   assert.equal(render.planObserved(...facts),render.plan(...facts.slice(0,2),record[58],...facts.slice(2,7),0,facts[7],0,...facts.slice(8),oracle.cargo.located));
   const old=oracle.cargo;
   const [c,s]=[0,1].map(i=>mesh.exports.cartridge_turn_value(old.spin,i));
   compareEffect(2,[...old.position,...old.axis,c,s,...light,old.glow,old.fill,...clip],render.cartridgeObserved);
   repairs++;
   const ink=[],expected=[];
   assert.equal(receiver.packet(station,playing,zoom,ink),oracle.packet(station,camera,playing,expected));
   assert.deepEqual(ink,expected);
   assert.deepEqual(namedDebrisFixture(receiver),oracle.poses);
  }
  compared++;
 }
}
console.log("PASS "+compared+" live WOSY camera records and exact cargo, apple, contact, camera, orbit, menu, visor and scanner receipts through typed module links");
console.log("PASS "+repairs+" exact WOSY power/cooling WebGL draw and uniform receipts");

let nativeProjection=0;
for(const [w,h] of [[320,568],[390,844],[720,480],[1440,920]])for(const z of [1,1.71,2.4])
for(const avatar of [0,1])for(const stock of [0,1])for(const alpha of [0,.35,1]){
 render.lensApply(z);
 explicit.wasm.project_viewport(alpha,w,h,stock?2:avatar?1:0);
 const expected=explicit.row();
 const flags=pointer.render_view(...[15,32,43,44,45].map(lane=>expected[lane]),z,avatar,stock);
 assert.equal(render.project(alpha,w,h,avatar,stock),flags);
 assert.deepEqual(observed.row(),expected);
 nativeProjection++;
}
console.log(`PASS ${nativeProjection} projection combinations: aspect, zoom, rig view and scene flags selected through the two linked modules`);

let exactRenderAdmission=0;
observed.wasm.select_deck(1);explicit.wasm.select_deck(1);
let frameMeta=0;
const rackCases=[0,.249,.25,.251,1,2.25,3.247,10.11,200.749,1000000000];
const rackPorters=new Map(provider);
rackPorters.set(0,{...observed.wasm,flight_record_value:i=>{
 assert.equal(i,37);return frameMeta;
}});
const nativeRack=await bindSceneRenderPolicy(rendererSource,"",globalThis,nativeWasmInterlinks(rendererSource,
 [["render_scene_engine",0],["render_scene_cargo",11],["render_scene_parts",15],["render_scene_pointer",7],["render_scene_menu",3]],rackPorters));
for(const clock of rackCases){
 frameMeta=Math.fround(clock);
 assert.equal(nativeRack.rackObserved(),render.rackLights(0,frameMeta));
 assert.equal(nativeRack.rackLights(1),render.rackLights(1));
}
for(const [w,h] of [[390,844],[1280,720]])for(const body of [0,1])for(const sky of [0,1]){
 for(let j=0;j<5;j++){
  if(j===3)render.epoch(3);
  assert.equal(render.drawObserved(w,h,body,sky),explicit.wasm.draw_plan(render.epoch(0),w,h,body,sky));
  exactRenderAdmission++;
 }
}
console.log(`PASS ${rackCases.length} native rack clock samples and ${exactRenderAdmission} identical draw admissions`);

let exactCameras=0;
const [frameW,frameH]=[390,844];
const zoomPair=[1,2.4];
function projectedCamera(lens){
 return [
  ...[38,39,40,54,55,56,57].map(lane=>Math.fround(observed.wasm.visual_record_value(lane))),
  ...[0,1].map(lane=>Math.fround(pointer.view_field(lane))),
  ...[46,47].map(lane=>Math.fround(observed.wasm.visual_record_value(lane))),
  pointer.view_field(2),pointer.view_field(3),
 ];
}
const placed=()=>Array.from({length:13},(_,lane)=>render.presentedView(lane));
for(const yaw of [-.8,-.2,.35,.63])for(const pitch of [-.31,0,.37])for(const stock of [0,1]){
 observed.wasm.tick(0,0,yaw,pitch);
 render.lensApply(zoomPair[exactCameras%2]);
 render.project(1,frameW,frameH,1,stock);
 const witness=projectedCamera(zoomPair[exactCameras%2]),writeSlot=render.nextSlot(),slot=render.capture(frameW,frameH);
 assert.equal(writeSlot,slot,"the GPU slot selected in color must be the slot that was captured");
 assert.equal(render.frame(1,frameW,frameH,0),slot);
 assert.deepEqual(placed(),witness);
 render.lensApply(3.1);render.project(1,frameW,frameH,0,0);
 assert.notDeepEqual(projectedCamera(3.1),witness);
 assert.notEqual(render.capture(frameW,frameH),slot);
 assert.deepEqual(placed(),witness);
 assert.equal(render.frame(1,frameW,frameH,1),0);
 assert.deepEqual(placed(),witness);
 assert.equal(render.frame(2),1);
 assert(placed().every(v=>v===0));
 exactCameras++;
}
console.log(`PASS ${exactCameras} exact frozen camera snapshots preserve the last drawn view through resize, zoom and a discarded pending frame`);

let linkedRelay=0;
for(const deck of [0,1,2])for(const active of [0,1])for(const playing of [0,1]){
 const {wasm:a}=observed,{wasm:b}=explicit;
 a.select_deck(deck);b.select_deck(deck);
 for(let i=0;i<6;i++){
  const flags=i%2?64:0;
  a.tick(1/60,flags,0,0);b.tick(1/60,flags,0,0);
  const legacy=oracle.exports.relay_live_frame(active,playing,b.flight_record_value(15),b.kit_status());
  assert.equal(receiver.updateEphemera(active,playing),Boolean(legacy&4));
  assert.equal(receiver.exports.relay_spark_state(-2),oracle.exports.relay_spark_state(-2));
  assert.equal(uiNative.wasm.relay_asset_observed(active),
   uiPrior.wasm.relay_asset_document(0,active,b.flight_record_value(15),b.debris_pose(22)|0,b.kit_status(),b.network_route(2)));
  assert.deepEqual(uiNative.sent.splice(0),uiPrior.sent.splice(0));
  linkedRelay++;
 }
}
console.log(`PASS ${linkedRelay} direct native relay activity, availability and DOM display states`);

let gripChecks=0,heldGrip=0;
for(const deck of [0,1,2])for(const view of [0,1,2]){
 const engine=observed.wasm;engine.select_deck(deck);engine.tick(0,0,0,0);
 for(let i=0;i<350;i++){
  const state=observed.state();
  engine.tick(1/60,state[9]!==0||state[10]===1?64:260,0,0);
  if(i%7!==0)continue;
  engine.project_viewport(.7,390,844,view);
  const camera=observed.row();
  const rail=Number(camera[15]===1&&camera[29]!==1);
  engine.avatar_grip(...[0,1,2,12,13,14,8,19].map(field=>camera[field]),rail);
  const [old,calls]=observed.rig();
  engine.avatar_station_grip(0);
  assert.equal(observed.rig()[1],calls,"shader-only draw must not materialize a grip in JS");
  assert.deepEqual(Float64Array.from({length:16},(_,lane)=>engine.avatar_station_value(lane)),old);
  engine.avatar_station_grip(1);
  assert.equal(observed.rig()[1],calls+1);
  assert.deepEqual(observed.rig()[0],old);
  heldGrip+=Number(old[0]!==0);
  gripChecks++;
 }
}
assert(heldGrip>0);
console.log(`PASS ${gripChecks} exact real-engine grip samples, ${heldGrip} active; shader-only draws do not copy the rig to JS`);

const mounts=[["render_scene_engine",0],["render_scene_cargo",11],["render_scene_parts",15],["render_scene_pointer",7],["render_scene_menu",3]];
const earlierProvider=new Map(provider);earlierProvider.set(0,explicit.wasm);
const beforeSurface=await bindSceneRenderPolicy(rendererSource,"",globalThis,nativeWasmInterlinks(rendererSource,mounts,earlierProvider));
const afterSurface=await bindSceneRenderPolicy(rendererSource,"",globalThis,nativeWasmInterlinks(rendererSource,mounts,provider));
const marks=[];
const surfacePort={execute:(...args)=>marks.push(["gpu",...args])};
let surfaceTransitions=0;
for(const css of [[0,0],[1,1],[390,844],[1200,900]])
for(const ratio of [1,2.625,NaN])
for(const full of [0,1])
for(const dimensionsMatch of [0,1]){
 const dimensions=[...css,ratio,4096,4096,2048,1024,full];
 const previous=[dimensionalCss(css[0]),dimensionalCss(css[1])];
 function dimensionalCss(v){return v===0?780:v+2;}
 const prior=beforeSurface.prepareSurface(...dimensions,...previous);
 const w=beforeSurface.rasterValue(0),h=beforeSurface.rasterValue(1);
 const actualBacking=dimensionsMatch?[w,h]:previous;
 for(const controller of [beforeSurface,afterSurface]){
  const slot=controller.frame(0);
  assert.equal(controller.frame(1,390,844,0),slot);
 }
 let expected=prior;
 if(dimensionsMatch)expected=prior&~1;
 if(expected&4)beforeSurface.epoch(1);
 if(expected&1){
  marks.push(["canvas",w,h]);
  if(beforeSurface.frame(2))beforeSurface.epoch(1);
 }
 beforeSurface.withNativePort(surfacePort,beforeSurface.mainViewport,w,h);
 const receipts=marks.splice(0);
 const result=afterSurface.submitSurface(surfacePort,(x,y)=>marks.push(["canvas",x,y]),...dimensions,...actualBacking);
 assert.equal(result,expected);
 assert.deepEqual(marks.splice(0),receipts,"physical canvas write and GL viewport keep the proven order");
 assert.deepEqual([afterSurface.rasterValue(0),afterSurface.rasterValue(1)],[w,h]);
 assert.equal(afterSurface.epoch(0),beforeSurface.epoch(0));
 assert.equal(afterSurface.equipmentPresentedId(),beforeSurface.equipmentPresentedId());
 surfaceTransitions++;
}
console.log(`PASS ${surfaceTransitions} exact surface transactions including zero size, clipping to limits and retirement of the previous pick frame`);
