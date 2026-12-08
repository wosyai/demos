%%start
out = extern wasm "menu_layout_view" { unit(i32,f64,f64,f64,f64) rect; };
f64(f64,f64) min=fn(a,b){if(a<b){a}else{b}};
f64(f64,f64) max=fn(a,b){if(a>b){a}else{b}};
f64(f64) safe_inset=fn(raw){if(raw-raw==0.0){raw}else{0.0}};

i32(f64,f64,i32,f64,f64,f64,f64,i32,i32) visor=fn(w,h,coarse,sl,sr,st,sb,leave,slot){
 if(w<260.0||h<250.0){0}else{
  bool portrait=w<650.0; bool low=h<480.0;
  f64 left=max(safe_inset(sl)+9.0,10.0); f64 right=max(safe_inset(sr)+9.0,10.0);
  f64 top=max(safe_inset(st)+54.0,if(low){53.0}else{72.0});
  f64 capacity=w-left-right; bool side=low&&w>=440.0; bool tiny=h<350.0&&w<440.0;
  f64 rw=min(if(side){capacity*0.54}else{if(portrait){capacity*0.88}else{387.0}},capacity);
  f64 rh=if(tiny){84.0}else{if(low){108.0}else{113.0}};
  f64 sw=min(if(side){capacity*0.40}else{if(portrait){capacity*0.69}else{241.0}},capacity);
  f64 sh=if(tiny){48.0}else{54.0};
  f64 route_y=if(leave!=0&&portrait){max(top,h*0.26)}else{top};
  f64 stat_x=if(slot==1){left}else{w-right-sw};
  f64 stat_y=if(slot==1){route_y+rh+8.0}else{
   if(side){top+8.0}else{if(coarse!=0||portrait){max(top+rh+7.0,h-max(148.0,safe_inset(sb)+125.0)-sh)}else{top+8.0}}
  };
  out.rect(0,left,route_y,rw,rh);
  out.rect(1,stat_x,stat_y,sw,sh);
  out.rect(2,min(255.0,capacity*0.82),37.0,if(portrait){1.0}else{0.0},if(low){1.0}else{0.0});
  1
 }
};

