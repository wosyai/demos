%%start
out=extern wasm "visor_art_view" {unit(i32,f64,f64,f64,f64,f64) number;};
f64(f64,f64) min=fn(a,b){if(a<b){a}else{b}};
f64(f64,f64) max=fn(a,b){if(a>b){a}else{b}};
f64(f64,f64,f64) clamp=fn(x,a,b){max(a,min(b,x))};
f64(f64,f64,i32) root_step=fn(s,v,n){if(n==0){v}else{root_step(s,(v+s/v)*0.5,n-1)}};
f64(f64) abs=fn(x){if(x<0.0){0.0-x}else{x}};
f64(f64,f64) norm=fn(x,y){f64 k=max(abs(x),abs(y));if(k<=0.0){0.0}else{k*root_step((x/k)*(x/k)+(y/k)*(y/k),1.0,8)}};
struct BootMesh { f32[] lanes; u64 used; }
unit(*!BootMesh,f64) boot_lane=fn(mesh,value){
 (*mesh).lanes[(*mesh).used]=core.float_trunc<f32>(value);
 (*mesh).used=(*mesh).used+1;
};
unit(*!BootMesh,f64,f64,f64,f64,f64,f64,f64) vertex=fn(mesh,x,y,u,v,at,d,t){
 boot_lane(&!(*mesh),x);boot_lane(&!(*mesh),y);boot_lane(&!(*mesh),u);boot_lane(&!(*mesh),v);boot_lane(&!(*mesh),at);boot_lane(&!(*mesh),d);boot_lane(&!(*mesh),t);
};
unit(*!BootMesh,f64,f64,f64,f64,f64,f64,f64,f64) segment=fn(mesh,x,y,a,b,at,d,w,t){
 f64 dx=a-x;f64 dy=b-y;f64 n=norm(dx,dy);
 if(n>0.0){
  f64 nx=(0.0-dy)/n*w;f64 ny=dx/n*w;
  vertex(&!(*mesh),x+nx,y+ny,0.0,-1.0,at,d,t);vertex(&!(*mesh),x-nx,y-ny,0.0,1.0,at,d,t);vertex(&!(*mesh),a-nx,b-ny,1.0,1.0,at,d,t);
  vertex(&!(*mesh),x+nx,y+ny,0.0,-1.0,at,d,t);vertex(&!(*mesh),a-nx,b-ny,1.0,1.0,at,d,t);vertex(&!(*mesh),a+nx,b+ny,1.0,-1.0,at,d,t);
 };
};
unit(*!BootMesh,i32,f64,f64,f64,f64,f64,f64) upper=fn(mesh,i,x,j,top,step,w,delay){
 if(i<12){f64 k=core.sint_to_float<f64>(i);f64 q=(k-5.5)/5.5;f64 q2=(k+0.63-5.5)/5.5;f64 y=top+k*step;
  segment(&!(*mesh),x+j*(q*q*w*0.083+w*0.003),y,x+j*(q2*q2*w*0.083+w*0.003),y+step*0.63,0.02+k*0.026+delay,0.12,4.05,0.0);
  upper(&!(*mesh),i+1,x,j,top,step,w,delay);
 };
};
unit(*!BootMesh,i32,f64,f64,f64,f64,f64) lower=fn(mesh,i,m,s,w,y,delay){
 if(i<8){f64 k=core.sint_to_float<f64>(i);f64 a=(k+0.04)/8.0;f64 b=(k+0.70)/8.0;
  segment(&!(*mesh),m+s*(w*(0.42-a*0.43)),y+a*a*10.0,m+s*(w*(0.42-b*0.43)),y+b*b*10.0,0.41+k*0.029+delay,0.11,3.10,1.0);
  lower(&!(*mesh),i+1,m,s,w,y,delay);
 };
};
unit(*!BootMesh,f64,f64,f64,f64,f64,f64,bool) wing=fn(mesh,x,s,m,w,t,h,small){
 f64 j=0.0-s;f64 top=t+h*(if(small){0.105}else{0.13});
 segment(&!(*mesh),x+j*8.0,top-9.0,x+j*28.0,top-13.0,0.0,0.14,3.4,0.0);
 upper(&!(*mesh),0,x,j,top,h*0.035,w,if(s>0.0){0.05}else{0.0});
 lower(&!(*mesh),0,m,s,w,t+h*(if(small){0.69}else{0.72}),if(s>0.0){0.032}else{0.0});
};
unit(*!BootMesh,i32,f64,f64,f64,f64,f64) panel_top=fn(mesh,i,x,y,w,j,p){
 if(i<5){f64 k=core.sint_to_float<f64>(i);f64 a=11.0+k*(w-12.0)/5.0;
  segment(&!(*mesh),x+j*a,y,x+j*(a+(w-12.0)*0.113),y,0.675+p*0.04+k*0.018,0.13,2.7,2.0);
  panel_top(&!(*mesh),i+1,x,y,w,j,p);
 };
};
unit(*!BootMesh,i32,f64,f64,f64,f64,f64,f64) panel_trace=fn(mesh,i,x,y,w,j,h,p){
 if(i<4){f64 k=core.sint_to_float<f64>(i);f64 yy=y+j*(8.0+k*h*0.108);f64 dx=15.0+k*7.0;
  segment(&!(*mesh),x+j*dx,yy,x+j*(dx+w*(0.60+0.07*k)),yy,0.685+p*0.03+k*0.042,0.125,1.6,3.0);
  panel_trace(&!(*mesh),i+1,x,y,w,j,h,p);
 };
};
unit(*!BootMesh,f64,f64,f64,f64,bool) panel=fn(mesh,xx,yy,ww,h,second){
 f64 p=if(second){1.0}else{0.0};f64 j=if(second){-1.0}else{1.0};
 f64 x=if(second){xx+ww-2.0}else{xx+2.0};f64 y=if(second){yy+h-1.0}else{yy+1.0};
 f64 w=if(second){min(ww*0.50,118.0)}else{min(ww*0.48,134.0)};
 segment(&!(*mesh),x,y+j*19.0,x,y+j*6.0,0.60+p*0.05,0.13,2.2,2.0);
 segment(&!(*mesh),x,y+j*6.0,x+j*7.0,y,0.63+p*0.05,0.12,2.1,2.0);
 panel_trace(&!(*mesh),0,x,y,w,j,h,p);panel_top(&!(*mesh),0,x,y,w,j,p);
};
f64[4] ticks=[0.21,0.27,0.17,0.24];
unit(*!BootMesh,i32,f64,f64,f64,f64) cross=fn(mesh,i,m,w,t,h){
 if(i<4){f64 k=core.sint_to_float<f64>(i);
 f64 x=m+(if(i%2==0){-1.0}else{1.0})*w*ticks[core.int_extend<u64>(i)];f64 y=t+h*(0.37+0.045*k);
 segment(&!(*mesh),x-5.0,y,x+5.0,y,0.23+k*0.080,0.095,1.75,1.0);segment(&!(*mesh),x,y-5.0,x,y+5.0,0.275+k*0.080,0.077,1.65,1.0);
 cross(&!(*mesh),i+1,m,w,t,h);};
};
unit(*!BootMesh,f64,f64,f64,f64,f64,f64,i32,f64,f64,f64,f64,f64,f64,f64,f64) write_boot=fn(mesh,width,height,sl,sr,st,sb,count,x1,y1,w1,h1,x2,y2,w2,h2){
 f64 l=max(12.0,sl+11.0);f64 r=width-max(12.0,sr+11.0);
 f64 t=max(15.0,st+13.0);f64 b=height-max(17.0,sb+13.0);f64 w=r-l;f64 h=b-t;f64 m=(l+r)*0.5;
 if(w>=210.0&&h>=210.0){
  wing(&!(*mesh),l+w*0.024,-1.0,m,w,t,h,width<650.0);wing(&!(*mesh),r-w*0.024,1.0,m,w,t,h,width<650.0);
  if(count>0){panel(&!(*mesh),x1,y1,w1,h1,false);};if(count>1){panel(&!(*mesh),x2,y2,w2,h2,true);};
  cross(&!(*mesh),0,m,w,t,h);
 };
};
i32(f64,f64,f64,f64,f64,f64,i32,f64,f64,f64,f64,f64,f64,f64,f64) boot=fn(width,height,sl,sr,st,sb,count,x1,y1,w1,h1,x2,y2,w2,h2){
 # OWNERSHIP: Two wings with 1+12+8 segments, up to two panels with 2+4+5, four two-segment crosses.
 u64 capacity=(2*(1+12+8)+2*(2+4+5)+4*2)*6*7;
 f32[capacity] lanes;
 BootMesh buffer={.lanes=lanes;.used=0;};
 write_boot(&!buffer,width,height,sl,sr,st,sb,count,x1,y1,w1,h1,x2,y2,w2,h2);
 i32 words=core.int_trunc<i32>(buffer.used);
 graphics.execute(24,1,34962.0,0.0,0.0,0.0);
 unsafe{graphics.buffer_f32_span(34962,core.pointer_cast<*?u8>(&?buffer.lanes[0]),words,35044);};
 if(words%7==0){words/7}else{0}
};
f64(f64) unit_phase=fn(x){clamp(x,0.0,1.0)};
i32(f64,f64) density=fn(d,maxtex){
 i32 i=core.float_to_sint_trunc<i32>(d);f64 next=if(core.sint_to_float<f64>(i)<d){core.sint_to_float<f64>(i+1)}else{core.sint_to_float<f64>(i)};
 core.float_to_sint_trunc<i32>(min(min(max(1.0,next),4.0),maxtex/512.0))
};
bool cache_visible=false;
bool cache_alert=false;
i32 cache_raster=0;
i32 texture_raster=0;
i32 cache_pending=0;
i32(i32,i32,f64,f64,i32,i32,i32) cache=fn(op,visible,dpr,hardware,changed,moved,warning){
 if(op==0){
  if(visible==0){
   i32 retired=if(cache_visible){8}else{0};
   cache_visible=false;retired
  }else{
   i32 raster=density(dpr,hardware);
   bool resize=raster!=cache_raster;
   i32 repaint=if(resize){7}else{changed&7};
   bool recompose=!cache_visible||moved!=0||repaint!=0;
   cache_raster=raster;cache_visible=true;cache_alert=warning!=0;
   cache_pending=cache_pending|repaint;
   (repaint&(if(cache_alert){7}else{3}))|(if(recompose){8}else{0})|
    (if(resize){16}else{0})|(cache_raster<<8)
  }
 }else{if(op==1){
  if(cache_visible){
   (cache_pending&(if(cache_alert){7}else{3}))|8|
    (if(texture_raster!=cache_raster){16}else{0})|(cache_raster<<8)
  }else{0}
 }else{
  if((changed&16)!=0){texture_raster=cache_raster;};
  cache_pending=cache_pending&((changed&7)^7);
  0
 }}
};
layout=namespace menu_presentation "layout.w";
layout.R(i32) atlas_rect=fn(which){
 if(which==0){layout.rectangle(0.0,0.0,512.0,224.0)}else{
 if(which==1){layout.rectangle(0.0,224.0,512.0,124.0)}else{
 if(which==2){layout.rectangle(0.0,352.0,512.0,90.0)}else{layout.rectangle(512.0,448.0,0.0,0.0)}}}
};
unit(i32) atlas=fn(which){
 if(which>=0&&which<=3){
  layout.R row=atlas_rect(which);
  out.number(which,row.x,row.y,row.w,row.h,0.0);
 };
};
unit(i32,i32) atlas_raster=fn(which,raster){
 if(which>=0&&which<=3){
  layout.R tile=atlas_rect(which);
  f64 scale=core.sint_to_float<f64>(raster);
  out.number(which,tile.x*scale,tile.y*scale,tile.w*scale,tile.h*scale,scale);
 };
};
unit(i32,f64,f64,f64,f64,f64,f64,i32) paint_tile=fn(which,rw,rh,sw,sh,aw,ah,shape){
 f64 width=if(which==0){rw}else{if(which==1){sw}else{aw}};
 f64 height=if(which==0){rh}else{if(which==1){sh}else{ah}};
 layout.R region=atlas_rect(which);
 if(shape==0){out.number(which,width,height,region.w,region.h,0.0);}
 else{out.number(which,region.w/width,region.h/height,0.0,0.0,0.0);};
};
unit(i32) atlas_uv=fn(which){
 layout.R row=atlas_rect(which);layout.R size=atlas_rect(3);
 out.number(which,(row.x+0.7)/size.x,(row.y+0.7)/size.y,(row.x+row.w-0.7)/size.x,(row.y+row.h-0.7)/size.y,0.0);
};
unit(i32,f64,f64,f64,f64) bar_cells=fn(i,x,y,cell,ratio){
 if(i<8){
  f64 k=core.sint_to_float<f64>(i);
  f64 left=x+k*(cell+2.0);
  f64 active=cell*clamp(ratio*8.0-k,0.0,1.0);
  out.number(i,left,y,cell,1.9,active);
  bar_cells(i+1,x,y,cell,ratio);
 };
};
unit(f64,f64,f64,f64) bar=fn(x,y,w,ratio){
 f64 cell=(w-14.0)/8.0;
 if(cell>0.0){bar_cells(0,x,y,cell,ratio);};
};
unit(i32,f64,f64,f64,f64,i32,i32,i32,i32,f64,f64) paint_bar_cells=fn(i,x,y,cell,ratio,base,base_accent,active,active_accent,blur,reset){
 if(i<8){
  f64 k=core.sint_to_float<f64>(i);
  f64 left=x+k*(cell+2.0);
  f64 size=cell*clamp(ratio*8.0-k,0.0,1.0);
  out.number(1,core.sint_to_float<f64>(base),core.sint_to_float<f64>(base_accent),0.0,0.0,0.0);
  out.number(0,left,y,cell,1.9,0.0);
  if(size>0.0){
   out.number(2,blur,0.0,0.0,0.0,0.0);
   out.number(1,core.sint_to_float<f64>(active),core.sint_to_float<f64>(active_accent),0.0,0.0,0.0);
   out.number(0,left,y,size,1.9,0.0);
   out.number(2,reset,0.0,0.0,0.0,0.0);
  };
  paint_bar_cells(i+1,x,y,cell,ratio,base,base_accent,active,active_accent,blur,reset);
 };
};
unit(f64,f64,f64,f64,i32,i32,i32,i32,f64,f64) paint_bar=fn(x,y,w,ratio,base,base_accent,active,active_accent,blur,reset){
 f64 cell=(w-14.0)/8.0;
 if(cell>0.0){paint_bar_cells(0,x,y,cell,ratio,base,base_accent,active,active_accent,blur,reset);};
};
f64(f64,f64,f64) px=fn(v,w,n){clamp(v,-0.9,0.9)*w*0.5+w*0.5-n*0.5};
f64(f64,f64,f64) py=fn(v,h,n){(0.0-clamp(v,-0.86,0.86))*h*0.5+h*0.5-n*0.5};
f64[5] headings=[8.0,0.0,3.141592653589793,1.5707963267948966,-1.5707963267948966];
f32[24] draw_zone=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
f32[24] draw_uv=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
f32[6] draw_motion=[0.0,0.0,0.0,0.0,0.0,0.0];
bool gpu_packet=false;
unit(i32,f64,f64,f64,f64,f64) draw_row=fn(row,x,y,w,h,angle){
 if(gpu_packet){
  u64 slot=core.int_extend<u64>(row);
  draw_zone[slot*4]=core.float_trunc<f32>(x);
  draw_zone[slot*4+1]=core.float_trunc<f32>(y);
  draw_zone[slot*4+2]=core.float_trunc<f32>(w);
  draw_zone[slot*4+3]=core.float_trunc<f32>(h);
  draw_motion[slot]=core.float_trunc<f32>(angle);
 }else{out.number(row,x,y,w,h,angle);};
};
unit(i32) draw_uv_rows=fn(row){
 if(row<3){
  layout.R rect=atlas_rect(row);layout.R size=atlas_rect(3);
  u64 address=core.int_extend<u64>(row)*4;
  draw_uv[address]=core.float_trunc<f32>((rect.x+0.7)/size.x);
  draw_uv[address+1]=core.float_trunc<f32>((rect.y+0.7)/size.y);
  draw_uv[address+2]=core.float_trunc<f32>((rect.x+rect.w-0.7)/size.x);
  draw_uv[address+3]=core.float_trunc<f32>((rect.y+rect.h-0.7)/size.y);
  draw_uv_rows(row+1);
 };
};
unit(i32,f64,f64,f64,f64,f64,f64,f64,f64,i32) projection=fn(kind,x,y,w,h,aw,ah,route,angle,edge){
 if(kind==0){draw_row(3,px(x,w,21.0),py(y,h,21.0),21.0,21.0,if(edge==1){2.0}else{0.0});};
 if(kind==1){draw_row(5,px(x,w,27.0),py(y,h,27.0),27.0,27.0,angle*3.141592653589793/180.0);
 draw_row(2,clamp(px(x,w,0.0)-aw*0.5,8.0,w-aw-8.0),clamp(py(y,h,0.0)-ah-19.0,route+4.0,h-146.0),aw,ah,0.0);};
 if(kind==2){draw_row(4,0.0,0.0,0.0,0.0,if(edge>=0&&edge<=4){headings[core.int_extend<u64>(edge)]}else{8.0});};
};
unit(i32) hide=fn(row){draw_row(row,-1024.0,-1024.0,1.0,1.0,0.0);};
unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,i32,f64,f64,i32,i32,f64,f64,i32,i32,f64,f64,f64) compose=
fn(w,h,aw,ah,ax,ay,awidth,aheight,bx,by,bwidth,bheight,marker,mx,my,aim,target,tx,ty,edge,warning,wx,wy,angle){
 draw_row(0,ax,ay,awidth,aheight,0.0);draw_row(1,bx,by,bwidth,bheight,0.0);
 if(marker!=0){projection(0,mx,my,w,h,0.0,0.0,0.0,0.0,aim);}else{hide(3);};
 if(target!=0){
  layout.R cue=layout.direction_rect(w,h,edge,tx,ty,ax,ay,awidth,aheight,bx,by,bwidth,bheight);
  f64 phase=if(edge>=0&&edge<=4){headings[core.int_extend<u64>(edge)]}else{8.0};
  draw_row(4,cue.x,cue.y,cue.w,cue.h,phase);
 }else{hide(4);};
 if(warning!=0){projection(1,wx,wy,w,h,aw,ah,ay+aheight,angle,0);}else{hide(2);hide(5);};
};
unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,i32,f64,f64,i32,i32,f64,f64,i32,i32,f64,f64,f64) packed_compose=
fn(w,h,aw,ah,ax,ay,awidth,aheight,bx,by,bwidth,bheight,marker,mx,my,aim,target,tx,ty,edge,warning,wx,wy,angle){
 gpu_packet=true;
 compose(w,h,aw,ah,ax,ay,awidth,aheight,bx,by,bwidth,bheight,marker,mx,my,aim,target,tx,ty,edge,warning,wx,wy,angle);
 gpu_packet=false;
 draw_uv_rows(0);
};
unit(i32,f64,f64) path_point=fn(i,x,y){
 out.number(i,x,y,if(i==0){0.0}else{1.0},0.0,0.0);
};
unit(i32,f64,f64) path=fn(kind,w,h){
 if(kind==0){
  path_point(0,10.0,0.0);path_point(1,w,0.0);path_point(2,w,h-9.0);
  path_point(3,w-9.0,h);path_point(4,0.0,h);path_point(5,0.0,10.0);
 };
 if(kind==1){path_point(0,2.0,27.0);path_point(1,2.0,9.0);path_point(2,8.0,3.0);path_point(3,39.0,3.0);};
 if(kind==2){path_point(0,2.0,29.0);path_point(1,2.0,9.0);path_point(2,8.0,3.0);path_point(3,51.0,3.0);};
 if(kind==3){path_point(0,w-43.0,h-2.0);path_point(1,w-8.0,h-2.0);path_point(2,w-2.0,h-9.0);path_point(3,w-2.0,h-25.0);};
 if(kind==4){path_point(0,2.0,25.0);path_point(1,2.0,14.0);path_point(2,7.0,8.0);};
};
std=namespace std "bootstrap.w";
graphics=extern wasm "native_webgl" {
 unit(i32,i32,f64,f64,f64,f64) execute;
 unsafe unit(i32,*?u8,i32,i32) buffer_f32_span;
 unsafe unit(i32,*?u8,i32,i32) uniform_float_span;
};
unit() gpu_spans=fn{
 unsafe{graphics.uniform_float_span(1,core.pointer_cast<*?u8>(&?draw_zone[0]),24,4);
 graphics.uniform_float_span(2,core.pointer_cast<*?u8>(&?draw_uv[0]),24,4);
 graphics.uniform_float_span(3,core.pointer_cast<*?u8>(&?draw_motion[0]),6,1);};
};
copy=extern wasm "visor_art_view" {unsafe unit(*?u8,u32) label;};
unit(std.utf8) say=fn(s){unsafe{copy.label(s.data,core.int_trunc<u32>(s.length));};};
std.utf8 bright_ink="#d9fff7";
std.utf8 caution_ink="#ffd0a1";
i32(i32,i32) color=fn(layer,mode){
 if(layer==0){say(bright_ink);}
 else{if(layer==1){say("#b2f1ec");}
 else{if(layer==2){say(caution_ink);}
 else{if(layer==3){if(mode==2){say(caution_ink);}else{say(bright_ink);};}
 else{if(layer==4){if(mode==0){say("#72e1df");}else{if(mode==2){say(caution_ink);}else{say(bright_ink);};};}
 else{if(layer==5){if(mode==0){say("rgba(117,228,226,.75)");}else{say("rgba(163,241,255,.85)");};}
 else{if(layer==6){if(mode==0){say("#7ce2da");}else{say("#cbfaff");};}
 else{if(layer==7){say("rgba(39,114,132,.53)");}
 else{if(layer==8){say("rgba(129,242,241,.80)");}
 else{if(layer==9){say("rgba(255,180,106,.88)");}
 else{say("rgba(121,221,229,.19)");}}}}}}}}}};
 1
};
unit(i32) chapter=fn(kind){
 if(kind==0){say("Thrust sideways");};
 if(kind==1){say("Match drift");};
 if(kind==2){say("THRUST");};
 if(kind==3){say("Propellant ");};
 if(kind==4){say("O₂ ");};
 if(kind==5){say("m/s");};
 if(kind==6){say("Δv");};
 if(kind==7){say("O₂");};
 if(kind==8){say("km");};
 if(kind==9){say(" · ");};
 if(kind==10){say(" / ");};
 if(kind==11){say(" ");};
};
unit(i32,f64,f64,f64,i32) typography=fn(kind,w,n,i,low){
 f64 index=i;
 if(kind==0){out.number(0,14.0,39.0+index*20.0,if(low==1){17.0}else{19.0},w-24.0,750.0);};
 if(kind==1){out.number(1,14.0,39.0+(max(1.0,n)-1.0)*20.0+19.0+index*15.0,13.0,w-24.0,630.0);};
 if(kind==2){
  f64 col=(w-16.0)/max(1.0,n);out.number(2,10.0+index*col,15.0+(if(low==1){26.0}else{29.0}),if(low==1){13.4}else{16.8},col-8.0,15.0+(if(low==1){29.0}else{34.0}));
 };
 if(kind==3){out.number(3,max(63.0,w*0.58),if(low==1){37.0}else{45.0},w*0.32,0.0,0.0);};
};
%%end
