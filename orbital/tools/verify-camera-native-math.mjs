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
console.log(JSON.stringify({comparisons,mismatches,maxF64,examples}));
assert.equal(mismatches, 0, "former Apollo uniform lanes at WebGL f32 precision");
