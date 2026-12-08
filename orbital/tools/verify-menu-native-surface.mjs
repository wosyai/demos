import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const wasm=new WebAssembly.Module(readFileSync(process.argv[2]));
const imports={};let context,copied,textRecords,pieces;
for(const {module,name} of WebAssembly.Module.imports(wasm))(imports[module]??={})[name]=()=>0;
imports.menu_layout_view.rect=(index,...rect)=>{context.layout[index]=rect;};
const decode=(p,n)=>new TextDecoder().decode(new Uint8Array(e.memory.buffer,p,n));
imports.menu_view.text=(slot,part,p,n)=>{if(copied)(copied[slot]??=[])[part]=decode(p,n);};
function geometry(slot){
 const node=context.nodes[slot];
 return node.rect??[slot*13+8.6,slot*19+.55,slot%6===0?0:slot*7+2.2,slot%7===0?0:23.67];
}
const obs=(slot,lane)=>lane===4?Number(slot%3===0):lane===5?Number(slot%4===0):geometry(slot)[lane];
const motion=(i,a)=>(i-.4)*(a-.35);
Object.assign(imports.menu_surface_view,{
 select_row(slot){if(textRecords)pieces=[];context.selected=slot;return context.nodes[slot].exists?Number(context.nodes[slot].visible):-1;},
 node_field(i){return obs(context.selected,i);},
 motion_field:motion,
 position(...rect){context.nodes[context.selected].rect=rect.map((v,i)=>v+(i===0?context.ox:i===1?context.oy:0));context.events.push(["style",context.selected,...rect]);},
 panel(...rect){context.events.push(["panel",...rect]);if(textRecords)textRecords.push([0,pieces]);},
 row(...fields){context.events.push(["row",...fields]);if(textRecords)textRecords.push([fields[0],pieces]);},
 text(part,p,n){assert(textRecords,"The geometry-only plan cannot produce labels without capture");pieces[part]=decode(p,n);},
});
const e=new WebAssembly.Instance(wasm,imports).exports;
e._start();
let total=0,pos=0;
for(const [w,h] of [[260,250],[320,420],[390,844],[430,932],[718,390],[1366,768],[1920,1080],[0,1]])
for(const safe of [[0,0,0,0],[15,12,36,27],[NaN,5,NaN,3]])
for(const phase of [0,1,2,3,4])
for(const coarse of [0,1])
for(const held of [0,2,4,6])
for(const variant of [0,1,2,3]){
 const ox=3.33,oy=-2.48;
 const nodes=Array.from({length:24},(_,i)=>({exists:variant!==3||i<18||i%3!==0,visible:(i+variant)%3!==0}));
 const state=e.interface_packet(phase,1,1,coarse,0,0,0,1);
 e.interface_network_controls(variant%2);
 const count=e.interface_row(-1);
 const flags=e.interface_panel(state),panel=Boolean(flags&2);
 context={ox,oy,nodes:structuredClone(nodes),events:[],layout:[]};
 if(flags&1){
  e.menu_zones(w,h,...safe,panel?count:0);
  if(panel)context.events.push(["panel",...context.layout[1]]);
  const tail=Array.from({length:6},(_,i)=>e.interface_shortcut_slot(i));
  const order=Array.from({length:count},(_,i)=>e.interface_row(i));
  for(const [index,slot] of order.concat(tail).entries()){
   const node=context.nodes[slot];
   if(!node.exists)continue;
   const style=e.interface_ink_route(state,slot,held,index<count?1:Number(node.visible)),kind=style&7;
   if(!kind)continue;
   const placement=(style>>5)&3,stick=(style>>7)-1;
   const rect=placement===1?context.layout[index+2]:placement===2?context.layout[0]:null;
   if(rect){
    node.rect=rect.map((v,i)=>v+(i===0?ox:i===1?oy:0));
    context.events.push(["style",slot,...rect]);pos++;
   }
   const [x,y,width,height]=geometry(slot);
   if(!e.interface_item_admission(width,height))continue;
   context.events.push(["row",slot,kind,x-ox,y-oy,width,height,obs(slot,4),obs(slot,5),style,stick>=0?motion(stick,0):0,stick>=0?motion(stick,1):0]);
  }
 }
 const expected=context.events;
 context={ox,oy,nodes:structuredClone(nodes),events:[]};
 assert.equal(e.interface_surface_plan(state,held,w,h,...safe,ox,oy),flags);
 assert.deepEqual(context.events,expected,JSON.stringify({w,h,safe,phase,coarse,held,variant}));
 total++;
}
assert(pos>400);
console.log(`PASS ${total} exact native DOM/Canvas menu layout, row order, focus/hover, thumb and positioning plans, ${pos} exact placed nodes`);

let decodedPlans=0;
for(const phase of [0,1,2,3,4])for(const coarse of [0,1])for(const camera of [0,1])
for(const quality of [0,1])for(const audio of [0,1])for(const held of [0,2,6]){
 const facts=[phase,1,1,coarse,camera,quality,audio,1];
 copied=[];
 const old=e.interface_packet(...facts),expected=copied;
 copied=[];
 e.interface_capture_text(1);
 const state=e.interface_packet(...facts);
 e.interface_capture_text(0);
 assert.equal(state,old);
 assert.deepEqual(copied,[]);
 textRecords=[];pieces=[];
 context={ox:0,oy:0,nodes:Array.from({length:24},()=>({exists:true,visible:true,rect:[17,17,180,39]})),events:[]};
 e.interface_surface_plan(state,held,390,844,15,12,36,27,0,0);
 for(const [slot,words] of textRecords){
  const pieces=record=>Array.from({length:3},(_,lane)=>record?.[lane]);
  assert.deepEqual(pieces(words),pieces(expected[slot]),JSON.stringify(facts));
 }
 decodedPlans++;
}
console.log(`PASS ${decodedPlans} represented menus retain exact UTF-8 captions, optional values and marks in WOSY spans without duplicated native text packets`);
