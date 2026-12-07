import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {nativeDocument,nativeNumericRecord} from '../web/browser-boundary.mjs';

const classNames=new Map(), styles=new Map();
const nodes={
 'wosy-application':{classList:{toggle:(name,enable)=>classNames.set(name,enable)}},
 'systems':{textContent:''},
 'drift-vector':{style:{getPropertyValue:key=>styles.get(key),setProperty:(key,value)=>styles.set(key,value)}}
};
const dom=nativeDocument({documentElement:{},getElementById:id=>nodes[id]});
const labels=new Map(), decoder=new TextDecoder('utf-8',{fatal:true});
const measures=nativeNumericRecord("native_measurement_record"),poses=nativeNumericRecord("native_pose_record");
let published;
const {instance}=await WebAssembly.instantiate(readFileSync(process.argv[2]??
 new URL('../components/flight_hud/.wosy/artifacts/menu/dev/main/main',import.meta.url)),{
 ...dom.imports,...measures.imports,...poses.imports,native_status_receipt:{publish:(...args)=>{published=args;}},flight_view:{text(slot,p,n){
  labels.set(slot,(labels.get(slot)??'')+decoder.decode(new Uint8Array(instance.exports.memory.buffer,p,n)));
 }}
});
const w=instance.exports;
dom.attach(w.memory);
w._start();
for(const lost of [0,1,0])for(const flags of [0,8,167]){
 labels.clear();
 assert.equal(w.flight_packet(0,0,1,0,0,0,0,0,flags,0,0,1,1,0,lost),flags);
 assert.equal(nodes.systems.textContent,lost?'SIGNAL LOST':'SYSTEMS ONLINE');
 assert.equal(labels.get(7),nodes.systems.textContent);
 const expected=[4,0,1,3,6].map(slot=>labels.get(slot)??'');
 labels.clear();
 assert.equal(w.flight_visor_packet(0,0,1,0,0,0,0,0,flags,0,0,1,1,0,lost),flags);
 assert.deepEqual(expected.map((_,slot)=>labels.get(slot)??''),expected);
 assert.ok([...labels.keys()].every(slot=>slot<5));
 assert.equal(nodes.systems.textContent,lost?'SIGNAL LOST':'SYSTEMS ONLINE');
 const direct=[...labels];
 const frame=new Float32Array(38),record=new Float64Array(23);
 record[1]=-.75;record[2]=.42;record[4]=lost;record[7]=0;record[8]=1;record[16]=1;record[22]=flags;
 labels.clear();
 measures.withRecord(record,()=>poses.withRecord(frame,w.flight_native_observe,1,1,0));
 assert.deepEqual([...labels],direct);
 const display=published[1];
 assert.deepEqual(published,[flags,display,display&1,(flags>>6)&1,(flags>>5)&1,.42,-.75]);
 for(const [drift,angle] of [[.6,-.5],[0,0],[1,1.2]]){
  w.flight_document_display(display,flags,drift,angle);
  assert.equal(classNames.get('signal-lost'),Boolean(lost));
  assert.equal(classNames.get('console-hud'),Boolean(flags&8));
  assert.equal(styles.get('opacity'),String(drift));
  assert.equal(nodes['drift-vector'].style.transform,`rotate(${angle}rad)`);
 }
}
console.log('PASS flight HUD native document operations across 27 rendering packets');
let receipts=0;
for(let message=-1;message<=65;message++)for(const coarse of [0,1])
for(const intent of [0,1,2,3])for(const lost of [0,1]){
 const args=[message,0,1,0,0,1,0,0,175,intent,0,coarse,2,1,lost];
 labels.clear();const status=w.flight_packet(...args),system=nodes.systems.textContent;
 const expected=[4,0,1,3,6].map(slot=>labels.get(slot)??"");
 labels.clear();assert.equal(w.flight_visor_packet(...args),status);
 assert.deepEqual(expected.map((_,slot)=>labels.get(slot)??""),expected);
 assert.equal(nodes.systems.textContent,system);
 assert.ok([...labels.keys()].every(slot=>slot>=0&&slot<5));
 receipts++;
}
console.log('PASS canonical visor receipt in',receipts,'message, input, gesture and signal conditions');
