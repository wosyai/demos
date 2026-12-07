import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindRelayParts} from './fixtures/component-interlink.mjs';
const bytes=readFileSync(process.env.RELAY_PARTS_WASM??new URL('../.wosy/artifacts/relay_parts/dev/main/main',import.meta.url));
const module=await WebAssembly.compile(bytes);
const shell=Object.fromEntries(WebAssembly.Module.imports(module).filter(x=>x.module==='relay_parts_scene').map(x=>[x.name,()=>0]));
const backoff=t=>t+60000;
let scores=Array(9).fill(1);
const request=(mask,active)=>{
 if(active>=2)return -1;
 let best=-1;
 for(let i=0;i<9;i++)if(mask&(1<<i))if(best<0||scores[i]>scores[best])best=i;
 return best;
};
const stock=process.env.ORBITAL_TEST_WASM?new WebAssembly.Module(readFileSync(process.env.ORBITAL_TEST_WASM)):null;
let run,tileRows;
const m={};
for(const item of stock?WebAssembly.Module.imports(stock):[]){
 (m[item.module]??={})[item.name]=item.name==='earth_tiles'?(p,n)=>{tileRows=new Float64Array(run.memory.buffer,p,n).slice();}:()=>0;
}
if(stock){run=new WebAssembly.Instance(stock,m).exports;run._start();run.select_deck(1);run.tick(0,0,0,0);}
let actualConfig={...shell,globe_request:request,globe_retry:backoff};
async function compare(config,chooser,retry,nextDesired){
 const p=(await bindRelayParts(config,bytes)).earth;
 const loaded=new Int32Array(9).fill(-1),waiting=new Map(),cooldown=new Map(),desired=new Int32Array(9).fill(-1);
 let tick=0,ready=0,moves=0,changes=0,failed=0,obsolete=0,setCount=0;
 assert.equal(p.update(new Float64Array([0.375]),false),0.375);
 assert.equal(p.next(0),null,'a retained angle alone must not request residency');
 const set=list=>{desired.set(list);assert.equal(p.update(Float64Array.from([0.625,...list]),true),0.625);setCount++;};
 const expected=()=>{
  let mask=0;for(const [i,id] of desired.entries())if(id>=0&&id!==loaded[i]&&!waiting.has(id)&&(cooldown.get(id)||0)<=tick)mask|=1<<i;
  const slot=chooser(mask,waiting.size);
  if(slot<0)return null;
  const id=desired[slot];waiting.set(id,[slot,id]);return [slot,id,"./"+String(Math.floor(id/32)).padStart(2,"0")+"-"+String(id%32).padStart(2,"0")+".avif"];
 };
 const pump=()=>{
  for(;;){
   const ref=expected(),actual=p.next(tick);assert.deepEqual(actual,ref,JSON.stringify({tick,desired,loaded}));
   assert(waiting.size<=2);
   if(actual===null)break;
   moves++;
  }
 };
 for(let i=0;i<16000;i++){
  tick+=2+(i%17);
  const list=nextDesired(i,tick);
  if(list)set(list);
  pump();
  if(waiting.size&&i%4!==0){
   const [slot,id]=[...waiting.values()][i%waiting.size];
   const wanted=desired[slot]===id;
   assert.equal(Boolean(p.current(slot,id,0)),wanted);
   assert.equal(p.current(slot,id,1),wanted?2:0,'first complete page requests full atlas allocation');
   assert.equal(p.current(slot,id,2),wanted?1:0,'a subsequent complete page reuses the full atlas');
   const status=i%7===2?-1:wanted?1:0;
   if(status<0){cooldown.set(id,retry(tick));failed++;}
   if(status===1){loaded[slot]=id;ready++;}
   if(status===0)obsolete++;
   waiting.delete(id);
   assert.equal(p.finish(slot,id,status,tick),Number(status===1));
   assert.deepEqual(p.pages,loaded);
   assert.equal(p.version(),ready);
   assert.equal(p.finish(slot,id,status,tick),0,'duplicate event must not manufacture an upload or a request slot');
   changes++;
  }
  pump();
 }
 assert(moves>0&&ready>0&&failed>0);
 return {moves,ready,changes,failed,obsolete,setCount};
}
let state=57;
const random=()=>((state=Math.imul(state,1664525)+1013904223)|0)>>>0;
const synthetic=await compare(actualConfig,request,backoff,(i)=>{
 if(i%3===0){scores=scores.map(()=>random()%31);return desired();}
 if(i%7===0)return desired();
 return null;
});
function desired(){return Array.from({length:9},(_,n)=>random()%7===0?-1:(random()+31*n)%512);}
console.log('PASS Earth Wosy residency/reference: exact request/skip/cooldown timings and zero stale uploads',synthetic);
if(run){
 const reports=await compare({...actualConfig,globe_request:run.globe_request,globe_retry:run.globe_retry},
  run.globe_request,run.globe_retry,(i,t)=>{
   if(i%5===0){
    run.tick(1/60,0,Math.cos(i*.03)*.028,Math.sin(i*.04)*.032);
    const h=i%11<5?844:1120;run.project_visual(1,390/h,2);
    if(run.globe_tiles(t,h)!==0)return tileRows.slice(1,10);
   }
   return null;
  });
 console.log('PASS Earth Wosy residency reuses real engine globe bitmap and request order',reports);
}

