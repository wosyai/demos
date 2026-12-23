import assert from 'node:assert/strict';
import {createHash} from 'node:crypto';
import {readFileSync} from 'node:fs';
import {generateRelayWreck} from './relay-wreck-geometry.mjs';

const [artifact] = process.argv.slice(2);
if (process.argv.length !== 3) throw Error('Usage: node verify-relay-wreck-geometry.mjs MODEL_WASM');
const archive = readFileSync(new URL('../assets/relay-debris.mesh', import.meta.url));
const catalog = JSON.parse(readFileSync(new URL('./browser-assets.json', import.meta.url), 'utf8'));
const digest = bytes => createHash('sha256').update(bytes).digest('hex');
assert.equal(digest(archive), catalog.sha256['relay-debris.mesh']);
assert.equal(archive.readInt32LE(12), 1, 'first archive record must be the relay wreck');

const wasm = readFileSync(artifact);
const {vertices, count} = await generateRelayWreck(wasm);
assert.equal(count, archive.readInt32LE(16));
assert.equal(count, archive.readInt32LE(20));
const floats = Buffer.alloc(vertices.length * 4);
for (let i = 0; i < vertices.length; i++) floats.writeFloatLE(vertices[i], i * 4);
assert.ok(floats.equals(archive.subarray(28, 28 + floats.length)), 'relay vertex bytes differ');
for (let i = 0; i < count; i++) assert.equal(archive.readUInt16LE(28 + floats.length + 2*i), i);
console.log(`PASS relay wreck: ${count} vertices, ${floats.length} identical attribute bytes, ${count} sequential indices; wasm ${digest(wasm)}`);
