export function createVisorArtTransport(getPolicy){
 let vertices,numeric,readLabel;const decoder=new TextDecoder();
 const imports={visor_art_view:{
  label(pointer,length){readLabel=decoder.decode(new Uint8Array(getPolicy().memory.buffer,pointer,length));},
  vertex(...v){vertices.push(...v);},
  number(i,a,b,c,d,e){numeric(a,b,c,d,e,i);}
 }};
 function label(i){readLabel="";getPolicy().visor_art_chapter(i);return readLabel;}
 function receive(fn,args,sink){numeric=sink;try{getPolicy()[fn](...args);}finally{numeric=null;}}
 function row(fn,...args){let out;receive(fn,args,(a,b,c,d,e)=>{out=[a,b,c,d,e];});return out;}
 function text(raw){
  const s=String(raw??""),w=getPolicy().hud_copy;w(0);
  for(let i=0;i<s.length;i++)w(1,s.charCodeAt(i),i);
  return s.slice(w(2),w(3));
 }
 function same(a,b){
  const w=getPolicy().hud_copy;a=a.toLowerCase();b=b.toLowerCase();
  w(4,a.length,b.length);for(let i=0;i<a.length;i++)w(5,a.charCodeAt(i),b.charCodeAt(i));
  return w(6);
 }
 return {imports,label,text,same,
  atlas:i=>row("visor_atlas_size",i).slice(0,4),
  uv:i=>row("visor_atlas_uv",i).slice(0,4),
  type:(i,w,n,k,low)=>row("visor_art_typography",i,w,n,k,low),
  boot(w,h,safe={},panels=[]){
   vertices=[];
   getPolicy().visor_boot_mesh(w,h,safe.left||0,safe.right||0,safe.top||0,safe.bottom||0,panels.length,...(panels[0]??[0,0,0,0]),...(panels[1]??[0,0,0,0]));
   const out=new Float32Array(vertices);vertices=null;return out;
  },
  progress:v=>getPolicy().visor_boot_progress(v),
  inkMetrics:id=>[0,1,2,3].map(lane=>getPolicy().hud_ink_token(id,lane)),
  metricOrder:flags=>[0,1,2,3,4].map(order=>getPolicy().hud_metric(order,...flags)),
  textWidth:(lane,width)=>getPolicy().hud_text_width(lane,width),
  promptFits:(...a)=>getPolicy().hud_prompt_fits(...a),
  telemetryRows:(...a)=>getPolicy().hud_telemetry_rows(...a),
  layoutRule:(id,flag=false,width=0)=>getPolicy().hud_layout(id,flag,width),
  choice:(...a)=>getPolicy().hud_choice(...a),
  cache:(...a)=>getPolicy().visor_cache(...a),
  path(k,w,h){const out=[];receive("visor_art_path",[k,w,h],(x,y)=>out.push([x,y]));return out;},
  compose(d,{marker:m,target:t,warning:a},emit){
   receive("visor_art_compose",[d.width,d.height,d.alertW,d.alertH,...d.route,...d.status,
    m?.on,m?.x??0,m?.y??0,m?.aim,t?.on,t?.x,t?.y,t?.edge,!!a,a?.x??0,a?.y??0,a?.angle??0],emit);
  },
  segments(x,y,w,r,cb){receive("visor_segment_bar",[x,y,w,r],cb);}
 };
}
