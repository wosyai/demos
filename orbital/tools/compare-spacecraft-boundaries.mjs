// Paired offline component test. The historical engine is an input to both
// sides, not an engine built by this test. No DOM, GPU or frame is exercised.
// Extract the four historical inputs from wosyai/demos-preview at
// 0a2b73b1dd077c9532a678b3a86debe7a8cd4490, under orbital/:
// browser-boundary.a66fd76c87520561.mjs, engine.45f45adc387f1518.wasm,
// spacecraft.2bcdb569a7cc1dc6.wasm, spacecraft-art.c6b70e46ab44b4ed.mesh.
// Build menu in orbital/components/spacecraft and pass its emitted module
// as the fifth argument. A historical ship in that slot should fail to link.
import assert from 'node:assert/strict';
import {createHash} from 'node:crypto';
import {readFileSync} from 'node:fs';
import {pathToFileURL} from 'node:url';
import {bindSpacecraftArt,nativeWasmInterlinks} from '../web/browser-boundary.mjs';

const [oldBoundary,engineFile,oldShipFile,artFile,newShipFile]=process.argv.slice(2);
if (!newShipFile) throw Error('Expected: historical-boundary.mjs engine.wasm historical-spacecraft.wasm spacecraft-art.mesh candidate-spacecraft.wasm');
const sha=b=>createHash('sha256').update(b).digest('hex');
function pinned(file,hash){
  const b=readFileSync(file);
  assert.equal(sha(b),hash,file);
  return b;
}
// Immutable artifacts from the original preview, not replacement providers.
pinned(oldBoundary,'a66fd76c87520561560953a43ef7128015bcf171d5e4ea8841112cdfb9125062');
const historical=await import(pathToFileURL(oldBoundary));
const engineBytes=pinned(engineFile,'45f45adc387f1518f55908b25edc1ee4e21e6bf76595ac6817f89f23f7362c06');
const oldShip=pinned(oldShipFile,'2bcdb569a7cc1dc634e939c50ceb471a66b312e38f6d27d1b4769a38a8664cfd');
const art=pinned(artFile,'c6b70e46ab44b4ed007da4de84d34e938c5b30ab9b295a2dd02df994cec7b033');
const newShip=readFileSync(newShipFile);
const asset=art.buffer.slice(art.byteOffset,art.byteOffset+art.byteLength);
const engineModule=new WebAssembly.Module(engineBytes);
function scene(){
  let engine,hull,indices;
  // These are output-only browser ports in this engine. Only the hull
  // upload is an input to the spacecraft. Unknown imports fail to link.
  const orbital={};
  for(const port of ['hands','avatar_rig','material_art','sky_art','hud_view','render_budget','earth_tiles','entry_shell','entry_visual','visual','frame'])
    orbital[port]=()=>{};
  orbital.indexed=(p,n,q,m,k)=>{
    if(k!==7)return;
    hull=new Float32Array(engine.memory.buffer,p,n).slice();
    indices=new Uint16Array(engine.memory.buffer,q,m).slice();
  };
  engine=new WebAssembly.Instance(engineModule,{orbital,wasi_snapshot_preview1:{proc_exit:n=>{throw Error('Station exited: '+n);}}}).exports;
  engine._start();engine.select_deck(1);engine.tick(0,0,0,0);
  assert(hull?.length && indices?.length,'no hull geometry was uploaded');
  return {engine,hull,indices};
}
const bytes=a=>Buffer.from(a.buffer,a.byteOffset,a.byteLength);
const a=scene(),b=scene();
assert(bytes(a.hull).equals(bytes(b.hull)) && bytes(a.indices).equals(bytes(b.indices)));
const old=await historical.bindSpacecraftArt(a.engine,oldShip,asset);
const module=new WebAssembly.Module(newShip);
const links=nativeWasmInterlinks(module,[['ship_scene',17]],new Map([[17,b.engine]]));
const candidate=await bindSpacecraftArt(module,links,asset);
const before=old.assemble(a.hull,a.indices),after=candidate.assemble(b.hull,b.indices);
for(const key of ['vertices','elements']){
  assert(before[key].length>0 && bytes(before[key]).equals(bytes(after[key])),key+' differs');
}
assert.equal(before.ranges.length,3);
let views=0,visible=0,hidden=0;
for(const [i,range] of before.ranges.entries()){
  const values=Array.from({length:8},(_,lane)=>candidate.inspectRangeValue(i,lane));
  assert.deepEqual(values,[range.start,range.count,...range.bounds.flat()]);
  const center=range.bounds[0].map((v,k)=>(v+range.bounds[1][k])/2);
  for(const side of [-1,1])for(const width of [390,1280])for(let step=0;step<128;step++){
    const t=step*Math.PI/64,p=.5*Math.sin(t),r=.3*Math.cos(t);
    const cam={eye:[center[0]+7*Math.sin(t),center[1]+2*Math.cos(t),center[2]+side*7],
      basis:[Math.cos(t),Math.sin(t),Math.cos(p),Math.sin(p)],optics:[844/width,1],roll:[Math.cos(r),Math.sin(r)]};
    const expected=old.visible(before.ranges,cam).filter(row=>row.count>0).map(row=>[row.count,row.start]);
    const draws=[];candidate.drawRanges(cam,(count,start)=>draws.push([count,start]));
    assert.deepEqual(draws,expected);
    for(const exterior of [0,1]) for(const changed of [0,1])
      assert.equal(candidate.rackRedraw(exterior,changed,cam),old.rackRedraw(exterior,changed,cam));
    if(expected.length) visible++; else hidden++;
    views++;
  }
}
assert(visible && hidden,'expected visible and culled frames');
console.log(JSON.stringify({candidate:sha(newShip),vertexBytes:after.vertices.byteLength,indexBytes:after.elements.byteLength,ranges:before.ranges.length,views,visible,hidden}));
