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
std.utf8[3] trace_names=["bytes","opening_field","opening_done"];

bool(i32,i32,u64) engine_bind=fn(target,source,index){
 if(index==26){wasm.export_install(target,"camera_gesture_effects",source,"camera_gesture_effects")}else{
  std.utf8 name=engine_names[index];
  wasm.export_install(target,name,source,name)&&engine_bind(target,source,index+1)
 }
};
bool(i32,i32,u64) menu_bind=fn(target,source,index){
 if(index==4){true}else{
  std.utf8 name=menu_names[index];
  wasm.export_install(target,name,source,name)&&menu_bind(target,source,index+1)
 }
};
bool(i32,i32,u64) relay_bind=fn(target,source,index){
 if(index==3){true}else{
  std.utf8 name=relay_names[index];
  wasm.export_install(target,name,source,name)&&relay_bind(target,source,index+1)
 }
};
bool(i32,i32,u64) trace_bind=fn(target,source,index){
 if(index==3){true}else{
  std.utf8 name=trace_names[index];
  wasm.export_install(target,name,source,name)&&trace_bind(target,source,index+1)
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
%%end
