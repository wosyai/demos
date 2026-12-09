%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
menu_text=namespace orbital "single_browser_opening_menu_text.w";
menu_dom=namespace orbital "single_browser_opening_menu_document.w";
document=namespace orbital "single_browser_lifecycle_document_effects.w";
resources=namespace orbital "single_browser_opening_resources.w";
browser=namespace orbital "single_browser_lifecycle_browser_facts.w";
native_mission=namespace orbital "single_browser_mission_presentation_scope.w";
router=namespace orbital "single_browser_opening_input_router.w";
quality=namespace orbital "single_browser_frame_quality.w";
audio=namespace orbital "single_browser_audio.w";
wasm=namespace orbital "browser_wasm.w";

i32(i32,f64,f64) announce=fn(menu,branded,slot){
 if(menu<=1||(branded!=0.0&&branded!=1.0)||(slot!=4.0&&slot!=5.0)||menu_text.begin(menu)!=1){0}else{
  io.release(io.call2(menu,"opening_copy",io.scalar(branded),io.scalar(slot)));
  i32 copy=menu_text.take();i32 target=document.node("wosy-boot-announcement");
  i32 posted=if(copy>1&&target>1){io.set(target,"textContent",copy)}else{0};
  io.release(target);io.release(copy);posted
 }
};
i32(i32) hide_zoom=fn(menu){
 if(menu<=1||menu_dom.begin(menu)!=1){0}else{
  io.release(io.call0(menu,"zoom_document_hide"));menu_dom.finish()
 }
};
i32(router.FlightInput) refresh_menu=fn(state){
 i32 full=quality.quality();
 if(state.menu<=1||state.flight_engine<=1||audio.status()!=2||full<0||menu_dom.begin(state.menu)!=1){0}else{
  i32 raw=io.call1(audio.synth,"audio_mute",io.scalar(-1.0));
  f64 mute=io.numeric(raw);io.release(raw);
  f64 phase=router.query_one(state.flight_engine,"interface_command",0.0);
  f64 mode=router.query_one(state.flight_engine,"camera_mode",0.0);
  i32 report=if(mute==0.0||mute==1.0){
   io.call8(state.menu,"interface_document_packet",io.scalar(phase),io.scalar(if(browser.hidden()==0){1.0}else{0.0}),
    io.scalar(state.playing),io.scalar(core.sint_to_float<f64>(native_mission.coarse())),io.scalar(mode),
    io.scalar(core.sint_to_float<f64>(full)),io.scalar(1.0-mute),io.scalar(state.active))
  }else{0};
  bool credible=report>1;io.release(report);
  i32 done=menu_dom.finish();if(credible&&done==1){1}else{0}
 }
};
i32(router.FlightInput,i32,i32) focus_panel=fn(state,selector,slot){
 if(selector<=1||slot<21||slot>24||refresh_menu(state)!=1){0}else{
  i32 target=resources.document_role(selector,slot);
  i32 focus=if(target>1){io.get(target,"focus")}else{0};
  i32 options=wasm.import_object();i32 ok=if(focus>1&&io.set(options,"preventScroll",3)==1){1}else{0};
  if(ok==1){io.release(io.call1(target,"focus",io.handle(options)));};
  io.release(options);io.release(focus);io.release(target);ok
 }
};
%%end
