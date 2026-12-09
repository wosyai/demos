%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
types=extern wasm "browser" { i32(i32) kind; };
wasi=extern wasm "wasi_snapshot_preview1" { unit(i32) proc_exit; };
# SOURCE: Generated from the four canonical Flight Session import namespaces.
# SOURCE: Like the original deferred exports, calls before attachment fail.
i32[4] models=[0,0,0,0];
i32() complete=fn{if(models[0]>1&&models[1]>1&&models[2]>1&&models[3]>1){1}else{0}};
std.utf8[27] names_0=["frame_input_alpha","quality_adapt","field_begin","frame_camera_step","interface_command","interface_pause_back","interface_lens","camera_pause_toggle","camera_gesture_effects","select_deck","tick","frame_enter_exercise","opening_attitude","input_advance","hud_view","select_arm","celestial_profile","material_profile","hud_record_value","flight_record_value","network_status","visual_record_value","kit_status","input_status","input_action","input_coast_at","relay_render_ready"];
bool(i32,u64) check_0=fn(node,index){
 if(index==27){true}else{
  i32 item=io.get(node,names_0[index]);bool valid=types.kind(item)==9;io.release(item);
  valid&&check_0(node,index+1)
 }
};
std.utf8[4] names_1=["coast_command","relay_asset_request","relay_asset_ready","relay_asset_native_receipt"];
bool(i32,u64) check_1=fn(node,index){
 if(index==4){true}else{
  i32 item=io.get(node,names_1[index]);bool valid=types.kind(item)==9;io.release(item);
  valid&&check_1(node,index+1)
 }
};
std.utf8[3] names_2=["apple_center","scene_plaque_dismissal","relay_live_observed"];
bool(i32,u64) check_2=fn(node,index){
 if(index==3){true}else{
  i32 item=io.get(node,names_2[index]);bool valid=types.kind(item)==9;io.release(item);
  valid&&check_2(node,index+1)
 }
};
std.utf8[3] names_3=["bytes","opening_field","opening_done"];
bool(i32,u64) check_3=fn(node,index){
 if(index==3){true}else{
  i32 item=io.get(node,names_3[index]);bool valid=types.kind(item)==9;io.release(item);
  valid&&check_3(node,index+1)
 }
};
i32(i32,i32) attach=fn(kind,model){
 if(kind<0||kind>=4||model<=1||types.kind(model)!=7){0}else{
  u64 slot=core.int_extend<u64>(kind);
  bool valid=if(kind==0){check_0(model,0)}else{if(kind==1){check_1(model,0)}else{if(kind==2){check_2(model,0)}else{check_3(model,0)}}};
  if(models[slot]>1||!valid){0}else{models[slot]=io.retain(model);1}
 }
};
i32(u64) require=fn(slot){
 i32 model=models[slot];
 if(model<=1){wasi.proc_exit(86);};model
};
f64(f64,i32,f64) frame_input_alpha=fn(a0,a1,a2){
 i32 out=io.call3(require(0),"frame_input_alpha",io.scalar(a0),io.scalar(core.sint_to_float<f64>(a1)),io.scalar(a2));
 f64 value=io.numeric(out);io.release(out);
 value
};
unit(f64,i32,i32,i32) quality_adapt=fn(a0,a1,a2,a3){
 io.release(io.call4(require(0),"quality_adapt",io.scalar(a0),io.scalar(core.sint_to_float<f64>(a1)),io.scalar(core.sint_to_float<f64>(a2)),io.scalar(core.sint_to_float<f64>(a3))));
};
unit(f64) field_begin=fn(a0){
 io.release(io.call1(require(0),"field_begin",io.scalar(a0)));
};
i32(i32,f64,i32) frame_camera_step=fn(a0,a1,a2){
 i32 out=io.call3(require(0),"frame_camera_step",io.scalar(core.sint_to_float<f64>(a0)),io.scalar(a1),io.scalar(core.sint_to_float<f64>(a2)));
 f64 value=io.numeric(out);io.release(out);
 core.float_to_sint_trunc<i32>(value)
};
i32(i32) interface_command=fn(a0){
 i32 out=io.call1(require(0),"interface_command",io.scalar(core.sint_to_float<f64>(a0)));
 f64 value=io.numeric(out);io.release(out);
 core.float_to_sint_trunc<i32>(value)
};
i32() interface_pause_back=fn{
 i32 out=io.call0(require(0),"interface_pause_back");
 f64 value=io.numeric(out);io.release(out);
 core.float_to_sint_trunc<i32>(value)
};
f64(i32,f64) interface_lens=fn(a0,a1){
 i32 out=io.call2(require(0),"interface_lens",io.scalar(core.sint_to_float<f64>(a0)),io.scalar(a1));
 f64 value=io.numeric(out);io.release(out);
 value
};
i32(i32,i32,i32) camera_pause_toggle=fn(a0,a1,a2){
 i32 out=io.call3(require(0),"camera_pause_toggle",io.scalar(core.sint_to_float<f64>(a0)),io.scalar(core.sint_to_float<f64>(a1)),io.scalar(core.sint_to_float<f64>(a2)));
 f64 value=io.numeric(out);io.release(out);
 core.float_to_sint_trunc<i32>(value)
};
i32(i32,f64,f64) camera_gesture_effects=fn(a0,a1,a2){
 i32 out=io.call3(require(0),"camera_gesture_effects",io.scalar(core.sint_to_float<f64>(a0)),io.scalar(a1),io.scalar(a2));
 f64 value=io.numeric(out);io.release(out);
 core.float_to_sint_trunc<i32>(value)
};
unit(i32) select_deck=fn(a0){
 io.release(io.call1(require(0),"select_deck",io.scalar(core.sint_to_float<f64>(a0))));
};
unit(f32,i32,f32,f32) tick=fn(a0,a1,a2,a3){
 io.release(io.call4(require(0),"tick",io.scalar(core.float_extend<f64>(a0)),io.scalar(core.sint_to_float<f64>(a1)),io.scalar(core.float_extend<f64>(a2)),io.scalar(core.float_extend<f64>(a3))));
};
unit(i32,i32) frame_enter_exercise=fn(a0,a1){
 io.release(io.call2(require(0),"frame_enter_exercise",io.scalar(core.sint_to_float<f64>(a0)),io.scalar(core.sint_to_float<f64>(a1))));
};
unit(i32) opening_attitude=fn(a0){
 io.release(io.call1(require(0),"opening_attitude",io.scalar(core.sint_to_float<f64>(a0))));
};
f64(f64,i32) input_advance=fn(a0,a1){
 i32 out=io.call2(require(0),"input_advance",io.scalar(a0),io.scalar(core.sint_to_float<f64>(a1)));
 f64 value=io.numeric(out);io.release(out);
 value
};
i32() hud_view=fn{
 i32 out=io.call0(require(0),"hud_view");
 f64 value=io.numeric(out);io.release(out);
 core.float_to_sint_trunc<i32>(value)
};
unit(i32) select_arm=fn(a0){
 io.release(io.call1(require(0),"select_arm",io.scalar(core.sint_to_float<f64>(a0))));
};
unit() celestial_profile=fn{
 io.release(io.call0(require(0),"celestial_profile"));
};
unit() material_profile=fn{
 io.release(io.call0(require(0),"material_profile"));
};
f64(i32) hud_record_value=fn(a0){
 i32 out=io.call1(require(0),"hud_record_value",io.scalar(core.sint_to_float<f64>(a0)));
 f64 value=io.numeric(out);io.release(out);
 value
};
f64(i32) flight_record_value=fn(a0){
 i32 out=io.call1(require(0),"flight_record_value",io.scalar(core.sint_to_float<f64>(a0)));
 f64 value=io.numeric(out);io.release(out);
 value
};
f32(i32) network_status=fn(a0){
 i32 out=io.call1(require(0),"network_status",io.scalar(core.sint_to_float<f64>(a0)));
 f64 value=io.numeric(out);io.release(out);
 core.float_trunc<f32>(value)
};
f64(i32) visual_record_value=fn(a0){
 i32 out=io.call1(require(0),"visual_record_value",io.scalar(core.sint_to_float<f64>(a0)));
 f64 value=io.numeric(out);io.release(out);
 value
};
i32() kit_status=fn{
 i32 out=io.call0(require(0),"kit_status");
 f64 value=io.numeric(out);io.release(out);
 core.float_to_sint_trunc<i32>(value)
};
i32() input_status=fn{
 i32 out=io.call0(require(0),"input_status");
 f64 value=io.numeric(out);io.release(out);
 core.float_to_sint_trunc<i32>(value)
};
unit(i32) input_action=fn(a0){
 io.release(io.call1(require(0),"input_action",io.scalar(core.sint_to_float<f64>(a0))));
};
unit(f64) input_coast_at=fn(a0){
 io.release(io.call1(require(0),"input_coast_at",io.scalar(a0)));
};
unit(i32) relay_render_ready=fn(a0){
 io.release(io.call1(require(0),"relay_render_ready",io.scalar(core.sint_to_float<f64>(a0))));
};
i32(i32,i32,i32,i32,i32,i32,i32) coast_command=fn(a0,a1,a2,a3,a4,a5,a6){
 i32 out=io.call7(require(1),"coast_command",io.scalar(core.sint_to_float<f64>(a0)),io.scalar(core.sint_to_float<f64>(a1)),io.scalar(core.sint_to_float<f64>(a2)),io.scalar(core.sint_to_float<f64>(a3)),io.scalar(core.sint_to_float<f64>(a4)),io.scalar(core.sint_to_float<f64>(a5)),io.scalar(core.sint_to_float<f64>(a6)));
 f64 value=io.numeric(out);io.release(out);
 core.float_to_sint_trunc<i32>(value)
};
i32(i32,i32) relay_asset_request=fn(a0,a1){
 i32 out=io.call2(require(1),"relay_asset_request",io.scalar(core.sint_to_float<f64>(a0)),io.scalar(core.sint_to_float<f64>(a1)));
 f64 value=io.numeric(out);io.release(out);
 core.float_to_sint_trunc<i32>(value)
};
i32() relay_asset_ready=fn{
 i32 out=io.call0(require(1),"relay_asset_ready");
 f64 value=io.numeric(out);io.release(out);
 core.float_to_sint_trunc<i32>(value)
};
i32(i32) relay_asset_native_receipt=fn(a0){
 i32 out=io.call1(require(1),"relay_asset_native_receipt",io.scalar(core.sint_to_float<f64>(a0)));
 f64 value=io.numeric(out);io.release(out);
 core.float_to_sint_trunc<i32>(value)
};
f64(i32) apple_center=fn(a0){
 i32 out=io.call1(require(2),"apple_center",io.scalar(core.sint_to_float<f64>(a0)));
 f64 value=io.numeric(out);io.release(out);
 value
};
i32(i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) scene_plaque_dismissal=fn(a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10){
 i32 out=io.call11(require(2),"scene_plaque_dismissal",io.scalar(core.sint_to_float<f64>(a0)),io.scalar(a1),io.scalar(a2),io.scalar(a3),io.scalar(a4),io.scalar(a5),io.scalar(a6),io.scalar(a7),io.scalar(a8),io.scalar(a9),io.scalar(a10));
 f64 value=io.numeric(out);io.release(out);
 core.float_to_sint_trunc<i32>(value)
};
i32(i32,i32) relay_live_observed=fn(a0,a1){
 i32 out=io.call2(require(2),"relay_live_observed",io.scalar(core.sint_to_float<f64>(a0)),io.scalar(core.sint_to_float<f64>(a1)));
 f64 value=io.numeric(out);io.release(out);
 core.float_to_sint_trunc<i32>(value)
};
unit(i32,i32) bytes=fn(a0,a1){
 io.release(io.call2(require(3),"bytes",io.scalar(core.sint_to_float<f64>(a0)),io.scalar(core.sint_to_float<f64>(a1))));
};
unit(i32,i32,i32,i32,i32,i32) opening_field=fn(a0,a1,a2,a3,a4,a5){
 io.release(io.call6(require(3),"opening_field",io.scalar(core.sint_to_float<f64>(a0)),io.scalar(core.sint_to_float<f64>(a1)),io.scalar(core.sint_to_float<f64>(a2)),io.scalar(core.sint_to_float<f64>(a3)),io.scalar(core.sint_to_float<f64>(a4)),io.scalar(core.sint_to_float<f64>(a5))));
};
unit() opening_done=fn{
 io.release(io.call0(require(3),"opening_done"));
};
%%end
