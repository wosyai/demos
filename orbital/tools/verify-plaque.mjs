import {shaderResource} from './fixtures/browser-shader-fetch.mjs';
import assert from 'node:assert/strict';
import {readFile} from 'node:fs/promises';
import {nativeDocument,bindPlaquePolicy,initWosyWall} from '../web/browser-boundary.mjs';
const base=await readFile(process.argv[2],'utf8');
const original=await import('data:text/javascript;base64,'+Buffer.from(base
  .replaceAll('import.meta.url','"https://example.invalid/orbital/web/wosy-plaque-full-mission.mjs"')+
  '\nexport {mode,compact,variants,makeMesh};').toString('base64'));
const bytes=await readFile(process.argv[3]);
let projections=0,shown=0,cases=0,activation=0;
for(const coarse of [false,true]){
 const q=await bindPlaquePolicy(bytes,coarse,nativeDocument({documentElement:{}}));
 const {wasm,forms,words}=q;
 for(const page of [0,1]){
  const accessible=page===0?[words[10]+" "+words[0],words[1],words[2]]:
    [words[3],...Array.from({length:5},(_,i)=>words[11+i*2]+": "+words[12+i*2]),words[6]];
  assert.deepEqual(accessible,original.plaqueCopy(coarse,page?'controls':'intro'));
 }
 assert.equal(words[9],original.repository);
 const expected=[...original.variants,original.compact];
 for(const [id,form] of forms.entries()){
  for(const key of ['w','h','W','H','cx','cy','cz','link','start','controls']) assert.deepEqual(form[key],expected[id][key],key);
 }
 for(const [width,height] of [[320,568],[359,780],[360,780],[390,844],[430,932],[844,390],[1120,1000],[1119,1000],[1280,720],[1920,1080]]){
  const portrait=original.mode(width,height)==='portrait';
  const id=portrait?(width<360?2:1):0;
  const form=forms[id];
  assert.equal(wasm.plaque_layout(width,height),id);cases++;
  let k=0;
  for(const [dx,dy,dz] of [[0,0,0],[.04,.06,-.04],[-.1,-.23,.1],[-.58,-.20,-.4],[-1.2,0,-1.3],[form.cx,form.cy,form.cz]]){
   for(const yaw of [-1.44,-1.14,-.98,-.81,-.62,-.24,.3,1.6]){
    for(const pitch of [-.2,.12,.36,.52])for(const theta of [-.26,0,.26]){
     const camera={eye:[dx,dy,dz],basis:[Math.cos(yaw),Math.sin(yaw),Math.cos(pitch),Math.sin(pitch)],optics:[1.4*height/width,1.4],roll:[Math.cos(theta),Math.sin(theta)]};
     const box={left:17.15,top:38.23,width,height};
     for(const kind of ['link','start','controls']){
      const a=original.projectPlaqueLink(expected[id],camera,box,kind),b=q.project(form,camera,box,kind);
      assert.deepEqual(b,a,JSON.stringify({width,height,kind,yaw,pitch,theta}));
      if(a){k++;shown++}projections++;
     }
    }
   }
  }
  assert(k>0,'wanted visible bounds at '+width);
 }
 for(const active of [0,1])for(const phase of [0,1,2,3,4])for(const admitted of [0,1])for(const suppressed of [0,1]){
  const mask=!active?0:phase===0?7:phase===1?0:1;
  assert.equal(wasm.plaque_state(1,active,phase,0,0),mask);
  const last=wasm.plaque_state(0,0,0,0,0);
  for(const [i,result] of [1,2,3].entries()){
   const expect=(mask&(1<<i))&&admitted&&!suppressed?result:0;
   assert.equal(wasm.plaque_state(2+i,active,phase,admitted,suppressed),expect);
   assert.equal(wasm.plaque_state(0,0,0,0,0),expect===3?1-last:last);
   activation++;
  }
 }
 for(let a=0;a<8;a++)assert.equal(wasm.plaque_clear(a&1,a&2,a&4),Number(Boolean((a&2)&&((a&1)||(a&4)))));
 for(const clear of [0,1])for(const same of [0,1])for(const age of [0,169,170,171,674,675,676])
  assert.equal(wasm.plaque_reprobe(same,clear,age),Number(!same||age>(clear?675:170)));
 for(const gesture of [0,1])for(const same of [0,1])for(const d of [0,5,-5,5.01,7,7.01])
  assert.equal(wasm.plaque_compatible(same,gesture,d,-d,d,-d),Number(Boolean(same)&&Math.abs(d)<=(gesture?7:5)));
}
function fixture(width,height){
 const sheets=[],buffers=[],captured=[],draws=[],styleWrites=new WeakMap();
 const style=()=>{
  const writes=[];
  const value=new Proxy({}, {set(target,key,value){writes.push(key);return Reflect.set(target,key,value);}});
  styleWrites.set(value,writes);
  return value;
 };
 const node=(tag)=>({tag,textContent:'',style:style(),children:[],dataset:{},setAttribute(){},
  append(n){this.children.push(n);},cloneNode(){return node(tag);},decode(){},remove(){}});
 globalThis.document={createElement:node,fonts:{add(){}}};globalThis.FontFace=class{async load(){}};
 const canvas={clientWidth:width,clientHeight:height,setAttribute(){},append(n){sheets.push(n);},
  requestPaint(){this.listener();},getElementImageDefaultSize(n){
   const [,w,h]=/width:(\d+)px;height:(\d+)px/.exec(n.style.cssText);return {width:Number(w),height:Number(h)};
  },addEventListener(_,fn){this.listener=fn},removeEventListener(){},getBoundingClientRect(){return {left:0,top:0,width,height}}};
 let tex=0,lastTexture;
 const gl=new Proxy({NO_ERROR:0,getError:()=>0,isContextLost:()=>false,
  TRIANGLES:4,POINTS:0,QUERY_RESULT:1,QUERY_RESULT_AVAILABLE:2,
  createTexture(){return ++tex},createVertexArray(){return {}},createQuery(){return {}},
  bindTexture(_,id){lastTexture=id;},texElementSubImage2D(...args){captured.push([lastTexture,args.at(-1)]);},
  bufferData(_,data){buffers.push([...data]);},
  drawArrays(type,start,count){draws.push([type,start,count,lastTexture]);},
  getQueryParameter(_,query){return query===1||query===2;}
 },{get(t,k){return t[k]??(()=>{});}});
 return {canvas,gl,sheets,buffers,captured,draws,node,styleWrites};
}
const capture=(x)=>[x.tag,x.textContent,x.style.cssText??'',
 x.children.map(capture)];
