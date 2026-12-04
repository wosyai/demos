import assert from "node:assert/strict";
import {readFileSync} from "node:fs";

const [path] = process.argv.slice(2);
assert(path, "usage: node verify-camera-native-math.mjs APOLLO_HAND_WASM");
const module = new WebAssembly.Module(readFileSync(path));
const imports = WebAssembly.Module.imports(module);
assert.deepEqual(imports.filter(({module}) => module === "apollo_camera_math").map(({name}) => name), ["result"]);
const boundary = {};
let packet;
for (const {module, name, kind} of imports) {
 assert.equal(kind, "function", `unhandled fixture import ${module}.${name}`);
 (boundary[module] ??= {})[name] = module === "apollo_camera_math" && name === "result"
    ? (...lanes) => { packet = lanes; }
    : () => { throw Error(`camera calls undeclared port ${module}.${name}`); };
}
const wasm = new WebAssembly.Instance(module, boundary).exports;
let comparisons = 0, mismatches = 0, maxF64 = 0;
const examples = [];
function check(yaw, pitch) {
 packet = undefined;
 wasm.suit_camera_basis(yaw, pitch);
 assert.equal(packet?.length, 4);
 const reference = [Math.cos(yaw), Math.sin(yaw), Math.cos(pitch), Math.sin(pitch)];
 reference.forEach((expected, index) => {
  const actual = packet[index];
  maxF64 = Math.max(maxF64, Math.abs(actual - expected));
  if (!Object.is(Math.fround(actual), Math.fround(expected))) {
   mismatches++;
   if (examples.length < 8) examples.push({yaw,pitch,index,actual,expected});
  }
  comparisons++;
 });
}
check(0, -0);
check(1.1873132522979821, 0.39870891216240656);
check(-1.1873132522979821, -0.39870891216240656);
// Independently rounded from the exact binary64 input angles at 100 decimal
// digits. JS Math is implementation-approximated and cannot be the oracle
// immediately around an exact Float32 midpoint.
const roundingEdges = [
 [1.1873132522979821,0.39870891216240656,[0.37415282101540015,0.9273670613765717,0.9215629994869232,0.3882288474297927]],
 [0.269555627354555,0.6926639895931618,[0.963889329359639,0.26630313694477087,0.769547551870346,0.6385895124493959]],
 [0.2916741494776518,0.781573575242874,[0.9577638060966505,0.287556067109108,0.7098059952259065,0.704397223973349]],
 [0.2682302560593932,0.8298130681075325,[0.9642414332015792,0.2650253921747208,0.675013691186905,0.7378052024147226]],
 [0.7031809699896654,0.6623836513405981,[0.7627890840590922,0.6466473639011383,0.7885285317897796,0.6149981744309934]],
];
for(const [yaw,pitch,expected] of roundingEdges){
 wasm.suit_camera_basis(yaw,pitch);
 assert.deepEqual(packet,expected,`rounded f64 midpoint neighbors ${yaw}, ${pitch}`);
}
for (let i = 0; i <= 262144; i++) {
 const yaw = -2.000001*Math.PI + 4.000002*Math.PI*i/262144;
 check(yaw, yaw*.23);
}
let bits = 1234229912;
for (let i = 0; i < 1_000_000; i++) {
 bits = (Math.imul(bits, 1664525) + 1013904223) >>> 0;
 check((bits/2**32-.5)*12.56638, (bits/2**32-.5)*2*Math.PI);
}
for (let i = -8; i <= 8; i++) for (let lane = -160; lane <= 160; lane++) {
 const x = i*Math.PI/4 + lane*2**-51;
 check(x, -x/2);
}
for (let i = 20; i <= 1074; i++) check(-(2**(-i)), 2**(-i));
console.log(JSON.stringify({comparisons,mismatches,maxF64,exactF64Edges:roundingEdges.length*4,examples}));
assert.equal(mismatches, 0, "former Apollo uniform lanes at WebGL f32 precision");
