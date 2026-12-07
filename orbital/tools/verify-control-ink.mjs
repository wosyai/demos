import './fixtures/browser-shader-fetch.mjs';
import {createVisorArtTransport} from './fixtures/visor-art-host.mjs';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {createControlInkTransport} from '../web/browser-boundary.mjs';
import {controlInkDensity,drawControl,drawPanel} from './fixtures/control-ink-reference.mjs';
const transport=createControlInkTransport();
const bytes=readFileSync(process.env.ORBITAL_MENU_WASM??new URL('../components/menu_presentation/.wosy/artifacts/menu/dev/main/main',import.meta.url));
let p;
p=(await WebAssembly.instantiate(bytes,{...transport.imports,...createVisorArtTransport(()=>p).imports,native_document:{text(){},has_attribute(){return 1;},erase_attribute(){},set_attribute(){},hidden(){},disabled(){},aria(){},class_toggle(){},focus_matches(){return 0;},stage_text(){},stage_integer(){},present_text(){},select_node(){}},menu_view:{text(){},integer(){}},
 menu_layout_view:{rect(){}},telemetry_view:{text(){},integer(){},fuel_ratio(){}}})).instance.exports;
p._start();
const color=str=>str[0]==='#'?[1,3,5].map(i=>parseInt(str.slice(i,i+2),16)).concat(1):str.slice(5,-1).split(',').map(Number);
function record(){
 const data=[],saved=[];
 let x=0,y=0,path=[];
 return {data,ctx:{
  fillStyle:'#000000',strokeStyle:'#000000',lineWidth:1,lineCap:'butt',
  save(){saved.push([x,y,this.lineCap,this.lineWidth,this.fillStyle,this.strokeStyle]);},
  restore(){[x,y,this.lineCap,this.lineWidth,this.fillStyle,this.strokeStyle]=saved.pop();},
  translate(a,b){x+=a;y+=b;},beginPath(){path=[];},closePath(){path.push(['close']);},
  moveTo(a,b){path.push(['m',a+x,b+y]);},lineTo(a,b){path.push(['l',a+x,b+y]);},
  arc(a,b,r,start,end){path.push(['arc',a+x,b+y,r,start,end]);},
  fill(){data.push(['fill',path,typeof this.fillStyle==='string'?color(this.fillStyle):{points:this.fillStyle.points,stops:this.fillStyle.stops}]);},
  stroke(){data.push(['stroke',path,color(this.strokeStyle),this.lineWidth,this.lineCap]);},
  createLinearGradient(...points){return {stops:[],points,addColorStop(i,c){this.stops.push([i,color(c)]);}};},
  fillText(t,a,b,max){data.push(['text',t,a,b,max,this.font,this.textAlign,color(this.fillStyle)]);},
 }};
}
function cmp(a,b){
 if(typeof a==='number'&&typeof b==='number'){assert(Math.abs(a-b)<1e-10||a===b,`${a} ≠ ${b}`);return;}
 if(Array.isArray(a)&&Array.isArray(b)){assert.equal(a.length,b.length,JSON.stringify([a,b]));a.forEach((v,i)=>cmp(v,b[i]));return;}
 if(a&&b&&typeof a==='object'&&typeof b==='object'){assert.deepEqual(Object.keys(a),Object.keys(b));for(const k of Object.keys(a))cmp(a[k],b[k]);return;}
 assert.deepEqual(a,b);
}
const controlKind={menu:1,stick:2,flight:3,message:4,row:5};
let count=0;
for(const x of [0,.19,90,512.513])for(const y of [0,38.99,39,70,844])for(const w of [42,83.3,125,445])for(const h of [19,37,47,91]){
 for(const kind of ['menu','stick','flight','message','row','panel'])for(const enabled of [false,true]){
  const rect=[x,y,w,h],label='Action / Option',item={kind,rect,label,focus:enabled,hover:enabled,caption:enabled,danger:enabled,value:enabled?'Low':'',mark:enabled?'':'↗'};
  const old=record(),now=record();
  if(kind==='panel'){
   const panel={rect,tag:'SYSTEM',title:'Flight Controls',status:'Ready'};
   drawPanel(old.ctx,panel);
   transport.paintPanel(p,now.ctx,panel);
  }else{
   drawControl(old.ctx,item);transport.paint(p,now.ctx,{...item,kind:controlKind[kind]});
  }
  try{cmp(now.data,old.data)}catch(e){e.message=kind+' '+rect+' '+enabled+': '+e.message;throw e;}
  const tgt=new Float32Array(6),motion=[-8.22,3.45],i=enabled?1:0;
  transport.knob(p,tgt,i,rect,motion);
  assert.deepEqual([...tgt.slice(i*3,i*3+3)],[x+w*.5+motion[0],y+h*.5+motion[1],Math.min(w,h)*.43*.34].map(Math.fround));
  count++;
 }
}
for(const w of [260,390,640,844,1366,4096,9999])for(const h of [260,390,844,1080,4096])for(const d of [.9,1,2.35,3.1,8])for(const paused of [false,true]){
 assert.equal(p.ink_density(w,h,d,paused),controlInkDensity(w,h,d,paused));
 assert.equal(p.ink_veil(paused),paused?.42:0);
}
console.log('PASS actual Wosy Canvas menu/joystick/panel transcript parity',count,'paint runs; 350 texture budget combinations');

for(const [w,h,ratio,paused] of [[390,844,1,false],[393.2,815.4,1.3,true],[1280,721,2,false]]){
 const d=p.ink_density(w,h,ratio,paused);
 const pw=p.menu_ink_pixels(w,d),ph=p.menu_ink_pixels(h,d);
 assert.deepEqual([0,1,2,3].map(lane=>p.menu_ink_canvas(lane,w,h,ratio,paused)),[pw,ph,pw/w,ph/h]);
}
