import {shaderResource} from './fixtures/browser-shader-fetch.mjs';
import {preparedOpeningShaders} from './fixtures/opening-shader-fixture.mjs';
import assert from 'node:assert/strict';
import {execFileSync} from 'node:child_process';
import {readFileSync,writeFileSync} from 'node:fs';
import {join} from 'node:path';
import {bindSceneRenderPolicy} from '../web/browser-boundary.mjs';
import {bindSceneFixture} from "./fixtures/scene-binding.mjs";
const bindFixture=(...args)=>bindSceneFixture(bindSceneRenderPolicy,...args);
const [proof,packagePath,cameraPath,candidatePath]=process.argv.slice(2);
const cameras=JSON.parse(readFileSync(cameraPath));
const receipt=JSON.parse(readFileSync(join(packagePath,'preview-receipt.json')));
const wasm=readFileSync(join(packagePath,receipt.files['wasm/render_scene.wasm'].url));
const renderer=await bindFixture(wasm);
const masks={};
for(let tick=0;tick<512;tick++) {
 renderer.rackLights(0,tick*.25);const mask=renderer.rackLights(1,0);
 masks[mask]=tick*.25;
}
assert.equal(Object.keys(masks).length,16);
const baseline=readFileSync(join(packagePath,receipt.files['assets/spacecraft-art.mesh'].url));
const candidate=readFileSync(candidatePath);
assert.equal(baseline.length,candidate.length);
assert(baseline.subarray(0,1848).equals(candidate.subarray(0,1848)));
const racks={};
for(let i=0;i<42;i++){
 const row=Array.from({length:11},(_,j)=>baseline.readFloatLE(i*44+j*4));
 const id=row[0];
 for(let j=0;j<row[8];j++){
  const p=1848+(row[7]+j)*32;
  assert(baseline.subarray(p,p+28).equals(candidate.subarray(p,p+28)));
  const old=baseline.readFloatLE(p+28),next=candidate.readFloatLE(p+28);
  if(Math.abs(old-next)<1e-6)continue;
  const bank=Math.round((old-1.11)*100);
  assert([111,112,113,218,222,311].includes(id));
  assert(bank>=0&&bank<4&&Math.abs(next-(1.02+.01*bank))<1e-6);
  const v=Array.from({length:7},(_,k)=>baseline.readFloatLE(p+k*4));
  const side=Math.sign(v[2]-row[3]);
  racks[id]??={};racks[id][bank]??={};
  racks[id][bank][side]??={color:v.slice(3,6),center:v.slice(0,3),old,next};
 }
}
assert(baseline.subarray(1848+212608).equals(candidate.subarray(1848+212608)),'indices/bounds must remain exact');
const beforeSource=execFileSync('git',['show',receipt.source_wosy+':orbital/web/host.mjs'],{encoding:'utf-8'});
const glsl=beforeSource.slice(beforeSource.indexOf('const view ='),beforeSource.indexOf('const svs='));
const before=Function('targetSurface','sun','material',glsl+'\nreturn fs(sunShader(sun),material);');
const sun=Float64Array.from(cameras.sun),material=Float64Array.from(cameras.material);
writeFileSync(join(proof,'before.frag'),before(readFileSync(shaderResource(62),'utf8'),sun,material));
const compose=await preparedOpeningShaders();
const sources=compose('opening_station_sources',new Map([[0,material],[1,sun]]));
writeFileSync(join(proof,'after.frag'),sources.get(4));
writeFileSync(join(proof,'cases.json'),JSON.stringify({racks,cameras:cameras.views,masks}));
