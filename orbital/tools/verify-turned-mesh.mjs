import fs from 'node:fs';import assert from 'node:assert/strict';
import {initCartridgeArt} from './fixtures/cartridge-mesh-before.mjs';
import {createPowerModuleArt} from './fixtures/power-mesh-before.mjs';
const uploads=[];const gl=new Proxy({bufferData(_t,d){uploads.push(d)}},{get:(x,k)=>x[k]??(()=>0)});
const p=()=>({p:1});initCartridgeArt(gl,p,'');createPowerModuleArt(gl,p,'');
let out=[];const inst=(await WebAssembly.instantiate(fs.readFileSync(process.env.TURNED_MESH_WASM??new URL('../components/turned_mesh/.wosy/artifacts/app/dev/main/main',import.meta.url)),{scene:{power_part:()=>0},mesh:{power(){},turn(){},vertex:(...values)=>out.push(...values)}})).instance.exports;
inst.__original_main();
for(const [id,stride] of [[1,10],[2,6]]){
 out=[];const count=inst.mesh_model(id);const actual=new Float32Array(id===1?out:out.flatMap((v,i)=>i%10<6?[v]:[]));
 const expected=uploads[id-1];assert.equal(actual.length,expected.length);assert.equal(count*stride,actual.length);
 const ab=new Uint32Array(actual.buffer),eb=new Uint32Array(expected.buffer);
 for(let i=0;i<ab.length;i++)if(ab[i]!==eb[i])throw Error(JSON.stringify({id,i,act:actual[i],exp:expected[i],ab:ab[i],eb:eb[i]}));
 console.log('PASS exact bits',id,count,stride);
}
