import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {join} from "node:path";
import {browserPort} from "../platform/browser.mjs";

const site = process.argv[2];
const fixtures = ".wosy/artifacts";
const html = readFileSync(join(site, "index.html"), "utf8");
const pinned = id => {
  const needle = `<meta id="${id}" data-wosy-resource="./`;
  const segments = html.split(needle);
  assert.equal(segments.length, 2);
  return segments[1].split('"')[0];
};
const main = html.match(/data-wasm="\.\/(main\.[a-f0-9]{16}\.wasm)"/)?.[1];
assert(main, "Missing tested game Wasm entry");
const worldExports = new Set(WebAssembly.Module.exports(new WebAssembly.Module(readFileSync(join(site, main)))).map(x=>x.name));
for (const key of ["opening_flight_visor_status", "opening_flight_visor_draws"])
  assert(worldExports.has(key), "Runtime does not contain the native flight visor");
assert(html.includes('<meta id="wosy-one-bridge-flight-visor" content="pinned">'));
const compositorRevision = target => {
  const manifest = JSON.parse(readFileSync(`${fixtures}/${target}/dev/main/artifact-manifest.json`,"utf8"));
  const observation = manifest.source_observations.find(row => row.source.path==="src/single_browser_flight_visor.w");
  assert(observation?.content_revision, "Missing build receipt for exact compositor source");
  return observation.content_revision;
};
assert.equal(compositorRevision("single_browser_world"), compositorRevision("browser_flight_visor_test"),
             "The native fixture must exercise the same compositor revision that ships");
const menuBytes = readFileSync(join(site, pinned("wasm/menu.wasm")));
assert.deepEqual(menuBytes, readFileSync("components/menu_presentation/.wosy/artifacts/menu/dev/main/main"));
const keys = ["web/shaders/visor-holograph-thin-vertex-1.glsl", "web/shaders/visor-holograph-thin-fragment-2.glsl"];
const input = new Map(keys.map(key => [pinned(key), readFileSync(join(site,pinned(key)), "utf8")]));
const href = "https://orbital.invalid/";
const allFetches = [], drawn = [], glyphs = [], uniforms = new Map();
const memory = new WebAssembly.Memory({initial: 1});
const encode = new TextEncoder();
const old = {program: {}, array: {}, texture: {}, active: 33987, depthWrite: true, depth: true, blend: false};
const gpu = {...old, srcRGB:1,dstRGB:0,srcAlpha:1,dstAlpha:0};
const program = {}, array = {}, texture = {};
let fixture;
const marks = new Map();
const app = {setAttribute(name,value){marks.set(name,value);},removeAttribute(name){marks.delete(name);}};
const view = {clientWidth:390,clientHeight:844,parentElement:app};
const canvas = {getContext(kind){assert.equal(kind,"2d");return ink;}};
const atlas = [];
const ink = {clearRect(x,y,w,h){assert.deepEqual([x,y,w,h],[0,0,512,448]);atlas.push("clear");},
  fillRect(){},fillText(text){glyphs.push(text);}};
