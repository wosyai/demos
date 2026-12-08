import {isolatedMenuDocument,isolatedMenuSurface} from "./fixtures/menu-native-document.mjs";
import './fixtures/browser-shader-fetch.mjs';
import {createControlInkTransport} from '../web/browser-boundary.mjs';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {createRelayReadiness as legacy} from './fixtures/relay-load-before.mjs';
import vm from 'node:vm';
const source=readFileSync(new URL('../web/host.mjs',import.meta.url),'utf8');
const relayCode=source.slice(source.indexOf('function relayAssetReady'),source.indexOf('let menuPolicy='));
const flush=()=>new Promise(setImmediate);
const bytes=readFileSync(process.env.ORBITAL_MENU_WASM??new URL('../components/menu_presentation/.wosy/artifacts/menu/dev/main/main',import.meta.url));
const module=new WebAssembly.Module(bytes);
const stateById=['idle','loading','ready','failed'];
async function fixture(useWosy){
 let policy, copy="", consumed=0;
 const decoder=new TextDecoder('utf-8',{fatal:true});
 const imports={
  ...createControlInkTransport().imports,native_document:isolatedMenuDocument(),menu_view:{text(_i,_j,p,n){copy+=decoder.decode(new Uint8Array(policy.memory.buffer,p,n));},integer(i){copy+=String(i);}},
  menu_surface_view:isolatedMenuSurface(),menu_layout_view:{rect(){}},telemetry_view:{text(){},integer(){},fuel_ratio(){}}
 };
 for(const {module:namespace,name} of WebAssembly.Module.imports(module))(imports[namespace]??={})[name]??=()=>0;
 policy=new WebAssembly.Instance(module,imports).exports;policy._start();
 const loads=[],history=[];
 const options={
  policy:()=>policy.relay_asset,
  load(retry){return new Promise((resolve,reject)=>loads.push({retry,resolve,reject}));},
  sync(state,draw){history.push([useWosy?stateById[state]:state,!!draw]);}
 };
 const reported=[];
 const io={menuPolicy:policy,worldVersion:0,flightFailed:()=>false,invalidate(){},
  resource(id){assert.equal(id,32);return new URL("https://example.invalid/selected-resource");},
  startupDiagnostic(id){assert.equal(id,2);return "fixture diagnostic";},
  failRequiredAsset(id,error){assert.equal(id,3);reported.push(error);},
  engine:{relay_render_ready(ready){
  assert.equal(Boolean(ready),state()==='ready');history.push([state(),typeof io.relayDebris==='function']);
 }},gl:{isContextLost:()=>false,NO_ERROR:0,getError:()=>0},program:null,view:null,relayPartsPolicy:{},URL,sceneRender:{},
  nativeEffects:{debris(u,_decode,cache,deadline,diagnostic){
   assert.equal(u.pathname,"/selected-resource");assert.equal(deadline,12000);assert.equal(diagnostic,"fixture diagnostic");
   assert(["default","reload"].includes(cache));return options.load(cache==="reload");
  },sparks(){}}};
 // Only import.meta.url is replaced, because this native-I/O fixture executes the actual adapter in a VM.
 const browser=vm.runInNewContext(relayCode.replaceAll('import.meta.url',JSON.stringify(import.meta.url))+'\n({requestRelayAsset,relayAssetReady})',io);
 const value=useWosy?{
  ready:()=>!!browser.relayAssetReady(),request:retry=>browser.requestRelayAsset(1,!!retry),
  start(eligible,launch){
   if(!eligible)return false;
   // Production no longer has a queued launch adapter. This checks WOSY's existing explicit-ready permission.
   if(state()==='ready'){assert.equal(policy.relay_asset(2,1),4);launch();return true;}
   browser.requestRelayAsset(6);return false;
  },prepare:()=>browser.requestRelayAsset(6),retry:visible=>browser.requestRelayAsset(5,visible),
 }:legacy(options);
 const state=()=>useWosy?stateById[policy.relay_asset(0,0)]:value.state();
 const result={state,loads,history,reported,show(active,deck,contact,kit,route){
  if(useWosy){
   copy="";const state=policy.relay_asset_display(0,active,deck,contact,kit,route);return {panel:!!(state&1),retry:!!(state&2),label:copy};
  }
  const s=state();return {panel:(s==='loading'||s==='failed')&&!!(active&&deck===1&&(contact===1||(kit===2&&route===1))),retry:s==='failed',
   label:s==='failed'?'Debris unavailable. You can keep flying.':'Loading debris…'};
 },ready:value.ready,start:eligible=>value.start(eligible,()=>{consumed++}),count:()=>consumed,request:value.request,
 prepare:()=>useWosy?value.prepare():value.request(state()==='failed'),
 retry:visible=>useWosy?value.retry(visible):visible&&state()==='failed'?value.request(true):null};
 return result;
}
let samples=0;
async function verify(throughPreload){
 const a=await fixture(false),b=await fixture(true);
 function compare(){
  assert.equal(a.state(),b.state());assert.equal(a.ready(),b.ready());
  assert.equal(a.count(),b.count());assert.deepEqual(a.history,b.history);
  assert.deepEqual(a.loads.map(x=>x.retry),b.loads.map(x=>x.retry));
  for(const active of [0,1])for(const deck of [0,1,2])for(const contact of [0,1,2])for(const kit of [0,1,2])for(const route of [0,1,2,3]){
   assert.deepEqual(b.show(active,deck,contact,kit,route),a.show(active,deck,contact,kit,route));samples++;
  }
 }
 compare();
 for(const fx of [a,b]){
  assert.equal(fx.start(false),false);
  if(throughPreload)fx.request();else fx.prepare();fx.request();
  assert.equal(fx.start(true),false);
 }
 await flush();compare();
 for(const fx of [a,b]){fx.loads[0].reject(Error('asset unavailable'));await flush();assert(!fx.ready());}
 assert.deepEqual(b.reported.map(error=>error.message),['asset unavailable']);
 compare();
 for(const fx of [a,b]){
  fx.retry(false);await Promise.resolve();assert.equal(fx.loads.length,1);
  fx.retry(true);assert.equal(fx.start(true),false);
  await Promise.resolve();assert.equal(fx.loads.length,2);assert(fx.loads[1].retry);fx.loads[1].resolve(()=>{});await flush();assert(fx.ready());
  assert.equal(fx.count(),0);assert.equal(fx.start(false),false);assert.equal(fx.start(true),true);assert.equal(fx.count(),1);
 }
 compare();
}
await verify(false);await verify(true);
console.log('PASS',samples,'UI visibility/state cases; prefetch, failure, hidden retry, explicit successful retry, no queued launch, no duplicate fetch');
