import assert from "node:assert/strict";
import {readFileSync,writeFileSync} from "node:fs";
import {join} from "node:path";
import {createHash} from "node:crypto";
import {browserPort} from "../platform/browser.mjs";
const site=process.argv[2];
const preflight=process.argv.includes("--require-complete-imports");
const missingByComponent=new Map();
const html=readFileSync(join(site,"index.html"),"utf8");
assert(html.includes("#view{display:block;position:absolute;inset:0"),"startup copy cannot displace the viewport");
assert(html.includes('html:not([data-wosy-opening]) #wosy-application[data-wosy-session="playing"] #opening-status{display:none}'),
 "opening copy only leaves the viewport after the verified running-state commit");
assert.match(html,/@media \(pointer:coarse\)\{\s*aside\{bottom:calc\(var\(--flight-bottom\) \+ var\(--thumb-size\) \+ \.75rem\)\}/,
 "compact touch instruments reserve one actual stick height plus a gap");
for(const id of ["view","wosy-plaque-link","wosy-plaque-summary","wosy-start-action","wosy-controls-action","wosy-boot-announcement",
 "move-stick","elevation-stick","compact-help","equipment-prompt","objective","help","exercise","flight-speed","desktop-mouse-hint",
 "pause","menu","render-quality","intro","launch-settings","pause-settings","resume","pause-options","pause-controls","pause-back",
 "start","training","reentry","pause-suit-audio","coast","visor-zoom"]){
 assert.equal(html.split(`id="${id}"`).length,2,`unique authored ${id}`);
}
for(const id of ["start","training","reentry"])assert(html.includes(`<button id="${id}" type="button" disabled>`));
if(html.includes('id="wosy-one-bridge-graphics"')){
 const relayAsset=html.match(/<meta id="assets\/relay-debris\.mesh" data-wosy-resource="([^"]+)">/)?.[1];
 assert(relayAsset,"canonical renderer requires its pinned Relay asset");
 const mesh=readFileSync(join(site,relayAsset));
 assert.deepEqual(mesh,readFileSync("assets/relay-debris.mesh"));
 assert.equal(relayAsset,`./relay-debris.${createHash("sha256").update(mesh).digest("hex").slice(0,16)}.mesh`);
}
const artifact=html.match(/<meta data-wosy-select-opening="([^"]+)">/)[1];
const entry=html.match(/<script type="module" src="\.\/(browser\.[0-9a-f]{16}\.mjs)" data-wasm="\.\/(main\.[0-9a-f]{16}\.wasm)"><\/script>/);
assert(entry,"fingerprinted Orbital entry and generic bridge");
const [,bridgeName,mainName]=entry;
const file=readFileSync(join(site,mainName));
assert.equal(mainName,`main.${createHash("sha256").update(file).digest("hex").slice(0,16)}.wasm`);
const selector=readFileSync(join(site,artifact));
const sessionName=html.match(/<meta id="wasm\/session\.wasm" data-wosy-resource="([^"]+)">/)[1];
const session=readFileSync(join(site,sessionName));
assert.equal(sessionName,`./flight-session.${createHash("sha256").update(session).digest("hex").slice(0,16)}.wasm`);
assert.deepEqual(session,readFileSync("components/flight_session/.wosy/artifacts/app/dev/main/main"));
assert.equal(artifact,`./opening-selector.${createHash("sha256").update(selector).digest("hex").slice(0,16)}.wasm`);
assert.deepEqual(selector,readFileSync("components/flight_session/.wosy/artifacts/shell/dev/main/main"));
const engineName=html.match(/<meta id="wasm\/engine\.wasm" data-wosy-resource="([^"]+)">/)?.[1];
const engine=engineName?readFileSync(join(site,engineName)):null;
if(preflight)assert(engine,"Opening preflight requires a pinned engine");
if(engine){
 assert.equal(engineName,`./opening-engine.${createHash("sha256").update(engine).digest("hex").slice(0,16)}.wasm`);
 assert.deepEqual(engine,readFileSync(".wosy/artifacts/app/dev/main/main"));
}
const authoredBridge=readFileSync("platform/browser.mjs");
assert.equal(bridgeName,`browser.${createHash("sha256").update(authoredBridge).digest("hex").slice(0,16)}.mjs`);
assert.deepEqual(readFileSync(join(site,bridgeName)),authoredBridge);
let pointerBytes;
const requirePointer=process.argv.includes("--require-pointer");
const pointerName=html.match(/<meta id="wasm\/pointer\.wasm" data-wosy-resource="([^"]+)">/)?.[1];
if(requirePointer)assert(pointerName,"Exact release-candidate preflight requires the pinned canonical Pointer");
if(pointerName){
 const bytes=pointerBytes=readFileSync(join(site,pointerName));
 assert.equal(pointerName,`./opening-pointer.${createHash("sha256").update(bytes).digest("hex").slice(0,16)}.wasm`);
 assert.deepEqual(bytes,readFileSync("components/pointer/.wosy/artifacts/pointer/dev/main/main"));
 const pointer=new WebAssembly.Module(bytes);
 const declarations=WebAssembly.Module.imports(pointer);
 for(const symbol of ["number","pointer_type"])assert(declarations.some(row=>row.module==="native_browser_event"&&row.name===symbol&&row.kind==="function"),symbol);
 assert(WebAssembly.Module.exports(pointer).some(row=>row.name==="thumb_display"&&row.kind==="function"));
}

