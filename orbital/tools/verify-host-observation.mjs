import './fixtures/browser-shader-fetch.mjs';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {createControlInkTransport} from '../web/browser-boundary.mjs';
import {createVisorArtTransport} from './fixtures/visor-art-host.mjs';
const bytes=readFileSync(process.env.ORBITAL_MENU_WASM??new URL('../components/menu_presentation/.wosy/artifacts/menu/dev/main/main',import.meta.url));
let w;
const wire=createControlInkTransport();
w=(await WebAssembly.instantiate(bytes,{
 ...wire.imports,...createVisorArtTransport(()=>w).imports,
 native_document:{text(){},has_attribute(){return 1;},erase_attribute(){},set_attribute(){},hidden(){},disabled(){},aria(){},class_toggle(){},focus_matches(){return 0;},stage_text(){},stage_integer(){},present_text(){},select_node(){}},menu_view:{text(){},integer(){}},menu_layout_view:{rect(){}},
 telemetry_view:{text(){},integer(){},fuel_ratio(){}}
})).instance.exports;
w._start();

function menu(payload,knobs=[0,0,0,0,0,0]){
 assert.equal(w.menu_ink_receipt(0,1,0,390,844),2);
 return wire.observe([payload],w.menu_observe,Float32Array.from(knobs));
}
const object1={x:undefined,y:NaN,z:[,Infinity,-0,3,'Σ']};
const object2={y:null,z:[undefined,null,0,3,'Σ']};
const reordered={z:object2.z,y:null};
assert.equal(menu(object1),2);w.menu_observed();
assert.equal(JSON.stringify(object1),JSON.stringify(object2));
assert.equal(menu(object2),0);
const moved=[.3,0,0,0,0,0];
assert.equal(menu(object2,moved),1);
assert.equal(menu(object2,moved),0);
assert.notEqual(JSON.stringify(object2),JSON.stringify(reordered));
assert.equal(menu(reordered,moved),2);
assert.equal(menu(object2,moved),0,'unpublished draw never becomes the committed identity');
assert.equal(w.menu_ink_receipt(0,0,0,390,844),1);
assert.equal(menu(object2,moved),2);w.menu_observed();
assert.equal(menu(object2,moved),0);
for(const nonfinite of [NaN,Infinity,-Infinity]){
 assert.equal(menu({x:nonfinite}),2);w.menu_observed();
 assert.equal(menu({x:null}),0,'nonfinite authored observations canonicalize to JSON null');
 assert.equal(w.menu_ink_receipt(0,0,0,390,844),1);
}
assert.equal(menu(object2,[NaN,0,0,0,0,0]),2);w.menu_observed();
assert.equal(menu(object2,[NaN,0,0,0,0,0]),1,'raw Float32 NaN still differs even from itself');
assert.equal(menu(object2,[Infinity,0,0,0,0,0]),1);
assert.equal(menu(object2,[Infinity,0,0,0,0,0]),0,'raw identical infinities retain their native equality');

const boot=x=>wire.observe([x],w.visor_boot_observe);
assert.equal(boot(object1),0);assert.equal(boot(object2),0);
w.visor_boot_observed();assert.equal(boot(object1),1);
assert.equal(boot(reordered),0);assert.equal(boot(object2),1);

const snapshot=Array(23).fill(null);
snapshot[4]='Kestrel';snapshot[12]=object1;snapshot[18]={width:390,height:844};
const visor=()=>wire.observe(snapshot,()=>w.visor_observe(1,2048,0));
assert.ok(visor()&8);assert.equal(visor()&15,0);
snapshot[12]=object2;assert.equal(visor()&15,0);
snapshot[12]=reordered;assert.equal(visor()&15,10,'only status changes, not route or alert');
snapshot[18]={width:391,height:844};assert.equal(visor()&15,8,'move without repaint');
