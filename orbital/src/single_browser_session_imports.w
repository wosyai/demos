%%start
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
std=namespace std "bootstrap.w";

# SOURCE: These import names come from the canonical Flight Session WASM.
# OWNERSHIP: Every entry links a function from a real provider; there are no stubs.
std.utf8[26] engine_names=[
 "hud_record_value","kit_status","input_status","hud_view","input_coast_at",
 "interface_command","input_action","quality_adapt","field_begin","frame_input_alpha",
 "frame_camera_step","visual_record_value","network_status","flight_record_value",
 "relay_render_ready","interface_lens","opening_attitude","frame_enter_exercise",
 "input_advance","select_deck","tick","select_arm","celestial_profile","material_profile",
 "interface_pause_back","camera_pause_toggle"
];
std.utf8[4] menu_names=[
 "coast_command","relay_asset_request","relay_asset_ready","relay_asset_native_receipt"
];
std.utf8[3] relay_names=["relay_live_observed","apple_center","scene_plaque_dismissal"];
std.utf8[8] trace_names=["bytes","opening_field","opening_done","frame_present","frame_lane","opening_length","opening_present","opening_value"];

bool(i32,i32,u64) engine_bind=fn(target,source,index){
 if(index==26){wasm.export_install(target,"camera_gesture_effects",source,"camera_gesture_effects")}else{
  wasm.export_install(target,engine_names[index],source,engine_names[index])&&engine_bind(target,source,index+1)
 }
};
bool(i32,i32,u64) menu_bind=fn(target,source,index){
 if(index==4){true}else{
  wasm.export_install(target,menu_names[index],source,menu_names[index])&&menu_bind(target,source,index+1)
 }
};
bool(i32,i32,u64) relay_bind=fn(target,source,index){
 if(index==3){true}else{
  wasm.export_install(target,relay_names[index],source,relay_names[index])&&relay_bind(target,source,index+1)
 }
};
bool(i32,i32,u64) trace_bind=fn(target,source,index){
 if(index==8){true}else{
  wasm.export_install(target,trace_names[index],source,trace_names[index])&&trace_bind(target,source,index+1)
 }
};
bool(i32,i32,i32,i32,i32) bind_application=fn(imports,engine,menu,relay,trace){
 if(imports<=1||engine<=1||menu<=1||relay<=1||trace<=1){false}else{
  i32 e=wasm.import_object();i32 m=wasm.import_object();
  i32 r=wasm.import_object();i32 t=wasm.import_object();
  bool complete=engine_bind(e,engine,0)&&menu_bind(m,menu,0)&&relay_bind(r,relay,0)&&trace_bind(t,trace,0)&&
   wasm.namespace_install(imports,"flight_runtime",e)&&wasm.namespace_install(imports,"flight_menu",m)&&
   wasm.namespace_install(imports,"flight_relay",r)&&wasm.namespace_install(imports,"flight_trace_view",t);
  io.release(t);io.release(r);io.release(m);io.release(e);complete
 }
};
bool(i32,i32) bind_lifecycle=fn(imports,provider){
 if(imports<=1||provider<=1){false}else{
  i32 life=wasm.import_object();i32 frame=wasm.import_object();i32 exits=wasm.import_object();
  bool complete=wasm.export_install(life,"fact",provider,"opening_lifecycle_fact")&&
   wasm.export_install(life,"effect",provider,"opening_lifecycle_effect")&&
   wasm.export_install(frame,"fact",provider,"opening_frame_fact")&&
   wasm.export_install(frame,"effect",provider,"opening_frame_effect")&&
   wasm.export_install(exits,"proc_exit",provider,"probe_exit")&&
   wasm.namespace_install(imports,"flight_lifecycle_browser",life)&&
   wasm.namespace_install(imports,"flight_frame_browser",frame)&&
   wasm.namespace_install(imports,"wasi_snapshot_preview1",exits);
  io.release(exits);io.release(frame);io.release(life);complete
 }
};
%%end
