%%start
std = namespace std "bootstrap.w";
math = namespace orbital "presentation.w";
scene=extern wasm "warning_scene" {
 i32(f64) visor_alert;
 f64(i32) visor_alert_value;
};
view=extern wasm "warning_view" {
 unit(i32,f64,f64,f64) ink;
};
native=extern wasm "native_document" {
 unsafe unit(i32,i32,*?u8,u32) stage_text;
 unit(i32,i32) stage_integer;
 unsafe unit(i32,i32,*?u8,u32) present_text;
 unsafe unit(*?u8,u32,i32) hidden;
 unsafe i32(*?u8,u32,*?u8,u32) has_attribute;
 unsafe unit(*?u8,u32,*?u8,u32,*?u8,u32) set_attribute;
 unsafe unit(*?u8,u32,*?u8,u32) erase_attribute;
 unsafe unit(*?u8,u32,*?u8,u32,f64,i32) style_number;
 unsafe unit(*?u8,u32,f64,i32) style_rotation;
};
i32 channel=0;
f64 document_left=0.0;f64 document_top=0.0;f64 document_width=0.0;f64 document_height=0.0;
unit(std.utf8) emit=fn(s){unsafe{native.stage_text(channel,1,s.data,core.int_trunc<u32>(s.length));};};
unit(i32,i32) warning_number=fn(field,value){native.stage_integer(field,value);};
f64(f64,f64,f64) warning_dom_anchor=fn(origin,size,point){origin+size*point};
unit(f64,f64,f64,f64,f64) warning_pose=fn(x,y,ink_x,ink_y,angle){
 view.ink(0,ink_x,ink_y,angle);
  std.utf8 panel="network-visor";
  std.utf8 left="left";std.utf8 top="top";
  std.utf8 icon="network-visor-icon";
  unsafe{
   native.style_number(panel.data,core.int_trunc<u32>(panel.length),left.data,core.int_trunc<u32>(left.length),warning_dom_anchor(document_left,document_width,x),2);
   native.style_number(panel.data,core.int_trunc<u32>(panel.length),top.data,core.int_trunc<u32>(top.length),warning_dom_anchor(document_top,document_height,y),2);
   native.style_rotation(icon.data,core.int_trunc<u32>(icon.length),angle,1);
  };
};
unit(i32,std.utf8) warning_text=fn(address,id){
 unsafe{native.present_text(address,0,id.data,core.int_trunc<u32>(id.length));};
};
unit(i32) warning_visibility=fn(kind){
 std.utf8 panel="network-visor";std.utf8 hidden="aria-hidden";std.utf8 yes="true";
 i32 invisible=if(kind==0){1}else{0};
 i32 has_aria=unsafe{native.has_attribute(panel.data,core.int_trunc<u32>(panel.length),hidden.data,core.int_trunc<u32>(hidden.length))};
 unsafe{native.hidden(panel.data,core.int_trunc<u32>(panel.length),invisible);};
 if(kind==0){
  if(has_aria==0){
   unsafe{native.set_attribute(panel.data,core.int_trunc<u32>(panel.length),hidden.data,core.int_trunc<u32>(hidden.length),yes.data,core.int_trunc<u32>(yes.length));};
  };
 }else{
  if(has_aria==1){
   unsafe{native.erase_attribute(panel.data,core.int_trunc<u32>(panel.length),hidden.data,core.int_trunc<u32>(hidden.length));};
  };
  warning_text(1,"network-visor-accessibility");
  warning_text(2,"network-visor-icon");
  warning_text(0,"network-visor-label");
 };
};
i32(i32,i32,i32,i32,f64,f64,f64,i32) warning_packet=fn(active,playing,visible,camera,depth_a,depth_b,height,objective){
 if(active!=1||playing!=1||visible!=1||camera!=1||!(height>0.0)){0}else{
 i32 kind=scene.visor_alert(depth_b/(1.0+depth_a));
 if(kind<1||kind>4||(kind==1&&objective==17)){0}else{
 if(kind==1){
  warning_pose(0.5,0.5,0.0,0.0,0.0);
  channel=0;emit("Relay dish missing");
  channel=1;emit("Relay dish missing");
  channel=2;emit("⚒");
 }else{
  f64 x=scene.visor_alert_value(0);
  f64 y=scene.visor_alert_value(1);
  f64 dx=scene.visor_alert_value(2);
  f64 dy=scene.visor_alert_value(3);
  f64 raw=scene.visor_alert_value(4);
  f64 seconds=math.clamp(raw,0.0,99.0);
  i32 tenth=core.float_to_sint_trunc<i32>(seconds*10.0+0.5);
  f64 lift=if(kind==2){math.clamp(height*0.058,0.0,48.0)}else{0.0};
  f64 angle=math.atan2(0.0-dy,dx)*180.0/math.PI;
  warning_pose(0.5+0.44*x,0.5-0.42*y-lift/height,0.88*x,0.84*y,angle);
  channel=0;emit("Relay impact · ");warning_number(channel,tenth/10);emit(".");warning_number(channel,tenth%10);emit(" s");
  channel=1;emit("Relay impact · ");warning_number(channel,tenth/10);emit(".");warning_number(channel,tenth%10);emit(" s · ");
  if(kind==4){emit("behind you");}
  else{
   bool has_x=math.abs(x)>0.16;
   bool has_y=math.abs(y)>0.16;
   if(has_x){if(x>0.0){emit("right");}else{emit("left");};};
   if(has_x&&has_y){emit(" and ");};
   if(has_y){if(y>0.0){emit("above");}else{emit("below");};};
   if(!has_x&&!has_y){emit("ahead");};
  };
  channel=2;emit("➜");
 };
 kind
 }}
};
i32(i32,i32,i32,i32,f64,f64,f64,i32,f64,f64,f64) warning_document_packet=fn(active,playing,visible,camera,depth_a,depth_b,height,objective,left,top,width){
 document_left=left;document_top=top;document_width=width;document_height=height;
 i32 kind=warning_packet(active,playing,visible,camera,depth_a,depth_b,height,objective);
 warning_visibility(kind);
 kind
};
mission=extern wasm "warning_mission" {i32(i32) mission_display_value;};
i32(i32,i32,i32,i32,f64,f64,f64,f64,f64,f64) warning_observe_view=fn(active,playing,visible,camera,depth_a,depth_b,height,left,top,width){
 warning_document_packet(active,playing,visible,camera,depth_a,depth_b,height,mission.mission_display_value(0),left,top,width)
};
%%end
