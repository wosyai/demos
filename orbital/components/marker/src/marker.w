%%start
std = namespace std "bootstrap.w";
view = extern wasm "marker_out" {
 unit(i32,f64,f64,i32,i32,f64,f64,f64,i32,i32,i32,i32,f64,f64,f64,f64) frame;
};
native=extern wasm "native_document" {
 unsafe unit(*?u8,i32,*?u8,i32) text;
 unsafe unit(*?u8,i32,i32) hidden;
 unsafe unit(*?u8,i32,*?u8,i32,i32) class_toggle;
 unsafe unit(*?u8,i32,*?u8,i32,f64,i32) style_number;
};
unit(std.utf8,std.utf8) copy=fn(id,s){
 unsafe{native.text(id.data,core.int_trunc<i32>(id.length),s.data,core.int_trunc<i32>(s.length));};
};
unit(std.utf8,i32) hidden=fn(id,hide){
 unsafe{native.hidden(id.data,core.int_trunc<i32>(id.length),hide);};
};
unit(std.utf8,std.utf8,i32) flag=fn(id,name,enabled){
 unsafe{native.class_toggle(id.data,core.int_trunc<i32>(id.length),name.data,core.int_trunc<i32>(name.length),enabled);};
};
unit(std.utf8,std.utf8,f64,i32) style=fn(id,name,value,dimension){
 unsafe{native.style_number(id.data,core.int_trunc<i32>(id.length),name.data,core.int_trunc<i32>(name.length),value,dimension);};
};
unit(std.utf8,f64,f64) position=fn(id,x,y){
 std.utf8 left="left";
 std.utf8 top="top";
 unsafe{
  native.style_number(id.data,core.int_trunc<i32>(id.length),left.data,core.int_trunc<i32>(left.length),50.0+50.0*x,1);
  native.style_number(id.data,core.int_trunc<i32>(id.length),top.data,core.int_trunc<i32>(top.length),50.0-50.0*y,1);
 };
};
unit(i32) waypoint_text=fn(edge){
 if(edge==1){copy("waypoint","▸");}
 else{if(edge==2){copy("waypoint","◂");}
 else{if(edge==3){copy("waypoint","▴");}
 else{if(edge==4){copy("waypoint","▾");}else{copy("waypoint","◇");}}}};
};
unit(i32) reticle_text=fn(code){
 if(code==4){copy("reticle","→");}
 else{if(code==5){copy("reticle","←");}
 else{if(code==6){copy("reticle","↑");}
 else{if(code==7){copy("reticle","↓");}
 else{if(code==8){copy("reticle","❯");}
 else{if(code==9){copy("reticle","❮");}else{copy("reticle","+");}}}}}};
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
 hidden("waypoint",1-target);
 hidden("reticle",1-marker);
 if(target==1){position("waypoint",px,py);};
 if(marker==1){position("reticle",x,y);style("reticle","opacity",alpha,0);};
 flag("reticle","aim-cue",use_flags&1);
 flag("reticle","route-aim",(use_flags>>1)&1);
 if(target==1){waypoint_text(edge);};
 if(marker==1){reticle_text(if(override==0){reticle}else{0});};
};
%%end