const labels = {
  exercise:{textContent:"EVA / 1 OF 3"},objective:{textContent:"Approach the airlock rail"},
  help:{textContent:"Drag to aim at the lit rail"}, "equipment-prompt":{textContent:"Use the rail"},
  "flight-status":{textContent:"FREE FLOAT"},"flight-speed-numeric":{textContent:"0.7"},
  "flight-fuel":{textContent:"49.4"},"flight-fuel-capacity":{textContent:"50.0"},
  "flight-oxygen":{textContent:"597"},"network-visor":{hidden:false},
  "network-visor-label":{textContent:"Impact warning"},
};
const device = {
 createShader(kind){return {kind};},
 shaderSource(shader,source){assert([...input.values()].includes(source));shader.source=source;},
 compileShader(shader){assert(shader.source);}, getShaderParameter(){return true;},
 createProgram(){return program;},attachShader(){},linkProgram(){},
 getProgramParameter(){return true;},deleteShader(){},
 getUniformLocation(p,name){assert.equal(p,program);return {name};},
 createVertexArray(){return array;},createTexture(){return texture;},
 getParameter(key){
   const state = {35725:"program",34229:"array",2930:"depthWrite",34016:"active",32873:"texture",
    32969:"srcRGB",32968:"dstRGB",32971:"srcAlpha",32970:"dstAlpha"}[key];
   assert(state, `unexpected GL parameter ${key}`);
   return gpu[state];
 },
 activeTexture(value){gpu.active=value;},bindTexture(target,value){assert.equal(target,3553);gpu.texture=value;},
 texImage2D(...args){assert.deepEqual(args,[3553,0,6408,6408,5121,canvas]);assert.equal(gpu.texture,texture);atlas.push("upload");},
 texParameteri(target){assert.equal(target,3553);},
 useProgram(p){gpu.program=p;},bindVertexArray(a){gpu.array=a;},
 uniform2f(where,x,y){uniforms.set(where.name,[x,y]);},
 uniform1i(where,value){uniforms.set(where.name,value);},uniform1f(where,value){uniforms.set(where.name,value);},
 uniform4fv(where,row){assert(row instanceof Float32Array);uniforms.set(where.name,[...row]);},
 uniform1fv(where,row){assert(row instanceof Float32Array);uniforms.set(where.name,[...row]);},
 blendFuncSeparate(a,b,c,d){Object.assign(gpu,{srcRGB:a,dstRGB:b,srcAlpha:c,dstAlpha:d});},
 isEnabled(key){return key===2929?gpu.depth:gpu.blend;},
 enable(key){if(key===2929)gpu.depth=true;else gpu.blend=true;},
 disable(key){if(key===2929)gpu.depth=false;else gpu.blend=false;},
 depthMask(on){gpu.depthWrite=on;},
 drawArrays(kind,start,count){assert.deepEqual([kind,start,count],[4,0,216]);assert.equal(gpu.array,array);
   assert.equal(gpu.program,program);assert.equal(gpu.texture,texture);assert(!gpu.depth&&!gpu.depthWrite&&gpu.blend);
   drawn.push(uniforms.get("zones[0]"));},
 getError(){return 0;},isContextLost(){return false;},
};
const doc = {
 getElementById(id){
   if(id==="wosy-one-bridge-flight-visor")return {};
   if(id==="wosy-application")return app;
   if(keys.includes(id))return {getAttribute(name){assert.equal(name,"data-wosy-resource");return "./"+pinned(id);}};
   return labels[id];
 },
 createElement(tag){assert.equal(tag,"canvas");return canvas;},
 fixtureView:view, fixtureDevice:device,
 fixtureSelector:{memory,opening_asset_name(slot){
   const key=keys[slot-68];assert(key);
   const bytes=encode.encode(key);new Uint8Array(memory.buffer).set(bytes,8);fixture.resource_name(8,bytes.length);
 }},
};
const api = {
 document:doc, location:{href}, URL, WebAssembly, TextDecoder, String, Number, Float32Array, Uint8Array,
 ArrayBuffer, DataView, JSON, getComputedStyle(){return {getPropertyValue(){return "0px";}};},
 async fetch(url) {
   const filename = new URL(url).pathname.slice(1);assert(input.has(filename));
   allFetches.push(filename);return {ok:true,text:async()=>input.get(filename)};
 },
};
const bridge = browserPort(api);
const wasm = await WebAssembly.instantiate(readFileSync(`${fixtures}/browser_flight_visor_test/dev/main/main`),{
 ...bridge.imports, wasi_snapshot_preview1:{proc_exit(code){throw Error(`Fixture exited: ${code}`);}},
});
fixture=wasm.instance.exports;bridge.attach(fixture);fixture.main();
const menuModule = new WebAssembly.Module(menuBytes);
const imports = {};
for (const {module,name,kind} of WebAssembly.Module.imports(menuModule)) {
 assert.equal(kind,"function");
 (imports[module]??={})[name]=(..._args)=>{throw Error(`Unexpected Menu call: ${module}.${name}`);};
}
imports.menu_layout_view.rect=fixture.layout_rect;
imports.native_webgl.uniform_float_span=fixture.uniform_span;
doc.fixtureMenu = new WebAssembly.Instance(menuModule,imports).exports;
doc.fixtureMenu._start();

assert.equal(fixture.begin(),1);
for(let i=0;i<40&&fixture.state()===1;i++)await new Promise(resolve=>setImmediate(resolve));
assert.equal(fixture.state(),2);
assert.deepEqual(allFetches,[...input.keys()]);
assert.equal(fixture.frame(100,1),1);
assert.equal(marks.get("data-wosy-flight-ink"),"curved");
assert.equal(uniforms.get("detached"),0);
assert.deepEqual(uniforms.get("viewport"),[390,844]);
assert(drawn[0][2]>0&&drawn[0][6]>0&&drawn[0][10]>0,"route, status and warning must be drawable");
assert.equal(drawn[0].length,24);assert.equal(uniforms.get("texCoords[0]").length,24);
assert(glyphs.includes(labels.objective.textContent)&&glyphs.includes(labels["flight-oxygen"].textContent));
assert.deepEqual(atlas,["clear","upload"]);
assert.equal(fixture.frame(128,1),1);assert.deepEqual(atlas,["clear","upload"],"do not upload unchanged atlas every frame");
labels["network-visor"].hidden=true;
view.clientWidth=1280;view.clientHeight=720;
assert.equal(fixture.frame(140,0),1);
assert.equal(drawn[2][8],-1024,"warning geometry vanishes with the real warning state");
assert.deepEqual(uniforms.get("viewport"),[1280,720]);
assert.deepEqual(atlas,["clear","upload","clear","upload"]);
assert.equal(fixture.draws(),3);
for (const [key,value] of Object.entries(old)) assert.equal(gpu[key],value,`shared GL state not restored: ${key}`);
view.clientWidth=200;view.clientHeight=190;
assert.equal(fixture.frame(160,1),2);assert(!marks.has("data-wosy-flight-ink"));assert.equal(fixture.draws(),3);
console.log("PASS WOSY native curved visor composition: real Menu geometry, live HUD ink, cached uploads, and shared GL state");
