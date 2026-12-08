%%start
std=namespace std "bootstrap.w";
i32(i32,i32) opening_shell=fn(orbital,procedural){
 if(orbital!=0||procedural!=0){0}else{1}
};
i32(i32,i32,f64,f64,f64,f64) opening_value=fn(option,n,a,b,c,d){
 i32 matched=0;
 if((option==0)&&n==7&&a==420914266223.0&&b==416619429993.0&&c==108.0&&d==0.0){matched=1;};
 if((option==1)&&n==10&&a==476748841072.0&&b==429503348835.0&&c==416619298933.0&&d==108.0){matched=1;};
 if((option==2)&&n==1&&a==49.0&&b==0.0&&c==0.0&&d==0.0){matched=1;};
 if((option==3)&&n==4&&a==463864135782.0&&b==108.0&&c==0.0&&d==0.0){matched=1;};
 if((option==4||option==5||option==6)&&n==6&&a==442388250732.0&&b==519697530977.0&&c==0.0&&d==0.0){matched=1;};
 if((option==7)&&n==6&&a==468158316660.0&&b==442388840553.0&&c==0.0&&d==0.0){matched=1;};
 matched
};
i32(i32,f64,f64,f64,f64,i32,f64,f64,f64,f64) opening_request=fn(en,ea,eb,ec,ed,sn,sa,sb,sc,sd){
 opening_shell(opening_value(0,en,ea,eb,ec,ed),opening_value(1,sn,sa,sb,sc,sd))
};
native_query=extern wasm "native_url_query" {
 unsafe i32(*?u8,i32) value_length;
 unsafe i32(*?u8,i32,i32) value_unit;
};
u8[56] query_keys=[101,110,116,114,121,115,117,105,116,101,110,116,114,121,68,101,98,117,103,113,117,97,108,105,116,121,115,107,121,112,114,97,99,116,105,99,97,108,115,116,97,116,105,111,110,70,105,110,105,115,104,100,101,98,117,103];
u64[8] query_begin=[0,5,9,19,26,29,38,51];
i32[8] query_length=[5,4,10,7,3,9,13,5];
i32(i32) opening_value_length=fn(field){
 if(field<0||field>=8){0}else{
  u64 slot=core.int_extend<u64>(field);
  u64 start=query_begin[slot];
  i32 length=query_length[slot];
  unsafe{native_query.value_length(&?query_keys[start],length)}
 }
};
i32(i32,i32) opening_value_unit=fn(field,index){
 if(field<0||field>=8){0}else{
  u64 slot=core.int_extend<u64>(field);
  u64 start=query_begin[slot];
  i32 length=query_length[slot];
  unsafe{native_query.value_unit(&?query_keys[start],length,index)}
 }
};
f64(i32,i32) opening_word=fn(field,index){
 core.sint_to_float<f64>(opening_value_unit(field,index))+
  65536.0*core.sint_to_float<f64>(opening_value_unit(field,index+1))+
  4294967296.0*core.sint_to_float<f64>(opening_value_unit(field,index+2))
};
i32(i32) opening_read_option=fn(field){
 opening_value(field,opening_value_length(field),opening_word(field,0),opening_word(field,3),opening_word(field,6),opening_word(field,9))
};
i32() opening_native_request=fn{
 opening_shell(opening_read_option(0),opening_read_option(1))
};
i32(i32) opening_resource=fn(route){if(route==1){1}else{if(route==0){0}else{-1}}};
# OWNERSHIP: Slot order is engine, mission, session, menu, audio, marker, HUD, pointer, warning, spacecraft program and art, parts, contact, drift, hand, turned mesh, visor and render.
i32(i32) opening_asset_mask=fn(route){
 if(route==1){262143}else{if(route==0){262143-8192}else{-1}}
};
# OWNERSHIP: Stable asset names are declared once here; the packager
# OWNERSHIP: resolves these names to immutable browser resources.
opening_assets=extern wasm "native_boot_resource" { unsafe unit(*?u8,i32) resource_name; };
unit(std.utf8) opening_publish_asset_name=fn(path){
 unsafe{opening_assets.resource_name(path.data,core.int_trunc<i32>(path.length));};
};
unit(i32,i32) opening_graphics_name=fn(kind,index){
 if(kind==0&&index==0){opening_publish_asset_name("webgl2");};
 if(kind==1){
  if(index==0){opening_publish_asset_name("alpha");};
  if(index==1){opening_publish_asset_name("antialias");};
  if(index==2){opening_publish_asset_name("preserveDrawingBuffer");};
 };
 if(kind==2){
  if(index==0){opening_publish_asset_name("MAX_VIEWPORT_DIMS");};
  if(index==1){opening_publish_asset_name("MAX_TEXTURE_SIZE");};
  if(index==2){opening_publish_asset_name("MAX_RENDERBUFFER_SIZE");};
  if(index==3){opening_publish_asset_name("UNMASKED_RENDERER_WEBGL");};
 };
 if(kind==3&&index==0){opening_publish_asset_name("WEBGL_debug_renderer_info");};
};
# OWNERSHIP: Context options and observed graphics capabilities for this surface.
# OWNERSHIP: A capability provider of -1 means the context itself.
i32(i32,i32,i32) opening_graphics_descriptor=fn(kind,index,field){
 if(index==-1){if(kind==1){3}else{if(kind==2){4}else{if(kind==3){1}else{-1}}}}
 else{if(kind==1&&index>=0&&index<3&&field==0){0}
 else{if(kind==2&&index>=0&&index<4&&field==0){if(index==3){0}else{-1}}
 else{-1}}}
};
# OWNERSHIP: Native initialization name, result contract and whether a start is deferred.
i32(i32) opening_module_initializer=fn(consumer){
 if(consumer==2){1}else{if(consumer==0){2}else{
 if(consumer==1||consumer==3||consumer==5||consumer==6||consumer==8){0}else{-1}
 }}
};
unit(i32) opening_module_entry=fn(consumer){
 i32 kind=opening_module_initializer(consumer);
 if(kind==1){opening_publish_asset_name("main");};
 if(kind==0||kind==2){opening_publish_asset_name("_start");};
};
i32(i32,i32) native_module_link_provider=fn(consumer,index){
 if(consumer==17){if(index==-1){5}else{if(index==0){0}else{if(index==1){11}else{if(index==2){15}else{if(index==3){7}else{if(index==4){3}else{-1}}}}}}}else{native_standard_link_provider(consumer,index)}
};
i32(i32,i32) native_standard_link_provider=fn(consumer,index){
 if(consumer==2||consumer==5||consumer==8||consumer==11){
  if(index==-1){if(consumer==5){3}else{2}}
  else{if(index==0){0}
  else{if(index==1){if(consumer==5){11}else{if(consumer==8){1}else{if(consumer==2){3}else{0}}}}
  else{if(consumer==5&&index==2){1}else{-1}}}}
 }else{if(consumer==12){
  if(index==-1){2}else{if(index==0){0}else{if(index==1){11}else{-1}}}
 }else{if(consumer==1||consumer==3||consumer==4||consumer==6||consumer==7||consumer==9||consumer==13||consumer==14||consumer==15){
  if(index==-1){1}else{if(index==0){0}else{-1}}
 }else{if(index==-1){0}else{-1}}}}
};
unit(i32,i32) native_module_link_namespace=fn(consumer,index){
 if(index==0){if(consumer==1){opening_publish_asset_name("mission_scene");};
 if(consumer==2){opening_publish_asset_name("flight_runtime");};
 if(consumer==3){opening_publish_asset_name("menu_flight_engine");};
 if(consumer==4){opening_publish_asset_name("scene");};
 if(consumer==5){opening_publish_asset_name("marker_engine");};
 if(consumer==6){opening_publish_asset_name("flight_hud_engine");};
 if(consumer==7){opening_publish_asset_name("pointer_runtime");};
 if(consumer==8){opening_publish_asset_name("warning_scene");};
 if(consumer==9){opening_publish_asset_name("ship_scene");};
 if(consumer==11){opening_publish_asset_name("relay_parts_scene");};
 if(consumer==12){opening_publish_asset_name("contact_engine");};
 if(consumer==13){opening_publish_asset_name("drift_scene");};
 if(consumer==14){opening_publish_asset_name("apollo_hand_scene");};
 if(consumer==15){opening_publish_asset_name("scene");};
 if(consumer==17){opening_publish_asset_name("render_scene_engine");};};
 if(consumer==12&&index==1){opening_publish_asset_name("contact_cargo");};
 if(consumer==17&&index==1){opening_publish_asset_name("render_scene_cargo");};
 if(consumer==17&&index==2){opening_publish_asset_name("render_scene_parts");};
 if(consumer==17&&index==3){opening_publish_asset_name("render_scene_pointer");};
 if(consumer==17&&index==4){opening_publish_asset_name("render_scene_menu");};
 if(consumer==2&&index==1){opening_publish_asset_name("flight_menu");};
 if(consumer==5&&index==1){opening_publish_asset_name("marker_guide");};
 if(consumer==5&&index==2){opening_publish_asset_name("marker_mission");};
 if(consumer==8&&index==1){opening_publish_asset_name("warning_mission");};
 if(consumer==11&&index==1){opening_publish_asset_name("earth_residency_scene");};
};
# OWNERSHIP: Trusted synchronous record descriptors; same slots are read by the WOSY renderer.
# OWNERSHIP: Fields are 0: native array element type (0 f32, 1 f64), 1: extent (-1 variable),
# OWNERSHIP: 2: retained identity when later producers overwrite the same record.
i32[8] opening_record_types=[1,1,1,1,1,0,1,0];
i32[8] opening_record_extents=[-1,132,37,23,19,6144,64,38];
i32[8] opening_record_stable=[0,0,0,1,0,0,1,1];
i32(i32,i32) opening_record_descriptor=fn(index,field){
 if(index==-1){8}else{if(index<0||index>=8){-1}else{
  u64 slot=core.int_extend<u64>(index);
  if(field==0){opening_record_types[slot]}else{if(field==1){opening_record_extents[slot]}else{if(field==2){opening_record_stable[slot]}else{-1}}}
 }}
};
# OWNERSHIP: Synchronous views into retained presentation rows; no offsets sit in the browser port.
i32[7] opening_window_fields=[0,38,44,46,49,54,0];
i32[7] opening_window_sizes=[38,3,2,2,4,4,15];
i32(i32,i32,i32) opening_record_window=fn(record,window,field){
 i32 index=if(record==6&&window>=0&&window<6){window}else{if(record==3&&window==0){6}else{-1}};
 if(index<0){-1}else{
  u64 slot=core.int_extend<u64>(index);
  if(field==0){opening_window_fields[slot]}else{if(field==1){opening_window_sizes[slot]}else{-1}}
 }
};
unit(i32) opening_record_name=fn(index){
 if(index==0){opening_publish_asset_name("avatar_rig");};
 if(index==1){opening_publish_asset_name("material_art");};
 if(index==2){opening_publish_asset_name("sky_art");};
 if(index==3){opening_publish_asset_name("hud_view");};
 if(index==4){opening_publish_asset_name("earth_tiles");};
 if(index==5){opening_publish_asset_name("entry_shell");};
 if(index==6){opening_publish_asset_name("visual");};
 if(index==7){opening_publish_asset_name("frame");};
};
i32() opening_asset_count=fn{18};
# OWNERSHIP: Download the route receipt first. The remainder is a concurrent
# OWNERSHIP: resource group, with explicit omitted ordinals so consumers keep their roles.
i32(i32,i32,i32) opening_download_slot=fn(route,phase,ordinal){
 i32 mask=opening_asset_mask(route);
 if(mask<0){-1}else{if(phase==0){
  if(ordinal==-1){1}else{if(ordinal==0){2}else{-1}}
 }else{if(phase==1){
  if(ordinal==-1){opening_asset_count()}else{
   if(ordinal>=0&&ordinal<opening_asset_count()&&ordinal!=2&&(mask&(1<<ordinal))!=0){ordinal}else{-1}
  }
 }else{-1}}}
};
# OWNERSHIP: WOSY declares every authored native element handle used by the opening.
std.utf8[30] opening_document_roles=["view","wosy-plaque-link","wosy-plaque-summary","wosy-start-action","wosy-controls-action","wosy-boot-announcement","move-stick","elevation-stick","compact-help","equipment-prompt","objective","help","exercise","flight-speed","desktop-mouse-hint","pause","menu","render-quality","intro","launch-settings","pause-settings","resume","pause-options","pause-controls","pause-back","start","training","reentry","pause-suit-audio","coast"];
unit(i32) opening_document_node=fn(index){
 if(index>=0&&index<30){
  opening_publish_asset_name(opening_document_roles[core.int_extend<u64>(index)]);
 };
};
# OWNERSHIP: Resources select diagnostics, never browser-side feature names.
i32[18] opening_fetch_diagnostics=[5,4,-1,10,8,11,12,13,9,7,7,6,16,15,14,17,18,3];
i32(i32) opening_fetch_diagnostic=fn(slot){
 if(slot==42){19}else{if(slot>=0&&slot<18){opening_fetch_diagnostics[core.int_extend<u64>(slot)]}else{-1}}
};
i32() opening_shader_count=fn{14};
i32() opening_resource_count=fn{84};
# OWNERSHIP: Each loading group declares its first resource, count and prerequisite group.
i32[10] shader_group_first=[47,57,58,60,62,64,66,68,70,18];
i32[10] shader_group_count=[10,1,2,2,2,2,2,2,9,14];
i32[10] shader_group_after=[-1,0,-1,-1,-1,-1,-1,-1,-1,-1];
i32(i32,i32) opening_shader_load=fn(group,field){
 if(group==-1){10}else{
  if(group<0||group>=10){-1}else{
   u64 g=core.int_extend<u64>(group);
   if(field==-2){shader_group_after[g]}
   else{if(field==-1){shader_group_count[g]}
   else{if(field>=0&&field<shader_group_count[g]){shader_group_first[g]+field}else{-1}}}
  }
 }
};
unit(i32) opening_asset_name=fn(slot){
 if(slot==0){opening_publish_asset_name("wasm/engine.wasm");};
 if(slot==1){opening_publish_asset_name("wasm/mission.wasm");};
 if(slot==2){opening_publish_asset_name("wasm/session.wasm");};
 if(slot==3){opening_publish_asset_name("wasm/menu.wasm");};
 if(slot==4){opening_publish_asset_name("wasm/audio.wasm");};
 if(slot==5){opening_publish_asset_name("wasm/marker.wasm");};
 if(slot==6){opening_publish_asset_name("wasm/flight_hud.wasm");};
 if(slot==7){opening_publish_asset_name("wasm/pointer.wasm");};
 if(slot==8){opening_publish_asset_name("wasm/warning.wasm");};
 if(slot==9){opening_publish_asset_name("wasm/spacecraft.wasm");};
 if(slot==10){opening_publish_asset_name("assets/spacecraft-art.mesh");};
 if(slot==11){opening_publish_asset_name("wasm/relay_parts.wasm");};
 if(slot==12){opening_publish_asset_name("wasm/contact_layout.wasm");};
 if(slot==13){opening_publish_asset_name("wasm/drift.wasm");};
 if(slot==14){opening_publish_asset_name("wasm/apollo_hand.wasm");};
 if(slot==15){opening_publish_asset_name("wasm/turned_mesh.wasm");};
 if(slot==16){opening_publish_asset_name("wasm/visor_text.wasm");};
 if(slot==17){opening_publish_asset_name("wasm/render_scene.wasm");};
 if(slot==18){opening_publish_asset_name("web/shaders/host-view-1.glsl");};
 if(slot==19){opening_publish_asset_name("web/shaders/host-skinVertex-2.glsl");};
 if(slot==20){opening_publish_asset_name("web/shaders/host-vs-3.glsl");};
 if(slot==21){opening_publish_asset_name("web/shaders/host-sunShader-4.glsl");};
 if(slot==22){opening_publish_asset_name("web/shaders/host-depthVS-5.glsl");};
 if(slot==23){opening_publish_asset_name("web/shaders/host-depthFS-6.glsl");};
 if(slot==24){opening_publish_asset_name("web/shaders/host-sunCompare-7.glsl");};
 if(slot==25){opening_publish_asset_name("web/shaders/host-earthLightingShader-8.glsl");};
 if(slot==26){opening_publish_asset_name("web/shaders/host-exteriorMaterial-9.glsl");};
 if(slot==27){opening_publish_asset_name("web/shaders/host-fs-10.glsl");};
 if(slot==28){opening_publish_asset_name("web/shaders/host-svs-11.glsl");};
 if(slot==29){opening_publish_asset_name("web/shaders/host-sfs-12.glsl");};
 if(slot==30){opening_publish_asset_name("web/shaders/host-skyCopyFS-13.glsl");};
 if(slot==31){opening_publish_asset_name("web/shaders/exterior-sky-airglow-exteriorSky-1.glsl");};
 if(slot==32){opening_publish_asset_name("assets/relay-debris.mesh");};
 if(slot==33){opening_publish_asset_name("assets/hull-coat-wear.webp");};
 if(slot==34){opening_publish_asset_name("assets/surfaces.jpg");};
 if(slot==35){opening_publish_asset_name("assets/apollo-material.webp");};
 if(slot==36){opening_publish_asset_name("assets/thermal-panel.jpg");};
 if(slot==37){opening_publish_asset_name("assets/pressure-skin.jpg");};
 if(slot==38){opening_publish_asset_name("assets/cargo-fascia.jpg");};
 if(slot==39){opening_publish_asset_name("assets/earth.jpg");};
 if(slot==40){opening_publish_asset_name("assets/moon-relief.webp");};
 if(slot==41){opening_publish_asset_name("assets/apollo-body.glb");};
 if(slot==42){opening_publish_asset_name("wasm/plaque.wasm");};
 if(slot==43){opening_publish_asset_name("web/shaders/apple-physical-vertex-1.glsl");};
 if(slot==44){opening_publish_asset_name("web/shaders/apple-physical-fragment-2.glsl");};
 if(slot==45){opening_publish_asset_name("web/shaders/wosy-wall-plaque-wosy-vertex-1.glsl");};
 if(slot==46){opening_publish_asset_name("web/shaders/wosy-wall-plaque-wosy-fragment-2.glsl");};
 if(slot==47){opening_publish_asset_name("web/shaders/reentry-glow-vertex-1.glsl");};
 if(slot==48){opening_publish_asset_name("web/shaders/reentry-glow-fragment-2.glsl");};
 if(slot==49){opening_publish_asset_name("web/shaders/power-module-drawing-vertex-1.glsl");};
 if(slot==50){opening_publish_asset_name("web/shaders/power-module-drawing-fragment-2.glsl");};
 if(slot==51){opening_publish_asset_name("web/shaders/coolant-cartridge-recessed-vertex-1.glsl");};
 if(slot==52){opening_publish_asset_name("web/shaders/coolant-cartridge-recessed-fragment-2.glsl");};
 if(slot==53){opening_publish_asset_name("web/shaders/field-debris-drawing-vertex-1.glsl");};
 if(slot==54){opening_publish_asset_name("web/shaders/field-debris-drawing-fragment-2.glsl");};
 if(slot==55){opening_publish_asset_name("web/shaders/relay-effects-continuous-vertex-1.glsl");};
 if(slot==56){opening_publish_asset_name("web/shaders/relay-effects-continuous-fragment-2.glsl");};
 if(slot==57){opening_publish_asset_name("web/shaders/cargo-interaction-mix-interactionMix-1.glsl");};
 if(slot==58){opening_publish_asset_name("web/shaders/contact-ink-cargo-cycle-vertex-1.glsl");};
 if(slot==59){opening_publish_asset_name("web/shaders/contact-ink-cargo-cycle-fragment-2.glsl");};
 if(slot==60){opening_publish_asset_name("web/shaders/drift-projection-vertex-1.glsl");};
 if(slot==61){opening_publish_asset_name("web/shaders/drift-projection-fragment-2.glsl");};
 if(slot==62){opening_publish_asset_name("web/shaders/equipment-pick-targetSurface-1.glsl");};
 if(slot==63){opening_publish_asset_name("web/shaders/equipment-pick-pickFragment-2.glsl");};
 if(slot==64){opening_publish_asset_name("web/shaders/hologram-controls-held-vertex-1.glsl");};
 if(slot==65){opening_publish_asset_name("web/shaders/hologram-controls-held-fragment-2.glsl");};
 if(slot==66){opening_publish_asset_name("web/shaders/visor-boot-lidar-wosy-vertex-1.glsl");};
 if(slot==67){opening_publish_asset_name("web/shaders/visor-boot-lidar-wosy-fragment-2.glsl");};
 if(slot==68){opening_publish_asset_name("web/shaders/visor-holograph-thin-vertex-1.glsl");};
 if(slot==69){opening_publish_asset_name("web/shaders/visor-holograph-thin-fragment-2.glsl");};
 if(slot==70){opening_publish_asset_name("web/shaders/apollo-woven-suit-vertex-1.glsl");};
 if(slot==71){opening_publish_asset_name("web/shaders/apollo-woven-suit-fragment-variant-3.glsl");};
 if(slot==72){opening_publish_asset_name("web/shaders/apollo-woven-suit-fragment-variant-4.glsl");};
 if(slot==73){opening_publish_asset_name("web/shaders/apollo-woven-suit-fragment-variant-5.glsl");};
 if(slot==74){opening_publish_asset_name("web/shaders/apollo-woven-suit-fragment-variant-6.glsl");};
 if(slot==75){opening_publish_asset_name("web/shaders/apollo-woven-suit-fragment-variant-7.glsl");};
 if(slot==76){opening_publish_asset_name("web/shaders/apollo-woven-suit-fragment-variant-8.glsl");};
 if(slot==77){opening_publish_asset_name("web/shaders/apollo-woven-suit-fragment-variant-9.glsl");};
 if(slot==78){opening_publish_asset_name("web/shaders/apollo-woven-suit-fragment-2.glsl");};
 if(slot==79){opening_publish_asset_name("assets/earth-detail/");};
 if(slot==80){opening_publish_asset_name("assets/art/kenney-apple.glb");};
 if(slot==81){opening_publish_asset_name("assets/woby-original-chalk.webp");};
 if(slot==82){opening_publish_asset_name("assets/wosy-original-semibold.woff2");};
 if(slot==83){opening_publish_asset_name("assets/wosy-original-annotation.woff2");};
};
i32(i32) opening_resource_version=fn(slot){
 if(slot==34){2}else{if(slot==36){2}else{if(slot==38){1}else{if(slot==39){2}else{if(slot==40){1}else{if(slot==41){1}else{0}}}}}}
};
# OWNERSHIP: Resource assignment records store an unsigned slot and handle index.
i32(i32) opening_material_sources=fn(step){
 if(step<0){6}else{if(step>=6){-1}else{((33+step)<<8)|(if(step==0){5}else{step-1})}}
};
i32(i32,i32,i32,i32,i32) opening_failure=fn(operation,branded,selector_error,installed,reported){
 if(operation==0){
  if(selector_error!=0){7}else{if(installed==0){11}else{
   1+(if(branded!=0){2}else{0})+(if(reported!=0){16}else{0})
  }}
 }else{if(operation==1){
  if(installed!=0){if(reported!=0){16}else{0}}else{if(branded!=0){16}else{0}}
 }else{
  if(operation==2&&branded!=0){2}else{if(operation==3){if(branded!=0){2}else{1}}else{0}}
 }}
};
# OWNERSHIP: Browser effects consume literal UTF-8 synchronously; WOSY owns
# OWNERSHIP: Every target, opening transition and message. No browser address is retained.
opening_doc=extern wasm "native_document" {
 unsafe unit(i32,i32,*?u8,i32,*?u8,i32) listen;
 unsafe unit(i32,i32,i32,*?u8,i32) listen_media;
 unsafe unit(i32,*?u8,i32) declare_media;
 i32(i32) media_matches;
 unsafe unit(i32,i32,*?u8,i32,*?u8,i32,i32) listen_options;
 unsafe unit(i32,i32,i32,*?u8,i32,i32) listen_global_options;
 unsafe unit(*?u8,i32) title;
 unsafe unit(*?u8,i32,*?u8,i32) text;
 unsafe unit(*?u8,i32,*?u8,i32,*?u8,i32) aria;
 unsafe unit(*?u8,i32,*?u8,i32) write_root_data;
 unsafe unit(*?u8,i32) erase_root_data;
 unsafe i32(*?u8,i32) has_text;
 unsafe unit(i32,i32,*?u8,i32) present_text;
 unsafe unit(i32,i32,*?u8,i32) stage_text;
 unit(i32,i32,i32,i32) broadcast_pairs;
 unsafe i32(*?u8,i32,*?u8,i32) root_data_equals;
};
# OWNERSHIP: Opening owns the exact plaque listener topology before flight assets can load.
std.utf8[3] opening_plaque_ids=["wosy-plaque-link","wosy-start-action","wosy-controls-action"];
std.utf8[9] opening_plaque_edges=["focus","blur","pointerenter","pointerleave","pointerdown","pointermove","pointercancel","pointerup","click"];
i32[9] opening_plaque_operations=[7,7,7,7,0,1,2,3,4];
unit(i32) opening_plaque_events=fn(index){
 if(index>=0&&index<27){
  i32 slot=index/9; i32 column=index%9;
  u64 lane=core.int_extend<u64>(column);
  i32 operation=opening_plaque_operations[lane];
  std.utf8 event=opening_plaque_edges[lane];
  if(column>=5&&column<=7){
   unsafe{opening_doc.listen_global_options(0,slot,operation,event.data,core.int_trunc<i32>(event.length),1);};
  }else{
   std.utf8 id=opening_plaque_ids[core.int_extend<u64>(slot)];
   unsafe{opening_doc.listen(slot,operation,id.data,core.int_trunc<i32>(id.length),event.data,core.int_trunc<i32>(event.length));};
  };
  opening_plaque_events(index+1);
 };
};
# OWNERSHIP: Native audio permission and final blur use exact authored document edges.
std.utf8[4] opening_finish_ids=["start","training","reentry","view"];
unit(i32) opening_finish_events=fn(index){
 if(index>=0&&index<4){
  std.utf8 route_id=opening_finish_ids[core.int_extend<u64>(index)];
  std.utf8 event_name=if(index==3){"pointerdown"}else{"click"};
  i32 receipt=if(index==3){1}else{0};
  unsafe{opening_doc.listen_options(receipt,0,route_id.data,core.int_trunc<i32>(route_id.length),event_name.data,core.int_trunc<i32>(event_name.length),1);};
  opening_finish_events(index+1);
 }else{
  if(index==4){
   std.utf8 lost="blur";
   unsafe{opening_doc.listen_global_options(0,2,15,lost.data,core.int_trunc<i32>(lost.length),0);};
  };
 };
};
# OWNERSHIP: Browser control identities and ordered command mapping belong to the opening plan.
std.utf8[8] opening_transport_controls=["view","render-quality","camera","push-off","coast","reset","quality-toggle","relay-asset-retry"];
std.utf8[8] opening_transport_triggers=["webglcontextlost","change","click","click","click","click","click","click"];
i32[8] opening_transport_commands=[0,0,20,1,1,5,1,5];
i32[8] opening_transport_channels=[4,5,0,1,2,0,3,6];
unit(i32) opening_transport_events=fn(index){
 if(index>=0&&index<8){
  u64 offset=core.int_extend<u64>(index);
  std.utf8 route_id=opening_transport_controls[offset];
  std.utf8 event_name=opening_transport_triggers[offset];
  unsafe{opening_doc.listen(opening_transport_channels[offset],opening_transport_commands[offset],route_id.data,core.int_trunc<i32>(route_id.length),event_name.data,core.int_trunc<i32>(event_name.length));};
  opening_transport_events(index+1);
 };
};
# OWNERSHIP: Attach the device preference click at the authorized startup phase.
unit() opening_sound_events=fn{
 std.utf8 id="pause-suit-audio";
 std.utf8 event="click";
 unsafe{opening_doc.listen(0,0,id.data,core.int_trunc<i32>(id.length),event.data,core.int_trunc<i32>(event.length));};
};
# OWNERSHIP: The pointer media constraint is authored by the application.
unit() opening_desktop_events=fn{
 std.utf8 query="(any-pointer: fine) and (any-hover: hover)";
 unsafe{opening_doc.listen_media(0,0,0,query.data,core.int_trunc<i32>(query.length));};
};
i32() opening_desktop_matches=fn{opening_doc.media_matches(0)};
# OWNERSHIP: Renderer and motion policies author their media facts independently of event registration.
unit(i32,std.utf8) opening_declare_media=fn(handle,query){
 unsafe{opening_doc.declare_media(handle,query.data,core.int_trunc<i32>(query.length));};
};
unit() opening_display_facts=fn{
 opening_declare_media(1,"(pointer:coarse)");
 opening_declare_media(2,"(prefers-reduced-motion: reduce)");
};
i32() opening_coarse_pointer=fn{opening_doc.media_matches(1)};
i32() opening_reduced_motion=fn{opening_doc.media_matches(2)};
unit(std.utf8) opening_title=fn(value){
 unsafe{opening_doc.title(value.data,core.int_trunc<i32>(value.length));};
};
unit(std.utf8,std.utf8) opening_text=fn(id,value){
 unsafe{opening_doc.text(id.data,core.int_trunc<i32>(id.length),value.data,core.int_trunc<i32>(value.length));};
};
unit(std.utf8,std.utf8,std.utf8) opening_aria=fn(id,key,value){
 unsafe{opening_doc.aria(id.data,core.int_trunc<i32>(id.length),key.data,core.int_trunc<i32>(key.length),value.data,core.int_trunc<i32>(value.length));};
};
unit(std.utf8,std.utf8) opening_data=fn(key,value){
 unsafe{opening_doc.write_root_data(key.data,core.int_trunc<i32>(key.length),value.data,core.int_trunc<i32>(value.length));};
};
unit(std.utf8) opening_erase_data=fn(key){
 unsafe{opening_doc.erase_root_data(key.data,core.int_trunc<i32>(key.length));};
};
i32(i32) opening_visor_surface=fn(receipt){
 i32 visible=receipt&1;
 if((receipt&2)!=0){
  if(visible!=0){opening_data("orbital-ink","visor");}
  else{opening_erase_data("orbital-ink");};
 };
 visible
};
i32(std.utf8) opening_has_text=fn(id){
 unsafe{opening_doc.has_text(id.data,core.int_trunc<i32>(id.length))}
};
i32(std.utf8,std.utf8) opening_matches_data=fn(key,value){
 unsafe{opening_doc.root_data_equals(key.data,core.int_trunc<i32>(key.length),value.data,core.int_trunc<i32>(value.length))}
};
unit(std.utf8) opening_provided_text=fn(id){
 unsafe{opening_doc.present_text(0,0,id.data,core.int_trunc<i32>(id.length));};
};
unit(i32) opening_host_status=fn(effect){
 if((effect&1)!=0){opening_provided_text("error");};
 if((effect&2)!=0){
  opening_provided_text("wosy-opening-status");
  opening_data("wosy-opening","error");
 };
 if((effect&4)!=0&&opening_native_request()!=0){opening_erase_data("wosy-opening");};
};
unit(i32,std.utf8) opening_signal_text=fn(channel,value){
 unsafe{opening_doc.stage_text(channel,0,value.data,core.int_trunc<i32>(value.length));};
};
unit(i32,i32) opening_signal=fn(phase,reason){
 opening_signal_text(1,"wosy.orbital.entry.v1");
 opening_signal_text(2,if(phase==0){"running"}else{"error"});
 opening_signal_text(3,"kind");
 opening_signal_text(4,"wosy.orbital.entry.v1");
 opening_signal_text(5,"phase");
 opening_signal_text(6,if(phase==0){"running"}else{"error"});
 i32 pairs=if(reason>=1&&reason<=5){
  opening_signal_text(7,"reason");
  opening_signal_text(8,if(reason==1){"opening-selector"}else{if(reason==2){"opening-load"}else{if(reason==3){"apollo"}else{if(reason==4){"html-in-canvas"}else{"plaque-art"}}}});
  3
 }else{2};
 opening_doc.broadcast_pairs(1,2,3,pairs);
};
unit(i32,i32) opening_failure_apply=fn(effect,reason){
 opening_host_status(effect&3);
 if((effect&4)!=0){opening_signal(1,1);};
 if((effect&8)!=0){opening_signal(1,2);};
 if((effect&16)!=0){opening_signal(1,reason);};
};
unit() browser_boot_ready=fn{
 if(opening_native_request()==0){
  opening_title("Orbital / Kestrel Station");
  opening_erase_data("wosy-opening");
 }else{
  opening_aria("wosy-application","label","Wosy station simulation");
  opening_text("wosy-entry-kicker","KESTREL STATION");
  opening_text("wosy-entry-title","Wosy");
  opening_text("wosy-entry-description","A language for agents. Explore the station and its flight systems.");
  opening_data("wosy-brand","");
  opening_data("wosy-opening","loading");
 };
};
unit() browser_boot_load_failed=fn{
 if(opening_matches_data("wosy-opening","error")==0&&opening_has_text("error")==0){
  i32 effect=opening_failure(3,opening_native_request(),0,0,0);
  std.utf8 message="WOSY could not load the station view. Reload to try again.";
  if(effect==1){opening_text("error",message);}
  else{if(effect==2){
   opening_text("wosy-opening-status",message);
   opening_data("wosy-opening","error");
  };};
 };
};
# OWNERSHIP: The opening program, not the native shader bridge, owns composition and ordering.
# OWNERSHIP: Numeric handles in this recipe are private to the opening program.
opening_shader=extern wasm "native_shader" {
 unit(i32) begin;
 unit() begin_concat;
 unsafe unit(i32,*?u8,i32) include;
 unsafe unit(i32,*?u8,i32) packet;
 unit(i32) append;
 unit(i32,i32) append_decimal;
 unit() append_empty;
 unit(i32) bind;
 unit(i32) compose;
 unit(i32) concatenate;
};
unit(i32,std.utf8) opening_include=fn(source,name){
 unsafe{opening_shader.include(source,name.data,core.int_trunc<i32>(name.length));};
};
unit(i32,std.utf8) opening_packet=fn(source,name){
 unsafe{opening_shader.packet(source,name.data,core.int_trunc<i32>(name.length));};
};
# OWNERSHIP: Lazy presentation surface shader shape and packet lanes are authored in WOSY.
unit(i32,i32) opening_plaque_sources=fn(vertex,fragment){
 opening_shader.begin(vertex);
 opening_shader.append(18);
 opening_shader.compose(0);
 opening_shader.begin(fragment);
 opening_shader.append_decimal(0,0);
 opening_shader.append_decimal(0,1);
 opening_shader.append_decimal(0,2);
 opening_shader.append_decimal(0,3);
 opening_shader.append_decimal(0,4);
 opening_shader.append_decimal(0,5);
 opening_shader.append_decimal(0,6);
 opening_shader.append_decimal(0,7);
 opening_shader.append_decimal(0,8);
 opening_shader.compose(1);
};
unit() opening_station_sources=fn{
 # OWNERSHIP: Material-aware geometry.
 opening_shader.begin(20);
 opening_packet(0,"material");
 opening_include(18,"view");
 opening_include(19,"skinVertex");
 opening_shader.bind(0);
 # OWNERSHIP: Light and atmosphere facts inserted independently.
 opening_shader.begin(21);
 opening_packet(1,"sky");
 opening_shader.bind(1);
 opening_shader.begin(25);
 opening_packet(0,"material");
 opening_shader.bind(2);
 opening_shader.begin(26);
 opening_packet(0,"material");
 opening_include(-2,"sun");
 opening_include(24,"sunCompare");
 opening_include(-3,"earthLighting");
 opening_shader.bind(3);
 opening_shader.begin(27);
 opening_shader.append(18);
 opening_shader.append(-4);
 opening_shader.append(62);
 opening_shader.append(57);
 opening_shader.compose(4);
 opening_shader.begin(31);
 opening_packet(1,"sky");
 opening_shader.bind(5);
 opening_shader.begin(29);
 opening_shader.append(18);
 opening_shader.append(-2);
 opening_shader.append(-6);
 opening_shader.compose(6);
 opening_shader.begin(22);
 opening_shader.append(-2);
 opening_shader.append(19);
 opening_shader.compose(7);
};
# OWNERSHIP: Contact ink, drift and selection each consume the shader strings authored here.
unit() opening_projection_sources=fn{
 opening_shader.begin(58);
 opening_shader.compose(0);
 opening_shader.begin(59);
 opening_shader.compose(1);
 opening_shader.begin(60);
 opening_shader.append(18);
 opening_shader.compose(2);
 opening_shader.begin(61);
 opening_shader.compose(3);
 opening_shader.begin(63);
 opening_shader.append(62);
 opening_shader.compose(4);
};
# OWNERSHIP: A stock hull samples station light; the procedural suit uses a shader without station shadow resources.
# OWNERSHIP: Effect and display shader composition, without a mutable browser source registry.
unit() opening_display_sources=fn{
 opening_shader.begin(47);
 opening_shader.append(18);
 opening_shader.compose(0);
 opening_shader.begin(48);
 opening_shader.append(57);
 opening_shader.compose(1);
 opening_shader.begin(49);
 opening_shader.append(18);
 opening_shader.compose(2);
 opening_shader.begin(50);
 opening_shader.append(57);
 opening_shader.compose(3);
 opening_shader.begin(51);
 opening_shader.append(18);
 opening_shader.compose(4);
 opening_shader.begin(52);
 opening_shader.append(57);
 opening_shader.compose(5);
 opening_shader.begin(53);
 opening_shader.append(18);
 opening_shader.compose(6);
 opening_shader.begin(54);
 opening_shader.append(57);
 opening_shader.compose(7);
 opening_shader.begin(55);
 opening_shader.append(18);
 opening_shader.compose(8);
 opening_shader.begin(56);
 opening_shader.append(57);
 opening_shader.compose(9);
 opening_shader.begin(64);
 opening_shader.compose(10);
 opening_shader.begin(65);
 opening_shader.compose(11);
 opening_shader.begin(66);
 opening_shader.compose(12);
 opening_shader.begin(67);
 opening_shader.compose(13);
 opening_shader.begin(68);
 opening_shader.compose(14);
 opening_shader.begin(69);
 opening_shader.compose(15);
 opening_shader.begin(18);
 opening_shader.compose(16);
 opening_shader.begin(23);
 opening_shader.compose(17);
 opening_shader.begin(28);
 opening_shader.compose(18);
 opening_shader.begin(30);
 opening_shader.compose(19);
};
unit(i32) opening_avatar_sources=fn(route){
 if(route==1){
  opening_shader.begin_concat();
  opening_shader.append(-2);
  opening_shader.append(24);
  opening_shader.append(-3);
  opening_shader.concatenate(8);
  opening_shader.begin(71);
  opening_shader.append(-9);
  opening_shader.compose(9);
  opening_shader.begin(78);
  opening_shader.append(-10);
  opening_shader.append(72);
  opening_shader.append(73);
  opening_shader.append(74);
  opening_shader.append(76);
  opening_shader.append(77);
  opening_shader.compose(10);
 }else{if(route==2){
  opening_shader.begin(78);
  opening_shader.append_empty();
  opening_shader.append_empty();
  opening_shader.append_empty();
  opening_shader.append(75);
  opening_shader.append_empty();
  opening_shader.append_empty();
  opening_shader.compose(11);
 };};
 opening_shader.begin(70);
 opening_shader.compose(12);
};
unit(i32) opening_render_sources=fn(route){
 opening_station_sources();
 opening_avatar_sources(route);
};
# OWNERSHIP: Each pipeline names its vertex/fragment within authored source groups.
# OWNERSHIP: 0 display, 1 scene rendering, 2 projection/selection.
i32[36] opening_program_lanes=[
 1,0,1,4,
 0,18,1,6,
 0,18,0,19,
 1,7,0,17,
 1,0,2,4,
 2,2,2,3,
 2,0,2,1,
 0,12,0,13,
 0,10,0,11
];
i32(i32,i32) opening_program_source=fn(slot,lane){
 if(slot==-1&&lane==0){9}else{if(slot>=0&&slot<9&&lane>=0&&lane<4){
  opening_program_lanes[core.int_extend<u64>(slot*4+lane)]
 }else{-1}}
};
i32() opening_visor_program=fn{5};
i32(i32,i32) opening_display_pipeline=fn(slot,lane){
 if(slot<0){if(slot== -1&&lane==0){6}else{-1}}else{
  if(slot>5||lane<0||lane>3){-1}else{
   if(lane==0||lane==2){0}else{
    i32 source=if(slot==opening_visor_program()){14}else{2*slot};
    source+(if(lane==3){1}else{0})
   }
  }
 }
};
# OWNERSHIP: The opening prop fetches its shader pair only when selected by the opening route.
i32(i32,i32) opening_prop_shader_load=fn(group,field){
 if(group==-1){1}else{if(group==0){
  if(field==-2){-1}else{if(field==-1){2}else{if(field>=0&&field<2){43+field}else{-1}}}
 }else{-1}}
};
i32() opening_prop_asset=fn{80};
unit() opening_prop_shader_sources=fn{
 opening_shader.begin(43);
 opening_shader.append(18);
 opening_shader.compose(0);
 opening_shader.begin(44);
 opening_shader.append(57);
 opening_shader.compose(1);
};
%%end
