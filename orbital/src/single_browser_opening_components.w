%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
load=namespace orbital "browser_component_load.w";
resources=namespace orbital "single_browser_opening_resources.w";
wasm=namespace orbital "browser_wasm.w";
contract=namespace orbital "single_browser_module_contract.w";
menu_events=namespace orbital "single_browser_opening_menu_events.w";
mission_text=namespace orbital "single_browser_opening_mission_document.w";
mission_warning=namespace orbital "single_browser_mission_warning.w";
menu_keyboard=namespace orbital "single_browser_opening_keyboard_facts.w";
menu_animation=namespace orbital "single_browser_opening_menu_animation.w";
menu_timer=namespace orbital "single_browser_opening_menu_timer.w";
menu_art_record=namespace orbital "single_browser_opening_art_record.w";
menu_telemetry=namespace orbital "single_browser_opening_telemetry.w";
menu_text=namespace orbital "single_browser_opening_menu_text.w";
menu_document=namespace orbital "single_browser_opening_menu_document.w";
menu_surface=namespace orbital "single_browser_opening_menu_surface.w";
menu_observation=namespace orbital "single_browser_opening_menu_observation.w";
menu_ink=namespace orbital "single_browser_opening_menu_ink.w";
relay_texture=namespace orbital "single_browser_relay_texture_transaction.w";
relay_contact=namespace orbital "single_browser_relay_contact_ink.w";
relay_equipment=namespace orbital "single_browser_relay_equipment.w";
relay_pages=namespace orbital "single_browser_opening_pages.w";
relay_numeric=namespace orbital "single_browser_numeric_record.w";
relay_json=namespace orbital "single_browser_relay_asset_json.w";
relay_hierarchy=namespace orbital "single_browser_relay_hierarchy.w";
relay_palette=namespace orbital "single_browser_relay_palette.w";
relay_apple_batch=namespace orbital "single_browser_relay_apple_batch.w";
relay_asset_spans=namespace orbital "single_browser_relay_asset_spans.w";
relay_graph=namespace orbital "single_browser_relay_upload_graph.w";
relay_debris_mesh=namespace orbital "single_browser_debris_meshes.w";
relay_apple_geometry=namespace orbital "single_browser_relay_apple_geometry.w";
relay_stock=namespace orbital "single_browser_relay_stock_asset.w";
relay_render=namespace orbital "single_browser_relay_debris.w";
relay_gl=namespace orbital "single_browser_opening_relay_gl.w";
# SOURCE: Canonical Menu and Relay modules must be compiled before linking the runtime providers.
# OWNERSHIP: Only the selector chooses route resources; this port never instantiates them.
i32[4] state=[0,0,0,0];
i32[4] compiled=[0,0,0,0];
i32[4] active=[0,0,0,0];
i32(u64) resource_slot=fn(lane){if(lane==0){3}else{if(lane==1){11}else{if(lane==2){7}else{1}}}};
i32(i32) resource_lane=fn(slot){if(slot==3){0}else{if(slot==11){1}else{if(slot==7){2}else{if(slot==1){3}else{-1}}}}};
i32(u64) fetch_tag=fn(lane){if(lane==3){544}else{if(lane==2){532}else{520+4*core.int_trunc<i32>(lane)}}};
i32(u64) instance_tag=fn(lane){if(lane==3){548}else{if(lane==2){536}else{528+2*core.int_trunc<i32>(lane)}}};
i32(i32,i32,u64) start=fn(selector,route,lane){
 if(lane>=4||selector<=1||route<0||route>1){0}else{
  if(state[lane]!=0){0}else{
   i32 slot=resource_slot(lane);
   i32 result=io.call3(selector,"opening_download_slot",io.scalar(core.sint_to_float<f64>(route)),io.scalar(1.0),io.scalar(core.sint_to_float<f64>(slot)));
   bool selected=io.numeric(result)==core.sint_to_float<f64>(slot);
   io.release(result);
   if(!selected){state[lane]=-1;0}else{
    i32 url=resources.url(selector,slot);
    if(url<=1){io.release(url);0}else{
     i32 fetch=io.root(16);i32 request=io.invoke1(fetch,io.handle(url));
     i32 first_tag=fetch_tag(lane);
     state[lane]=1;io.settle(request,first_tag,first_tag+3);
     io.release(request);io.release(fetch);io.release(url);1
    }
   }
  }
 }
};
unit(i32,i32) event=fn(tag,value){
 if((tag>=520&&tag<=527)||(tag>=532&&tag<=535)||(tag>=544&&tag<=547)){
  u64 lane=if(tag>=544){3}else{if(tag>=532){2}else{core.int_extend<u64>((tag-520)/4)}};
  i32 step=tag-fetch_tag(lane);
  if(step==0&&state[lane]==1){
   if(load.bytes(value,tag+1,tag+3)!=1){state[lane]=-1;}else{state[lane]=2;};
  }else{if(step==1&&state[lane]==2){
   state[lane]=3;load.compile(value,tag+1,tag+2);
  }else{if(step==2&&state[lane]==3){
   compiled[lane]=io.retain(value);state[lane]=4;
  }else{if(step==3&&state[lane]>=1&&state[lane]<=3){state[lane]=-1;};};};};
 };
};
unit(i32,i32) instance_event=fn(tag,value){
 if((tag>=528&&tag<=531)||tag==536||tag==537||tag==548||tag==549){
  u64 lane=if(tag>=548){3}else{if(tag>=536){2}else{core.int_extend<u64>((tag-528)/2)}};
  if(state[lane]==5){
   if(tag!=instance_tag(lane)){state[lane]=-1;}else{
    i32 exports=wasm.exports(value);
    i32 entry=if(exports>1){io.get(exports,"_start")}else{0};
    if(entry<=1){io.release(exports);state[lane]=-1;}else{active[lane]=exports;state[lane]=6;};
    io.release(entry);
   };
  };
 };
};
i32(i32) status=fn(slot){
 i32 lane=resource_lane(slot);if(lane<0){-1}else{state[core.int_extend<u64>(lane)]}
};
i32(i32) module=fn(slot){
 i32 lane=resource_lane(slot);if(lane<0){0}else{u64 i=core.int_extend<u64>(lane);if(state[i]>=4){compiled[i]}else{0}}
};
# SOURCE: These provider names are the imports of the unchanged canonical modules.
std.utf8[9] menu_engine=["hud_record_value","flight_record_value","network_status","entry_flow",
 "camera_mode","kit_status","input_status","debris_pose","network_route"];
