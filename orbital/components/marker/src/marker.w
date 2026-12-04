%%start
std = namespace std "bootstrap.w";
view = extern wasm "marker_out" {
 unsafe unit(i32,*?u8,u32) copy;
 unit(i32,f64,f64,i32,i32,f64,f64,f64,i32,i32,i32,i32,f64,f64,f64,f64) frame;
};
i32 field=0;
unit(std.utf8) text=fn(s){
 unsafe {view.copy(field,s.data,core.int_trunc<u32>(s.length));};
};
unit(i32) waypoint_text=fn(edge){
 field=0;
 if(edge==1){text("▸");}
 else{if(edge==2){text("◂");}
 else{if(edge==3){text("▴");}
 else{if(edge==4){text("▾");}else{text("◇");}}}};
};
unit(i32) reticle_text=fn(code){
 field=1;
 if(code==4){text("→");}
 else{if(code==5){text("←");}
 else{if(code==6){text("↑");}
 else{if(code==7){text("↓");}
 else{if(code==8){text("❯");}
 else{if(code==9){text("❮");}else{text("+");}}}}}};
};
f64(f64) abs=fn(v){if(v<0.0){0.0-v}else{v}};
unit(i32,i32,i32,i32,f64,f64,i32,f64,f64,f64,f64,i32,i32,i32) marker_packet=fn(active,playing,foreground,route,px,py,edge,marker_x,marker_y,opacity,zoom,reticle,flags,override){
 bool live=active==1&&playing==1&&foreground==1;
 i32 target=if(live&&route>0){1}else{0};
 f64 x=marker_x*zoom;
 f64 y=marker_y*zoom;
 f64 alpha=if(zoom!=1.0&&(abs(x)>1.0||abs(y)>1.0)){0.0}else{opacity};
 i32 marker=if(live){1}else{0};
 i32 visible=if(live&&alpha>0.2){1}else{0};
 i32 use_flags=if(override==0){flags}else{0};
 view.frame(target,px,py,edge,marker,x,y,alpha,visible,use_flags&1,(use_flags>>1)&1,
  if((use_flags&3)!=0){1}else{0},50.0+50.0*px,50.0-50.0*py,50.0+50.0*x,50.0-50.0*y);
 if(target==1){waypoint_text(edge);};
 if(marker==1){reticle_text(if(override==0){reticle}else{0});};
};
%%end
