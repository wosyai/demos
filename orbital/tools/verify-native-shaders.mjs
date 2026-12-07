import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {resolve} from 'node:path';
import {pathToFileURL} from 'node:url';
const [bridgePath,openingPath,sourceRoot,chartPath]=process.argv.slice(2);
const {nativeShaderSourcePort,composeShader,bindShader,composeNativeBootShaderSources,nativeBoot,nativeBootExports}=await import(pathToFileURL(resolve(bridgePath)));
const p=nativeShaderSourcePort(), m=new WebAssembly.Memory({initial:1}),encoder=new TextEncoder();
p.attach(m);
const {begin,append,compose,packet,bind}=p.imports.native_shader;
const names=new Uint8Array(m.buffer), label=encoder.encode("axis");
names.set(label,0);
const chartResources=new Map([[7,'scale({{axis:1:1:1}})'],[12,'draw({{@0}})']]);
const chartPackets=new Map([[91,new Float64Array([2,3.25])]]);
function chart(){
 begin(7);packet(91,0,label.length);bind(24);
 begin(12);append(-25);compose(2);
}
assert.throws(()=>begin(7),Error);
assert.equal(p.produce(chartResources,chartPackets,chart).get(2),'draw(scale(3.3))');
assert.throws(()=>p.produce(chartResources,new Map(),chart),ReferenceError);
assert.throws(()=>p.produce(chartResources,chartPackets,()=>{begin(7);begin(12);}),Error);
assert.equal(p.produce(chartResources,chartPackets,chart).get(2),'draw(scale(3.3))');
if(openingPath){
 const document={documentElement:{setAttribute(){},removeAttribute(){}}};
 const page={dataset:{wosyShell:readFileSync(openingPath).toString('base64'),wosyAssets:'{}'}};
 await nativeBoot(document,page,()=>{},'?entry=orbital');
 const wasm=nativeBootExports(document);
 assert.ok(wasm,'new native shader imports must admit the actual opening');
 const names=[
 'host-view-1','host-skinVertex-2','host-vs-3','host-sunShader-4','host-depthVS-5','host-depthFS-6','host-sunCompare-7',
 'host-earthLightingShader-8','host-exteriorMaterial-9','host-fs-10','host-svs-11','host-sfs-12','host-skyCopyFS-13',
 'exterior-sky-airglow-exteriorSky-1',
 ];
 const load=n=>readFileSync(resolve(sourceRoot,'web/shaders',n+'.glsl'),'utf8');
 const resources=new Map(names.map((file,i)=>[18+i,load(file)]));
 resources.set(57,load('cargo-interaction-mix-interactionMix-1'));
 resources.set(62,load('equipment-pick-targetSurface-1'));
 for(const [id,file] of [
   [58,'contact-ink-cargo-cycle-vertex-1'],[59,'contact-ink-cargo-cycle-fragment-2'],
   [60,'drift-projection-vertex-1'],[61,'drift-projection-fragment-2'],
   [63,'equipment-pick-pickFragment-2']
 ])resources.set(id,load(file));
 const projection=composeNativeBootShaderSources(document,resources,new Map(),wasm.opening_projection_sources);
 assert.deepEqual([...projection.values()],[resources.get(58),resources.get(59),
  composeShader(resources.get(60),resources.get(18)),resources.get(61),
  composeShader(resources.get(63),resources.get(62))]);
 console.log('5 contact, drift and selection shader sources remain byte-equivalent');
 assert.equal(wasm.opening_prop_shader_load(-1,-1),1);
 assert.deepEqual([-2,-1,0,1,2].map(i=>wasm.opening_prop_shader_load(0,i)),[-1,2,43,44,-1]);
 assert.equal(wasm.opening_prop_asset(),80);
 resources.set(43,load('apple-physical-vertex-1'));
 resources.set(44,load('apple-physical-fragment-2'));
 const prop=composeNativeBootShaderSources(document,resources,new Map(),wasm.opening_prop_shader_sources);
 assert.deepEqual([...prop.values()],[composeShader(resources.get(43),resources.get(18)),composeShader(resources.get(44),resources.get(57))]);
 const raw=id=>resources.get(id), view=raw(18),skinVertex=raw(19),sunCompare=raw(24);
 resources.set(70,load("apollo-woven-suit-vertex-1"));
 resources.set(78,load("apollo-woven-suit-fragment-2"));
 for(let variant=3;variant<=9;variant++)resources.set(68+variant,load("apollo-woven-suit-fragment-variant-"+variant));
 for(const scale of [1,3.5]){
  const material=Float64Array.from({length:132},(_,i)=>(i+.25)*scale),
        sky=Float64Array.from({length:37},(_,i)=>(i+.75)*scale);
  const vertex=bindShader(raw(20),{material},{view,skinVertex}),
        sun=bindShader(raw(21),{sky}),
        earthLighting=bindShader(raw(25),{material}),
        exterior=bindShader(raw(26),{material},{sun,sunCompare,earthLighting}),
        color=composeShader(raw(27),view,exterior,raw(62),raw(57)),
        air=bindShader(raw(31),{sky}),
        space=composeShader(raw(29),view,sun,air),
        depth=composeShader(raw(22),sun,skinVertex);
  const got=composeNativeBootShaderSources(document,resources,new Map([[0,material],[1,sky]]),wasm.opening_station_sources);
  assert.deepEqual([...got.values()],[vertex,sun,earthLighting,exterior,color,air,space,depth]);
  const full=composeNativeBootShaderSources(document,resources,new Map([[0,material],[1,sky]]),wasm.opening_render_sources,1);
  const lighting=sun+sunCompare+earthLighting,bodyPreamble=composeShader(raw(71),lighting);
  assert.equal(full.get(10),composeShader(raw(78),bodyPreamble,raw(72),raw(73),raw(74),raw(76),raw(77)));
  assert.equal(full.has(11),false);
  const procedural=composeNativeBootShaderSources(document,resources,new Map(),wasm.opening_avatar_sources,2);
  assert.equal(procedural.get(11),composeShader(raw(78),"","","",raw(75),"",""));
  assert.equal(procedural.has(10),false);
  assert.equal(full.get(12),raw(70));
  const incomplete=new Map(resources);incomplete.delete(62);
  assert.throws(()=>composeNativeBootShaderSources(document,incomplete,new Map([[0,material],[1,sky]]),wasm.opening_station_sources),ReferenceError);
 }
 console.log('8 station, selected EVA variants and 2 lazily fetched prop sources byte-equivalent; unselected sources absent; missing dependency rejected');
}
console.log('Unchanged native shader binding accepts an unrelated chart and rejects missing facts');
if(chartPath){
 const native=nativeShaderSourcePort();
 const {instance}=await WebAssembly.instantiate(readFileSync(chartPath),native.imports);
 const exports=instance.exports;native.attach(exports.memory);
 assert.equal(exports.main(),0);
 assert.equal(native.produce(chartResources,chartPackets,exports.declare_chart).get(2),'draw(scale(3.3))');
 assert.throws(()=>native.produce(chartResources,new Map(),exports.declare_chart),ReferenceError);
 console.log('Independent WOSY chart uses the identical bridge with its own shader names and handles');
}
