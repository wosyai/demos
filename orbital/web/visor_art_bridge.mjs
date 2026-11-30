export function createVisorArtTransport(getPolicy){
 let vertices,numeric,readLabel;const decoder=new TextDecoder();
 const imports={visor_art_view:{
  label(pointer,length){readLabel=decoder.decode(new Uint8Array(getPolicy().memory.buffer,pointer,length));},
  vertex(...v){vertices.push(...v);},
  number(i,a,b,c,d,e){numeric(a,b,c,d,e,i);}
 }};
 function label(i){readLabel="";getPolicy().visor_art_chapter(i);return readLabel;}
 function type(i,w,n,k,low){
  let out;numeric=(a,b,c,d,e)=>{out=[a,b,c,d,e];};getPolicy().visor_art_typography(i,w,n,k,Number(low));numeric=null;return out;
 }
 function atlas(i){
  let out;numeric=(a,b,c,d)=>{out=[a,b,c,d];};getPolicy().visor_atlas_size(i);numeric=null;return out;
 }
 return {imports,atlas,label,type,
  boot(w,h,safe={},panels=[]){
   vertices=[];
   getPolicy().visor_boot_mesh(w,h,safe.left||0,safe.right||0,safe.top||0,safe.bottom||0,panels.length,...(panels[0]??[0,0,0,0]),...(panels[1]??[0,0,0,0]));
   const out=new Float32Array(vertices);vertices=null;return out;
  },
  progress:v=>getPolicy().visor_boot_progress(v),
  density:(d,m)=>getPolicy().visor_atlas_density(d,m),
  path(kind,w,h){const out=[];numeric=(x,y)=>out.push([x,y]);getPolicy().visor_art_path(kind,w,h);numeric=null;return out;},
  project(kind,q,layout,emit){
   numeric=(x,y,w,h,angle,i)=>emit(i,x,y,w,h,angle);
   getPolicy().visor_art_projection(kind,q.x??0,q.y??0,layout.width,layout.height,layout.alertW,layout.alertH,
    layout.route[1]+layout.route[3],q.angle??0,q.edge??Number(Boolean(q.aim)));numeric=null;
  },
  segments(x,y,w,r,callback){numeric=callback;getPolicy().visor_segment_bar(x,y,w,r);numeric=null;}
 };
}
