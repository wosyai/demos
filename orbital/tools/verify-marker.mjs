import assert from 'node:assert/strict';
import fs from 'node:fs';
import {nativeBoot,nativeBootInterlinks,nativeDocument,nativeNumericRecord} from '../web/browser-boundary.mjs';
import {bindRelayParts} from './fixtures/component-interlink.mjs';
const artifact=key=>new URL(key,import.meta.url);
const moduleAt=path=>new WebAssembly.Module(fs.readFileSync(path));
const [enginePath,markerPath,relayPath,shellPath,missionPath]=process.argv.slice(2);
const markerModule=moduleAt(markerPath??process.env.ORBITAL_MARKER_WASM??artifact('../components/marker/.wosy/artifacts/menu/dev/main/main'));
const liveInputs=nativeNumericRecord();
let e,V,H;
let receipt;
const state=()=>{
 const properties=new Map(),classes=new Map();
 return {properties,classes,style:{getPropertyValue:k=>properties.get(k),setProperty:(k,v)=>properties.set(k,v)},
  classList:{toggle:(k,v)=>classes.set(k,v)}};
};
let nodes;
const port=nativeDocument({documentElement:{},getElementById:id=>nodes[id]});
const attrs=new Map();
const browser={baseURI:"https://example.invalid/",title:"Fixture",
 documentElement:{setAttribute:(k,v)=>attrs.set(k,v),removeAttribute:k=>attrs.delete(k),getAttribute:k=>attrs.get(k)??null},
 getElementById:()=>({setAttribute(){},textContent:""})
};
const game=moduleAt(enginePath??artifact('../.wosy/artifacts/app/dev/main/main'));
const i={};
for(const {module,name} of WebAssembly.Module.imports(game))(i[module]??={})[name]=name==='visual'?(p,n)=>V=[...new Float64Array(e.memory.buffer,p,n)]:name==='hud_view'?(p,n)=>H=[...new Float64Array(e.memory.buffer,p,n)]:()=>0;
e=new WebAssembly.Instance(game,i).exports;e._start();
const guide=await bindRelayParts(e,fs.readFileSync(relayPath??artifact('../.wosy/artifacts/relay_parts/dev/main/main')));
const shellBytes=fs.readFileSync(shellPath??artifact('../components/flight_session/.wosy/artifacts/shell/dev/main/main'));
await nativeBoot(browser,{dataset:{wosyShell:shellBytes.toString("base64"),wosyAssets:"{}"}},()=>{},"?entry=orbital");
const missionModule=moduleAt(missionPath??artifact('../.wosy/artifacts/mission_hud/dev/main/main'));
const missionFallback={};
for(const {module,name} of WebAssembly.Module.imports(missionModule))(missionFallback[module]??={})[name]=()=>0;
const mission=new WebAssembly.Instance(missionModule,{...missionFallback,
 ...nativeBootInterlinks(browser,missionModule,1,new Map([[0,e]]))}).exports;