let paints=0;
for(const coarse of [false,true])for(const [width,height] of [[320,568],[390,844],[430,932],[1280,720]]){
 const a=fixture(width,height),b=fixture(width,height);
 const sa=await original.initWosyWall(a.canvas,a.gl,()=>({}),"",()=>{},{coarse});
 const policy=await bindPlaquePolicy(bytes,coarse,nativeDocument({documentElement:{}}));
 const sb=await initWosyWall(b.canvas,b.gl,()=>({}),"",()=>{},{policy,resource:shaderResource});
 assert.deepEqual([a.buffers[1],a.buffers[2],a.buffers[0]],b.buffers,'mesh and depth-sample buffers');
 assert.deepEqual(a.captured.map(([tex,n])=>[tex,capture(n)]),b.captured.map(([tex,n])=>[tex,capture(n)]),'exact HTML artwork, copy, labels and CSS');
 const aa=Object.fromEntries(['link','start','controls'].map(k=>[k,a.node('button')]));
 const bb=Object.fromEntries(['link','start','controls'].map(k=>[k,b.node('button')]));
 const yaw=-.83,pitch=.36;
 const camera={eye:[0,0,0],basis:[Math.cos(yaw),Math.sin(yaw),Math.cos(pitch),Math.sin(pitch)],roll:[1,0],optics:[height/width,1]};
 const bind=()=>{},clip=[1,1],sun=[0,0,1];
 for(const page of [0,1]){
  sa(bind,clip,sun,camera,aa,{link:true,start:true,controls:true},page===0?'intro':'controls');
  sb(bind,clip,sun,camera,bb,true,0);
  assert.deepEqual(sa.textureSize,sb.textureSize);
  sa.observe(bind,clip);sb.observe(bind,clip);
  sa.poll();sb.poll();
  const kinds=['link','start','controls'];
  const compareLinks=()=>{
   for(const kind of kinds){
    assert.equal(bb[kind].hidden,aa[kind].hidden,kind+' hidden');
    assert.deepEqual(bb[kind].style,aa[kind].style,kind+' style');
    assert.equal(sb.linkVisible(bb[kind]),!aa[kind].hidden,kind+' visibility receipt');
    for(const memo of ['projection','pointerGrip'])assert.equal(Object.hasOwn(bb[kind].dataset,memo),false,kind+' DOM memo '+memo);
    assert.equal(sb.hasAdmittedFace(kind),sa.hasAdmittedFace(kind),kind+' occlusion');
   }
  };
  compareLinks();
  const visible=kinds.filter(kind=>!aa[kind].hidden);
  assert.ok(visible.length,'fixture must exercise a visible projection');
  for(const kind of visible){
   assert.ok(Object.hasOwn(aa[kind].dataset,'projection'),'historical projection cache exercised');
   for(const [view,links] of [[a,aa],[b,bb]]){
    const writes=view.styleWrites.get(links[kind].style);
    if(page===0)assert.deepEqual(writes.slice(-5),['left','top','width','height','clipPath']);
    writes.length=0;
   }
  }
  sa.poll();sb.poll();
  compareLinks();
  for(const kind of visible)for(const [view,links] of [[a,aa],[b,bb]])
   assert.deepEqual(view.styleWrites.get(links[kind].style),[],kind+' unchanged projection does not rewrite CSS');
  const held=visible[0];
  aa[held].dataset.pointerGrip='1';sb.holdLink(bb[held],true);
  const drawHidden=()=>{
   sa(bind,clip,sun,camera,aa,{link:false,start:false,controls:false},page===0?'intro':'controls');
   sb(bind,clip,sun,camera,bb,false,0);
  };
  drawHidden();compareLinks();
  assert.equal(sb.linkVisible(bb[held]),true,'held link stays visible');
  delete aa[held].dataset.pointerGrip;sb.holdLink(bb[held],false);
  drawHidden();compareLinks();
  assert.equal(sb.linkVisible(bb[held]),false,'released link hides');
  policy.wasm.plaque_state(4,1,0,1,0);
  paints++;
 }
 assert.deepEqual(a.draws,b.draws,'same draw VAO commands/texture');
}
console.log(JSON.stringify({cases,projections,shown,activation,paints,exact:true,remaining:'native HTML-in-Canvas paint and driver depth-query validation not run'}));

