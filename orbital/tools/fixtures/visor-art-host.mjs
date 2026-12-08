import {nativeWebGLDispatch} from "../../web/browser-boundary.mjs";
import {readFileSync} from 'node:fs';
const host=readFileSync(new URL('../../web/host.mjs',import.meta.url),'utf8');
const binding=host.slice(host.indexOf('function createVisorArtTransport('),host.indexOf('async function createFlightHud('));
const production=Function(binding+'\nreturn createVisorArtTransport')();

export function createVisorArtTransport(getPolicy,controlInk,scope){
 const graphics=nativeWebGLDispatch(scope);
 const art=production(getPolicy,controlInk),port=art.imports.visor_art_view;
 const number=port.number;let probe;
 port.number=(id,a,b,c,d,e)=>probe?probe(a,b,c,d,e,id):number(id,a,b,c,d,e);
 function receive(method,args,consume){
  probe=consume;try{getPolicy()[method](...args);}finally{probe=null;}
 }
 function four(method,i){
  let values;receive(method,[i],(a,b,c,d)=>{values=[a,b,c,d];});return values;
 }
 const packed=art.packedCompose;
 art.imports.native_webgl=graphics.imports.native_webgl;
 art.imports.menu_flight_engine=Object.fromEntries(
  ["network_status","entry_flow","camera_mode","kit_status","input_status","hud_record_value","flight_record_value","debris_pose","network_route"]
   .map(name=>[name,()=>{throw Error("Unexpected isolated scene witness: "+name);}])
 );
 return Object.assign(art,{
  attach:graphics.attach,
  capturePacked(d,r){
   const out={};packed(d,r);graphics.attach(getPolicy().memory);
   graphics.withNativePort({uniformFloatSpan(slot,span,width){
    if(span.buffer!==getPolicy().memory.buffer||width!==(slot===3?1:4))throw Error("Expected direct native visor span");
    out[["","zones","coords","motion"][slot]]=span.slice();
   }},getPolicy().visor_gpu_spans);
   return out;
  },
  atlas:i=>four("visor_atlas_size",i),uv:i=>four("visor_atlas_uv",i),
  compose(d,{marker:m,target:t,warning:a},emit){
   receive("visor_art_compose",[d.width,d.height,d.alertW,d.alertH,...d.route,...d.status,
    m?.on,m?.x??0,m?.y??0,m?.aim,t?.on,t?.x??0,t?.y??0,t?.edge,!!a,a?.x??0,a?.y??0,a?.angle??0],emit);
  },
  choice:(...a)=>getPolicy().hud_choice(...a),blocks:(...a)=>getPolicy().hud_blocks(...a),
  text(raw){
   const s=String(raw??""),w=getPolicy().hud_copy;w(0);
   for(let i=0;i<s.length;i++)w(1,s.charCodeAt(i),i);
   return s.slice(w(2),w(3));
  },
 });
}
