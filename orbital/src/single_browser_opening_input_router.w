%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
browser=namespace orbital "single_browser_opening_pointer_facts.w";
abilities=namespace orbital "single_browser_opening_actions.w";
facts=namespace orbital "single_browser_lifecycle_browser_facts.w";
mission_document=namespace orbital "single_browser_opening_mission_document.w";
canvas_lock=namespace orbital "single_browser_pointer_canvas_lock.w";

struct copy FlightInput {
 i32 session;
 i32 menu;
 i32 pointer_policy;
 i32 active_mission;
 i32 flight_engine;
 f64 active;
 f64 playing;
 f64 paused;
 f64 phase;
 f64 live;
}
f64(i32,std.utf8) queried=fn(target,method){
 i32 result=io.call0(target,method);f64 value=io.numeric(result);io.release(result);value
};
f64(i32,std.utf8,f64) query_one=fn(target,method,a){
 i32 result=io.call1(target,method,io.scalar(a));f64 value=io.numeric(result);io.release(result);value
};
f64(i32) session_phase=fn(session){
 i32 value=io.call4(session,"session",io.scalar(0.0),io.scalar(0.0),io.scalar(0.0),io.scalar(0.0));
 f64 phase=io.numeric(value);io.release(value);phase
};
FlightInput(i32,i32,i32,i32,i32) interpret=fn(session,menu,pointer_policy,mission_owner,engine){
 {
  .session=session;.menu=menu;.pointer_policy=pointer_policy;.active_mission=mission_owner;.flight_engine=engine;
  .active=query_one(session,"flight_activity",0.0);
  .playing=query_one(session,"flight_activity",7.0);
  .paused=if(query_one(engine,"interface_command",0.0)!=0.0){1.0}else{0.0};
  .phase=session_phase(session);.live=queried(session,"flight_input_live");
 }
};
f64(i32) flag_repeat=fn(event){
 i32 value=io.get(event,"repeat");f64 flag=if(value==3){1.0}else{0.0};io.release(value);flag
};
f64() clock=fn{
 i32 timing=io.root(2);f64 ticks=queried(timing,"now");io.release(timing);ticks
};
i32(FlightInput,f64) escape=fn(state,kind){
 i32 result=io.call7(state.menu,"keyboard_observe_escape",io.scalar(kind),io.scalar(state.playing),io.scalar(state.phase),io.scalar(state.active),io.scalar(state.paused),
  io.scalar(query_one(state.flight_engine,"interface_command",0.0)),io.scalar(clock()));
 f64 route=io.numeric(result);io.release(result);
 if(route>0.0){
  io.release(io.call5(state.session,"flight_lifecycle",io.scalar(route),io.scalar(0.0),io.scalar(0.0),io.scalar(0.0),
   io.scalar(core.sint_to_float<f64>(abilities.fine_pointer()))));
 };
 1
};
i32(FlightInput,i32,f64,i32) keyboard=fn(state,slot,down,event){
 if(down!=0.0&&down!=1.0){0}else{
  f64 when=browser.number(event,4);
  if(slot==0&&state.pointer_policy>1){
   f64 kit=queried(state.flight_engine,"kit_status");
   i32 packet=io.call4(state.menu,"keyboard_observe_flight",io.scalar(down),io.scalar(state.active),io.scalar(state.playing),io.scalar(kit));
   io.release(io.call5(state.pointer_policy,"keyboard_route",io.scalar(io.numeric(packet)),io.scalar(down),io.scalar(state.phase),io.scalar(flag_repeat(event)),io.scalar(when)));
   io.release(packet);1
  }else{if(slot==1){escape(state,1.0-down)}
  else{if(slot==2&&state.active_mission>1){
   i32 packet=io.call2(state.menu,"keyboard_observe_mission",io.scalar(down),io.scalar(state.live));
   f64 intent=io.numeric(packet);io.release(packet);
   if(intent!=0.0&&mission_document.begin(state.active_mission)==1){
    io.release(io.call7(state.active_mission,"mission_keyboard_dispatch",io.scalar(intent),io.scalar(down),io.scalar(state.live),
     io.scalar(queried(state.menu,"relay_asset_ready")),io.scalar(state.active),io.scalar(state.playing),io.scalar(state.paused)));
    mission_document.finish(0)
   }else{if(intent==0.0){1}else{0}}
  }else{0}}}
 }
};
i32(FlightInput,i32,i32) thumb=fn(state,slot,operation){
 if(state.pointer_policy<=1||(slot!=6&&slot!=7)||operation<2||operation>4){0}else{
  i32 host=io.root(1);i32 width=io.get(host,"innerWidth");f64 viewport_width=io.numeric(width);
  io.release(width);io.release(host);
  if(viewport_width<=0.0||viewport_width-viewport_width!=0.0){0}else{
   io.release(io.call5(state.pointer_policy,"pointer_observe_thumb",io.scalar(core.sint_to_float<f64>(operation)),io.scalar(core.sint_to_float<f64>(slot-6)),io.scalar(state.active),io.scalar(state.playing),io.scalar(viewport_width)));
   1
  }
 }
};
i32(FlightInput,i32,i32,i32) mission=fn(state,slot,operation,event){
 if(state.active_mission<=1||(operation!=3&&(slot<0||slot>1||operation<0||operation>2))||mission_document.begin(state.active_mission)!=1){0}else{
  f64 asset=queried(state.menu,"relay_asset_ready");
  if(operation==3){
   io.release(io.call2(state.active_mission,"mission_touch_blur_record",io.scalar(state.live),io.scalar(asset)));
  }else{if(slot>=0&&slot<=1&&operation>=0&&operation<=2){
   io.release(io.call5(state.active_mission,"mission_touch_event_record",io.scalar(core.sint_to_float<f64>(operation)),io.scalar(core.sint_to_float<f64>(slot)),io.scalar(browser.number(event,0)),io.scalar(state.live),io.scalar(asset)));
  };};
  mission_document.finish(0)
 }
};
# SOURCE: Press, motion and release always originate on the actual game canvas.
i32(FlightInput,i32,i32,i32,i32,bool) canvas_contact=fn(state,canvas,slot,operation,event,local_roster){
 if(state.pointer_policy<=1||canvas<=1||event<=1){0}else{
  i32 target=io.get(event,"currentTarget");
  i32 trusted=io.get(event,"isTrusted");
  i32 same=if(target>1){io.call1(target,"isSameNode",io.handle(canvas))}else{0};
  bool permitted=trusted==3&&same==3;
  io.release(same);io.release(trusted);io.release(target);
  if(!permitted){0}else{
   bool touch=browser.pointer_type(event,0)==1;
   if(slot==1&&operation==0){
    if(local_roster&&touch){io.release(io.call3(state.pointer_policy,"pointer_observe_roster",io.scalar(1.0),io.scalar(state.active),io.scalar(1.0)));};
    io.release(io.call4(state.pointer_policy,"pointer_observe_press",io.scalar(state.active),io.scalar(state.playing),
     io.scalar(if(canvas_lock.locked(canvas)){1.0}else{0.0}),io.scalar(if(canvas_lock.available(canvas)){1.0}else{0.0})));1
   }else{if(slot==2&&operation==0){
    io.release(io.call1(state.pointer_policy,"pointer_observe_move",io.scalar(state.phase)));1
   }else{if(slot==3&&(operation==0||operation==1)){
    if(local_roster&&touch){io.release(io.call3(state.pointer_policy,"pointer_observe_roster",io.scalar(0.0),io.scalar(0.0),io.scalar(0.0)));};
    io.release(io.call1(state.pointer_policy,"pointer_observe_release",io.scalar(core.sint_to_float<f64>(operation))));
    1
   }else{0}}}
  }
 }
};
i32(FlightInput,i32) wheel=fn(state,canvas){
 if(state.pointer_policy<=1||canvas<=1){0}else{
  i32 extent=io.get(canvas,"clientHeight");f64 height=io.numeric(extent);io.release(extent);
  if(height<=0.0||height-height!=0.0){0}else{
   io.release(io.call4(state.pointer_policy,"pointer_observe_native_wheel",io.scalar(state.active),io.scalar(state.playing),io.scalar(clock()),io.scalar(height)));
   1
  }
 }
};
i32(FlightInput,i32,i32,i32) lifecycle=fn(state,slot,operation,event){
 if(slot==0&&operation==14){abilities.deliver(state.session,event,14,0);1}
 else{if(slot==1&&operation==13){abilities.deliver(state.session,event,13,facts.hidden());1}
 else{if(slot==2&&(operation==2||operation==4)){escape(state,core.sint_to_float<f64>(operation))}else{0}}}
};
%%end
