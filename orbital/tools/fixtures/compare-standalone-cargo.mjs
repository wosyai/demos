// For verify-kestrel-hatch.mjs --compare-cargo (default complete route).
// Engine, historical boundary and relay are from demos-preview@0a2b73b1.
// CARGO_POLICY is the ordinary output of wosy build single_browser_cargo_policy.
import assert from 'node:assert/strict';
import {createHash} from 'node:crypto';
import {readFileSync} from 'node:fs';
import {pathToFileURL} from 'node:url';
const sha=bytes=>createHash('sha256').update(bytes).digest('hex');
export async function compareCargo(engine,engineBytes){
 assert.equal(sha(engineBytes),'45f45adc387f1518f55908b25edc1ee4e21e6bf76595ac6817f89f23f7362c06');
 const {CARGO_BOUNDARY,CARGO_RELAY,CARGO_POLICY}=process.env;
 assert(CARGO_BOUNDARY&&CARGO_RELAY&&CARGO_POLICY,'set CARGO_BOUNDARY, CARGO_RELAY and CARGO_POLICY');
 const relay=readFileSync(CARGO_RELAY),candidate=readFileSync(CARGO_POLICY);
 assert.equal(sha(relay),'6f55c60ec45b047e0e2eb4c62d2f548c49bae16e494360a307de100ea8530d22');
 assert.equal(sha(readFileSync(CARGO_BOUNDARY)),'a66fd76c87520561560953a43ef7128015bcf171d5e4ea8841112cdfb9125062');
 const old=await (await import(pathToFileURL(CARGO_BOUNDARY))).bindRelayParts(engine,relay);
 const fresh=(await WebAssembly.instantiate(candidate,{relay_parts_scene:engine})).instance.exports;
 fresh.main();
 const phases=new Set(),spares=new Set();let samples=0,changed=0,located=0;
 return {sample(eye){
  const flags=[1,1,1],was=old.prepareCargo(...flags,eye);
  assert.equal(fresh.prepare(...flags,...eye),was,'dirty flag at sample '+samples);
  const c=old.cargo;
  // The old receiver exposes lanes 0..14. Its provider is the source of lane 15.
  const expected=[...c.position,...c.axis,c.spin,c.glow,c.fill,c.located,c.ready,c.scan,c.near,c.phase,c.door,engine.spare_descriptor(0)];
  for(const [i,value] of expected.entries()){
   assert(Number.isFinite(value)&&fresh.observed_value(i)===value,'cargo lane '+i+' at sample '+samples);
  }
  assert.equal(old.prepareCargo(...flags,eye),0);
  assert.equal(fresh.prepare(...flags,...eye),0);
  phases.add(c.phase);spares.add(expected[15]);samples++;changed+=was;located+=c.located;
 },finish(){
  assert(samples>100&&changed>0&&changed<samples&&located>0&&located<samples);
  for(const phase of [0,1,2,3,4])assert(phases.has(phase));
  for(const state of [0,1,2,3,4])assert(spares.has(state),'missing spare state '+state+'; saw '+[...spares]);
  console.log(JSON.stringify({candidate:sha(candidate),samples,changed,located,phases:[...phases],spares:[...spares]}));
 }};
}