const missionName=html.match(/<meta id="wasm\/mission\.wasm" data-wosy-resource="([^"]+)">/)?.[1];
const missionBytes=missionName?readFileSync(join(site,missionName)):null;
const warningName=html.match(/<meta id="wasm\/warning\.wasm" data-wosy-resource="([^"]+)">/)?.[1];
const warningBytes=warningName?readFileSync(join(site,warningName)):null;
const flightHudName=html.match(/<meta id="wasm\/flight_hud\.wasm" data-wosy-resource="([^"]+)">/)?.[1];
const flightHudBytes=flightHudName?readFileSync(join(site,flightHudName)):null;
if(flightHudName){
 assert.equal(flightHudName,`./opening-flight-hud.${createHash("sha256").update(flightHudBytes).digest("hex").slice(0,16)}.wasm`);
 assert.deepEqual(flightHudBytes,readFileSync("components/flight_hud/.wosy/artifacts/menu/dev/main/main"));
 for(const id of ["camera","controls","entry-keys","flight-keys","flight-instrument","flight-speed","flight-speed-numeric","objective","push-off","systems","drift-vector"])
  assert.equal(html.split(`id="${id}"`).length,2,`single owned Flight HUD role ${id}`);
}
const driftPin=html.split('id="wasm/drift.wasm" data-wosy-resource="')[1]?.split('"')[0];
if(preflight){
 assert(html.includes('id="wosy-one-bridge-graphics"'), "exact opening preflight requires the graphics runtime");
 assert(missionName&&warningName&&flightHudName&&driftPin, "exact opening preflight requires every native flight presentation pin");
}
if(driftPin){
 const drift=readFileSync(join(site,driftPin));
 const digest=bytes=>createHash("sha256").update(bytes).digest("hex").slice(0,16);
 assert.equal(driftPin,`./opening-drift.${digest(drift)}.wasm`);
 assert.deepEqual(drift,readFileSync(".wosy/artifacts/drift/dev/main/main"));
 assert(engine,"the authored drift module uses the exact native engine");
 const engineExports=new Set(WebAssembly.Module.exports(new WebAssembly.Module(engine)).map(x=>x.name));
 const module=new WebAssembly.Module(drift);
 for(const i of WebAssembly.Module.imports(module).filter(i=>i.module==="drift_scene"))assert(engineExports.has(i.name),i.name);
 for(const [kind,ordinal] of [["vertex",1],["fragment",2]]){
  const source=`web/shaders/drift-projection-${kind}-${ordinal}.glsl`;
  const url=html.split(`id="${source}" data-wosy-resource="`)[1]?.split('"')[0];
  assert(url,`authored drift ${kind} shader must be pinned`);
  const expected=kind==="vertex"?Buffer.from(readFileSync(source,"utf8").replace("{{@0}}",readFileSync("web/shaders/host-view-1.glsl","utf8"))):readFileSync(source);
  assert.equal(url,`./orbital-drift-${kind}.${digest(expected)}.glsl`);
  assert.deepEqual(readFileSync(join(site,url)),expected);
 }
}
const bootMeshArg=process.argv.find(item=>item.startsWith("--boot-mesh="))?.slice("--boot-mesh=".length);
if(warningName)for(const [kind,source] of [["vertex","visor-boot-lidar-wosy-vertex-1.glsl"],["fragment","visor-boot-lidar-wosy-fragment-2.glsl"]]){
 const token=`web/shaders/${source}`;
 const name=html.split(`id="${token}" data-wosy-resource="`)[1]?.split('"')[0];
 assert.ok(name,"the exact authored boot shader must have a declared pin");
 const bytes=readFileSync(join(site,name));
 assert.deepEqual(bytes,readFileSync(token));
 assert.equal(name,`./orbital-boot-${kind}.${createHash("sha256").update(bytes).digest("hex").slice(0,16)}.glsl`);
}
if(warningName){
 assert.equal(warningName,`./opening-warning.${createHash("sha256").update(warningBytes).digest("hex").slice(0,16)}.wasm`);
 assert.deepEqual(warningBytes,readFileSync(".wosy/artifacts/visor_warning/dev/main/main"));
 for(const id of ["network-visor","network-visor-icon","network-visor-label","network-visor-accessibility"])
  assert.equal(html.split(`id="${id}"`).length,2,`single authored warning role ${id}`);
}
if(missionBytes){
 assert.equal(missionName,`./opening-mission.${createHash("sha256").update(missionBytes).digest("hex").slice(0,16)}.wasm`);
 assert.deepEqual(missionBytes,readFileSync(".wosy/artifacts/mission_hud/dev/main/main"));
 for(const id of ["network-touch","network-touch-primary","network-touch-secondary","relay-asset-panel","relay-asset-retry"]){
  assert.equal(html.split(`id="${id}"`).length,2,`single authored Mission role ${id}`);
 }
 const touchCSS=readFileSync("web/network-visor.css","utf8");
 const accessible=warningName?readFileSync("web/visor-instrument.css","utf8").match(/\.visor-ax-only\{[^}]+\}/)?.[0]:null;
 if(warningName)assert.ok(accessible);
 assert.equal(readFileSync(join(site,"network-touch.css"),"utf8"),touchCSS+(accessible?"\n"+accessible+"\n":""));
}
if(html.includes('id="wosy-one-bridge-graphics"')&&html.includes('id="wasm/relay_parts.wasm"')){
 const apple=(key,prefix,ext)=>{
  const match=html.match(new RegExp('<meta id="assets/art/kenney-apple[.]'+key+'" data-wosy-resource="([^"]+)">'));
  assert(match,"pinned Apple "+key);
  const data=readFileSync(join(site,match[1]));
  assert.equal(match[1],`./${prefix}.${createHash("sha256").update(data).digest("hex").slice(0,16)}.${ext}`);
  return data;
 };
 const raw=apple("glb","kenney-apple","glb");
 assert.deepEqual(raw,readFileSync("assets/art/kenney-apple.glb"));
 const geometry=apple("mesh","kenney-apple","mesh");
 assert.equal(geometry.subarray(0,4).toString(),"KAPL");
 assert.equal(geometry.readUInt32LE(4),1);
 assert.equal(geometry.readUInt32LE(8),252);
 assert.equal(geometry.readUInt32LE(12),408);
 assert.equal(geometry.length,16+252*32+408);
 const texture=apple("png","kenney-apple-color","png");
 assert.equal(texture.readUInt32BE(0),0x89504e47);
 assert(apple("vert","kenney-apple-vertex","glsl").toString().includes("turn(pos*meshRadius)"));
 assert(!apple("frag","kenney-apple-fragment","glsl").toString().includes("{{@0}}"));
}
const components=[
 [3,"wasm/menu.wasm","opening-menu","components/menu_presentation/.wosy/artifacts/menu/dev/main/main",["coast_command","relay_asset_request","relay_asset_ready","relay_asset_native_receipt"]],
 [11,"wasm/relay_parts.wasm","opening-relay",".wosy/artifacts/relay_parts/dev/main/main",["relay_live_observed","apple_center","scene_plaque_dismissal"]],
].flatMap(([slot,id,stem,source,required])=>{
 const resource=html.match(new RegExp(`<meta id="${id.replace(".","\\.")}" data-wosy-resource="([^"]+)">`))?.[1];
 if(!resource)return [];
 const bytes=readFileSync(join(site,resource));
 assert.equal(resource,`./${stem}.${createHash("sha256").update(bytes).digest("hex").slice(0,16)}.wasm`);
 assert.deepEqual(bytes,readFileSync(source));
 const exports=new Set(WebAssembly.Module.exports(new WebAssembly.Module(bytes)).map(x=>x.name));
 for(const name of required)assert(exports.has(name),name);
 return [[slot,id,resource,bytes]];
});
assert(preflight?components.length===2:[0,2].includes(components.length),"Opening preflight requires both pinned Menu and Relay");
function node(){
 const attrs=new Map();
 return {attrs,textContent:"",setAttribute(name,value){attrs.set(name,value)},removeAttribute(name){attrs.delete(name)},
  toggleAttribute(name,force){if(force){attrs.set(name,"");}else{attrs.delete(name);}return force;},
  getAttribute(name){return attrs.get(name)??null;}};
}
const menuLinked=new Set(["stage_text","stage_integer","present_text","text","hidden","disabled","select_node",
 "aria","has_attribute","erase_attribute","set_attribute","class_toggle","style_keyword","style_number","listen","timer_start","timer_cancel","animation_available","animation_begin","animation_opacity","animation_play","keyboard_length","keyboard_unit","keyboard_flags","focus_matches","listen_global","listen_options","listen_global_options","event_effect"]);
const relayLinked=new Set(["native_draw_batch","apollo_hierarchy_input","apollo_palette_view","earth_residency_scene",
 "apollo_asset_buffer","native_numeric_record","native_json_fields","glb_material_browser","native_asset_spans","apollo_upload_graph",
 "relay_parts_scene","native_indexed_scene","native_texture_transaction","apollo_equipment_view","relay_parts_view","debris_asset_buffer","apple_packed_browser","apple_asset_buffer","wasi_snapshot_preview1"]);
