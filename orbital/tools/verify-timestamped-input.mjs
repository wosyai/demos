// Usage: node orbital/tools/verify-timestamped-input.mjs <compiled Orbital engine WASM>
import assert from "node:assert/strict";
import {readFileSync} from "node:fs";

assert(process.argv[2], "Pass the engine WASM built from this candidate.");
const module = new WebAssembly.Module(readFileSync(process.argv[2]));
function make() {
  const imports = {};
  for (const {module: namespace, name} of WebAssembly.Module.imports(module)) {
    (imports[namespace] ??= {})[name] = name === "proc_exit"
      ? code => { throw new Error("Orbital engine exited: " + code); }
      : () => 0;
  }
  const engine = new WebAssembly.Instance(module, imports).exports;
  engine._start();
  engine.select_deck(1);
  engine.input_clear();
  return engine;
}
// Link these imports against actual Wasm functions. The Wasm linker checks
// parameter count and scalar kind (including f64 timestamps), and verifies unit
// results; JS Function.length or an export name check cannot check that ABI.
const inputABI = [
  ["input_key_at", [0x7f, 0x7f, 0x7c]],
  ["input_pointer_at", [0x7c, 0x7c, 0x7f, 0x7c]],
  ["input_stick_at", [0x7f, 0x7c, 0x7c, 0x7c, 0x7c]],
  ["input_release_at", [0x7f, 0x7c]],
  ["input_coast_at", [0x7c]],
];
const uleb = n => n < 128 ? [n] : [(n & 127) | 128, ...uleb(n >>> 7)];
const str = s => [...uleb(s.length), ...new TextEncoder().encode(s)];
const section = (id, bytes) => [id, ...uleb(bytes.length), ...bytes];
const types = [inputABI.length, ...inputABI.flatMap(([, args]) =>
  [0x60, args.length, ...args, 0])];
const imports = [inputABI.length, ...inputABI.flatMap(([name], type) =>
  [...str("engine"), ...str(name), 0, type])];
const inputConsumer = new WebAssembly.Module(Uint8Array.from([
  0, 97, 115, 109, 1, 0, 0, 0, ...section(1, types), ...section(2, imports),
]));
new WebAssembly.Instance(inputConsumer, {engine: make()});
console.log("Five timestamped input exports matched the exact WASM signatures.");

const coast = engine => (engine.input_status() & 2) !== 0;
const step = (engine, elapsed, now, lease = 1) => engine.frame_input_alpha(elapsed, lease, now);
const stick = (engine, at) => engine.input_stick_at(0, 640, 48, 0, at);

{
  const engine = make();
  step(engine, 20, 20);
  engine.input_coast_at(39);
  assert.equal(coast(engine), false, "receiving a native coast event is not a simulation tick");
  step(engine, 20, 40);
  assert.equal(coast(engine), false, "coast must not affect a catch-up step that began before the event");
  step(engine, 30, 70);
  assert.equal(coast(engine), true, "the first eligible tick applies coast");
}

for (const releaseLast of [false, true]) {
  const engine = make();
  engine.input_action(1);
  if (!releaseLast) engine.input_release_at(0, 10);
  stick(engine, 10);
  if (releaseLast) engine.input_release_at(0, 10);
  step(engine, 20, 20);
  assert.equal(coast(engine), true, "future stick must not affect the preceding tick");
  step(engine, 20, 40);
  assert.equal(coast(engine), releaseLast, "stick and release at the same instant must apply in arrival order");
}

for (const latestHeld of [false, true]) {
  const engine = make();
  engine.input_action(1);
  engine.input_key_at(0, Number(!latestHeld), 10);
  engine.input_key_at(0, Number(latestHeld), 10);
  step(engine, 20, 20);
  assert(coast(engine), "a same-time key pair must not affect the preceding tick");
  step(engine, 20, 40);
  assert.equal(coast(engine), !latestHeld, "same-key press and release at equal time must apply in arrival order");
}

{
  const engine = make();
  const sawTouch = () => (engine.input_status() & 1) !== 0;
  engine.input_action(1);
  engine.input_pointer_at(25, 0, 1, 39);
  engine.input_key_at(0, 1, 10);
  step(engine, 20, 20);
  assert(coast(engine), "out-of-order key does not affect an earlier step");
  assert.equal(sawTouch(), false, "future touch is not sampled at enqueue");
  step(engine, 20, 40);
  assert.equal(coast(engine), false, "earlier key is consumed first despite arriving after touch");
  assert.equal(sawTouch(), false, "compacting the earlier key does not deliver the future touch");
  step(engine, 30, 70);
  assert(sawTouch(), "the future touch survives compaction and reaches its first eligible step");
}

for (const lease of [0, 2]) {
  const engine = make();
  engine.input_pointer_at(25, 0, 1, 30);
  engine.input_key_at(0, 1, 30);
  step(engine, 20, 20, lease);
  engine.input_action(1);
  step(engine, 80, 100);
  assert.equal(engine.input_status() & 1, 0, "suspended touch must not reappear on resume");
  assert(coast(engine), "suspended key must not reappear on resume");
}

for (const latestHeld of [false, true]) {
  const engine = make();
  engine.input_action(1);
  engine.input_key_at(0, Number(latestHeld), 599);
  engine.input_key_at(0, Number(!latestHeld), 598);
  step(engine, 1000, 1000);
  assert.equal(coast(engine), !latestHeld, "a capped frame must sample the latest expired key even when events arrived out of order");
}
console.log("Integrated WOSY receiver: timestamp causality, FIFO keyboard and stick pairs, suspension, and capped-frame sampling passed.");
