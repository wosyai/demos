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
const strings=[], pose=[];
const values=[.25,.4,1,.5,12.34],decoder=new TextDecoder('utf-8',{fatal:true});
let cause=0, wasm;
const bytes=readFileSync(process.argv[2]??new URL('../.wosy/artifacts/visor_warning/dev/main/main',import.meta.url));
const {instance}=await WebAssembly.instantiate(bytes,{
 ...dom.imports,
 warning_scene:{visor_alert:()=>cause,visor_alert_value:i=>values[i]},
 warning_view:{
  text:(i,p,n)=>strings[i]=(strings[i]??'')+decoder.decode(new Uint8Array(wasm.memory.buffer,p,n)),
  number:(i,n)=>strings[i]=(strings[i]??'')+String(n),
  pose:(...v)=>pose.splice(0,pose.length,...v),
 },
});
wasm=instance.exports;dom.attach(wasm.memory);wasm._start();
for(const kind of [0,1,2,3,4])for(const active of [0,1])for(const objective of [0,17]){
 cause=kind;
 const args=[active,1,1,1,1,1,600,objective];
 const visible=active&&kind&&!(kind===1&&objective===17);
 strings.length=0;pose.length=0;
 assert.equal(dom.renderText(wasm.warning_document_packet,...args,20,40,800),visible?kind:0);
 assert.equal(panel.hidden,!visible);
 assert.equal(panel.hasAttribute('aria-hidden'),!visible);
 if(visible){
  assert.equal(label.textContent,strings[0]);
  assert.equal(accessibility.textContent,strings[1]);
  assert.equal(icon.textContent,strings[2]);
  assert.equal(panel.styles.get('left'),String(20+800*pose[0])+'px');
  assert.equal(panel.styles.get('top'),String(40+600*pose[1])+'px');
  assert.equal(icon.style.transform,'rotate('+pose[4]+'deg)');
  assert.equal(label.textContent,kind===1?'Relay dish missing':'Relay impact · 12.3 s');
 }
}
console.log('PASS warning DOM visibility, position, text and native attributes across 20 state combinations');
