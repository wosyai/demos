import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {nativeBoot,nativeBootExports,nativeBootFetchResources,nativeBootNode,nativeFetchResources} from "../web/browser-boundary.mjs";

const plot=readFileSync(process.argv[2]);
const observed=[];
const plan=position=>position<0?3:[12,-1,42][position];
const native=await nativeFetchResources(plan,String,async location=>{
 observed.push(location);
 return location==="12"?new Response(plot):new Response("not available",{status:503});
},id=>"plot source "+id);
assert.deepEqual(observed,["12","42"]);
assert.equal(native.has(12),true);assert.equal(native.has(42),true);assert.equal(native.has(1),false);
assert.ok(await native.module(12) instanceof WebAssembly.Module);
assert.throws(()=>native.checked(42),/plot source 42/);
let attempted=0;
await assert.rejects(nativeFetchResources(index=>index<0?2:8,String,()=>{attempted++;},String),/Invalid native resource slot/);
assert.equal(attempted,0);
console.log("PASS generic resource receipt compiles unrelated WOSY, distinguishes omitted and unavailable resources, and admits no malformed plan");
if(process.argv[3]){
 const source=readFileSync(process.argv[3]);
 const root=process.env.ORBITAL_SOURCE_ROOT??new URL("../",import.meta.url);
 const markup=readFileSync(new URL("index.html",root),"utf8"),nodes=new Map(
  Array.from(markup.matchAll(/\sid="([^"]+)"/g),([,id])=>[id,{id}])
 );
 const paths=[
  "wasm/engine.wasm","wasm/mission_hud.wasm","wasm/flight_session.wasm","wasm/menu.wasm","wasm/audio.wasm","wasm/marker.wasm",
  "wasm/flight_hud.wasm","wasm/input.wasm","wasm/visor_warning.wasm","wasm/spacecraft.wasm","assets/spacecraft-art.mesh","wasm/relay_parts.wasm",
  "wasm/contact_layout.wasm","wasm/drift.wasm","wasm/apollo_hand.wasm","wasm/turned_mesh.wasm","wasm/visor_text.wasm","wasm/render_scene.wasm"
 ];
 // The fixture reads the exact authored names through the real WASM
 // rather than treating any historical synthetic map as authoritative.
 for(const route of [0,1]){
  const d={baseURI:"https://example.invalid/",getElementById:id=>nodes.get(id)??null,defaultView:{},documentElement:{setAttribute(){},removeAttribute(){}}};
  const {nativeResourcePort}=await import("../web/browser-boundary.mjs");
  const resourcePort=nativeResourcePort(), raw=new WebAssembly.Module(source), funcs=Object.create(null);
  for(const {module,name} of WebAssembly.Module.imports(raw))(funcs[module]??=Object.create(null))[name]=()=>0;
  const producer=new WebAssembly.Instance(raw,{...funcs,...resourcePort.imports}).exports;
  resourcePort.attach(producer.memory);assert.equal(producer.main(),0);
  const resources=Object.fromEntries(paths.map((_,slot)=>[resourcePort.name(producer.opening_asset_name,slot),`./${slot}.wasm`]));
  const visited=[];
  await nativeBoot(d,{dataset:{wosyShell:source.toString("base64"),wosyAssets:JSON.stringify(resources)}},()=>{},"?entry=orbital");
  assert.ok(nativeBootExports(d));
  assert.deepEqual([0,1,7,15,22,28,29].map(slot=>nativeBootNode(d,slot).id),["view","wosy-plaque-link","elevation-stick","pause","pause-options","pause-suit-audio","coast"]);
  const handles=Array.from({length:30},(_,slot)=>nativeBootNode(d,slot));
  assert.ok(handles.every(Boolean));
  assert.equal(new Set(handles).size,30);
  assert.throws(()=>nativeBootNode(d,30),/Native name not supplied/);
  const authoredDiagnostics=Array.from({length:18},(_,slot)=>nativeBootExports(d).opening_fetch_diagnostic(slot));
  assert.deepEqual(authoredDiagnostics,[5,4,-1,10,8,11,12,13,9,7,7,6,16,15,14,17,18,3]);
  const initial=nativeBootExports(d).opening_download_slot(route,0,0);
  const startup=await nativeBootFetchResources(d,route,0,String,async url=>{
   visited.push(Number(url.pathname.split(".")[0].slice(1)));return new Response(plot);
  });
  assert.deepEqual(visited,[initial]);
  assert.deepEqual(Buffer.from(await startup.bytes(initial)),plot);
  visited.length=0;
  const boot=await nativeBootFetchResources(d,route,1,id=>"authored diagnostic "+id,async url=>{
   const slot=Number(url.pathname.split(".")[0].slice(1));visited.push(slot);
   return slot===0?new Response("no",{status:400}):new Response(plot);
  });
  assert.deepEqual(visited,Array.from({length:18},(_,id)=>id).filter(id=>id!==2&&(route!==0||id!==13)));
  assert.throws(()=>boot.checked(0),/authored diagnostic 5/);
  assert.equal(boot.has(13),route!==0);
  assert.ok(await boot.module(1) instanceof WebAssembly.Module);
 }
 console.log("PASS actual WOSY launch plans, drift omission and mapped error receipt");
}
