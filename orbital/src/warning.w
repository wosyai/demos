%%start
std = namespace std "bootstrap.w";
math = namespace orbital "presentation.w";
scene=extern wasm "warning_scene" {
 i32(f64) visor_alert;
 f64(i32) visor_alert_value;
};
view=extern wasm "warning_view" {
 unsafe unit(i32,*?u8,u32) text;
 unit(i32,i32) number;
 unit(f64,f64,f64,f64,f64) pose;
};
i32 channel=0;
unit(std.utf8) emit=fn(s){unsafe{view.text(channel,s.data,core.int_trunc<u32>(s.length));};};
f64(f64,f64,f64) warning_dom_anchor=fn(origin,size,point){origin+size*point};
i32(i32,i32,i32,i32,f64,f64,f64,i32) warning_packet=fn(active,playing,visible,camera,depth_a,depth_b,height,objective){
 if(active!=1||playing!=1||visible!=1||camera!=1||!(height>0.0)){0}else{
 i32 kind=scene.visor_alert(depth_b/(1.0+depth_a));
 if(kind<1||kind>4||(kind==1&&objective==17)){0}else{
 if(kind==1){
  view.pose(0.5,0.5,0.0,0.0,0.0);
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
  view.pose(0.5+0.44*x,0.5-0.42*y-lift/height,0.88*x,0.84*y,angle);
  channel=0;emit("Relay impact · ");view.number(channel,tenth/10);emit(".");view.number(channel,tenth%10);emit(" s");
  channel=1;emit("Relay impact · ");view.number(channel,tenth/10);emit(".");view.number(channel,tenth%10);emit(" s · ");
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
%%end
