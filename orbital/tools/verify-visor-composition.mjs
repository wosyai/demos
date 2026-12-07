import './fixtures/browser-shader-fetch.mjs';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {createControlInkTransport} from '../web/browser-boundary.mjs';
import {createHologramLayout} from '../web/browser-boundary.mjs';
import {createVisorArtTransport} from './fixtures/visor-art-host.mjs';

let w;
const art=createVisorArtTransport(()=>w),layout=createHologramLayout(()=>w);
const bytes=readFileSync(process.env.ORBITAL_MENU_WASM??new URL('../components/menu_presentation/.wosy/artifacts/menu/dev/main/main',import.meta.url));
w=(await WebAssembly.instantiate(bytes,{...art.imports,...createControlInkTransport().imports,menu_layout_view:layout.view,
 native_document:{text(){},has_attribute(){return 1;},erase_attribute(){},set_attribute(){},hidden(){},disabled(){},aria(){},class_toggle(){},focus_matches(){return 0;},stage_text(){},stage_integer(){},present_text(){},select_node(){}},menu_view:{text(){},integer(){}},telemetry_view:{text(){},integer(){},fuel_ratio(){}}
})).instance.exports;
w._start();
const atlas=[[0,0,512,224],[0,224,512,124],[0,352,512,90]];
for(const [i,[x,y,width,height]] of atlas.entries()){
 assert.deepEqual(art.atlas(i),atlas[i]);
 assert.deepEqual(art.uv(i),[(x+.7)/512,(y+.7)/448,(x+width-.7)/512,(y+height-.7)/448]);
}
const hide=[-1024,-1024,1,1,0],clamp=(v,l,r)=>Math.max(l,Math.min(r,v));
const phases=[8,0,Math.PI,Math.PI/2,-Math.PI/2];
let n=0;
for(const [width,height] of [[260,250],[390,844],[430,932],[718,390],[768,1024],[1366,768],[1920,1080]])
 for(const safe of [{},{left:15,right:12,top:36,bottom:27}])
  for(const mask of [0,1,2,3,4,5,6,7])
   for(const edge of [0,1,2,3,4,5])
    for(const [x,y,angle] of [[0,0,0],[-2,1.1,122],[.3,-.5,-84],[1,-1,179]]){
     const d=layout.visor(width,height,width<650,safe,Boolean(mask&2),mask&1);
     const r={marker:{on:!!(mask&1),x,y,aim:edge===1}, target:{on:!!(mask&2),x,y,edge}, warning:mask&4?{x,y,angle}:null};
     const rows=[];
     art.compose(d,r,(x,y,w,h,p,i)=>{assert.equal(rows[i],undefined);rows[i]=[x,y,w,h,p];});
     const px=n=>clamp(x,-.9,.9)*width*.5+width*.5-n*.5;
     const py=n=>-clamp(y,-.86,.86)*height*.5+height*.5-n*.5;
     const alert=[clamp(px(0)-d.alertW*.5,8,width-d.alertW-8),clamp(py(0)-d.alertH-19,d.route[1]+d.route[3]+4,height-146),d.alertW,d.alertH,0];
     const expected=[[...d.route,0],[...d.status,0],r.warning?alert:hide,
      r.marker.on?[px(21),py(21),21,21,r.marker.aim?2:0]:hide,
      r.target.on?[...layout.waypoint(d,r.target),phases[edge]??8]:hide,
      r.warning?[px(27),py(27),27,27,angle*Math.PI/180]:hide];
     assert.deepEqual(rows,expected);
     const packed=art.packedCompose(d,r);
     assert.deepEqual(packed.zones,Float32Array.from(expected.flatMap(row=>row.slice(0,4))));
     assert.deepEqual(packed.motion,Float32Array.from(expected.map(row=>row[4])));
     assert.deepEqual(packed.coords,Float32Array.from([...atlas.flatMap((_,i)=>art.uv(i)),...Array(12).fill(0)]));
     n++;
    }
console.log('PASS',n,'six-zone layouts and three exact normalized atlas rectangles');