struct copy R {f64 x;f64 y;f64 w;f64 h;}
R(f64,f64,f64,f64) rectangle=fn(x,y,w,h){{.x=x;.y=y;.w=w;.h=h;}};
struct copy InterfaceGeometry {R menu;R panel;f64 row_height;f64 gap;}
R(InterfaceGeometry,i32) interface_row_rect=fn(geometry,index){
 R frame=geometry.panel;
 f64 stride=geometry.row_height+geometry.gap;
 rectangle(frame.x+17.0,frame.y+94.0+core.sint_to_float<f64>(index)*stride,max(1.0,frame.w-34.0),geometry.row_height)
};
InterfaceGeometry(f64,f64,f64,f64,f64,f64,i32) interface_geometry=fn(w,h,raw_l,raw_r,raw_t,raw_b,count){
 f64 l=safe_inset(raw_l);f64 r=safe_inset(raw_r);f64 t=safe_inset(raw_t);f64 b=safe_inset(raw_b);
 bool narrow=w<480.0;
 f64 margin=if(narrow){14.0}else{22.0};
 f64 panel_w=max(1.0,min(445.0,w-l-r-margin*2.0));
 f64 menu_w=if(narrow){99.0}else{125.0};
 R trigger=rectangle(w-r-margin-menu_w,t+12.0,menu_w,37.0);
 bool compact=h-t-b<440.0;
 f64 gap=if(compact){4.0}else{7.0};
 f64 n=core.sint_to_float<f64>(count);
 f64 row_h=if(count>0){max(1.0,min(if(compact){42.0}else{47.0},(h-t-b-94.0-(n-1.0)*gap-24.0)/n))}else{0.0};
 f64 panel_h=94.0+n*(row_h+gap)+14.0-gap;
 f64 x=l+(w-l-r-panel_w)/2.0;
 f64 y=t+max(4.0,(h-t-b-panel_h)/2.0);
 {.menu=trigger;.panel=rectangle(x,y,panel_w,panel_h);.row_height=row_h;.gap=gap;}
};
unit(i32,R) present_rectangle=fn(slot,r){out.rect(slot,r.x,r.y,r.w,r.h);};
unit(i32,i32,InterfaceGeometry) rows=fn(i,count,geometry){
 if(i<count){
  present_rectangle(i+2,interface_row_rect(geometry,i));
  rows(i+1,count,geometry);
 };
};
unit(f64,f64,f64,f64,f64,f64,i32) interface=fn(w,h,l,r,t,b,count){
 InterfaceGeometry geometry=interface_geometry(w,h,l,r,t,b,count);
 present_rectangle(0,geometry.menu);
 present_rectangle(1,geometry.panel);
 rows(0,count,geometry);
};
f64(f64,f64,f64) clamp=fn(v,lo,hi){max(lo,min(hi,v))};
bool(R,R) overlaps=fn(a,b){a.x<b.x+b.w&&a.x+a.w>b.x&&a.y<b.y+b.h&&a.y+a.h>b.y};
bool(R,R,R) clear=fn(c,a,b){!overlaps(c,a)&&!overlaps(c,b)};
R(R,f64,f64,R,R,f64,f64) prefer=fn(origin,x,y,a,b,w,h){
 f64 xx=clamp(x,9.0,w-origin.w-9.0);f64 yy=clamp(y,9.0,h-origin.h-9.0);
 R candidate=rectangle(xx,yy,origin.w,origin.h);
 if(clear(candidate,a,b)){candidate}else{origin}
};
R(f64,f64,i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) direction_rect=fn(w,h,edge,u,v,ax,ay,aw,ah,bx,by,bw,bh){
 f64 n=if(edge==0){26.0}else{34.0};
 f64 px=clamp(u,-0.9,0.9)*w*0.5+w*0.5-n*0.5;
 f64 py=-clamp(v,-0.86,0.86)*h*0.5+h*0.5-n*0.5;
 R a=rectangle(ax-5.0,ay-5.0,aw+10.0,ah+10.0);
 R b=rectangle(bx-5.0,by-5.0,bw+10.0,bh+10.0);
 R origin=rectangle(px,py,n,n);
 bool side=edge==1||edge==2;
 f64 edge_x=if(edge==1){w-n-12.0}else{if(edge==2){12.0}else{px}};
 f64 edge_y=if(edge==3){12.0}else{if(edge==4){h-n-12.0}else{py}};
 if(edge!=0){
  origin=rectangle(clamp(edge_x,9.0,w-n-9.0),clamp(edge_y,9.0,h-n-9.0),n,n);
  if(!clear(origin,a,b)){
   if(side){
    origin=prefer(origin,origin.x,max(a.y+a.h,b.y+b.h)+8.0,a,b,w,h);
    if(!clear(origin,a,b)){origin=prefer(origin,origin.x,min(a.y,b.y)-n-8.0,a,b,w,h);};
   }else{
    origin=prefer(origin,max(a.x+a.w,b.x+b.w)+8.0,origin.y,a,b,w,h);
    if(!clear(origin,a,b)){origin=prefer(origin,min(a.x,b.x)-n-8.0,origin.y,a,b,w,h);};
   };
   if(!clear(origin,a,b)){origin=prefer(origin,origin.x,a.y+a.h+8.0,a,b,w,h);};
   if(!clear(origin,a,b)){origin=prefer(origin,origin.x,b.y-n-8.0,a,b,w,h);};
  };
 };
 origin
};
unit(f64,f64,i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) direction_cue=fn(w,h,edge,u,v,ax,ay,aw,ah,bx,by,bw,bh){
 R cue=direction_rect(w,h,edge,u,v,ax,ay,aw,ah,bx,by,bw,bh);
 out.rect(0,cue.x,cue.y,cue.w,cue.h);
};
%%end
