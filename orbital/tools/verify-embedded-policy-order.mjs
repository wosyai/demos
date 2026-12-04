import {readFileSync} from "node:fs";import assert from "node:assert/strict";
const [host,pointerPath,warningPath]=process.argv.slice(2),t=readFileSync(host,"utf8");
const endpoint=t.match(/const endpoint=\[([^]*?)\];/);
const block=t.match(/const \[([^\]]+)\]=await Promise\.all\(\[\.\.\.endpoint\.map\(fetchAsset\),/);
const labels=block[1].split(","),paths=[...endpoint[1].matchAll(/"([^"]+)"/g)].map(a=>a[1]);assert.equal(labels.length,paths.length);
const mapped=Object.fromEntries(labels.map((v,i)=>[v,paths[i]]));
assert(/pointer(-intent)?\./.test(mapped.pointerResponse));assert(/(network-)?warning\./.test(mapped.warningResponse));
const mod=n=>new Set(WebAssembly.Module.imports(new WebAssembly.Module(readFileSync(n))).map(x=>x.module));
assert(mod(pointerPath).has("pointer_view"));assert(mod(warningPath).has("warning_scene"));console.log("PASS actual pointer and warning response identities and WASM ABI");
