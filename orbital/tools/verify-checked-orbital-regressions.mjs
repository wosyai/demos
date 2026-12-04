import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {join} from "node:path";

const [artifactDirectory, ...requested] = process.argv.slice(2);
if (!artifactDirectory) {
 throw new Error("usage: node tools/verify-checked-orbital-regressions.mjs ARTIFACT_DIR [FIXTURE ...]");
}
const expected = new Map([
 ["stable_reborrow_after_branch", 53],
 ["module_storage_reference", 75],
 ["runtime_array_move_and_resize", 49],
 ["owned_array_field_upload", 1],
]);
for (const fixture of requested.length ? requested : expected.keys()) {
 assert(expected.has(fixture), `not a positive Orbital regression: ${fixture}`);
 const bytes = readFileSync(join(artifactDirectory, fixture + ".wasm"));
 const module = new WebAssembly.Module(bytes);
 let engine, output;
 const imports = {
  wasi_snapshot_preview1: {
   fd_write() { return 0; },
   proc_exit(code) { throw new Error(`${fixture}: WASI exit ${code}`); },
  },
  browser: {
   upload_words(pointer, count) {
    assert.equal(output, undefined, "exactly one bounded upload");
    assert.equal(pointer % Float32Array.BYTES_PER_ELEMENT, 0, "naturally aligned upload");
    assert.equal(count, 4);
    // Capture inside the host callback while this checked default owner is live.
    output = Array.from(new Float32Array(engine.memory.buffer, pointer, count));
   },
  },
 };
 engine = new WebAssembly.Instance(module, imports).exports;
 assert.equal(typeof engine._start, "function", "fixture exports canonical startup");
 engine._start();
 assert.equal(typeof engine.result, "function", "fixture exports the observed result");
 assert.equal(engine.result(), expected.get(fixture), fixture);
 if (fixture === "owned_array_field_upload") {
  assert.deepEqual(output, [0.5, 1.5, 2.5, 3.5], "ordered typed field lanes copied before owner scope exit");
 } else {
  assert.equal(output, undefined, `${fixture}: no native upload`);
 }
 console.log("PASS", fixture);
}
