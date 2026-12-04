import {readFileSync} from 'node:fs';
import assert from 'node:assert/strict';
const [oldPath,newPath,casesPath]=process.argv.slice(2);
function load(path){
 const module=new WebAssembly.Module(readFileSync(path));let e,text='',catalog='';
 const decoder=new TextDecoder(),decode=(p,n)=>decoder.decode(new Uint8Array(e.memory.buffer,p,n));
 const imports={mission_view:{
  mission_copy(p,n){catalog+=decode(p,n)},mission_metric_text(p,n,offset){text+=decode(p+offset,n)},mission_metric_integer(n){text+=String(n)}
 }};
 for(const {module:owner,name} of WebAssembly.Module.imports(module))(imports[owner]??={})[name]??=()=>0;
 e=new WebAssembly.Instance(module,imports).exports;
 e._start();e.mission_hud_copy();
 return {catalog, render(id,x,y){text='';return [e.mission_metrics_render(id,x,y),text]},
  line(field,id,direction,x,y){text='';e.mission_hud_line(field,id,direction,x,y);return text;},
  touch(packet){text='';e.mission_hud_touch_label(packet);return text;}};

}
const a=load(oldPath),b=load(newPath),cases=Object.entries(JSON.parse(readFileSync(casesPath,'utf8')));
assert.equal(b.catalog,a.catalog,'accessible UTF-8 catalog byte identity');
function next(value,direction){
 const d=new DataView(new ArrayBuffer(8));d.setFloat64(0,value);d.setBigUint64(0,d.getBigUint64(0)+BigInt(direction));
 return d.getFloat64(0);
}
const values=[0,-0,5e-324,-5e-324,.125,.145,.155,.945,.9500000000000001,1.005,1.015,-1.005,-1.015,99999,1e12,-1e12];
for(const scale of [1,10,100])for(let n=0;n<160;n++){
 const x=(n+.5)/scale;
 for(const y of [next(x,-1),x,next(x,1)])values.push(y,-y);
}
let seed=0x67ca125;
for(let i=0;i<5000;i++){
 seed=Math.imul(seed,1664525)+1013904223|0;
 values.push(seed/0x100000000*(i%4===0?1e11:i%4===1?1e6:i%4===2?50:.1));
}
let matches=0;
for(const [id,msg] of cases)for(let i=0;i<values.length;i++){
 const x=values[i],y=values[(i*153+3)%values.length],expected=msg.replace(/\{([01]):([012])\}/g,(_,k,d)=>[x,y][k].toFixed(+d));
 const [accepted,s]=b.render(+id,x,y);assert.equal(accepted,1);assert.equal(s,expected);matches++;
}
for(const id of [2,-1])assert.deepEqual(b.render(id,1,2),[0,'']);
for(const x of [NaN,Infinity,-Infinity,1e14])assert.equal(b.render(80,x,0)[1], 'Cooling station · — m');
const captions=a.catalog.split('\n');
const original=(id,x,y)=>{const [dynamic,txt]=a.render(id,x,y);return dynamic?txt:(captions[id]??'');};
for(const id of [-1,...captions.keys(),captions.length]){
 for(const [x,y] of [[33.4,.125],[NaN,Infinity],[-.001,-1.005]]){
  assert.equal(b.line(0,id,0,x,y),original(id,x,y));
  for(const direction of [0,240,241,242,243,244,245]){
   assert.equal(b.line(4,id,direction,x,y),[original(direction,x,y),original(id,x,y)].filter(Boolean).join(' · '));
  }
 }
}
assert.equal(b.touch(7|(7<<8)),'Lock cartridge');
assert.equal(b.touch(5|(11<<8)),'Keep holding');
assert.equal(b.touch(0),'');
console.log(JSON.stringify({catalogBytes:Buffer.byteLength(b.catalog),matches,nonfiniteSafe:true}));