mission._start();
const producers=new Map([[0,e],[11,guide.exports],[1,mission]]);
assert.throws(()=>nativeBootInterlinks(browser,markerModule,5,new Map([[0,e]])),ReferenceError);
const links=nativeBootInterlinks(browser,markerModule,5,producers);
assert.deepEqual(Object.keys(links),["marker_engine","marker_guide","marker_mission"]);
assert.equal(links.marker_engine.forward_marker,e.forward_marker);
assert.equal(links.marker_guide.relay_waypoint,guide.exports.relay_waypoint);
assert.equal(links.marker_guide.relay_waypoint_value,guide.exports.relay_waypoint_value);
assert.equal(links.marker_mission.mission_display_value,mission.mission_display_value);
const m=new WebAssembly.Instance(markerModule,{
 ...port.imports,...liveInputs.imports,...links,marker_out:{frame(...row){receipt=row;}}
}).exports;
port.attach(m.memory);m._start();
const glyph=['◇','▸','◂','▴','▾'],ret=['+','+','+','+','→','←','↑','↓','❯','❮'];
function parity(a,run=()=>m.marker_packet(...a)){
 const [active,playing,shown,route,x,y,edge,fx,fy,alpha,zoom,k,flags,override]=a;
 const present=Boolean(active&&playing&&shown);
 const oldFx=fx*zoom,oldFy=fy*zoom,oldAlpha=zoom!==1&&Math.max(Math.abs(oldFx),Math.abs(oldFy))>1?0:alpha;
 nodes={waypoint:state(),reticle:state()};receipt=null;run();
 assert.deepEqual(receipt,[Number(present&&route>0),x,y,edge,Number(present),oldFx,oldFy,oldAlpha,Number(present&&oldAlpha>.2),override?0:flags&1,override?0:flags>>1&1,Number(!override&&!!(flags&3)),50+50*x,50-50*y,50+50*oldFx,50-50*oldFy]);
 const {waypoint,reticle}=nodes;
 assert.equal(waypoint.textContent,present&&route>0?glyph[edge]:undefined);
 assert.equal(reticle.textContent,present?(override?'+':ret[k]):undefined);
 assert.equal(waypoint.hidden,!(present&&route>0));
 assert.equal(reticle.hidden,!present);
 assert.deepEqual([...waypoint.properties],present&&route>0?[['left',50+50*x+'%'],['top',50-50*y+'%']]:[]);
 assert.deepEqual([...reticle.properties],present?[['left',50+50*oldFx+'%'],['top',50-50*oldFy+'%'],['opacity',String(oldAlpha)]]:[]);
 assert.deepEqual([...reticle.classes],[['aim-cue',Boolean(!override&&(flags&1))],['route-aim',Boolean(!override&&(flags&2))]]);
}
for(let edge=0;edge<=4;edge++)for(let k=0;k<=9;k++)for(const flag of [0,1,2,3])for(const override of [0,1])for(const state of [[1,1,1],[1,0,1],[0,1,1],[1,1,0]]){
 parity([...state,3,[-.86,0,.86][edge%3],.22,edge,edge%2?-.74:.74,-.35,1,2,k,flag,override]);
}
for(const right of [-1,1])for(const proximity of [.5,.5000001,0]){
 parity([1,1,1,8,.86*right,0,right>0?1:2,proximity*right,0,proximity===0?0:1,2,8,1,0]);
}
const observed=new Map();
for(const [w,h] of [[320,690],[390,844],[430,932],[1280,720]])for(const cam of [0,1]){
 const seen=new Set();
 for(const zoom of [1,1.7])for(const yaw of [0,Math.PI/2,Math.PI,-Math.PI/2])for(const pitch of [-.4,0,.4]){
  e.select_deck(1);e.tick(0,0,0,0);
  e.camera_mode(cam?3:2);
  for(let t=0;t<100;t++)e.camera_advance(1/60,1);
  e.interface_lens(1,zoom);
  e.tick(0,0,yaw,pitch);
  e.project_visual(1,w/h,2);e.hud_view();
  assert.equal(V.length,64);assert(V[60]>0);
  const [x,y,edge]=V.slice(61,64);
  seen.add(edge);assert(Math.max(Math.abs(x),Math.abs(y))<=1);
  if(edge)assert(Math.abs(Math.max(Math.abs(x),Math.abs(y))-.86)<1e-7);
  const linked=guide.waypoint(...V.slice(38,41),...V.slice(54,58),...V.slice(46,48),...V.slice(44,46),zoom,...V.slice(60,64));
  for(const live of [1,0]){
   mission.mission_hud_present(live,0,0,1,1,...V.slice(38,41),10);
   parity([1,1,1,...linked,e.forward_marker(0),e.forward_marker(1),e.forward_marker(2),zoom,H[17],H[22],mission.mission_display_value(1)],
     ()=>liveInputs.withRecord(V,m.marker_observe_view,1,1,1,zoom,H[17],H[22]));
  }
 }
 if(cam===0)assert(seen.has(0)&&seen.has(1)&&seen.has(2));else assert(seen.has(0));
 observed.set(w+'×'+h+' / '+(cam?'third':'first'),[...seen].sort());
}
console.log('PASS synthetic glyph, viewport/home/paused, zoom and linked current app camera/waypoint projections',JSON.stringify(Object.fromEntries(observed)));
