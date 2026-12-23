import assert from 'node:assert/strict';
import {nativeWasi} from '../web/browser-boundary.mjs';

// The WOSY module authors every vertex. The host records its import calls;
// a bounds failure must propagate through the actual linked WASI runtime.
export async function generateRelayWreck(bytes) {
  const vertices = [];
  const {instance} = await WebAssembly.instantiate(bytes, {
    mesh: {vertex: (...row) => vertices.push(...row)},
    wasi_snapshot_preview1: nativeWasi('Relay wreck'),
  });
  instance.exports.__original_main();
  const count = instance.exports.mesh_model(1);
  assert.equal(vertices.length, count * 9);
  return {vertices, count};
}
