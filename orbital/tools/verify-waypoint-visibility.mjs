import './fixtures/browser-shader-fetch.mjs';
import {createVisorArtTransport} from './fixtures/visor-art-host.mjs';
import {createControlInkTransport} from '../web/browser-boundary.mjs';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {createHologramLayout} from '../web/browser-boundary.mjs';
let policy;
const hud=createHologramLayout(()=>policy);
policy=(await WebAssembly.instantiate(readFileSync(process.env.ORBITAL_MENU_WASM??new URL('../components/menu_presentation/.wosy/artifacts/menu/dev/main/main',import.meta.url)),{
 ...createControlInkTransport().imports,...createVisorArtTransport(()=>policy).imports,native_document:{text(){},has_attribute(){return 1;},erase_attribute(){},set_attribute(){},hidden(){},disabled(){},aria(){},class_toggle(){},focus_matches(){return 0;},stage_text(){},stage_integer(){},present_text(){},select_node(){}},menu_view:{text(){},integer(){}},menu_layout_view:hud.view,telemetry_view:{text(){},integer(){},fuel_ratio(){}}
})).instance.exports;
policy._start();
const sizes=[[260,250],[320,420],[390,844],[430,932],[718,390],[1366,768],[1920,1080]];
const insets=[{}, {top:36,left:15,right:12,bottom:27}];
const over=(a,b)=>a[0]<b[0]+b[2]&&a[0]+a[2]>b[0]&&a[1]<b[1]+b[3]&&a[1]+a[3]>b[1];
let ready=0,cross=0;
for(const [width,height] of sizes)for(const safe of insets)for(const held of [0,1])for(const course of [false,true]){
 const view=hud.visor(width,height,width<600,safe,course,held);
 for(const edge of [1,2,3,4])for(const x of [-5,-.86,-.43,0,.33,.86,5])for(const y of [-5,-.86,-.33,0,.44,.86,5]){
  const dot=hud.waypoint(view,{edge,x,y});
  assert(dot[0]>=9&&dot[1]>=9&&dot[0]+dot[2]<=width-9&&dot[1]+dot[3]<=height-9);
  assert.equal(dot[2],34);assert.equal(dot[3],34);
  if(over(dot,view.route)||over(dot,view.status))cross++;
  ready++;
 }
 assert.deepEqual(hud.waypoint(view,{edge:0,x:.2,y:-.1}),[.2*width*.5+width*.5-13,.1*height*.5+height*.5-13,26,26]);
}
assert.equal(cross,0);
const vista=hud.visor(390,844,true,{},false,0);
const rawX=(2*876/390)-1,rawY=1-(2*(-288)/844);
const shot=hud.waypoint(vista,{edge:1,x:.86,y:.86*rawY/rawX});
assert(shot[0]>390*.85&&shot[0]+34<=390-9&&shot[1]>=9&&shot[1]<=844-43);
assert(!over(shot,vista.route)&&!over(shot,vista.status));
console.log('PASS',ready,'direction cues fully on screen, none occluded by text panes; exact CSS (876,-288) right edge repro',shot);