const fullyLinkedMenu=new Set(["menu_flight_engine","menu_view","native_dom","menu_layout_view","menu_observation_view","telemetry_view","visor_art_view","native_webgl","wasi_snapshot_preview1"]);
function remaining(slot,data){
 return WebAssembly.Module.imports(new WebAssembly.Module(data)).filter(row=>slot===3?
  !(fullyLinkedMenu.has(row.module)||row.module==="native_document"&&menuLinked.has(row.name)||
    row.module==="menu_surface_view"||row.module==="menu_ink_view"):
  !(relayLinked.has(row.module)||row.module==="earth_residency_view"&&["page","launch"].includes(row.name)||row.module==="native_webgl"&&
    ["define_uniform","execute","uniform_float_span","integer_attribute","attribute","volume_storage","volume_upload"].includes(row.name))).map(row=>[row.module,row.name,row.kind]);
}
function reconcileMissing(port,world,slot,expected){
 const ref=world.opening_component_missing(slot), browser=port.imports.browser;
 assert(ref>1);const json=browser.root(22), encoder=new TextEncoder();
 const at=world.memory.buffer.byteLength-8192;
 const str=encoder.encode("stringify");new Uint8Array(world.memory.buffer).set(str,at);
 new Float64Array(world.memory.buffer,at+64,2).set([1,ref]);
 const text=browser.call(json,at,str.length,at+64,1), length=browser.length(text);
 assert(length<=8000);browser.encode(text,at+128,8000);
 assert.deepEqual(JSON.parse(new TextDecoder().decode(new Uint8Array(world.memory.buffer,at+128,length))),expected);
 browser.release(text);browser.release(json);browser.release(ref);
}
const cases=[["?entry=orbital&quality=full",0,false],["",1,false]];
if(components.length===2)cases.push(["",1,true]);
if(engine&&!preflight)cases.push(["",1,false,true]);
if(missionName&&!preflight)cases.push(["",1,false,false,true]);
const hasTiming=html.includes('id="timing-panel"')&&html.includes('id="timing-start"')&&html.includes('id="timing-save"');
if(hasTiming&&flightHudName&&components.length===2)cases.push(["?debug=timing",1,false]);
for(const [search,route,menuUnavailable,graphicsUnavailable,missionUnavailable] of cases){
 const href="https://example.test/orbital/"+search;
 const elements=new Map(["wosy-application","wosy-entry-kicker","wosy-entry-title","wosy-entry-description","wosy-opening-status","wosy-boot-announcement","error"].map(id=>[id,node()]));
 elements.set("wasm/session.wasm",{getAttribute(name){assert.equal(name,"data-wosy-resource");return sessionName;}});
 if(engine)elements.set("wasm/engine.wasm",{getAttribute(name){assert.equal(name,"data-wosy-resource");return engineName;}});
 if(pointerName)elements.set("wasm/pointer.wasm",{getAttribute(name){assert.equal(name,"data-wosy-resource");return pointerName;}});
 if(missionName)elements.set("wasm/mission.wasm",{getAttribute(name){assert.equal(name,"data-wosy-resource");return missionName;}});
 if(warningName)elements.set("wasm/warning.wasm",{getAttribute(name){assert.equal(name,"data-wosy-resource");return warningName;}});
 if(flightHudName)elements.set("wasm/flight_hud.wasm",{getAttribute(name){assert.equal(name,"data-wosy-resource");return flightHudName;}});
 const requestedTiming=search==="?debug=timing", timingClicks=new Map();
 if(hasTiming)for(const id of ["timing-panel","timing-start","timing-save","timing-readout"]){
  const button=node();button.hidden=id==="timing-panel";button.disabled=id==="timing-save";
  button.isSameNode=value=>value===button;
  button.addEventListener=(kind,call)=>{assert.equal(kind,"click");assert(!timingClicks.has(id));timingClicks.set(id,call);};
  elements.set(id,button);
 }
 const label={identity:"same-node"}, destinations=[];
 elements.set("render-quality",{parentElement:label});
 for(const role of ["launch-settings","pause-settings"])elements.set(role,{append(value){
  assert.equal(value,label);destinations.push(role);
 }});
 const exerciseNames=["start","training","reentry"], clicks=new Map();
 for(const role of exerciseNames)elements.set(role,{disabled:true,addEventListener(name,fn){
  assert.equal(name,"click");assert(!clicks.has(role));clicks.set(role,fn);
 },removeEventListener(name,fn){assert.equal(name,"click");assert.equal(clicks.get(role),fn);clicks.delete(role);}});
 for(const [,id,resource] of components)elements.set(id,{getAttribute(name){assert.equal(name,"data-wosy-resource");return resource;}});
 elements.set("view",{clientWidth:392, clientHeight:821});
 if(graphicsUnavailable){
  elements.set("wosy-one-bridge-graphics",node());
  elements.get("view").getContext=api=>{assert.equal(api,"webgl2");return null;};
 }

 const doc={URL:href,title:"Initial",hidden:false,documentElement:node(),getElementById(id){return elements.get(id)??null;},
  querySelector(name){assert.equal(name,"meta[data-wosy-select-opening]");return {getAttribute(){return artifact;}};}};
 const urls=[];
 let requestedFrames=0;
 const wasmErrors=[];
 let nativeMenu;
 const webAssembly={
  compile:bytes=>WebAssembly.compile(bytes),
  instantiate(module,imports){return WebAssembly.instantiate(module,imports).then(instance=>{
   if(typeof instance.exports.canvas_local_input_bindings==="function")nativeMenu=instance.exports;
   return instance;
  }).catch(error=>{wasmErrors.push(String(error));throw error;})},
  Module:WebAssembly.Module,
 };

 const api={requestAnimationFrame(){return ++requestedFrames;},performance:{now(){return 1234.5}},matchMedia(){return {matches:true};},document:doc,location:{href},URL,WebAssembly:webAssembly,TextDecoder,String,Number,ArrayBuffer,JSON,
  fetch(url){
   urls.push(url);
   const bytes=new Map([[new URL(artifact,href).href,selector],[new URL(sessionName,href).href,session]]);
   if(engine)bytes.set(new URL(engineName,href).href,engine);
   if(pointerName)bytes.set(new URL(pointerName,href).href,pointerBytes);
   if(missionName)bytes.set(new URL(missionName,href).href,missionBytes);
   if(warningName)bytes.set(new URL(warningName,href).href,warningBytes);
   if(flightHudName)bytes.set(new URL(flightHudName,href).href,flightHudBytes);
   for(const [,,resource,data] of components)bytes.set(new URL(resource,href).href,data);
   assert(bytes.has(url),url);
   const data=bytes.get(url);
   if((menuUnavailable&&url===new URL(components[0][2],href).href)||
      (missionUnavailable&&url===new URL(missionName,href).href))return Promise.resolve({ok:false});
   return Promise.resolve({ok:true,arrayBuffer(){return Promise.resolve(Uint8Array.from(data).buffer);}});
 }};
 const port=browserPort(api);
 const {instance}=await WebAssembly.instantiate(file,{...port.imports,
  wasi_snapshot_preview1:{proc_exit(code){throw Error("Unexpected WASI exit "+code)}}});
 const world=instance.exports;port.attach(world);world.main();
 assert.equal(world.opening_input_event(0,0,1,0),0,"input cannot be dispatched outside its own registered receipt");
 assert.equal(world.opening_stage_mission_effect(0,0),0,"a Relay request cannot be sourced from an unowned Mission");
 assert.equal(world.opening_safe_pointer_output(0,1,6,2,5),0,"Pointer side effects cannot run without an owned event");
 assert.equal(world.opening_safe_pointer_output(0,9,18,0,5),0,"Canvas touch drag cannot hold an unowned pointer");
 assert.equal(world.opening_frame_effect(10,0,0),-1,"opening cannot publish before a real frame and GPU receipt");
 assert.equal(world.opening_event_number(0),-1,"numeric input unavailable outside receipt");
 assert.equal(world.opening_event_pointer_type(0),-1,"pointer kind unavailable outside receipt");
 const browser=port.imports.browser, bogus=browser.object(), number=browser.number(17);
 const scratch=world.memory.buffer.byteLength-8192;
 for(const name of ["bytes","opening_field","opening_done"]){
  const key=new TextEncoder().encode(name);
  new Uint8Array(world.memory.buffer).set(key,scratch);
  assert.equal(browser.set(bogus,scratch,key.length,number),1);
 }
 assert.equal(world.opening_attach_provider(3,bogus),0,"own numeric properties are not callable providers");
 assert.equal(world.opening_attach_provider(3,number),0,"primitives cannot become provider namespaces");
 for(const name of ["lifecycle_fact","lifecycle_effect","frame_fact","frame_effect"]){
  const key=new TextEncoder().encode(name);
  new Uint8Array(world.memory.buffer).set(key,scratch);
  assert.equal(browser.set(bogus,scratch,key.length,number),1);
 }
 assert.equal(world.opening_install_lifecycle(bogus),0,"numeric properties cannot authorize lifecycle startup");
 assert.equal(world.opening_native_ready(),0);

 browser.release(bogus);browser.release(number);
 const input=new Float64Array(world.memory.buffer,scratch,4);
 input.set([0,3.25,0,-7.5]);
 const samples=browser.list(scratch,2);
 assert.throws(()=>world.opening_numeric_float_at(0),/Unexpected WASI exit 87/);
 assert.equal(world.opening_numeric_begin(samples),1);
 assert.equal(world.opening_numeric_begin(samples),0);
 assert.equal(world.opening_numeric_float_at(0),3.25);
 assert.equal(world.opening_numeric_float_at(1),-7.5);
 assert.throws(()=>world.opening_numeric_float_at(2),/Unexpected WASI exit 87/);
 world.opening_numeric_finish();browser.release(samples);
 const provider=browser.root(18);
 const missionSlots=["mission-section","mission-objective","mission-help","mission-compact","mission-action"];
 for(const id of missionSlots)elements.set(id,node());
 const missionWord=new TextEncoder().encode("serviço");
 new Uint8Array(world.memory.buffer).set(missionWord,scratch);
 assert.equal(world.opening_mission_begin(provider),1);
 assert.equal(world.opening_mission_begin(provider),0,"mission cannot overlap another memory receipt");
 world.opening_mission_choose(0);world.opening_mission_copy(scratch,missionWord.length);
 assert.equal(world.opening_mission_finish(1),0,"partial row cannot publish");
 assert.equal(elements.get(missionSlots[0]).textContent,"");
 assert.equal(world.opening_mission_begin(provider),1);
 for(let lane=0;lane<5;lane++){
  world.opening_mission_choose(lane);
  world.opening_mission_copy(scratch,missionWord.length);
  world.opening_mission_chunk(scratch,1,2);
 }
 assert.equal(world.opening_mission_finish(1),1);
 for(const id of missionSlots)assert.equal(elements.get(id).textContent,"serviçor");
 assert.equal(world.opening_mission_begin(provider),1);
 world.opening_mission_choose(0);
 world.opening_mission_chunk(world.memory.buffer.byteLength-1,5,0);
 assert.equal(world.opening_mission_finish(1),0,"bad extent cannot clear existing text");
 assert.equal(elements.get(missionSlots[0]).textContent,"serviçor");
 assert.equal(world.opening_telemetry_begin(provider),1);
 assert.equal(world.opening_telemetry_begin(provider),0);
 const glyph=new TextEncoder().encode("O₂ ");
 new Uint8Array(world.memory.buffer).set(glyph,scratch);
 world.opening_telemetry_text(5,scratch,glyph.length);
 world.opening_telemetry_integer(5,601);
 world.opening_telemetry_fuel_ratio(0.625);
 const record=world.opening_telemetry_finish(), json=browser.root(22);
 const stringify=new TextEncoder().encode("stringify");
 new Uint8Array(world.memory.buffer).set(stringify,scratch);
 new Float64Array(world.memory.buffer,scratch+64,2).set([1,record]);
 const receipt=browser.call(json,scratch,stringify.length,scratch+64,1);
 const count=browser.encode(receipt,scratch+128,256);
 assert.deepEqual(JSON.parse(new TextDecoder().decode(new Uint8Array(world.memory.buffer,scratch+128,count))),["","","","","","O₂ 601","",0.625]);
 browser.release(record);browser.release(receipt);browser.release(json);
 assert.equal(world.opening_telemetry_begin(provider),1);
 world.opening_telemetry_fuel_ratio(1.01);
 assert.equal(world.opening_telemetry_finish(),0,"invalid fuel is not published as a good observation");
 assert.equal(world.opening_art_record_begin(provider),1);
 assert.equal(world.opening_art_record_begin(provider),0);
 new Uint8Array(world.memory.buffer).set(glyph,scratch);
 world.opening_art_record_label(scratch,glyph.length);
 world.opening_art_record_number(4,1.125,2.25,3.5,4.75,5.0);
 const artwork=world.opening_art_record_finish(), artJson=browser.root(22);
 new Uint8Array(world.memory.buffer).set(stringify,scratch);
 new Float64Array(world.memory.buffer,scratch+64,2).set([1,artwork]);
 const out=browser.call(artJson,scratch,stringify.length,scratch+64,1);
 const artSize=browser.encode(out,scratch+128,256);
 assert.deepEqual(JSON.parse(new TextDecoder().decode(new Uint8Array(world.memory.buffer,scratch+128,artSize))),["O₂ ",[[4,1.125,2.25,3.5,4.75,5]]]);
 browser.release(out);browser.release(artJson);browser.release(artwork);
 const completed=[];
 const animationTarget=node();
 animationTarget.getAnimations=()=>[{cancel(){completed.push("cancelled");}}];
 animationTarget.animate=(frames,ms)=>completed.push([frames.map(({offset,opacity})=>[offset,opacity]),ms]);
 elements.set("animation-fixture",animationTarget);
 const openingName=new TextEncoder().encode("animation-fixture");
 new Uint8Array(world.memory.buffer).set(openingName,scratch);
 assert.equal(world.opening_menu_document_begin(provider),1);
 assert.equal(world.opening_menu_animation_available(scratch,openingName.length),1);
 world.opening_menu_animation_begin(scratch,openingName.length);
 world.opening_menu_animation_opacity(0,1);
 world.opening_menu_animation_opacity(1,0);
 world.opening_menu_animation_play(250);
 assert.equal(world.opening_menu_document_finish(),1);
 assert.deepEqual(completed,["cancelled",[[[0,1],[1,0]],250]]);
 elements.delete("animation-fixture");
 const gl=browser.root(0), glRows=browser.list(0,0), glUniforms=browser.list(0,0), uploads=[];
 doc.bufferData=(target,values,usage)=>uploads.push([target,[...values],usage]);
 const vertices=new Float32Array(world.memory.buffer,scratch,4);
 vertices.set([1.25,2.5,-8,0.125]);
 assert.equal(world.opening_relay_gl_begin(provider,gl,gl,glRows,glUniforms),1);
 world.opening_menu_gl_buffer_span(34962,scratch,4,35044);
 assert.equal(world.opening_relay_gl_finish(),1);
 assert.deepEqual(uploads,[[34962,[1.25,2.5,-8,0.125],35044]]);
 assert.equal(world.opening_relay_gl_begin(provider,gl,gl,glRows,glUniforms),1);
 world.opening_menu_gl_buffer_span(34962,world.memory.buffer.byteLength-4,4,35044);
 assert.equal(world.opening_relay_gl_finish(),0);
 assert.equal(uploads.length,1,"out-of-range data was not submitted");
 delete doc.bufferData;
 browser.release(gl);browser.release(glRows);browser.release(glUniforms);
 const keyboard=browser.root(0), target=node();
 target.matches=selector=>selector==="select";
 target.closest=selector=>selector==="button"?target:null;
 target.isSameNode=other=>other===target;
 Object.assign(doc,{code:"KeyA",key:"𝄞",shiftKey:true,metaKey:true,target});
 elements.set("focus-fixture",target);
 assert.equal(world.opening_menu_keyboard_begin(provider,keyboard),1);
 assert.equal(world.opening_menu_keyboard_begin(provider,keyboard),0);
 assert.equal(world.opening_menu_keyboard_length(0),4);
 assert.equal(world.opening_menu_keyboard_length(1),2);
 assert.equal(world.opening_menu_keyboard_unit(1,0),"𝄞".charCodeAt(0));
 assert.equal(world.opening_menu_keyboard_unit(1,2),0);
 assert.equal(world.opening_menu_keyboard_flags(),9);
 for(const [mode,selector,match] of [[0,"select",1],[1,"button",1],[2,"focus-fixture",1],[0,"other",0]]){
  const data=new TextEncoder().encode(selector);
  new Uint8Array(world.memory.buffer).set(data,scratch);
  assert.equal(world.opening_menu_focus_matches(mode,scratch,data.length),match);
 }
 world.opening_menu_keyboard_end();
 assert.equal(world.opening_menu_keyboard_length(0),0);
 elements.delete("focus-fixture");browser.release(keyboard);
 assert.equal(world.opening_pages_read(3),-1);
 world.opening_pages_page(3,250);
 world.opening_pages_page(9,1);
 world.opening_pages_page(3,512);
 assert.equal(world.opening_pages_read(3),250);
 assert.equal(world.opening_pages_read(9),-1);
 assert.equal(world.opening_pages_version(),1);
 assert.equal(world.opening_pages_take_changed(),1);
 world.opening_pages_page(3,250);
 assert.equal(world.opening_pages_take_changed(),0);
 world.opening_pages_page(3,-1);
 assert.equal(world.opening_pages_read(3),-1);
 assert.equal(world.opening_pages_version(),2);
 new Float64Array(world.memory.buffer,scratch,4).set([0,12.25,0,-4]);
 const traceFrame=browser.list(scratch,2), traceValues=browser.list(scratch,2);
 new Float64Array(world.memory.buffer,scratch,2).set([1,traceValues]);
 const traceBanks=browser.list(scratch,1);
 assert.equal(world.opening_trace_observations_begin(traceFrame,traceBanks),1);
 assert.equal(world.opening_trace_observations_begin(traceFrame,traceBanks),0);
 assert.equal(world.frame_present(0),1);
 assert.equal(world.frame_lane(0),12.25);
 assert.equal(world.frame_present(2),0);
 assert.equal(world.opening_length(0),2);
 assert.equal(world.opening_length(1),-1);
 assert.equal(world.opening_present(0,0),1);
 assert.equal(world.opening_value(0,1),-4);
 assert.equal(world.opening_present(0,2),0);
 world.opening_trace_observations_end();
 assert.equal(world.frame_present(0),0);
 browser.release(traceBanks);browser.release(traceValues);browser.release(traceFrame);
 if(!pointerName){
 const motion=browser.root(0);
 assert.throws(()=>world.opening_menu_surface_motion_field(0,0),/Unexpected WASI exit 87/);
 doc.thumb_display=(stick,lane)=>[[0,-17.625],[8.75,4]][stick][lane];
 assert.equal(world.opening_menu_surface_attach_motion(motion),1);
 assert.equal(world.opening_menu_surface_motion_field(0,1),-17.625);
 assert.equal(world.opening_menu_surface_motion_field(1,0),8.75);
 assert.throws(()=>world.opening_menu_surface_motion_field(2,0),/Unexpected WASI exit 87/);
 browser.release(motion);
 }
 assert.equal(world.opening_request_canvas_lock(),0,"no pointer lock without active native flight and a trusted canvas receipt");
 assert.equal(world.opening_native_ready(),0,"a visual motion provider alone cannot admit flight");
 const tile=new TextEncoder().encode("./07-26.avif");
 new Uint8Array(world.memory.buffer).set(tile,scratch);
 assert.equal(world.opening_pages_begin_request(provider),1);
 world.opening_pages_launch(3,250,scratch,tile.length);
 const tileRequest=world.opening_pages_finish_request();
 assert(tileRequest>1);
 browser.release(tileRequest);
 assert.equal(world.opening_pages_begin_request(provider),1);
 world.opening_pages_launch(3,251,scratch,tile.length);
 assert.equal(world.opening_pages_finish_request(),0,"reject mismatched tile ID before any fetch");
 const inputOwner=browser.root(0), activeListeners=new Map();
 let observedEvents=0;
 doc.opening_input_event=()=>{++observedEvents;};
 doc.addEventListener=(name,callback,options)=>activeListeners.set(name,{callback,options});
 doc.removeEventListener=(name,callback,options)=>{
  assert.equal(activeListeners.get(name)?.callback,callback);
  assert.equal(activeListeners.get(name)?.options,options);
  activeListeners.delete(name);
 };
 const keydown=new TextEncoder().encode("keydown");
 new Uint8Array(world.memory.buffer).set(keydown,scratch);
 assert.equal(world.opening_menu_event_begin(provider,inputOwner,0),1);
 world.opening_menu_event_listen_global_options(1,0,1,scratch,keydown.length,3);
 assert.equal(world.opening_menu_event_finish(),1);
 assert.equal(activeListeners.get("keydown").options.capture,true);
 assert.equal(activeListeners.get("keydown").options.passive,false);
 assert.equal(world.opening_menu_event_begin(provider,inputOwner,0),0,"duplicate registration group");
 activeListeners.get("keydown").callback({isTrusted:true,code:"KeyW"});
 assert.equal(observedEvents,0,"no dispatch while the full startup gate is closed");
 world.opening_menu_event_clear();
 assert.equal(activeListeners.size,0);
 assert.equal(world.opening_menu_event_begin(provider,inputOwner,0),1);
 world.opening_menu_event_listen_global(1,0,1,scratch,keydown.length);
 world.opening_menu_event_listen_global(9,0,1,scratch,keydown.length);
 assert.equal(world.opening_menu_event_finish(),0);
 assert.equal(activeListeners.size,0,"a rejected group rolls back its real listeners");
 browser.release(inputOwner);
 browser.release(provider);


 world.opening_menu_timer_start(0,1200);
 world.opening_menu_timer_cancel(0);
 assert.equal(world.opening_native_ready(),0,"an unbound timer cannot enable flight");
 world.browser_start();
 for(let i=0;i<200&&world.opening_selector_state()>0&&world.opening_selector_state()!==2;i++)
  await new Promise(resolve=>setImmediate(resolve));
 assert.equal(world.opening_selector_state(),2,search);
 assert.equal(world.opening_selector_route(),route,search);
 assert.equal(world.opening_lifecycle_fact(6),392);
 assert.equal(world.opening_lifecycle_fact(7),821);
 assert.equal(world.opening_lifecycle_fact(18),1234.5);
 assert.equal(world.opening_lifecycle_fact(10),0);
 doc.hidden=true;
 assert.equal(world.opening_lifecycle_fact(10),1);
 assert.equal(world.opening_frame_fact(1),1);
 assert.equal(world.opening_lifecycle_fact(9),1);
 assert.equal(world.opening_frame_fact(6),1);
 const settings=world.opening_lifecycle_document_settings;
 assert.equal(settings(22,20,0,0),1);
 assert.equal(settings(48,19,0,0),1);
 assert.equal(settings(22,19.5,0,0),0);
 assert.deepEqual(destinations,["pause-settings","launch-settings"]);
 assert.equal(settings(36,25,26,26),0);
 assert.equal(elements.get("training").disabled,true);
 const reentry=elements.get("reentry");
 elements.delete("reentry");
 assert.equal(settings(36,25,26,27),0);
 assert.equal(elements.get("training").disabled,true);
 elements.set("reentry",reentry);
 assert.equal(settings(36,25,26,27),1);
 world.opening_lifecycle_effect(51,25,26,27,0);
 world.opening_lifecycle_effect(22,20,0,0,0);
 assert.equal(destinations.at(-1),"pause-settings");
 for(const role of ["start","training","reentry"])assert.equal(elements.get(role).disabled,true);
 assert.equal(settings(26,0,0,0),-1);
 for(let i=0;i<200&&world.opening_session_fetch_state()!==4&&world.opening_session_fetch_state()>=0;i++)
  await new Promise(resolve=>setImmediate(resolve));
 assert.equal(world.opening_session_fetch_state(),4,search);
 assert.equal(world.opening_handoff_pinned_session(0,0,0,0),-1);
 for(let i=0;i<200&&world.opening_session_state()!==2&&world.opening_session_state()>=0;i++)
  await new Promise(resolve=>setImmediate(resolve));
 assert.equal(world.opening_session_state(),2,[search,...wasmErrors].join(" / "));
 assert.equal(world.opening_phase_receipt(),route===1?0:2);
 assert.equal(world.opening_lifecycle_fact(0),0,"Flight Session has not marked input active");
 assert.equal(world.opening_frame_fact(0),0);
 world.opening_lifecycle_effect(12,0,0,0,0);
 world.opening_lifecycle_effect(23,0,0,0,0);
 world.opening_lifecycle_effect(40,0,0,0,0);
 world.opening_lifecycle_effect(42,0,0,0,0);
 assert.equal(world.opening_lifecycle_fact(0),0,"deactivation updates the actual Flight Session");
 elements.get("wosy-application").attrs.set("data-wosy-intro","");
 world.opening_lifecycle_effect(7,0,0,5,0);
 assert.equal(elements.get("wosy-application").attrs.has("data-wosy-intro"),false,
  "ending the wall intro clears the actual authored document state");
 world.opening_lifecycle_effect(41,0,0,0,0);
 assert.equal(world.opening_pointer_select_visible(0,100,120),0,
  "retirement does not make an unowned pointer action valid");
 assert.equal(world.opening_lifecycle_fact(3),route===1?0:1,"playing follows actual selected session phase");
 assert.equal(world.opening_frame_fact(2),route===1?0:1);
 assert.equal(world.opening_lifecycle_fact(11),0);
 assert.equal(world.opening_frame_fact(3),0);

 assert.equal(elements.get("render-quality").selectedIndex,route===1?0:1);
 assert.equal(world.opening_lifecycle_fact(2),route);
 assert.equal(world.opening_exercise_actions(),3);
 assert.deepEqual([...clicks.keys()],exerciseNames);
 for(const role of exerciseNames){
  elements.get(role).disabled=false;
  clicks.get(role)({isTrusted:true,pointerType:"touch"});
  elements.get(role).disabled=true;
 }
 assert.equal(world.opening_native_ready(),0,"a pre-ready exercise click cannot dispatch");
 const nativeEffects=[];
 const view=elements.get("view");
 view.focus=options=>nativeEffects.push(["focus",options.preventScroll]);
 const dialog={close(){nativeEffects.push(["close"]);},showModal(){nativeEffects.push(["show"]);}};
 const intro={hidden:false},plaque={hidden:true};
 elements.set("pause",dialog);
 elements.set("intro",intro);
 elements.set("wosy-plaque-summary",plaque);
 world.opening_lifecycle_effect(13,1,0,0,0);
 assert.equal(intro.hidden,true);
 world.opening_lifecycle_effect(49,0,0,0,0);
 assert.equal(intro.hidden,false);
 world.opening_lifecycle_effect(19,0,0,0,0);
 assert.equal(plaque.hidden,false);
 for(const code of [25,30,21,47])world.opening_lifecycle_effect(code,0,0,0,0);
 assert.deepEqual(nativeEffects,[["focus",true],["show"],["close"],["close"]]);
 assert.equal(world.opening_native_ready(),0,"DOM receipts alone cannot start flight");

 assert.equal(world.opening_selected_options()&1,route);
 assert.equal(world.opening_trace_begin(),1,"the real session memory supplied the trace provider");
 assert.equal(world.opening_native_ready(),0);
 if(engine){
  for(let i=0;i<200&&world.opening_pinned_engine_status()!==4&&world.opening_pinned_engine_status()>=0;i++)
   await new Promise(resolve=>setImmediate(resolve));
  assert.equal(world.opening_pinned_engine_status(),4);
  assert.equal(world.opening_lifecycle_fact(1),1,"the pinned engine exists before input opens");
  assert.doesNotThrow(()=>world.kit_status(),"the actual engine attached as provider");
 }
 const expected=[new URL(artifact,href).href,new URL(sessionName,href).href];
 if(engine)expected.push(new URL(engineName,href).href);
 for(const [slot,,resource,bytes] of components){
  expected.push(new URL(resource,href).href);
  const missing=menuUnavailable&&slot===3;
  const pending=engine&& !missing?remaining(slot,bytes):null;
  const stage=missing?-1:pending?.length===0?7:4;
  for(let i=0;i<200&&world.opening_component_status(slot)>=0&&world.opening_component_status(slot)!==stage;i++)
   await new Promise(resolve=>setImmediate(resolve));
  assert.equal(world.opening_component_status(slot),stage,resource);
  assert.equal(world.opening_component_engine(slot),missing?0:Number(Boolean(engine)),resource+" engine imports");
  if(slot===11&&stage===7){
   assert.equal(world.scene_plaque_dismissal(0,0,0,0,0,0,0,0,0,0,0),0);
   assert.equal(world.scene_plaque_dismissal(0,.1,0,0,0,0,0,0,0,0,0),1,
    "the original Relay producer dismisses the wall intro after actual displacement");
   assert.equal(world.scene_plaque_dismissal(1,0,0,0,0,0,0,0,0,0,0),1);
  }
  if(slot===3&&stage===7){
   assert.ok(nativeMenu,"local canvas handlers must come from the real pinned Menu");
   const localBindings=new Map();const original=new Map();
   for(const id of ["view","move-stick","elevation-stick"]){
    original.set(id,elements.get(id));const bound=new Map();localBindings.set(id,bound);
    elements.set(id,{...elements.get(id),addEventListener(name,fn,options){
     assert.ok(!bound.has(name));bound.set(name,{fn,options});
    },removeEventListener(name,fn,options){
     const current=bound.get(name);assert.equal(current.fn,fn);assert.equal(current.options,options);bound.delete(name);
    }});
   }
   doc.orbitalRealMenu=nativeMenu;
   const owner=browser.root(18),documentLease=browser.root(0);
   const key=new TextEncoder().encode("orbitalRealMenu");new Uint8Array(world.memory.buffer).set(key,scratch);
   const producer=browser.get(documentLease,scratch,key.length);delete doc.orbitalRealMenu;
   assert.equal(world.opening_menu_event_begin(producer,owner,4),1);nativeMenu.canvas_local_input_bindings();
   assert.equal(world.opening_menu_event_finish(),1);
   assert.deepEqual([...localBindings.values()].map(rows=>[...rows.keys()]),[
    ["wheel","pointerdown","pointermove","pointerup","pointercancel","lostpointercapture"],
    ["pointerdown","pointermove","pointerup","pointercancel","lostpointercapture"],
    ["pointerdown","pointermove","pointerup","pointercancel","lostpointercapture"],
   ]);
   assert.equal(activeListeners.size,0,"local bindings cannot enroll global cursor or document events");
   assert.equal(world.opening_native_ready(),0,"local wheel and touch bindings are not the complete opening contract");
   world.opening_menu_event_clear();
   assert.ok([...localBindings.values()].every(rows=>rows.size===0));
   for(const [id,node] of original){if(node)elements.set(id,node);else elements.delete(id);}
   if(bootMeshArg&&warningName&&route===1&&!graphicsUnavailable&&!missionUnavailable){
    const values=[];const resource={};const available={
     gl:{bindBuffer(target,value){assert.equal(target,34962);assert.equal(value,resource);},
      bufferData(target,vertices,usage){assert.equal(target,34962);assert.equal(usage,35044);
       assert(vertices instanceof Float32Array);values.push(...vertices);}},
     program:{},items:[{},resource],uniforms:[],
    };
    doc.orbitalBootFixture=available;
    const name=new TextEncoder().encode("orbitalBootFixture");new Uint8Array(world.memory.buffer).set(name,scratch);
    const box=browser.get(documentLease,scratch,name.length);delete doc.orbitalBootFixture;
    const scoped=["gl","program","items","uniforms"].map(field=>{
     const key=new TextEncoder().encode(field);new Uint8Array(world.memory.buffer).set(key,scratch);
     return browser.get(box,scratch,key.length);
    });
    assert.equal(world.opening_relay_gl_begin(producer,...scoped),1);
    const count=nativeMenu.visor_boot_mesh(384,720,0,0,0,0,2,30,45,120,110,220,630,120,62);
    assert.equal(world.opening_relay_gl_finish(),1);
    assert.equal(count*7,values.length);assert.ok(count>300&&values.every(Number.isFinite));
    writeFileSync(bootMeshArg,Buffer.from(Float32Array.from(values).buffer));
    for(const value of [box,...scoped])browser.release(value);
   }
   browser.release(producer);browser.release(documentLease);browser.release(owner);
   const announcement=elements.get("wosy-boot-announcement");
   world.opening_lifecycle_effect(32,route,4,0,0);
   assert.equal(announcement.textContent,route===1?"Helmet systems starting.":"");
   world.opening_lifecycle_effect(32,route,5,0,0);
   assert.equal(announcement.textContent,route===1?"Flight systems online.":"");
   assert.equal(world.opening_boot_frame_progress(),-1);
   world.opening_lifecycle_effect(34,1,0.75,0.25,0);
   assert.equal(world.opening_boot_frame_progress(),0.75);
   assert.equal(world.opening_lifecycle_fact(17),0.25);
   // A deliberate WASI exit invalidates this instance; the separate timing
   // case still dispatches more DOM events later and uses an unpoisoned engine.
   if(!requestedTiming)assert.throws(()=>world.opening_lifecycle_effect(34,1,1.001,0.25,0),/Unexpected WASI exit 87/);
   assert.equal(world.opening_boot_frame_progress(),0.75,"invalid progress cannot replace the last real boot receipt");
   world.opening_lifecycle_effect(16,1,0,0,0);
   assert.equal(world.opening_boot_frame_progress(),-1);
   assert.equal(world.opening_lifecycle_fact(17),1);
   assert.equal(announcement.textContent,"","cancelling the startup also clears its announcement");
  }
  if(pending){
   const expected=pending;
   assert.equal(world.opening_component_missing_count(slot),expected.length);
   reconcileMissing(port,world,slot,expected);
   if(preflight&&!missingByComponent.has(slot))missingByComponent.set(slot,expected.map(([ns,name])=>ns+"."+name));
  }else{assert.equal(world.opening_component_missing_count(slot),-1);}
 }
 if(pointerName){
  expected.push(new URL(pointerName,href).href);
  const pending=WebAssembly.Module.imports(new WebAssembly.Module(pointerBytes))
    .filter(row=>!["pointer_runtime","native_browser_event","wasi_snapshot_preview1"].includes(row.module)&& !(row.module==="pointer_view"&&["camera","stick","pick_point","view","event_output","request_pointer_lock"].includes(row.name)))
    .map(row=>[row.module,row.name,row.kind]);
  for(let i=0;i<200&&world.opening_component_status(7)>=0&&world.opening_component_status(7)!==7;i++)await new Promise(resolve=>setImmediate(resolve));
  assert.equal(world.opening_component_status(7),7,"the pinned Pointer must instantiate and initialize with real canvas providers");
  assert.equal(world.opening_component_engine(7),1);
  assert.equal(world.opening_pointer_select_visible(0,100,120),0,"cannot select without an owned input receipt");
  assert.equal(world.opening_component_missing_count(7),pending.length);
  reconcileMissing(port,world,7,pending);
  if(preflight&&!missingByComponent.has(7))missingByComponent.set(7,pending.map(([ns,name])=>ns+"."+name));
 }
 if(missionName){
  expected.push(new URL(missionName,href).href);
  const pending=WebAssembly.Module.imports(new WebAssembly.Module(missionBytes))
    .filter(row=>row.module!=="mission_scene"&&row.module!=="mission_view"&&!(warningName&&row.module==="mission_browser"&&row.name==="effect")&&!(row.module==="native_document"&&["hidden","text_slice","listen","listen_global","event_effect"].includes(row.name)))
    .map(row=>[row.module,row.name,row.kind]);
  for(let i=0;i<200&&!missionUnavailable&&world.opening_component_missing_count(1)<0;i++)await new Promise(resolve=>setImmediate(resolve));
  if(missionUnavailable){
   for(let i=0;i<200&&world.opening_component_status(1)>=0;i++)await new Promise(resolve=>setImmediate(resolve));
   assert.equal(world.opening_component_status(1),-1,"missing Mission cannot stay in loading");
  }else{
  const missionStage=warningName?7:4;
  for(let i=0;i<200&&world.opening_component_status(1)>=0&&world.opening_component_status(1)!==missionStage;i++)await new Promise(resolve=>setImmediate(resolve));
  assert.equal(world.opening_component_status(1),missionStage,"Mission must require its complete real warning view");
  assert.equal(world.opening_component_engine(1),1);
  assert.equal(world.opening_component_missing_count(1),pending.length);
  reconcileMissing(port,world,1,pending);
  if(preflight&&!missingByComponent.has(1))missingByComponent.set(1,pending.map(([ns,name])=>ns+"."+name));
  }
 }
 if(engine&&!menuUnavailable&&components.some(([slot])=>slot===3)){
  world.opening_lifecycle_effect(17,0,0,0,0);
  assert.equal(elements.get("wosy-application").attrs.get("data-wosy-session"),route===1?"ready":"playing");
  assert.equal(world.opening_native_ready(),0,"phase display never admits input");
 }
 if(warningName){
  expected.push(new URL(warningName,href).href);
  if(!missionUnavailable){
   for(let i=0;i<200&&world.opening_warning_status()>=0&&world.opening_warning_status()!==6;i++)await new Promise(resolve=>setImmediate(resolve));
   assert.equal(world.opening_warning_status(),6,"the exact warning must instantiate with the real Mission and engine");
  }
 }
 if(flightHudName){
  expected.push(new URL(flightHudName,href).href);
  if(!missionUnavailable&&!menuUnavailable){
   for(let i=0;i<200&&world.opening_flight_hud_status()>=0&&world.opening_flight_hud_status()!==6;i++)await new Promise(resolve=>setImmediate(resolve));
   assert.equal(world.opening_flight_hud_status(),6,"the original Flight HUD must link against the real session, engine, Menu and Mission");
  }
 }
 const attached=Boolean(engine)&&!menuUnavailable&&components.length===2&&components.every(([slot])=>world.opening_component_status(slot)===7);
 if(hasTiming&&attached){
  for(let i=0;i<30&&requestedTiming&&timingClicks.size<2;i++)await new Promise(resolve=>setImmediate(resolve));
  assert.equal(Boolean(world.opening_selected_options()&128),requestedTiming);
  assert.equal(timingClicks.size,requestedTiming?2:0,"optional timing click receivers are mounted only when requested");
  if(requestedTiming){
   const start=elements.get("timing-start"), save=elements.get("timing-save");
   const initial=start.textContent;
   assert.notEqual(doc.documentElement.attrs.get("data-wosy-opening"),"error",`before timing interaction: ${world.opening_pinned_engine_status()} ${elements.get("wosy-opening-status").textContent}`);
   assert(initial.length>0&&!elements.get("timing-panel").hidden);
   assert.equal(save.disabled,true);
   timingClicks.get("timing-start")({isTrusted:false,currentTarget:start});
   timingClicks.get("timing-start")({isTrusted:true,currentTarget:save});
   assert.equal(start.textContent,initial,"untrusted or unrelated events cannot begin the local diagnostics");
   timingClicks.get("timing-start")({isTrusted:true,currentTarget:start});
   assert.notEqual(start.textContent,initial,"authentic Game Menu and Session switch to recording");
   assert.equal(save.disabled,true);
   timingClicks.get("timing-start")({isTrusted:true,currentTarget:start});
   assert.equal(start.textContent,initial,"stopping without a frame does not leave a downloadable report");
   assert.equal(save.disabled,true);
   assert.notEqual(doc.documentElement.attrs.get("data-wosy-opening"),"error",`after timing interaction: ${world.opening_pinned_engine_status()} ${elements.get("wosy-opening-status").textContent}`);
  }
 }
 assert.equal(world.opening_deferred_complete(),Number(attached),"deferred session readiness follows real initialized providers");
 assert.deepEqual(urls.slice(0,2),expected.slice(0,2));
 assert.deepEqual(urls.slice(2).sort(),expected.slice(2).sort());
 assert.equal(world.opening_menu_ink_thumb_begin(),1);
 assert.equal(world.opening_menu_ink_thumb_begin(),0,"nested geometry scopes are rejected");
 world.opening_menu_ink_thumb(2,900,900,12);
 world.opening_menu_ink_thumb(0,1,2,-1);
 world.opening_menu_ink_thumb(1,9.1,18.2,3.3);
 assert.equal(world.opening_menu_ink_thumb_point(3),0,"partial samples are not published");
 assert.equal(world.opening_menu_ink_thumb_finish(),2,"only one valid geometry slot");
 assert.deepEqual([3,4,5].map(world.opening_menu_ink_thumb_point),[9.1,18.2,3.3].map(Math.fround));
 assert.equal(world.opening_menu_ink_thumb_point(0),0);
 assert.equal(world.opening_menu_ink_thumb_begin(),1);
 assert.equal(world.opening_menu_ink_thumb_finish(),0,"next lease clears the prior output");
 assert.equal(world.opening_native_ready(),0,"initialized engines alone must not enable unregistered flight controls");
 if(route===0)assert.equal(doc.title,"Orbital / Kestrel Station");
 else {
  assert.equal(doc.documentElement.attrs.get("data-wosy-opening"),menuUnavailable||graphicsUnavailable||missionUnavailable?"error":"loading",`opening baseline ${search}: ${elements.get("wosy-opening-status").textContent} (${elements.get("error").textContent})`);
  if(menuUnavailable)assert.match(elements.get("wosy-opening-status").textContent,/flight menu could not load/);
  if(graphicsUnavailable){
   assert.match(elements.get("wosy-opening-status").textContent,/WebGL 2 or a required graphics resource/);
   assert.equal(requestedFrames,0,"failed graphics startup must not schedule a flight frame");
  }
  if(missionUnavailable)assert.match(elements.get("wosy-opening-status").textContent,/mission display could not load/);
  assert.equal(elements.get("wosy-entry-title").textContent,"Wosy");
  assert.equal(elements.get("wosy-application").attrs.get("aria-label"),"Wosy station simulation");
 }

 assert.throws(()=>world.opening_lifecycle_effect(36,25,26,26,0),/Unexpected WASI exit 87/);
 assert.throws(()=>world.opening_lifecycle_effect(12,1,0,0,0),/Unexpected WASI exit 87/,
  "lifecycle rejects an active claim when the real Flight Session is inactive");

}
if(preflight){
 const lines=[...missingByComponent].filter(([_slot,rows])=>rows.length>0)
  .map(([slot,rows])=>`${slot===3?"Menu":slot===11?"Relay":slot===1?"Mission":"Pointer"}: ${rows.length} unresolved imports (${rows.join(", ")})`);
 if(lines.length){
  console.error("Opening preflight did not qualify the exact package:");
  for(const line of lines)console.error(line);
  process.exitCode=2;
 }else{
  console.log("PASS exact import closure only; full browser qualification and publication remain separate");
 }
}else{console.log("PASS packaged one-bridge WOSY loads the unmodified canonical selector and applies both startup routes");}
