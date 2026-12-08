import {nativeDeferredExports,nativeBootModule,nativeProgramRecipes,createFlightTraceTransport,nativeUrlQuery,nativeBoot,nativeBootExports,nativeBootResource,nativeFetchResources,assignNativeSources,renderNativeBootText} from "../web/browser-boundary.mjs";
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
{
 // Unrelated query consumer: strings retain ordinary URL/UTF-16 semantics;
 // addresses and keys are supplied by the producer, not host-side names.
 const query=nativeUrlQuery('?cor=%F0%9F%8C%8C&cor=second&num=17&chave%C3%A9=data');
 const {value_length:length,value_unit:unit}=query.imports.native_url_query;
 assert.throws(()=>length(0,3),RangeError);
 const memory=new WebAssembly.Memory({initial:1});
 query.attach(memory);
 const read=(key)=>{
  const bytes=new TextEncoder().encode(key);
  new Uint8Array(memory.buffer,0,bytes.length).set(bytes);
  const count=length(0,bytes.length);
  return String.fromCharCode(...Array.from({length:count},(_,i)=>unit(0,bytes.length,i)));
 };
 assert.equal(read('cor'),'🌌');
 assert.equal(unit(0,3,2),0);
 assert.equal(read('num'),'17');
 assert.equal(read('chaveé'),'data');
 assert.equal(read('not-present'),'');
 assert.throws(()=>length(0,0),RangeError);
 assert.throws(()=>length(0,513),RangeError);
 assert.throws(()=>length(65535,2),RangeError);
}
const [entry,sessionFile]=process.argv.slice(2);
const source=readFileSync(entry,'utf8');
const [,entryTag,payload]=source.match(/(<script [^>]*?data-wosy-shell="([^"]+)"[^>]*>)<\/script>/);
assert.match(entryTag,/src="[^"]+browser-boundary\.[^"]+\.mjs"/);
assert(payload.length>0);
const [,assetText]=entryTag.match(/data-wosy-assets="([^"]+)"/);
const assets=JSON.parse(assetText.replaceAll('&quot;','"'));
assert.equal(Object.keys(assets).length,84);
assert.match(assets["assets/earth-detail/"],/^\.\/earth-detail\.[a-f0-9]+\/$/);
assert.match(assets["wasm/session.wasm"],/^\.\/session\.[a-f0-9]+\.wasm$/);
assert.match(source,/<html[^>]+data-wosy-opening="selecting"/);
assert.match(source,/@keyframes orbital-opening-delay/);
assert.match(source,/id="opening-transport-warning"/);
const sessionBytes=readFileSync(sessionFile);
const cases=[
 ['',true],['?v=0a2b73b',true],['?v=arbitrary-cache-key',true],['?entry=orbital',false],['?suit=procedural',false],['?entry=orbital&suit=procedural',false],
 ['?entry=other&suit=stock',true],['?entry=Orbital',true],['?suit=Procedural',true],['?entry=orbital&entry=other',false],
 ['?entry=or%62ital&quality=high&debug=timing',false],
 ['?entryDebug=1&quality=high&sky=legacy&practical=legacy&stationFinish=legacy&debug=timing',true],
];
const receipts=new Map();
for(const [search,branded] of cases){
 const attrs=new Map([["data-wosy-opening","selecting"]]);
 const root={
  setAttribute:(k,v)=>attrs.set(k,v),removeAttribute:k=>attrs.delete(k),
  getAttribute:k=>attrs.get(k)??null,
 };
 const general={textContent:""},brand={textContent:""},aria=new Map();
 const entryNodes=Object.fromEntries(['wosy-entry-kicker','wosy-entry-title','wosy-entry-description'].map(id=>[id,{textContent:""}]));
 const page={dataset:{wosyShell:payload,wosyAssets:JSON.stringify(assets)}};
 const broadcasts=[],events=[],receiver={
  parent:{postMessage:(value,origin)=>broadcasts.push([value,origin])},
  location:{origin:"https://example.invalid"},
  CustomEvent:class {constructor(type,options){this.type=type;this.detail=options.detail;}},
  dispatchEvent:event=>events.push([event.type,event.detail])
 };
 const document={defaultView:receiver,baseURI:"https://example.invalid/preview/",documentElement:root,title:'Wosy — A language for agents',
   getElementById:id=>({"error":general,"wosy-opening-status":brand,"wosy-application":{setAttribute:(k,v)=>aria.set(k,v)},...entryNodes})[id]};
 await nativeBoot(document,page,()=>Promise.reject(Error("simulated module failure")),search);
 const wasm=nativeBootExports(document);
 const route=wasm.opening_native_request();
 assert.equal(route,Number(branded),search);
 assert.equal(wasm.opening_resource(route),Number(branded),search);
 assert.equal(wasm.opening_asset_mask(route),branded?0x3ffff:0x3dfff,search);
 assert.equal(wasm.opening_asset_count(),18);
 const fetched=[];
 const fetchPhase=phase=>nativeFetchResources(index=>wasm.opening_download_slot(route,phase,index),
  slot=>slot,async slot=>{fetched.push(slot);return {ok:true,slot};},String);
 const sessionRegistry=await fetchPhase(0);
 assert.equal(sessionRegistry.checked(2).slot,2,search);
 assert.deepEqual(fetched,[2],search);
 const expected=Array.from({length:18},(_,slot)=>slot===2||(slot===13&&!branded)?null:{slot});
 const modules=await fetchPhase(1);
 assert.deepEqual(Array.from({length:18},(_,slot)=>modules.has(slot)?{slot:modules.checked(slot).slot}:null),expected,search);
 assert.deepEqual(fetched,[2,...expected.filter(Boolean).map(row=>row.slot)],search);
 await assert.rejects(()=>fetchPhase(2),RangeError);
 assert.equal(wasm.opening_resource_count(),Object.keys(assets).length);
 assert.equal(wasm.opening_shader_count(),14);
 const shaderGroups=Array.from({length:wasm.opening_shader_load(-1,-1)},(_,g)=>[
   wasm.opening_shader_load(g,-2),
   ...Array.from({length:wasm.opening_shader_load(g,-1)},(_,i)=>wasm.opening_shader_load(g,i))
 ]);
 assert.deepEqual(shaderGroups,[[-1,47,48,49,50,51,52,53,54,55,56],[0,57],
   [-1,58,59],[-1,60,61],[-1,62,63],[-1,64,65],[-1,66,67],[-1,68,69],[-1,70,71,72,73,74,75,76,77,78],[-1,18,19,20,21,22,23,24,25,26,27,28,29,30,31]]);

 assert(Object.keys(assets).slice(18,32).every(x=>x.startsWith("web/shaders/")));
 assert(Object.keys(assets).slice(43,79).every(x=>x.startsWith("web/shaders/")));
 const resourceUrls=Array.from({length:wasm.opening_resource_count()},(_,i)=>nativeBootResource(document,i).href);
 const queryVersions={"assets/surfaces.jpg":2,"assets/thermal-panel.jpg":2,"assets/cargo-fascia.jpg":1,
  "assets/earth.jpg":2,"assets/moon-relief.webp":1,"assets/apollo-body.glb":1};
 assert.deepEqual(resourceUrls,
  Object.entries(assets).map(([name,path])=>{
   const url=new URL(path,document.baseURI);
   if(queryVersions[name])url.searchParams.set("v",String(queryVersions[name]));
   return url.href;
  }));
 const groups=new Map(Array.from({length:3},(_,g)=>[g,new Map(Array.from({length:20},(_,i)=>[i,`source-group-${g}-ordinal-${i}`]))]));
 const expectedPrograms=[[1,0,1,4],[0,18,1,6],[0,18,0,19],[1,7,0,17],[1,0,2,4],[2,2,2,3],[2,0,2,1],[0,12,0,13],[0,10,0,11]];
 const plan=nativeProgramRecipes(groups,wasm.opening_program_source);
 assert.deepEqual(Array.from({length:expectedPrograms.length},(_,slot)=>plan.create(slot,(vs,fs)=>[vs,fs])),
  expectedPrograms.map(([vg,vs,fg,fs])=>[groups.get(vg).get(vs),groups.get(fg).get(fs)]));
 assert.throws(()=>plan.sources(-1),RangeError);
 assert.throws(()=>nativeProgramRecipes(new Map(),wasm.opening_program_source),ReferenceError);
 const assignments=[];
 const sources=Array.from({length:6},(_,i)=>({set src(url){assignments.push([i,url]);}}));
 assignNativeSources(sources,wasm.opening_material_sources,slot=>nativeBootResource(document,slot));
 assert.deepEqual(assignments,[5,0,1,2,3,4].map((id,index)=>[id,nativeBootResource(document,33+index).href]));
 assert.throws(()=>nativeBootResource(document,-1),ReferenceError);
 assert.throws(()=>nativeBootResource(document,wasm.opening_resource_count()),ReferenceError);
 const fault=wasm.opening_failure,mode=Number(branded);
 assert.equal(typeof fault,"function");
 assert.equal(fault(0,mode,1,0,0),7);
 assert.equal(fault(0,mode,0,0,0),11);
 assert.equal(fault(1,mode,0,0,0),mode?16:0);
 assert.equal(fault(2,mode,0,0,0),mode?2:0);
 assert.equal(attrs.has("data-wosy-opening"),branded,search);
 assert.equal(attrs.has("data-wosy-brand"),branded,search);
 assert.equal(Boolean(general.textContent),!branded);
 assert.equal(Boolean(brand.textContent),branded);
 assert.equal(document.title,branded?'Wosy — A language for agents':'Orbital / Kestrel Station');
 assert.deepEqual([...aria],branded?[["aria-label","Wosy station simulation"]]:[]);
 assert.deepEqual(Object.values(entryNodes).map(n=>n.textContent),branded?[
   "KESTREL STATION","Wosy","A language for agents. Explore the station and its flight systems."
 ]:["","",""]);
 renderNativeBootText(document,"Main cause",wasm.opening_host_status,1);
 assert.equal(general.textContent,"Main cause");
 renderNativeBootText(document,"Displayed cause",wasm.opening_host_status,2);
 assert.equal(brand.textContent,"Displayed cause");
 assert.equal(attrs.get("data-wosy-opening"),"error");
 renderNativeBootText(document,"",wasm.opening_host_status,4);
 assert.equal(attrs.has("data-wosy-opening"),!branded);
 assert.equal(wasm.opening_visor_surface(0),0);
 assert.equal(attrs.has("data-orbital-ink"),false);
 assert.equal(wasm.opening_visor_surface(3),1);
 assert.equal(attrs.get("data-orbital-ink"),"visor");
 assert.equal(wasm.opening_visor_surface(1),1);
 assert.equal(attrs.get("data-orbital-ink"),"visor");
 assert.equal(wasm.opening_visor_surface(2),0);
 assert.equal(attrs.has("data-orbital-ink"),false);
 const signal="wosy.orbital.entry.v1";
 const reports=[[0,0,"running",null],[1,0,"error",null],[1,1,"error","opening-selector"],
  [1,2,"error","opening-load"],[1,3,"error","apollo"],[1,4,"error","html-in-canvas"],[1,5,"error","plaque-art"]];
 for(const [step,code] of reports)renderNativeBootText(document,"",wasm.opening_signal,step,code);
 assert.deepEqual(events,reports.map(([, ,phase])=>[signal,phase]));
 assert.deepEqual(broadcasts,reports.map(([, ,phase,reason])=>[
  {kind:signal,phase,...(reason?{reason}:{})},"https://example.invalid"
 ]));
 const firstBroadcast=broadcasts.length;
 renderNativeBootText(document,"Single failure receipt",wasm.opening_failure_apply,31,5);
 assert.equal(general.textContent,"Single failure receipt");
 assert.equal(brand.textContent,"Single failure receipt");
 assert.deepEqual(broadcasts.splice(firstBroadcast),[
  [{kind:signal,phase:"error",reason:"opening-selector"},"https://example.invalid"],
  [{kind:signal,phase:"error",reason:"opening-load"},"https://example.invalid"],
  [{kind:signal,phase:"error",reason:"plaque-art"},"https://example.invalid"]
 ]);
 assert.deepEqual(events.splice(firstBroadcast),[[signal,"error"],[signal,"error"],[signal,"error"]]);
 receiver.parent=receiver;
 renderNativeBootText(document,"",wasm.opening_signal,0,0);
 assert.equal(broadcasts.length,reports.length);
 assert.equal(events.length,reports.length+1);

 const nativeSessionQuery=nativeUrlQuery(search);
 let session;
 const sessionTrace=createFlightTraceTransport(()=>session,()=>null,{fact:()=>0,effect:()=>0,lifecycleFact:()=>0,lifecycleEffect:()=>{}},nativeSessionQuery);
 const engine=nativeDeferredExports();
 const booted=await nativeBootModule(document,sessionBytes,2,new Map([[0,engine],[3,{coast_command(){return 0;}}]]),sessionTrace.imports,exports=>{
  session=exports;nativeSessionQuery.attach(exports.memory);
 });
 assert.equal(booted.exports,session);
 assert.throws(()=>session.flight_frame_dispatch(1),/Native linked export is not yet attached/);
 assert.throws(()=>engine.attach({}),/Native linked export unavailable/);
 const frames=[];
 const direct=new WebAssembly.Module(sessionBytes);
 const gameplay=Object.fromEntries(WebAssembly.Module.imports(direct).filter(({module})=>module==="flight_runtime").map(({name})=>[name,()=>0]));
 engine.attach({...gameplay,frame_input_alpha:(...row)=>{frames.push(row);return 0;}});
 session.flight_frame_dispatch(21);
 assert.deepEqual(frames,[[20,0,21]],"A real WOSY frame call reaches its declared engine provider");
 assert.throws(()=>engine.attach({}),/already attached/);
 assert.deepEqual([-2147483648,-1,0,1,2,3,4,5,6,2147483647].map(id=>session.flight_material_asset(id)),[-1,-1,10,5,6,7,8,9,-1,-1]);
 assert.throws(()=>booted.initialize(),/already invoked/);
 await assert.rejects(()=>nativeBootModule(document,sessionBytes,13,new Map(),sessionTrace.imports),RangeError);
 assert.deepEqual([0,1,2].map(id=>sessionTrace.text(()=>session.flight_startup_diagnostic(id))),[
  "The EVA suit did not finish loading.",
  "The Wosy spacewalk requires HTML-in-Canvas (Chrome 157 or another browser exposing the feature).",
  "Relay debris asset unavailable",
 ]);
 const q=new URLSearchParams(search);
 const option=(key,slot)=>{
  const v=q.get(key)??"";
  return session.session_option_value(slot,v.length,...[0,3,6,9].map(i=>(v.charCodeAt(i)||0)+(v.charCodeAt(i+1)||0)*65536+(v.charCodeAt(i+2)||0)*4294967296));
 };
 assert.equal(option("entry",0),Number(q.get("entry")==="orbital"),search);
 assert.equal(option("suit",1),Number(q.get("suit")==="procedural"),search);
 const keys=['entry','suit','entryDebug','quality','sky','practical','stationFinish','debug'];
 const pack=session.opening_options(1,...keys.map(option));
 assert.equal(session.opening_native_options(),pack,search);
 assert.equal(Boolean(pack&1),branded,search);
 const [host]=entryTag.match(/data-wosy-host="([^"]+)"/).slice(1);
 receipts.set(search,{route,pack,host,shaderGroups,resourceUrls});
}
for(const query of ['?v=0a2b73b','?v=arbitrary-cache-key']){
 assert.deepEqual(receipts.get(query),receipts.get(''),'The page query does not select a different packaged release');
}
{
 let loads=0;const status=new Map();
 const document={documentElement:{setAttribute:(k,v)=>status.set(k,v)}};
 await nativeBoot(document,{dataset:{wosyShell:"not a Wasm module"}},
  ()=>{loads++;},"");
 assert.equal(nativeBootExports(document),undefined);
 assert.equal(loads,0);
 assert.deepEqual([...status],[["data-wosy-native-loader","failed"]]);
}
console.log('PASS same first-paint and session route in twelve packaged URL cases and exact expanded option flags; v does not select a host or sky');
