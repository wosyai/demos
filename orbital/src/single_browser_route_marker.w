%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
engine=namespace orbital "browser_engine_probe.w";
i32 marker=0;
i32 style=0;
bool visible=false;
f64 previous_x=-2.0;
f64 previous_y=-2.0;
f64 previous_edge=-1.0;
unit() start=fn{
 i32 doc=io.root(0);
 if(doc>1){
  i32 key=io.string("world-waypoint");
  marker=io.call1(doc,"getElementById",io.handle(key));io.release(key);
  if(marker>1){style=io.get(marker,"style");};
 };
 io.release(doc);
};
unit(std.utf8,f64) position=fn(property,value){
 if(style>1){
  i32 key=io.string(property);i32 lane=io.number(value);
  io.release(io.call2(style,"setProperty",io.handle(key),io.handle(lane)));
  io.release(lane);io.release(key);
 };
};
unit() paint=fn{
 if(marker>1){
  f64 target=engine.camera_field(60.0);
  f64 x=engine.camera_field(61.0);f64 y=engine.camera_field(62.0);f64 edge=engine.camera_field(63.0);
  bool drawn=target>0.0&&x==x&&y==y&&edge>=0.0&&edge<5.0&&x>=-1.0&&x<=1.0&&y>=-1.0&&y<=1.0;
  if(drawn!=visible){io.set(marker,"hidden",if(drawn){2}else{3});visible=drawn;};
  if(drawn){
   if(x!=previous_x){position("--waypoint-x",50.0+50.0*x);previous_x=x;};
   if(y!=previous_y){position("--waypoint-y",50.0-50.0*y);previous_y=y;};
   if(edge!=previous_edge){
    position("--waypoint-angle",if(edge==1.0){90.0}else{if(edge==2.0){270.0}else{if(edge==4.0){180.0}else{0.0}}});
    i32 key=io.string("data-edge");i32 name=io.string(if(edge>0.0){"1"}else{"0"});
    io.release(io.call2(marker,"setAttribute",io.handle(key),io.handle(name)));io.release(key);io.release(name);
    previous_edge=edge;
   };
  };
 };
};
%%end