const {earthDetail}=await import('../web/browser-boundary.mjs');
for(const [faults,expected,order] of [
 [{0:-1},-4,[0]],[{0:-3},-3,[0]],[{1:-1},-1,[0,1]],[{2:-1},-1,[0,1,2]],
 [{3:-1},-1,[0,1,2,3]],[{4:-1},-1,[0,1,2,3,4]],[{},1,[0,1,2,3,4,5,6]],
]){
 const p=(await bindRelayParts(actualConfig,bytes)).earth,stages=[];
 p.update(new Float64Array([1,4,-1,-1,-1,-1,-1,-1,-1,-1]),true);
 const callback=(op,lane)=>{stages.push(op);assert.equal(lane,0);return faults[op]??0;};
 assert.equal(p.transfer(callback,0,5),0);
 assert.deepEqual(stages,[]);
 assert.equal(p.transfer(callback,0,4),expected);
 assert.deepEqual(stages,order);
 if(expected===1){
  stages.length=0;
  assert.equal(p.transfer(op=>{stages.push(op);return op===4?-1:0;},0,4),-2);
  assert.deepEqual(stages,[0,3,4]);
 }
}
const fixture=(await bindRelayParts(actualConfig,bytes)).earth;
const pending=[],uploaded=[],allocated=[],closed=[],filters=[],errors=[];
let lost=false,faultLevel=-1,faultCode=0;
let time=0,invalidations=0,stamp=0,strata=[];
const scalarUniforms=[],textureUnits=[];
Object.defineProperty(globalThis,'performance',{value:{now:()=>time},configurable:true});
globalThis.Image=class {
 set src(value){this.uri=value;pending.push(this);}
};
globalThis.createImageBitmap=async(image,{resizeWidth,resizeQuality})=>{
 assert.equal(resizeQuality,"medium");
 return {image,resizeWidth,close(){closed.push(resizeWidth);}};
};
const gl=new Proxy({TEXTURE0:33000,NO_ERROR:0,CONTEXT_LOST_WEBGL:0x9242,
 isContextLost:()=>lost,getError:()=>errors.shift()??0},{
 get(target,name){
  if(name==='createTexture')return ()=>({stamp:++stamp});
  if(name==='texStorage3D')return (...x)=>allocated.push(x);
  if(name==='texSubImage3D')return (...x)=>{
   uploaded.push(x);
   if(x[1]===faultLevel){errors.push(faultCode);lost=faultCode===0x9242;faultLevel=-1;}
  };
  if(name==='texParameteri')return (_,field,value)=>{if(field===10241)filters.push(value);};
  if(name==='uniform1iv')return (loc,values)=>{assert.equal(loc,'earthPages[0]');strata.push([...values]);};
  if(name==='uniform1i'||name==='uniform1f')return (...fields)=>scalarUniforms.push(fields);
  if(name==='activeTexture')return slot=>textureUnits.push(slot);
  if(name==='getUniformLocation')return (_,n)=>n;
  if(name in target)return target[name];
  return /^[_A-Z0-9]+$/.test(name)?name:()=>0;
 }
});
const row=new Float64Array(19);
row.fill(-1,1,10);
const texture=earthDetail(gl,{},()=>{invalidations++;},()=>({row,scanned:true}),fixture,new URL("../assets/earth-detail/",import.meta.url));
row[1]=3;row[2]=4;texture.update(844);
assert.equal(pending.length,2);
assert(pending[0].uri.endsWith('/earth-detail/00-03.avif'));
row[1]=6;time=40;texture.update(844);
assert.equal(pending.length,2,'bounded inflight loads retain ownership during retarget');
await pending[0].onload();
assert.equal(uploaded.length,0,'stale image was never uploaded');
assert.equal(pending.length,3,'completing a stale request release starts the new desired image');
assert(pending[2].uri.endsWith('/earth-detail/00-06.avif'));
await pending[1].onload();await pending[2].onload();
assert.equal(uploaded.length,8);assert.equal(closed.length,6);assert.equal(invalidations,2);
assert.deepEqual(allocated,[[35866,1,33321,1,1,1],[35866,4,33321,1024,1024,9]],'one lazy upgrade and WOSY-selected array layout');
assert.deepEqual(filters,[9729,9987]);
texture.bind();texture.bind();
assert.deepEqual(strata,[[6,4,-1,-1,-1,-1,-1,-1,-1]]);
assert.deepEqual(scalarUniforms,[["earthFine",8],["earthTexelAngle",0],["earthFine",8],["earthTexelAngle",0]]);
assert(textureUnits.every(slot=>slot===33008));
assert.deepEqual(uploaded.map(a=>[a[1],a[4],a[5]]),[[0,1,1024],[1,1,512],[2,1,256],[3,1,128],[0,0,1024],[1,0,512],[2,0,256],[3,0,128]]);
row[2]=7;time=60;texture.update(844);
const error=pending.at(-1);assert(error.uri.endsWith('00-07.avif'));
error.onerror();time=60059;texture.update(844);assert.equal(pending.at(-1),error);
time=60060;texture.update(844);assert.notEqual(pending.at(-1),error);
await pending.at(-1).onload();texture.bind();
assert.equal(uploaded.length,12);assert.equal(invalidations,3);
assert.deepEqual(strata.at(-1),[6,7,-1,-1,-1,-1,-1,-1,-1]);
row[2]=8;texture.update(844);
errors.push(0x0502);
await pending.at(-1).onload();texture.bind();
assert.equal(uploaded.length,12,'an unrelated WebGL error must not initiate a tile upload');
assert.deepEqual(strata.at(-1),[6,7,-1,-1,-1,-1,-1,-1,-1],'older committed page stays valid when no write began');
assert.equal(invalidations,3);
row[2]=9;texture.update(844);
faultLevel=2;faultCode=0x0502;
await pending.at(-1).onload();texture.bind();
assert.equal(uploaded.length,16,'the driver can report a failed mip without throwing JavaScript');
assert.deepEqual(strata.at(-1),[6,-1,-1,-1,-1,-1,-1,-1,-1],'a partial overwrite invalidates the previous page and cannot commit the new one');
assert.equal(invalidations,4);
row[2]=10;texture.update(844);
faultLevel=1;faultCode=0x9242;
await pending.at(-1).onload();
assert.deepEqual([...fixture.pages],[-1,-1,-1,-1,-1,-1,-1,-1,-1],'context loss retires all GPU pages');
assert.equal(invalidations,5);
row[2]=11;const beforeLost=pending.length;texture.update(844);
assert.equal(pending.length,beforeLost,'a lost device must not retry into the dead context');
console.log('PASS native-resource adapter simulation: stale image suppressed, 4 mips per ready tile, same texture pages, real logical retry deadline');
