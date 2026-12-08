import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {nativeDocument} from '../web/browser-boundary.mjs';

const makeNode=()=>{
 const styles=new Map(), attributes=new Map();
 return {styles,attributes,textContent:'',
  style:{getPropertyValue:key=>styles.get(key),setProperty:(key,value)=>styles.set(key,value)},
  setAttribute:(key,value)=>attributes.set(key,value),
  removeAttribute:key=>attributes.delete(key),
  hasAttribute:key=>attributes.has(key)};
};
const panel=makeNode(),label=makeNode(),accessibility=makeNode(),icon=makeNode();
const document={documentElement:{},getElementById:id=>({
 'network-visor':panel,'network-visor-icon':icon,'network-visor-label':label,'network-visor-accessibility':accessibility,
})[id]};
const dom=nativeDocument(document);
const pose=[];
const values=[.25,.4,1,.5,12.34];
let cause=0, objectiveReceipt=0, wasm;
const bytes=readFileSync(process.argv[2]??new URL('../.wosy/artifacts/visor_warning/dev/main/main',import.meta.url));
const {instance}=await WebAssembly.instantiate(bytes,{
 ...dom.imports,
 warning_scene:{visor_alert:()=>cause,visor_alert_value:i=>values[i]},
 warning_mission:{mission_display_value(lane){assert.equal(lane,0);return objectiveReceipt;}},
 warning_view:{ink:(...v)=>pose.splice(0,pose.length,...v)},
});
wasm=instance.exports;dom.attach(wasm.memory);wasm._start();
for(const kind of [0,1,2,3,4])for(const active of [0,1])for(const objective of [0,17]){
 cause=kind;objectiveReceipt=objective;
 const args=[active,1,1,1,1,1,600,objective];
 const visible=active&&kind&&!(kind===1&&objective===17);
 pose.length=0;
 const snapshot=dom.renderText(()=>{
  const result=wasm.warning_observe_view(...args.slice(0,-1),20,40,800);
  return {result,text:result?dom.stagedText(pose[0]):null};
 });
 assert.equal(snapshot.result,visible?kind:0);
 assert.equal(pose.length,visible?4:0);
 assert.equal(panel.hidden,!visible);
 assert.equal(panel.hasAttribute('aria-hidden'),!visible);
 if(visible){
  assert.equal(label.textContent,snapshot.text);
  const [x,y,dx,dy]=values,angle=Math.atan2(-dy,dx)*180/Math.PI;
  const worldX=kind===1?.5:.5+.44*x, worldY=kind===1?.5:.5-.42*y-(kind===2?Math.min(600*.058,48)/600:0);
  assert.equal(panel.styles.get('left'),String(20+800*worldX)+'px');
  assert.equal(panel.styles.get('top'),String(40+600*worldY)+'px');
  assert(Math.abs(pose[1]-(kind===1?0:.88*x))<1e-12);
  assert(Math.abs(pose[2]-(kind===1?0:.84*y))<1e-12);
  assert(Math.abs(pose[3]-(kind===1?0:angle))<1e-10);
  assert.equal(icon.style.transform,'rotate('+pose[3]+'deg)');
  assert.equal(label.textContent,kind===1?'Relay dish missing':'Relay impact · 12.3 s');
  assert.equal(accessibility.textContent,kind===1?'Relay dish missing':'Relay impact · 12.3 s · '+(kind===4?'behind you':'right and above'));
  assert.equal(icon.textContent,kind===1?'⚒':'➜');
 }
}
console.log('PASS warning DOM visibility, position, text and native attributes across 20 state combinations');