std.utf8[4] earth_engine=["globe_tile_lane","globe_tiles_observe","globe_request","globe_retry"];
std.utf8[20] relay_engine=["field_debris_count","flight_record_value","kit_status","relay_part_descriptor",
 "camera_clip","visual_record_value","field_prop","opening_prop","field_ready","network_shape",
 "mission_message","relay_effects","debris_pose","scan_value","field_debris","cargo_cycle",
 "cargo_scene","cargo_compartment","spare_descriptor","cargo_guidance"];
bool(i32,i32,i32,u64) link_exports=fn(group,engine,kind,index){
 u64 length=if(kind==0){9}else{if(kind==1){4}else{20}};
 if(index>=length){true}else{
  bool bound=if(kind==0){wasm.export_install(group,menu_engine[index],engine,menu_engine[index])}
  else{if(kind==1){wasm.export_install(group,earth_engine[index],engine,earth_engine[index])}
  else{wasm.export_install(group,relay_engine[index],engine,relay_engine[index])}};
  bound&&link_exports(group,engine,kind,index+1)
 }
};
i32[4] engine_imports=[0,0,0,0];
i32[4] unresolved=[0,0,0,0];
std.utf8[23] mission_engine=["network_route","mission_message","power_part","interception_guidance","spare_descriptor","camera_clip","power_reseat","cooling_fixture_ready","mission_bearing","cooling_latch_action","cargo_guidance","mission_target","interface_actions","relay_part_focus","debris_control","kit_take","network_release","debris_pose","relay_part_take","kit_status","secondary_input","flight_record_value","visual_record_value"];
bool(i32,i32,u64) mission_engine_links=fn(target,engine,i){
 if(i>=23){true}else{wasm.export_install(target,mission_engine[i],engine,mission_engine[i])&&mission_engine_links(target,engine,i+1)}
};
std.utf8[9] pointer_engine=["tick","input_pointer_at","input_release_at","world_use_ray","input_key_at","network_release","visual_record_value","camera_mode","interface_lens"];
bool(i32,i32,u64) bind_pointer_engine=fn(target,engine,i){
 if(i==9){true}else{wasm.export_install(target,pointer_engine[i],engine,pointer_engine[i])&&bind_pointer_engine(target,engine,i+1)}
};
bool(i32,i32,i32,i32) bind_pointer_base=fn(imports,runtime,events,engine){
 i32 owner=io.root(18);i32 wasi=wasm.import_object();i32 view=wasm.import_object();
 bool complete=bind_pointer_engine(runtime,engine,0)&&wasm.namespace_install(imports,"pointer_runtime",runtime)&&
  wasm.export_install(events,"number",owner,"opening_event_number")&&wasm.export_install(events,"pointer_type",owner,"opening_event_pointer_type")&&wasm.namespace_install(imports,"native_browser_event",events)&&
  wasm.export_install(view,"camera",owner,"opening_pointer_camera")&&wasm.export_install(view,"stick",owner,"opening_pointer_stick")&&wasm.export_install(view,"pick_point",owner,"opening_pointer_pick_point")&&wasm.export_install(view,"view",owner,"opening_pointer_view")&&
  wasm.export_install(view,"request_pointer_lock",owner,"opening_request_canvas_lock")&&
  wasm.export_install(view,"event_output",owner,"opening_canvas_pointer_output")&&wasm.namespace_install(imports,"pointer_view",view)&&
  wasm.export_install(wasi,"proc_exit",owner,"probe_exit")&&wasm.namespace_install(imports,"wasi_snapshot_preview1",wasi);
 io.release(view);io.release(wasi);io.release(owner);complete
};
bool(i32,i32) menu_time_exports=fn(imports,owner){
 i32 document=io.get(imports,"native_document");
 bool ready=document>1&&menu_timer.install(document,owner)&&menu_animation.install(document,owner)&&menu_keyboard.install(document,owner)&&menu_events.install(document,owner);
 io.release(document);ready
};
i32(i32,i32) bind_engine=fn(slot,engine){
 if(engine<=1||module(slot)<=1){0}else{
  u64 lane=core.int_extend<u64>(resource_lane(slot));
  if(engine_imports[lane]>1){1}else{
   i32 imports=wasm.import_object();i32 first=wasm.import_object();i32 second=wasm.import_object();
   bool complete=if(slot==3){
    i32 owner=io.root(18);
    i32 wasi=wasm.import_object();
    bool linked=wasm.export_install(wasi,"proc_exit",owner,"probe_exit")&&wasm.namespace_install(imports,"wasi_snapshot_preview1",wasi)&&
     link_exports(first,engine,0,0)&&wasm.namespace_install(imports,"menu_flight_engine",first)&&menu_text.bind(imports,owner)&&menu_document.bind(imports,owner)&&menu_surface.bind(imports,owner)&&menu_observation.bind(imports,owner)&&menu_ink.bind(imports,owner)&&menu_telemetry.bind(imports,owner)&&menu_art_record.bind(imports,owner)&&menu_time_exports(imports,owner)&&relay_gl.bind_menu(imports,owner);
    io.release(wasi);io.release(owner);linked
   }else{if(slot==7){bind_pointer_base(imports,first,second,engine)}else{if(slot==1){
    i32 owner=io.root(18);
    bool effects=if(mission_warning.declared()){
     wasm.export_install(second,"effect",owner,"opening_mission_browser_effect")&&wasm.namespace_install(imports,"mission_browser",second)
    }else{true};
    bool linked=effects&&mission_engine_links(first,engine,0)&&wasm.namespace_install(imports,"mission_scene",first)&&mission_text.install(imports,owner)&&menu_events.install_mission(imports,owner);
    io.release(owner);linked
   }else{
    i32 owner=io.root(18);
    i32 wasi=wasm.import_object();
    bool linked=wasm.export_install(wasi,"proc_exit",owner,"probe_exit")&&wasm.namespace_install(imports,"wasi_snapshot_preview1",wasi)&&
     link_exports(first,engine,1,0)&&link_exports(second,engine,2,0)&&
     wasm.namespace_install(imports,"earth_residency_scene",first)&&wasm.namespace_install(imports,"relay_parts_scene",second)&&
     relay_json.bind(imports,owner)&&relay_hierarchy.bind(imports,owner)&&relay_palette.bind(imports,owner)&&relay_apple_batch.bind(imports,owner)&&relay_asset_spans.bind(imports,owner)&&relay_graph.bind(imports,owner)&&relay_debris_mesh.bind(imports,owner)&&relay_apple_geometry.bind(imports,owner)&&relay_stock.bind(imports,owner)&&relay_render.bind_indexed(imports,owner)&&relay_gl.bind(imports,owner)&&relay_numeric.bind(imports,owner)&&relay_pages.bind(imports,owner)&&relay_equipment.bind(imports,owner)&&relay_contact.bind(imports,owner)&&relay_texture.bind(imports,owner);
    io.release(wasi);io.release(owner);linked
   }}};
   io.release(second);io.release(first);
   if(complete){
    i32 absent=contract.missing(module(slot),imports);
    if(absent>1){
     engine_imports[lane]=imports;unresolved[lane]=absent;
     # SOURCE: A compiled module is not a live provider. Instantiate only the
     # SOURCE: exact binary after every declared import has a real callable.
     if(contract.size(absent)==0){
      i32 tag=instance_tag(lane);
      state[lane]=5;load.instantiate(compiled[lane],imports,tag,tag+1);
     };
     1
    }else{io.release(imports);0}
   }else{io.release(imports);0}
  }
 }
};
i32(i32) has_engine=fn(slot){
 i32 lane=resource_lane(slot);if(lane>=0&&engine_imports[core.int_extend<u64>(lane)]>1){1}else{0}
};
i32(i32) missing=fn(slot){
 i32 lane=resource_lane(slot);
 i32 deps=if(lane>=0){unresolved[core.int_extend<u64>(lane)]}else{0};
 if(deps>1){io.retain(deps)}else{0}
};
i32(i32) missing_count=fn(slot){
 i32 deps=missing(slot);
 i32 count=contract.size(deps);
 io.release(deps);count
};
i32(i32) initialized=fn(slot){
 i32 lane=resource_lane(slot);
 if(lane<0){0}else{u64 i=core.int_extend<u64>(lane);if(state[i]==7){active[i]}else{0}}
};
unit(i32) reject=fn(slot){
 i32 index=resource_lane(slot);
 if(index>=0){
  u64 lane=core.int_extend<u64>(index);
  io.release(active[lane]);active[lane]=0;state[lane]=-1;
 };
};
i32(i32) initialize=fn(slot){
 i32 index=resource_lane(slot);
 if(index<0){0}else{
  u64 lane=core.int_extend<u64>(index);
  if(state[lane]!=6||active[lane]<=1){0}else{
   io.release(io.call0(active[lane],"_start"));
   state[lane]=7;active[lane]
  }
 }
};
%%end
