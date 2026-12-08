%%start
io=namespace orbital "browser_device.w";
std=namespace std "bootstrap.w";
common=namespace orbital "browser_wasm.w";
loader=namespace orbital "browser_component_load.w";
text=namespace orbital "browser_cross_memory_text.w";
engine=namespace orbital "browser_engine_probe.w";
rig=namespace orbital "single_browser_apollo_rig.w";
i32 pose_state=0;
i32 provider=0;
i32 solver_memory=0;
i32 decoder=0;
i32 named_joints=0;
std.utf8[7] scene_names=["field_grip","avatar_object_motion","debris_status","visual_record_value","avatar_station_value","avatar_object_pose","eva_leg_sample"];
std.utf8[9] callback_names=["joint_index","read","pose_fact","report_vector","write","select_contact","report_scalar","knuckle_row","knuckle_count"];
std.utf8[9] callback_symbols=["apollo_joint_index","apollo_read","apollo_pose_fact","apollo_report_vector","apollo_write","apollo_select_contact","apollo_report_scalar","apollo_knuckle_row","apollo_knuckle_count"];
bool(i32,i32,u64) attach_scene=fn(target,source,index){
 if(index==7){true}else{common.export_install(target,scene_names[index],source,scene_names[index])&&attach_scene(target,source,index+1)}
};
bool(i32,i32,u64) attach_view=fn(target,source,index){
 if(index==9){true}else{common.export_install(target,callback_names[index],source,callback_symbols[index])&&attach_view(target,source,index+1)}
};
unit(i32) connect=fn(module){
 i32 scope=common.import_object();i32 scene=common.import_object();i32 view=common.import_object();i32 model=common.import_object();i32 wasi=common.import_object();
 i32 own=io.root(18);
 bool ok=attach_scene(scene,engine.engine_exports(),0)&&attach_view(view,own,0)&&
  common.export_install(model,"joint",own,"apollo_mesh_joint")&&common.export_install(wasi,"proc_exit",own,"probe_exit")&&
  common.namespace_install(scope,"apollo_hand_scene",scene)&&common.namespace_install(scope,"apollo_solve_view",view)&&
  common.namespace_install(scope,"apollo_hand_view",model)&&common.namespace_install(scope,"wasi_snapshot_preview1",wasi);
 if(ok){loader.instantiate(module,scope,283,289);}else{pose_state=-1;};
 io.release(own);io.release(wasi);io.release(model);io.release(view);io.release(scene);io.release(scope);
};
unit() start=fn{
 if(pose_state==0&&engine.engine_exports()>1){
  pose_state=1;decoder=text.decoder();loader.request("./apollo-pose.wasm",280,289);
 };
};
bool(i32) data=fn(value){
 if(named_joints>1){false}else{
  if(rig.load(value)){named_joints=io.get(value,"names");named_joints>1}else{false}
 }
};
unit(i32,i32) event=fn(id,value){
 if(pose_state==1){
  if(id==289){pose_state=-1;}else{
   if(id==280){if(loader.bytes(value,281,289)==0){pose_state=-1;};}else{
    if(id==281){loader.compile(value,282,289);}else{
     if(id==282){connect(value);}else{if(id==283){
      provider=common.exports(value);solver_memory=io.get(provider,"memory");
      io.release(io.call0(provider,"main"));pose_state=2;
     };};
    };
   };
  };
 };
};
i32() status=fn{pose_state};
i32(i32,i32,i32,i32) named_joint=fn(a,an,b,bn){
 if(named_joints<=1||solver_memory<=1||a<0||(an!=0&&an!=4&&an!=5)||bn<=0||bn>64){-1}else{
  i32 collection=io.get(named_joints,if(an==4){"left"}else{if(an==5){"right"}else{"center"}});
  i32 suffix=text.read(decoder,solver_memory,b,bn);
  i32 item=if(collection>1&&suffix>1){io.property(collection,suffix)}else{0};
  f64 value=if(item>1){io.numeric(item)}else{-1.0};
  io.release(item);io.release(suffix);io.release(collection);
  if(value>=0.0&&value<119.0){core.float_to_sint_trunc<i32>(value)}else{-1}
 }
};
bool() solve=fn{
 if(pose_state==2&&named_joints>1){
  io.release(io.call1(engine.engine_exports(),"avatar_station_grip",io.scalar(1.0)));
  io.release(io.call2(provider,"suit_solve_observed",io.scalar(1.0),io.scalar(0.0)));true
 }else{false}
};
%%end