const {wasm:upload}=await bindPlaquePolicy(bytes,false,nativeDocument({documentElement:{}}));
const count=upload.plaque_art_count();
assert.equal(count,4);
assert.deepEqual(Array.from({length:count},(_,i)=>[upload.plaque_art_variant(i,0),upload.plaque_art_variant(i,1)]),[[0,0],[0,1],[1,0],[1,1]]);
assert.equal(upload.plaque_upload(2,0,0,0),0,'an unplanned native receipt does not become ready');
for(let i=0;i<count;i++){
 assert.equal(upload.plaque_upload(3,0,0,0),0,'startup cannot finish before the last confirmed upload');
 assert.equal(upload.plaque_upload(1,i,299,179),0);
 assert.equal(upload.plaque_upload(1,i,320.125,240.125),1);
 assert.deepEqual([upload.plaque_upload_size(i,0),upload.plaque_upload_size(i,1)],[321,241]);
 assert.equal(upload.plaque_upload(2,i,0,0),1);
 assert.equal(upload.plaque_upload(2,i,0,0),0,'duplicate receipts do not advance readiness');
}
assert.equal(upload.plaque_upload(3,0,0,0),1);
upload.plaque_upload(4,0,0,0);
assert.equal(upload.plaque_upload(3,0,0,0),0,'terminal GPU failure cannot publish readiness');
