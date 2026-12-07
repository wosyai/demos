import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindSpacecraftArt,nativeWasmInterlinks} from '../web/browser-boundary.mjs';
const [enginePath,shipPath,artPath]=process.argv.slice(2);
const raw=readFileSync(artPath), asset=raw.buffer.slice(raw.byteOffset,raw.byteOffset+raw.byteLength);
const engineModule=new WebAssembly.Module(readFileSync(enginePath)),imports={};
let engine,verts,indices;
for(const {module,name} of WebAssembly.Module.imports(engineModule)){
 (imports[module]??={})[name]=name==='indexed'?(p,n,q,m,k)=>{
  if(k===7){verts=new Float32Array(engine.memory.buffer,p,n).slice();indices=new Uint16Array(engine.memory.buffer,q,m).slice();}
 }:()=>0;
}
engine=new WebAssembly.Instance(engineModule,imports).exports;
engine._start();engine.select_deck(1);engine.tick(0,0,0,0);
const module=new WebAssembly.Module(readFileSync(shipPath));
const links=nativeWasmInterlinks(module,[["ship_scene",17]],new Map([[17,engine]]));
const art=await bindSpacecraftArt(module,links,asset);
const camera=(eye,sign=1,optics=[1.2,1])=>({eye,basis:[sign,0,1,0],optics,roll:[1,0]});
const cooling=camera([44,18,-30]), relay=camera([-35.6,-20.6,-37.5]), power=camera([-10,39,37]);
assert.equal(art.rackRedraw(1,1,cooling),false,'no authored assembly yet');
const before=[];
art.drawRanges(cooling,(...r)=>before.push(r));
assert.deepEqual(before,[],"no geometry range exists before assembly");
art.assemble(verts,indices);
const coolingRange=[art.inspectRangeValue(0,1),art.inspectRangeValue(0,0)];
assert(coolingRange[0]>0);
assert.equal(art.inspectRangeValue(-1,1),0);
assert.equal(art.inspectRangeValue(3,1),0);
for(const view of [cooling,relay,power]){
 assert.equal(art.rackRedraw(1,1,view),true);
 assert.equal(art.rackRedraw(0,1,view),false,'inside station');
 assert.equal(art.rackRedraw(1,0,view),false,'no changed LED state');
 assert.equal(art.rackRedraw(1,1,camera(view.eye,-1,[6,6])),false,'looking away');
}
// A narrow camera sees Cooling's upper panel, but no authored rack face.
const radiatorOnly=camera([43.14,22.2,-32],1,[12,12]);
const draws=[];art.drawRanges(radiatorOnly,(count,start)=>draws.push([count,start]));
assert(draws.some(([count,start])=>count===coolingRange[0]&&start===coolingRange[1]));
assert.throws(()=>art.assemble(verts,new Uint16Array(0)),/assembly receipt/);
const after=[];
art.drawRanges(radiatorOnly,(...r)=>after.push(r));
assert.deepEqual(after,draws,"a failed assembly must not replace submitted range metadata");
assert.equal(art.rackRedraw(1,1,radiatorOnly),false,'visible ordinary hull does not redraw a hidden rack');
console.log('PASS WOSY rack-only redraw with real asset assembly: 3 on-screen racks, inactive/exterior vetoes, reversed views, and radiator-only framing');
