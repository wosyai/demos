%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
document=namespace orbital "single_browser_opening_mission_document.w";

i32(std.utf8) node=fn(id){
 i32 doc=io.root(0);i32 key=io.string(id);i32 result=io.call1(doc,"getElementById",io.handle(key));
 io.release(key);io.release(doc);result
};
bool(i32,bool) show=fn(target,visible){
 i32 desired=if(visible){2}else{3};i32 current=io.get(target,"hidden");
 bool done=current==desired||io.set(target,"hidden",desired)==1;io.release(current);done
};
bool(bool) panel=fn(mission_visible){
 i32 mission=node("mission-flight");i32 early=node("early-flight");
 bool ready=mission>1&&early>1&&show(mission,mission_visible)&&show(early,!mission_visible);
 io.release(early);io.release(mission);ready
};
i32() coarse=fn{
 i32 window=io.root(1);i32 name=io.string("(pointer: coarse)");i32 query=io.get(window,"matchMedia");
 i32 result=if(query>1){io.call1(window,"matchMedia",io.handle(name))}else{0};
 i32 flag=if(result>1){io.get(result,"matches")}else{0};
 i32 mode=if(flag==3){1}else{0};
 io.release(flag);io.release(result);io.release(query);io.release(name);io.release(window);mode
};
i32(i32,f64,bool,bool,f64) hud=fn(mission,live,have_camera,cargo_ready,now){
 if(mission<=1||document.begin(mission)!=1){0}else{
  i32 capture=io.call7(mission,"mission_hud_capture",io.scalar(5.0),io.scalar(0.0),io.scalar(0.0),io.scalar(0.0),io.scalar(0.0),io.scalar(0.0),io.scalar(0.0));
  f64 held=io.numeric(capture);io.release(capture);
  i32 visible=io.call6(mission,"mission_hud_record",io.scalar(if(live!=0.0&&have_camera){1.0}else{0.0}),
   io.scalar(core.sint_to_float<f64>(coarse())),io.scalar(held),io.scalar(if(have_camera){1.0}else{0.0}),
   io.scalar(if(cargo_ready){1.0}else{0.0}),io.scalar(now));
  f64 result=io.numeric(visible);io.release(visible);
  bool recognized=result==0.0||result==1.0;
  i32 finished=document.finish(if(recognized&&result==1.0){1}else{0});
  if(recognized&&finished==1&&panel(result==1.0)){1}else{0}
 }
};
i32(i32,i32,f64,f64,f64) touch=fn(mission,menu,active,live,relay_ready){
 if(mission<=1||menu<=1||document.begin_touch(mission)!=1){0}else{
  i32 visible=io.call3(mission,"mission_touch_update_record",io.scalar(active),io.scalar(live),io.scalar(relay_ready));
  f64 result=io.numeric(visible);io.release(visible);
  i32 show_buttons=if(result==0.0){0}else{if(result==1.0){1}else{-1}};
  if(document.finish_touch(show_buttons)!=1){0}else{
   io.release(io.call1(menu,"interface_network_controls",io.scalar(result)));1
  }
 }
};
%%end
