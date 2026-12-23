// Node boundary check, not a browser/GPU renderer. Build single_browser_debris_policy first.
// node tools/verify-standalone-debris-policy.mjs <built wasm> <R55 relay-debris.mesh>
import assert from 'node:assert/strict';
import {createHash} from 'node:crypto';
import {readFileSync} from 'node:fs';

// The WOSY runner passes its verified artifact manifest, not the wasm itself.
// Keep explicit file mode available for independent replay.
function inputs(args) {
 if (args[0] !== '--manifest') {
  assert.equal(args.length, 2, 'expected wasm and R55 mesh paths');
  return args;
 }
 assert.equal(args.length, 3, 'this runner takes no additional arguments');
 assert.equal(args[2], '--');
 const manifest = JSON.parse(readFileSync(args[1], 'utf8'));
 assert.equal(manifest.identity.artifact_identity, 'single_browser_debris_policy:dev:Main');
 return [manifest.executable, new URL('../assets/relay-debris.mesh', import.meta.url)];
}
const [wasm, mesh] = inputs(process.argv.slice(2));
const canonical = readFileSync(mesh);
assert.equal(createHash('sha256').update(canonical).digest('hex'),
 'd177323c7df79a7801dd007e1377ed026394629716fa24070aa3f28f8934891d');
// Published R55 packet spans: id, vertex byte offset, float count, index byte offset, index count.
const rows = [
 [1,28,12636,50572,1404], [2,53396,3114,65852,660], [3,67188,414,68844,96],
 [4,69052,1278,74164,264], [5,74708,3816,89972,822], [6,91632,5616,114096,1218],
 [7,116548,2340,125908,402],
];
let input, received;
const mod = new WebAssembly.Module(readFileSync(wasm));
const instance = new WebAssembly.Instance(mod, {debris_asset_buffer: {
 word(at) { return input.readInt32LE(at); },
 coordinate(at) { return input.readFloatLE(at); },
 index(at) { return input.readUInt16LE(at); },
 mesh(...span) { received.push(span); },
}});
instance.exports.main();
function check(packet, code, expected) {
 input = packet;
 received = [];
 assert.equal(instance.exports.decode(packet.length), code);
 assert.deepEqual(received, expected);
}
check(canonical, 1, rows);
// Fault only in seventh model: not even the first six meshes may be delivered.
const badIndex = Buffer.from(canonical);
badIndex.writeUInt16LE(260, 125908 + (402 - 1) * 2); // vertex count is 260; largest legal index is 259
check(badIndex, 5, []);
const badCoordinate = Buffer.from(canonical);
badCoordinate.writeFloatLE(NaN, 116548 + (2340 - 1) * 4);
check(badCoordinate, 5, []);
check(canonical.subarray(0, canonical.length - 1), 3, []);
check(Buffer.concat([canonical, Buffer.alloc(4)]), 6, []);
// A rejection must not leave an outstanding mesh or poison a later valid decode.
check(canonical, 1, rows);
console.log('PASS: standalone WOSY decoder delivered the seven exact R55 spans, no partial spans in four rejections, and the same seven on replay.');
