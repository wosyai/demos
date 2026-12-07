import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {preparedOpeningShaders} from "./fixtures/opening-shader-fixture.mjs";
import {composeShader,nativeProgramRecipes} from "../web/browser-boundary.mjs";

const root=new URL(process.env.ORBITAL_SOURCE_ROOT??"../",import.meta.url);
const files=[
 "reentry-glow-vertex-1","reentry-glow-fragment-2",
 "power-module-drawing-vertex-1","power-module-drawing-fragment-2",
 "coolant-cartridge-recessed-vertex-1","coolant-cartridge-recessed-fragment-2",
 "field-debris-drawing-vertex-1","field-debris-drawing-fragment-2",
 "relay-effects-continuous-vertex-1","relay-effects-continuous-fragment-2",
 "hologram-controls-held-vertex-1","hologram-controls-held-fragment-2",
 "visor-boot-lidar-wosy-vertex-1","visor-boot-lidar-wosy-fragment-2",
 "visor-holograph-thin-vertex-1","visor-holograph-thin-fragment-2",
 "host-view-1","host-depthFS-6","host-svs-11","host-skyCopyFS-13"
];
const read=name=>readFileSync(new URL(`web/shaders/${name}.glsl`,root),"utf8");
const fixtures=await preparedOpeningShaders({root,artifact:process.argv[2]});
const produced=fixtures("opening_display_sources",new Map());
assert.equal(produced.size,files.length);
const inputs=[read("host-view-1"),read("cargo-interaction-mix-interactionMix-1")];
for(const [index,name] of files.entries()){
 const shader=read(name);
 assert.equal(produced.get(index),index<10?composeShader(shader,inputs[index%2]):shader,name);
}
console.log("PASS byte-identical 20 WOSY-selected effects, visor, control and common shader inputs");
const programs=nativeProgramRecipes(new Map([[0,produced]]),fixtures.wasm.opening_display_pipeline);
for(let slot=0;slot<5;slot++)assert.deepEqual(programs.sources(slot),[produced.get(slot*2),produced.get(slot*2+1)]);
assert.deepEqual(programs.sources(fixtures.wasm.opening_visor_program()),[produced.get(14),produced.get(15)]);
console.log("PASS exact shader pairs supplied by WOSY for the five flight programs and the visor");
