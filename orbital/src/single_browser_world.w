%%start
sky=namespace orbital "single_browser_sky.w";
engine=namespace orbital "browser_engine_probe.w";
io=namespace orbital "browser_device.w";
std=namespace std "bootstrap.w";
station=namespace orbital "single_browser_station.w";
mouse=namespace orbital "single_browser_mouse.w";
telemetry=namespace orbital "single_browser_telemetry.w";
celestial=namespace orbital "single_browser_celestial.w";
viewport=namespace orbital "single_browser_viewport.w";
labels=namespace orbital "single_browser_labels.w";
audio=namespace orbital "single_browser_audio.w";
actions=namespace orbital "single_browser_actions.w";
cargo=namespace orbital "single_browser_cargo.w";
marker=namespace orbital "single_browser_route_marker.w";
relay=namespace orbital "single_browser_relay_debris.w";
objectives=namespace orbital "single_browser_mission_copy.w";
rock_mesh=namespace orbital "single_browser_debris_meshes.w";
apollo=namespace orbital "single_browser_apollo_draw.w";
kenney_apple=namespace orbital "single_browser_kenney_apple.w";
apollo_link=namespace orbital "single_browser_apollo_link.w";
apollo_rig=namespace orbital "single_browser_apollo_rig.w";
opening_query=namespace orbital "single_browser_opening_query.w";
opening_link=namespace orbital "single_browser_opening_link.w";
opening_imports=namespace orbital "single_browser_session_imports.w";
opening_session=namespace orbital "single_browser_session_boot.w";
opening_selector=namespace orbital "single_browser_selector_boot.w";
opening_session_fetch=namespace orbital "single_browser_session_fetch.w";
opening_components=namespace orbital "single_browser_opening_components.w";
opening_module_contract=namespace orbital "single_browser_module_contract.w";
i32(i32,i32) opening_module_missing=fn(module,imports){opening_module_contract.missing(module,imports)};
i32(i32) opening_component_missing=fn(slot){opening_components.missing(slot)};
i32(i32) opening_component_missing_count=fn(slot){opening_components.missing_count(slot)};

opening_actions=namespace orbital "single_browser_opening_actions.w";
opening_relay_json=namespace orbital "single_browser_relay_asset_json.w";
opening_hierarchy=namespace orbital "single_browser_relay_hierarchy.w";
opening_palette=namespace orbital "single_browser_relay_palette.w";
opening_apple_batch=namespace orbital "single_browser_relay_apple_batch.w";
opening_asset=namespace orbital "single_browser_relay_asset_spans.w";
opening_upload=namespace orbital "single_browser_relay_upload_graph.w";
opening_apple_geometry=namespace orbital "single_browser_relay_apple_geometry.w";
opening_stock=namespace orbital "single_browser_relay_stock_asset.w";
opening_relay_gl=namespace orbital "single_browser_opening_relay_gl.w";
i32(i32,i32,i32,i32,i32) opening_relay_gl_begin=fn(module,gl,p,items,locations){opening_relay_gl.begin(module,gl,p,items,locations)};
i32() opening_relay_gl_finish=fn{opening_relay_gl.finish()};
unit(i32,i32,i32) opening_relay_gl_define=fn(p,n,s){opening_relay_gl.define(p,n,s);};
unit(i32,i32,f64,f64,f64,f64) opening_relay_gl_execute=fn(o,s,a,b,c,d){opening_relay_gl.execute(o,s,a,b,c,d);};
unit(i32,i32,i32,i32) opening_relay_gl_float_span=fn(s,p,n,w){opening_relay_gl.float_span(s,p,n,w);};
unit(i32,i32,i32,i32,i32,i32) opening_relay_gl_attribute=fn(i,n,f,v,s,o){opening_relay_gl.attribute(i,n,f,v,s,o,false);};
unit(i32,i32,i32,i32,i32) opening_relay_gl_integer_attribute=fn(i,n,f,s,o){opening_relay_gl.attribute(i,n,f,0,s,o,true);};
i32(i32,i32) opening_relay_gl_bind=fn(imports,owner){if(opening_relay_gl.bind(imports,owner)){1}else{0}};

i32(f64,f64,f64) opening_indexed_scene_begin=fn(w,h,p){relay.begin_indexed(w,h,p)};
i32() opening_indexed_scene_end=fn{relay.end_indexed()};
unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) opening_indexed_scene_submit=fn(i,x,y,z,r,s,a,b,c,d,e,f,g,h,j){
 relay.indexed(i,x,y,z,r,s,a,b,c,d,e,f,g,h,j);
};
i32(i32,i32) opening_indexed_scene_bind=fn(imports,owner){if(relay.bind_indexed(imports,owner)){1}else{0}};

i32(i32) opening_stock_begin=fn(context){opening_stock.begin(context)};
i32() opening_stock_end=fn{opening_stock.end()};
i32(i32) opening_stock_word=fn(i){opening_stock.word(i)};
i32(i32) opening_stock_latin=fn(i){opening_stock.latin(i)};
i32(i32) opening_stock_hash_byte=fn(i){opening_stock.hash_byte(i)};
i32(i32) opening_stock_joint=fn(i){opening_stock.joint(i)};
f32(i32) opening_stock_weight=fn(i){opening_stock.weight(i)};
i32(i32) opening_stock_triangle=fn(i){opening_stock.triangle_index(i)};
i32(i32) opening_stock_covered=fn(i){opening_stock.covered(i)};
unit(i32,i32) opening_stock_vertex=fn(i,a){opening_stock.vertex(i,a);};
unit(i32,i32,i32) opening_stock_keep=fn(a,b,c){opening_stock.keep(a,b,c);};
i32(i32,i32) opening_stock_bind=fn(imports,owner){if(opening_stock.bind(imports,owner)){1}else{0}};

i32(i32,i32) opening_apple_geometry_begin=fn(parts,triangles){opening_apple_geometry.begin(parts,triangles)};
i32() opening_apple_geometry_end=fn{opening_apple_geometry.end()};
f64(i32) opening_apple_triangle_index=fn(i){opening_apple_geometry.triangle_index(i)};
i32(i32) opening_apple_position_words=fn(i){opening_apple_geometry.position_words(i)};
f64(i32,i32,i32) opening_apple_coordinate_read=fn(p,i,a){opening_apple_geometry.coordinate_read(p,i,a)};
unit(i32,i32,f64,f64,f64) opening_apple_coordinate_write=fn(p,i,x,y,z){opening_apple_geometry.coordinate_write(p,i,x,y,z);};
i32(i32,i32) opening_apple_geometry_bind=fn(imports,owner){if(opening_apple_geometry.bind(imports,owner)){1}else{0}};

i32() opening_upload_begin=fn{opening_upload.begin()};
i32() opening_upload_finish=fn{opening_upload.finish()};
unit(i32) opening_upload_image=fn(i){opening_upload.image(i);};
unit(i32,i32,i32,i32,i32,i32,f64,f64,f64,f64) opening_upload_part=fn(f,i,n,x,j,w,r,g,b,a){opening_upload.part(f,i,n,x,j,w,r,g,b,a);};
unit(i32,i32,i32,i32,i32) opening_upload_vertex=fn(s,i,w,f,n){opening_upload.vertex(s,i,w,f,n);};
unit(i32,i32,i32,i32,i32,i32,i32,f64,f64,f64,f64) opening_upload_apple_part=fn(p,n,u,i,f,t,l,r,g,b,a){opening_upload.apple(p,n,u,i,f,t,l,r,g,b,a);};
i32(i32,i32) opening_upload_bind=fn(imports,owner){if(opening_upload.bind(imports,owner)){1}else{0}};

i32(i32,i32) opening_asset_begin=fn(asset,module){opening_asset.begin(asset,module)};
i32() opening_asset_finish=fn{opening_asset.finish()};
unit(i32,f64,f64) opening_asset_typed_view=fn(k,p,n){opening_asset.typed_view(k,p,n);};
unit(f64,f64,i32) opening_asset_blob_view=fn(p,n,m){opening_asset.blob_view(p,n,m);};
unit(i32,i32,i32) opening_asset_packed_input=fn(p,s,n){opening_asset.packed_input(p,s,n);};
unit(i32,i32,i32) opening_asset_packed_output=fn(p,n,k){opening_asset.packed_output(p,n,k);};
unit(i32,i32) opening_asset_white_pixel=fn(p,n){opening_asset.white_pixel(p,n);};
i32() opening_asset_integer_begin=fn{opening_asset.integer_begin()};
unit(i32,i32) opening_asset_integer_lane=fn(k,v){opening_asset.integer_lane(k,v);};
i32(i32) opening_asset_integer_take=fn(k){opening_asset.integer_take(k)};
unit() opening_asset_integer_end=fn{opening_asset.integer_end();};
i32(i32,i32) opening_asset_bind=fn(imports,owner){if(opening_asset.bind(imports,owner)){1}else{0}};

i32(i32,i32) opening_apple_batch_begin=fn(resources,numbers){opening_apple_batch.begin(resources,numbers)};
i32() opening_apple_batch_end=fn{opening_apple_batch.end()};
i32(i32) opening_apple_batch_select=fn(row){opening_apple_batch.select(row)};
f64(i32,i32) opening_apple_batch_value=fn(row,lane){opening_apple_batch.value(row,lane)};
i32(i32) opening_apple_batch_resource=fn(slot){opening_apple_batch.resource(slot)};
i32(i32,i32) opening_apple_batch_bind=fn(imports,owner){if(opening_apple_batch.bind(imports,owner)){1}else{0}};

i32(i32,i32,i32,i32,i32) opening_palette_begin=fn(module,joints,order,inverse,target){opening_palette.begin(module,joints,order,inverse,target)};
i32() opening_palette_end=fn{opening_palette.end()};
unit(i32,i32,i32,i32,i32) opening_palette_banks=fn(w,i,s,n,m){opening_palette.inspect_banks(w,i,s,n,m);};
unit(i32,i32,i32,i32) opening_palette_source_joint=fn(j,a,b,n){opening_palette.source_joint(j,a,b,n);};
unit(i32,i32) opening_palette_skin_packet=fn(a,n){opening_palette.skin_packet(a,n);};
i32(i32,i32) opening_palette_bind=fn(imports,owner){if(opening_palette.bind(imports,owner)){1}else{0}};

i32(i32,i32,i32) opening_hierarchy_begin=fn(owner,table,transforms){opening_hierarchy.begin(owner,table,transforms)};
i32() opening_hierarchy_end=fn{opening_hierarchy.end()};
i32(i32,i32) opening_hierarchy_read=fn(c,r){opening_hierarchy.column_read(c,r)};
unit(i32,i32,i32) opening_hierarchy_write=fn(c,r,v){opening_hierarchy.column_write(c,r,v);};
unit(i32,i32,i32) opening_hierarchy_matrix=fn(k,r,p){opening_hierarchy.transfer(k,r,p,false);};
unit(i32,i32,i32) opening_hierarchy_publish=fn(k,r,p){opening_hierarchy.transfer(k,r,p,true);};
i32(i32,i32) opening_hierarchy_bind=fn(imports,owner){if(opening_hierarchy.bind(imports,owner)){1}else{0}};

i32(i32,i32) opening_relay_json_begin=fn(asset,module){opening_relay_json.begin(asset,module)};
unit() opening_relay_json_end=fn{opening_relay_json.end();};
i32(i32) opening_relay_json_unit=fn(lane){opening_relay_json.selected_unit(lane)};
f64(i32,i32,i32,i32,i32,i32) opening_relay_json_read=fn(a,n,x,y,z,op){opening_relay_json.read(a,n,x,y,z,op)};
i32(i32,i32) opening_relay_json_bind=fn(imports,owner){if(opening_relay_json.bind(imports,owner)){1}else{0}};

i32() opening_exercise_actions=fn{opening_actions.registered()};
opening_menu_text=namespace orbital "single_browser_opening_menu_text.w";
opening_menu_document=namespace orbital "single_browser_opening_menu_document.w";
opening_menu_surface=namespace orbital "single_browser_opening_menu_surface.w";
opening_menu_observation=namespace orbital "single_browser_opening_menu_observation.w";
opening_menu_ink=namespace orbital "single_browser_opening_menu_ink.w";
opening_menu_events=namespace orbital "single_browser_opening_menu_events.w";
i32(i32,i32,i32) opening_menu_event_begin=fn(menu,consumer,route){opening_menu_events.begin(menu,consumer,route)};
i32() opening_menu_event_finish=fn{opening_menu_events.finish()};
unit() opening_menu_event_clear=fn{opening_menu_events.clear();};
unit(i32,i32,i32,i32,i32,i32,i32) opening_menu_event_listen_options=fn(slot,op,p,n,at,count,flags){opening_menu_events.local(slot,op,p,n,at,count,flags);};
unit(i32,i32,i32,i32,i32) opening_menu_event_listen_global=fn(scope,slot,op,address,count){opening_menu_events.global(scope,slot,op,address,count);};
unit(i32,i32,i32,i32,i32,i32) opening_menu_event_listen_global_options=fn(scope,slot,op,address,count,flags){opening_menu_events.global_options(scope,slot,op,address,count,flags);};
unit(i32) opening_menu_event_effect=fn(op){opening_menu_events.effect(op);};
unit(i32,i32,i32,i32,i32,i32) opening_mission_listen=fn(slot,op,id,name_bytes,event_at,event_count){
 opening_menu_events.local(slot,op,id,name_bytes,event_at,event_count,0);
};
f64(i32) opening_event_number=fn(lane){opening_menu_events.event_number(lane)};
i32(i32) opening_event_pointer_type=fn(kind){opening_menu_events.event_pointer_type(kind)};
# SOURCE: Canonical Pointer sends gesture and thumb receipts to the very same
# SOURCE: Flight Session, engine and Menu that received the opening.
i32(i32,f64) opening_pointer_camera=fn(operation,value){
 i32 session=opening_session.flight_exports();
 if(session<=1||(!opening_lifecycle.available()&&opening_native_ready()!=1)){probe_exit(87);-1}
 else{pointer_effects.gesture(session,operation,value,opening_browser_facts.now())}
};
unit(i32,f64,f64,f64,f64,f64,f64) opening_pointer_stick=fn(zone,width,x,y,style_x,style_y,at){
 i32 flight=engine.prepared_exports();i32 menu=opening_components.initialized(3);
 if(flight<=1||menu<=1||zone<0||zone>1){probe_exit(87);}else{
  f64 lane=core.sint_to_float<f64>(zone);
  io.release(io.call4(menu,"flight_thumb_style",io.scalar(lane),io.scalar(1.0),io.scalar(style_x),io.scalar(style_y)));
  io.release(io.call5(flight,"input_stick_at",io.scalar(lane),io.scalar(width),io.scalar(x),io.scalar(y),io.scalar(at)));
 };
};

opening_menu_keyboard=namespace orbital "single_browser_opening_keyboard_facts.w";
i32(i32,i32) opening_menu_keyboard_begin=fn(module,event){opening_menu_keyboard.begin(module,event)};
unit() opening_menu_keyboard_end=fn{opening_menu_keyboard.end();};
i32(i32) opening_menu_keyboard_length=fn(which){opening_menu_keyboard.length(which)};
i32(i32,i32) opening_menu_keyboard_unit=fn(which,index){opening_menu_keyboard.unit_at(which,index)};
i32() opening_menu_keyboard_flags=fn{opening_menu_keyboard.flags()};
i32(i32,i32,i32) opening_menu_focus_matches=fn(mode,address,count){opening_menu_keyboard.focus(mode,address,count)};
opening_menu_animation=namespace orbital "single_browser_opening_menu_animation.w";
i32(i32,i32) opening_menu_animation_available=fn(address,count){opening_menu_animation.available(address,count)};
unit(i32,i32) opening_menu_animation_begin=fn(address,count){opening_menu_animation.begin(address,count);};
unit(f64,f64) opening_menu_animation_opacity=fn(offset,value){opening_menu_animation.opacity(offset,value);};
unit(f64) opening_menu_animation_play=fn(duration){opening_menu_animation.play(duration);};
opening_menu_timer=namespace orbital "single_browser_opening_menu_timer.w";
unit(i32,i32) opening_menu_timer_start=fn(slot,delay){opening_menu_timer.start(slot,delay);};
unit(i32) opening_menu_timer_cancel=fn(slot){opening_menu_timer.cancel(slot);};
unit(i32,i32,i32,i32,i32,i32) opening_relay_gl_volume_storage=fn(a,b,c,d,e,f){opening_relay_gl.volume_storage(a,b,c,d,e,f);};
unit(i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32) opening_relay_gl_volume_upload=fn(a,b,c,d,e,f,g,h,i,j,k){opening_relay_gl.volume_upload(a,b,c,d,e,f,g,h,i,j,k);};
unit(i32,i32,i32,i32) opening_menu_gl_buffer_span=fn(target,address,count,usage){opening_relay_gl.buffer_span(target,address,count,usage);};
opening_art_record=namespace orbital "single_browser_opening_art_record.w";
i32(i32) opening_art_record_begin=fn(menu){opening_art_record.begin(menu)};
unit(i32,i32) opening_art_record_label=fn(address,count){opening_art_record.label(address,count);};
unit(i32,f64,f64,f64,f64,f64) opening_art_record_number=fn(index,a,b,c,d,e){opening_art_record.number(index,a,b,c,d,e);};
i32() opening_art_record_finish=fn{opening_art_record.finish()};
opening_relay_texture=namespace orbital "single_browser_relay_texture_transaction.w";
i32(i32,i32,i32,i32,i32) opening_relay_texture_begin=fn(a,b,c,d,e){opening_relay_texture.begin(a,b,c,d,e)};
i32(i32,i32) opening_relay_texture_stage=fn(op,lane){opening_relay_texture.stage(op,lane)};
i32() opening_relay_texture_finish=fn{opening_relay_texture.finish()};
opening_contact=namespace orbital "single_browser_relay_contact_ink.w";
i32() opening_contact_ink_begin=fn{opening_contact.begin()};
i32() opening_contact_ink_finish=fn{opening_contact.finish()};
unit(i32,f64,f64,f64,i32,i32,i32,i32,i32) opening_contact_ink=fn(id,x,y,distance,kind,style,c,d,far){opening_contact.ink(id,x,y,distance,kind,style,c,d,far);};
opening_equipment=namespace orbital "single_browser_relay_equipment.w";
i32(i32,i32,i32,i32) opening_equipment_begin=fn(a,b,c,d){opening_equipment.begin(a,b,c,d)};
i32() opening_equipment_finish=fn{opening_equipment.finish()};
unit(i32) opening_equipment_gear_source=fn(address){opening_equipment.gear_source(address);};
unit(i32,i32) opening_equipment_pivot_source=fn(id,address){opening_equipment.pivot_source(id,address);};
unit(i32,i32) opening_equipment_effect=fn(id,address){opening_equipment.effect(id,address);};
unit(i32,i32) opening_equipment_mount_effect=fn(id,address){opening_equipment.mount_effect(id,address);};
opening_pages=namespace orbital "single_browser_opening_pages.w";
i32(i32) opening_pages_begin_request=fn(module){opening_pages.begin_request(module)};
unit(i32,i32,i32,i32) opening_pages_launch=fn(layer,id,address,count){opening_pages.launch(layer,id,address,count);};
i32() opening_pages_finish_request=fn{opening_pages.finish_request()};
unit(i32,i32) opening_pages_page=fn(layer,id){opening_pages.page(layer,id);};
i32(i32) opening_pages_read=fn(layer){opening_pages.read(layer)};
i32() opening_pages_version=fn{opening_pages.version()};
i32() opening_pages_take_changed=fn{opening_pages.take_changed()};
opening_numeric=namespace orbital "single_browser_numeric_record.w";
i32(i32) opening_numeric_begin=fn(record){opening_numeric.begin(record)};
unit() opening_numeric_finish=fn{opening_numeric.finish();};
f64(i32) opening_numeric_float_at=fn(index){opening_numeric.float_at(index)};
opening_telemetry=namespace orbital "single_browser_opening_telemetry.w";
i32(i32) opening_telemetry_begin=fn(menu){opening_telemetry.begin(menu)};
unit(i32,i32,i32) opening_telemetry_text=fn(slot,address,count){opening_telemetry.text(slot,address,count);};
unit(i32,i32) opening_telemetry_integer=fn(slot,value){opening_telemetry.integer(slot,value);};
unit(f64) opening_telemetry_fuel_ratio=fn(value){opening_telemetry.fuel_ratio(value);};
i32() opening_telemetry_finish=fn{opening_telemetry.finish()};
i32() opening_live_telemetry=fn{opening_telemetry.retained_snapshot()};
i32() opening_menu_ink_thumb_begin=fn{opening_menu_ink.thumb_begin()};
unit(i32,f64,f64,f64) opening_menu_ink_thumb=fn(index,x,y,r){opening_menu_ink.thumb(index,x,y,r);};
i32() opening_menu_ink_thumb_finish=fn{opening_menu_ink.thumb_finish()};
f64(i32) opening_menu_ink_thumb_point=fn(index){opening_menu_ink.thumb_point(index)};
i32(i32,i32,i32) opening_menu_ink_begin=fn(module,context,copy){opening_menu_ink.begin(module,context,copy)};
i32() opening_menu_ink_finish=fn{opening_menu_ink.finish()};
unit(i32) opening_menu_ink_op=fn(c){opening_menu_ink.op(c);};
unit(i32,i32,i32,i32,f64) opening_menu_ink_color=fn(k,r,g,b,a){opening_menu_ink.color(k,r,g,b,a);};
unit(i32) opening_menu_ink_line_cap=fn(k){opening_menu_ink.line_cap(k);};
unit(i32,f64,f64) opening_menu_ink_point=fn(k,x,y){opening_menu_ink.point(k,x,y);};
unit(f64,f64,f64,f64,f64) opening_menu_ink_arc=fn(x,y,r,s,e){opening_menu_ink.arc(x,y,r,s,e);};
unit(f64) opening_menu_ink_stroke=fn(w){opening_menu_ink.stroke(w);};
unit(f64,f64,f64,f64) opening_menu_ink_gradient=fn(a,b,c,d){opening_menu_ink.gradient(a,b,c,d);};
unit(f64,i32,i32,i32,f64) opening_menu_ink_stop=fn(f,r,g,b,a){opening_menu_ink.stop(f,r,g,b,a);};
unit(i32,f64,f64,f64,f64,i32,i32,i32,i32) opening_menu_ink_text=fn(j,x,y,size,width,weight,align,p,n){
 opening_menu_ink.text(j,x,y,size,width,weight,align,p,n);
};
i32(i32,i32) opening_menu_ink_bind=fn(imports,owner){if(opening_menu_ink.bind(imports,owner)){1}else{0}};

i32(i32) opening_menu_observation_begin=fn(values){opening_menu_observation.begin(values)};
unit() opening_menu_observation_end=fn{opening_menu_observation.end();};
i32(i32) opening_menu_observation_length=fn(i){opening_menu_observation.length(i)};
f64(i32,i32) opening_menu_observation_lane=fn(i,j){opening_menu_observation.lane(i,j)};
i32(i32,i32) opening_menu_observation_bind=fn(imports,owner){if(opening_menu_observation.bind(imports,owner)){1}else{0}};

mission_document=namespace orbital "single_browser_opening_mission_document.w";
mission_scope=namespace orbital "single_browser_mission_presentation_scope.w";
mission_effects=namespace orbital "single_browser_mission_effect_receipt.w";
mission_warning=namespace orbital "single_browser_mission_warning.w";
i32() opening_warning_status=fn{mission_warning.status()};
boot_visor=namespace orbital "single_browser_boot_visor.w";
flight_visor=namespace orbital "single_browser_flight_visor.w";
i32() opening_flight_visor_status=fn{flight_visor.status()};
i32() opening_flight_visor_draws=fn{flight_visor.drawn()};
i32() opening_boot_visor_status=fn{boot_visor.status()};
native_hud=namespace orbital "single_browser_flight_hud_provider.w";
i32() opening_flight_hud_status=fn{native_hud.status()};
drift_policy=namespace orbital "single_browser_drift_provider.w";
i32() opening_drift_status=fn{drift_policy.status()};
unit() opening_drift_camera=fn{drift_policy.camera();};
f64(f64) opening_drift_sqrt=fn(value){drift_policy.sqrt(value)};
i32(i32,i32,i32,i32,i32) opening_hud_menu_document=fn(a,b,c,d,e){native_hud.menu_document(a,b,c,d,e)};
i32(i32,i32,i32) opening_hud_menu_secondary=fn(a,b,c){native_hud.menu_secondary(a,b,c)};
unit(i32,i32) opening_hud_menu_telemetry=fn(a,b){native_hud.menu_telemetry(a,b);};
unit(i32,i32,i32,i32) opening_hud_document_text=fn(a,b,c,d){native_hud.document_text(a,b,c,d);};
unit(i32,i32,i32,i32,i32) opening_hud_document_class=fn(a,b,c,d,e){native_hud.document_class(a,b,c,d,e);};
unit(i32,i32,i32,i32,f64,i32) opening_hud_document_style=fn(a,b,c,d,v,e){native_hud.document_style(a,b,c,d,v,e);};
unit(i32,i32,f64,i32) opening_hud_document_rotation=fn(a,b,v,c){native_hud.document_rotation(a,b,v,c);};
unit(i32,i32,i32) opening_hud_caption=fn(a,b,c){native_hud.caption(a,b,c);};
unit(i32,i32,i32,i32,i32,f64,f64) opening_hud_status=fn(a,b,c,d,e,f,g){native_hud.observation(a,b,c,d,e,f,g);};
unit(i32) opening_hud_effect=fn(a){native_hud.effect(a);};
unit(i32,i32,f64,i32) opening_warning_rotation=fn(p,n,a,u){mission_warning.rotation(p,n,a,u);};
unit(i32,f64,f64,f64) opening_warning_ink=fn(channel,x,y,angle){mission_warning.ink(channel,x,y,angle);};
f64(i32) opening_warning_ink_field=fn(lane){mission_warning.ink_field(lane)};
unit(i32) opening_mission_browser_effect=fn(operation){
 if(opening_stage_mission_effect(opening_components.initialized(1),operation)!=1){probe_exit(87);};
};
i32(i32,i32) opening_stage_mission_effect=fn(module,operation){
 if(module<=1||module!=opening_components.initialized(1)||opening_native_ready()!=1){0}else{
  i32 queued=mission_effects.enqueue(module,operation);
  if(queued==1){opening_redraw_pending=true;};queued
 }
};
i32(i32) opening_mission_begin=fn(module){mission_document.begin(module)};
i32(i32) opening_mission_touch_begin=fn(module){mission_document.begin_touch(module)};
i32(i32) opening_mission_touch_finish=fn(visible){mission_document.finish_touch(visible)};
unit(i32) opening_mission_choose=fn(lane){mission_document.choose(lane);};
unit(i32,i32,i32) opening_mission_chunk=fn(start,count,offset){mission_document.chunk(start,count,offset);};
unit(i32,i32) opening_mission_copy=fn(start,count){mission_document.copy(start,count);};
unit(i32,i32,i32) opening_mission_hidden=fn(target,name_bytes,value){mission_document.hidden(target,name_bytes,value);};
unit(i32,i32,i32,i32,i32) opening_mission_text_slice=fn(target,name_bytes,start,count,offset){mission_document.text_slice(target,name_bytes,start,count,offset);};
unit(i32,i32) opening_mission_prompt=fn(start,count){mission_document.prompt(start,count);};
i32(i32) opening_mission_finish=fn(publish){mission_document.finish(publish)};
i32() opening_menu_layout_begin=fn{opening_menu_surface.begin_layout()};
i32() opening_menu_layout_end=fn{opening_menu_surface.end_layout()};
unit(i32,f64,f64,f64,f64) opening_menu_layout_rect=fn(s,x,y,w,h){opening_menu_surface.rect(s,x,y,w,h);};
i32(i32,f64,f64) opening_menu_surface_begin=fn(module,x,y){opening_menu_surface.begin(module,x,y)};
i32() opening_menu_surface_finish=fn{opening_menu_surface.finish()};
i32(i32) opening_menu_surface_select=fn(s){opening_menu_surface.select_row(s)};
f64(i32) opening_menu_surface_node_field=fn(s){opening_menu_surface.node_field(s)};
unit(f64,f64,f64,f64) opening_menu_surface_position=fn(x,y,w,h){opening_menu_surface.position(x,y,w,h);};
unit(f64,f64,f64,f64) opening_menu_surface_panel=fn(x,y,w,h){opening_menu_surface.panel(x,y,w,h);};
unit(i32,i32,i32) opening_menu_surface_text=fn(s,p,n){opening_menu_surface.text(s,p,n);};
unit(i32,i32,f64,f64,f64,f64,i32,i32,i32,f64,f64) opening_menu_surface_row=fn(s,k,x,y,w,h,f,b,y2,a,c){
 opening_menu_surface.row(s,k,x,y,w,h,f,b,y2,a,c);
};
i32(i32,i32) opening_menu_surface_bind=fn(imports,owner){if(opening_menu_surface.bind(imports,owner)){1}else{0}};

i32(i32) opening_menu_document_begin=fn(module){opening_menu_document.begin(module)};
i32() opening_menu_document_finish=fn{opening_menu_document.finish()};
unit(i32,i32,i32,i32) opening_menu_document_stage_text=fn(o,k,p,n){opening_menu_document.stage_text(o,k,p,n);};
unit(i32,i32) opening_menu_document_stage_integer=fn(o,k){opening_menu_document.stage_integer(o,k);};
unit(i32,i32,i32,i32) opening_menu_document_present_text=fn(o,k,p,n){opening_menu_document.present_text(o,k,p,n);};
unit(i32,i32,i32,i32) opening_menu_document_text=fn(p,n,t,z){opening_menu_document.direct_text(p,n,t,z);};
unit(i32,i32,i32) opening_menu_document_hidden=fn(p,n,z){opening_menu_document.hidden(p,n,z);};
unit(i32,i32,i32) opening_menu_document_disabled=fn(p,n,z){opening_menu_document.disabled(p,n,z);};
unit(i32,i32) opening_menu_document_select=fn(p,n){opening_menu_document.select_node(p,n);};
i32() opening_menu_document_take=fn{opening_menu_document.take_selection()};
unit(i32,i32,i32,i32,i32,i32) opening_menu_document_listen=fn(s,o,p,n,t,w){
 if(opening_menu_events.registering()){opening_menu_events.local(s,o,p,n,t,w,0);}
 else{opening_menu_document.listen(s,o,p,n,t,w);};
};
unit() opening_menu_document_clear_clicks=fn{opening_menu_document.clear_clicks();};

i32(i32) opening_menu_document_style_target=fn(node){opening_menu_document.select_style_target(node)};
unit(i32,i32,i32,i32,i32,i32) opening_menu_document_style_keyword=fn(p,n,k,m,v,w){opening_menu_document.style_keyword(p,n,k,m,v,w);};
unit(i32,i32,i32,i32,f64,i32) opening_menu_document_style_number=fn(p,n,k,m,v,u){opening_menu_document.style_number(p,n,k,m,v,u);};
unit(i32,i32,f64,i32) opening_menu_document_style_pixel=fn(k,n,v,p){opening_menu_document.style_pixel(k,n,v,p);};

unit(i32,i32,i32,i32,i32,i32) opening_menu_document_aria=fn(a,n,k,m,v,w){opening_menu_document.set_attribute(a,n,k,m,v,w,true);};
i32(i32,i32,i32,i32) opening_menu_document_has_attribute=fn(a,n,k,m){opening_menu_document.has_attribute(a,n,k,m)};
unit(i32,i32,i32,i32) opening_menu_document_erase_attribute=fn(a,n,k,m){opening_menu_document.erase_attribute(a,n,k,m);};
unit(i32,i32,i32,i32,i32,i32) opening_menu_document_set_attribute=fn(a,n,k,m,v,w){opening_menu_document.set_attribute(a,n,k,m,v,w,false);};
unit(i32,i32,i32,i32,i32) opening_menu_document_class_toggle=fn(a,n,k,m,e){opening_menu_document.class_toggle(a,n,k,m,e);};

i32(i32,i32) opening_menu_document_bind=fn(imports,owner){if(opening_menu_document.bind(imports,owner)){1}else{0}};

i32(i32) opening_menu_text_begin=fn(menu){opening_menu_text.begin(menu)};
unit(i32,i32,i32,i32) opening_menu_text_piece=fn(slot,part,address,count){opening_menu_text.piece(slot,part,address,count);};
unit(i32) opening_menu_text_integer=fn(value){opening_menu_text.integer(value);};
i32() opening_menu_text_take=fn{opening_menu_text.take()};
i32(i32,i32) opening_menu_text_bind=fn(imports,owner){if(opening_menu_text.bind(imports,owner)){1}else{0}};

i32(i32) opening_component_status=fn(slot){opening_components.status(slot)};
i32(i32) opening_component_engine=fn(slot){opening_components.has_engine(slot)};
unit() opening_link_component_engine=fn{
 i32 origin=engine.prepared_exports();
 if(origin>1){opening_components.bind_engine(3,origin);opening_components.bind_engine(11,origin);opening_components.bind_engine(7,origin);opening_components.bind_engine(1,origin);};
};
opening_lifecycle=namespace orbital "single_browser_session_lifecycle.w";
opening_deferred=namespace orbital "single_browser_deferred_session.w";
opening_trace=namespace orbital "single_browser_session_trace.w";
native_timing=namespace orbital "single_browser_native_timing.w";
unit(i32,i32) opening_component_instance=fn(tag,value){
 opening_components.instance_event(tag,value);
 if(tag==528||tag==530||tag==536||tag==548){
  i32 slot=if(tag==528){3}else{if(tag==530){11}else{if(tag==536){7}else{1}}};
  i32 model=opening_components.initialize(slot);
  if(model>1){
   if(slot==7){
    if(opening_menu_surface.attach_motion(model)!=1){opening_components.reject(slot);};
   }else{if(slot==3||slot==11){
    i32 kind=if(slot==3){1}else{2};
    if((slot==3&&opening_menu_timer.attach(model)!=1)||opening_deferred.attach(kind,model)!=1){opening_components.reject(slot);};
   };};
  };
 };
};
opening_wasm=namespace orbital "browser_wasm.w";
i32() opening_bind_trace_provider=fn{
 i32 session=opening_session.flight_exports();
 if(session<=1||opening_trace.attach(session)!=1){0}else{
  i32 owner=io.root(18);i32 port=opening_wasm.import_object();
  bool linked=opening_wasm.export_install(port,"bytes",owner,"trace_bytes")&&
   opening_wasm.export_install(port,"opening_field",owner,"trace_opening_field")&&
   opening_wasm.export_install(port,"opening_done",owner,"trace_opening_done");
  i32 active=if(linked){opening_deferred.attach(3,port)}else{0};
  io.release(port);io.release(owner);active
 }
};
i32(i32,i32) opening_trace_observations_begin=fn(frame,banks){opening_trace.begin_observations(frame,banks)};
unit() opening_trace_observations_end=fn{opening_trace.end_observations();};
i32(i32) frame_present=fn(lane){opening_trace.frame_present(lane)};
f64(i32) frame_lane=fn(lane){opening_trace.frame_lane(lane)};
i32(i32) opening_length=fn(bank){opening_trace.opening_length(bank)};
i32(i32,i32) opening_present=fn(bank,lane){opening_trace.opening_present(bank,lane)};
f64(i32,i32) opening_value=fn(bank,lane){opening_trace.opening_value(bank,lane)};
i32(i32) opening_trace_attach=fn(session){opening_trace.attach(session)};
i32() opening_trace_begin=fn{opening_trace.begin()};
i32() opening_trace_take_fields=fn{opening_trace.take_fields()};
i32() opening_trace_take_bytes=fn{opening_trace.take_bytes()};
unit(i32,i32) trace_bytes=fn(a,n){opening_trace.bytes(a,n);};
unit(i32,i32,i32,i32,i32,i32) trace_opening_field=fn(a,n,k,v,m,p){opening_trace.opening_field(a,n,k,v,m,p);};
unit() trace_opening_done=fn{opening_trace.opening_done();};
i32(i32,i32) opening_attach_provider=fn(kind,provider){opening_deferred.attach(kind,provider)};
i32() opening_deferred_complete=fn{opening_deferred.complete()};
i32() opening_initialize_pinned_session=fn{
 if(opening_selector.state()!=2||opening_session_fetch.state()!=4){-1}else{
  i32 owner=io.root(18);
  i32 accepted=opening_session.begin(opening_session_fetch.compiled(),opening_selector.current_route(),owner,owner,owner,owner,owner);
  io.release(owner);accepted
 }
};
i32() opening_pinned_engine_status=fn{engine.engine_status()};
i32() opening_preload_engine=fn{
 i32 selector=opening_selector.runtime_exports();
 if(opening_session.state()!=2||selector<=1){0}else{
  i32 url=opening_resources.url(selector,0);
  i32 enrolled=if(url>1){engine.preload(url)}else{0};
  io.release(url);enrolled
 }
};
i32 opening_initial_phase=-1;
i32() opening_phase_receipt=fn{opening_initial_phase};
i32() opening_commit_initial_session=fn{
 i32 selector=opening_selector.runtime_exports();i32 session=opening_session.flight_exports();
 i32 route=opening_selector.current_route();
 if(opening_initial_phase>=0||selector<=1||session<=1||route<0){0}else{
  i32 field=io.call3(session,"opening_native_field",
   io.scalar(core.sint_to_float<f64>(opening_session.selected_options())),io.scalar(core.sint_to_float<f64>(route)),io.scalar(1.0));
  f64 quality=io.numeric(field);io.release(field);
  i32 control=opening_resources.document_role(selector,17);
  i32 index=if(quality==0.0||quality==1.0){io.number(quality)}else{0};
  i32 attached=if(control>1&&index>1){io.set(control,"selectedIndex",index)}else{0};
  io.release(index);io.release(control);
  if(attached!=1){0}else{
   io.release(io.call5(session,"flight_lifecycle",io.scalar(0.0),io.scalar(0.0),io.scalar(0.0),io.scalar(0.0),io.scalar(0.0)));
   i32 actual=io.call4(session,"session",io.scalar(0.0),io.scalar(0.0),io.scalar(0.0),io.scalar(0.0));
   f64 phase=io.numeric(actual);io.release(actual);
   if(phase==(if(route==1){0.0}else{2.0})){opening_initial_phase=core.float_to_sint_trunc<i32>(phase);1}else{0}
  }
 }
};
i32(i32) opening_menu_surface_attach_motion=fn(provider){opening_menu_surface.attach_motion(provider)};
f64(i32,i32) opening_menu_surface_motion_field=fn(stick,lane){opening_menu_surface.motion_field(stick,lane)};
i32 opening_startup_phase=0;
bool opening_relay_pending=false;
bool opening_relay_failed=false;
bool opening_pointer_failed=false;
bool opening_redraw_pending=false;
f64 opening_apple_elapsed=0.0;
# SOURCE: Flight Session owns the boot clock. This native presentation receipt
# SOURCE: does not signal that a boot or flight frame has been rendered.
f64 opening_boot_progress=-1.0;
f64 opening_boot_ink=1.0;
f64() opening_boot_frame_progress=fn{opening_boot_progress};
i32(f64,f64,f64) opening_commit_boot_frame=fn(present,progress,ink){
 if(!(ink>=0.0&&ink<=1.0)||!((present==0.0&&progress== -1.0)||(present==1.0&&progress>=0.0&&progress<=1.0))){0}else{
  opening_boot_progress=progress;opening_boot_ink=ink;1
 }
};
bool() opening_startup_inputs=fn{
 opening_session.state()==2&&opening_initial_phase>=0&&opening_renderer_live&&world_ready()==2&&audio.status()==2&&!opening_relay_failed&&!opening_pointer_failed&&
 # OWNERSHIP: Every selected native provider must be ready before Session activity can begin.
 opening_deferred.complete()==1&&((opening_selected_options()&128)==0||native_timing.status()==1)&&mission_warning.status()==6&&boot_visor.status()==2&&native_hud.status()==6&&drift_policy.status()==3&&
 (!flight_visor.required()||flight_visor.status()==2)&&
 opening_actions.registered()==3&&opening_menu_surface.has_motion()&&opening_menu_events.ready()&&opening_components.missing_count(3)==0&&opening_components.missing_count(11)==0&&
 opening_components.initialized(3)>1&&opening_components.initialized(11)>1&&opening_components.initialized(7)>1&&opening_components.initialized(1)>1&&opening_menu_events.mission_ready()&&
 (opening_selector.current_route()!=1||kenney_apple.status()==2)
};
unit() opening_finish_startup=fn{
 if(opening_startup_phase==0&&opening_startup_inputs()){
  i32 session=opening_session.flight_exports();
  if(session>1){
   # SOURCE: Reentrancy cannot publish input readiness before the real lifecycle finishes.
   opening_startup_phase=1;
   io.release(io.call5(session,"flight_lifecycle",io.scalar(1.0),io.scalar(0.0),io.scalar(0.0),io.scalar(0.0),io.scalar(0.0)));
   io.release(io.call5(session,"flight_lifecycle",io.scalar(2.0),io.scalar(0.0),io.scalar(0.0),io.scalar(0.0),io.scalar(0.0)));
   io.release(io.call5(session,"flight_lifecycle",io.scalar(3.0),io.scalar(0.0),io.scalar(0.0),io.scalar(0.0),io.scalar(0.0)));
   opening_startup_phase=2;
  };
 };
};
i32() opening_native_ready=fn{if(opening_startup_phase==2&&opening_startup_inputs()){1}else{0}};
i32(i32,i32,i32,i32) opening_input_event=fn(group,slot,op,seen_event){
 if(!opening_menu_events.owns_receipt(seen_event)||opening_native_ready()!=1){0}else{
  input_router.FlightInput state=input_router.interpret(opening_session.flight_exports(),opening_components.initialized(3),
   opening_components.initialized(7),opening_components.initialized(1),engine.prepared_exports());
  if(group==0){input_router.keyboard(state,slot,core.sint_to_float<f64>(op),seen_event)}
  else{if((group==1||group==4)&&slot==0){input_router.wheel(state,sky.sky_canvas())}
  else{if((group==1||group==4)&&slot>=1&&slot<=3){input_router.canvas_contact(state,sky.sky_canvas(),slot,op,seen_event,group==4)}
  else{if((group==1||group==4)&&(slot==6||slot==7)){input_router.thumb(state,slot,op)}
  else{if(group==5){opening_canvas_lock_input(state,slot,op,seen_event)}
  else{if(group==2){input_router.lifecycle(state,slot,op,seen_event)}
  else{if(group==3){input_router.mission(state,slot,op,seen_event)}else{0}}}}}}}
 }
};
unit(i32,i32,i32,std.utf8) enroll_input_group=fn(source,owner,group,action){
 if(opening_menu_events.begin(source,owner,group)==1){
  io.release(io.call0(source,action));
  if(group==3){io.release(io.call0(source,"mission_blur_binding"));};
  opening_menu_events.finish();
 };
};
unit() enroll_native_noncanvas=fn{
 if(opening_renderer_live&&opening_session.state()==2){
  i32 owner=io.root(18);i32 menu=opening_components.initialized(3);i32 mission=opening_components.initialized(1);
  if(menu>1){enroll_input_group(menu,owner,0,"keyboard_document_bindings");enroll_input_group(menu,owner,2,"lifecycle_document_bindings");};
  if(mission>1){enroll_input_group(mission,owner,3,"mission_touch_register");};
  if(menu>1&&opening_components.initialized(7)>1){
   enroll_input_group(menu,owner,4,"canvas_local_input_bindings");
   enroll_input_group(menu,owner,5,"canvas_lock_local_bindings");
  };
  io.release(owner);
 };
};
f64(f64,i32,f64) frame_input_alpha=fn(v0,v1,v2){opening_deferred.frame_input_alpha(v0,v1,v2)};
unit(f64,i32,i32,i32) quality_adapt=fn(v0,v1,v2,v3){opening_deferred.quality_adapt(v0,v1,v2,v3);};
unit(f64) field_begin=fn(v0){opening_deferred.field_begin(v0);};
i32(i32,f64,i32) frame_camera_step=fn(v0,v1,v2){opening_deferred.frame_camera_step(v0,v1,v2)};
i32(i32) interface_command=fn(v0){opening_deferred.interface_command(v0)};
i32() interface_pause_back=fn{opening_deferred.interface_pause_back()};
f64(i32,f64) interface_lens=fn(v0,v1){opening_deferred.interface_lens(v0,v1)};
i32(i32,i32,i32) camera_pause_toggle=fn(v0,v1,v2){opening_deferred.camera_pause_toggle(v0,v1,v2)};
i32(i32,f64,f64) camera_gesture_effects=fn(v0,v1,v2){opening_deferred.camera_gesture_effects(v0,v1,v2)};
unit(i32) select_deck=fn(v0){opening_deferred.select_deck(v0);};
unit(f32,i32,f32,f32) tick=fn(v0,v1,v2,v3){opening_deferred.tick(v0,v1,v2,v3);};
unit(i32,i32) frame_enter_exercise=fn(v0,v1){opening_deferred.frame_enter_exercise(v0,v1);};
unit(i32) opening_attitude=fn(v0){opening_deferred.opening_attitude(v0);};
f64(f64,i32) input_advance=fn(v0,v1){opening_deferred.input_advance(v0,v1)};
i32() hud_view=fn{opening_deferred.hud_view()};
unit(i32) select_arm=fn(v0){opening_deferred.select_arm(v0);};
unit() celestial_profile=fn{opening_deferred.celestial_profile();};
unit() material_profile=fn{opening_deferred.material_profile();};
f64(i32) hud_record_value=fn(v0){opening_deferred.hud_record_value(v0)};
f64(i32) flight_record_value=fn(v0){opening_deferred.flight_record_value(v0)};
f32(i32) network_status=fn(v0){opening_deferred.network_status(v0)};
f64(i32) visual_record_value=fn(v0){opening_deferred.visual_record_value(v0)};
i32() kit_status=fn{opening_deferred.kit_status()};
i32() input_status=fn{opening_deferred.input_status()};
unit(i32) input_action=fn(v0){opening_deferred.input_action(v0);};
unit(f64) input_coast_at=fn(v0){opening_deferred.input_coast_at(v0);};
unit(i32) relay_render_ready=fn(v0){opening_deferred.relay_render_ready(v0);};
i32(i32,i32,i32,i32,i32,i32,i32) coast_command=fn(v0,v1,v2,v3,v4,v5,v6){opening_deferred.coast_command(v0,v1,v2,v3,v4,v5,v6)};
i32(i32,i32) relay_asset_request=fn(v0,v1){opening_deferred.relay_asset_request(v0,v1)};
i32() relay_asset_ready=fn{opening_deferred.relay_asset_ready()};
unit() opening_relay_sync=fn{
 if(opening_relay_pending&&relay.status()!=1){
  opening_relay_pending=false;
  i32 available=relay_asset_native_receipt(if(relay.status()==2){1}else{0});
  relay_render_ready(available);
  if(available!=1){opening_relay_failed=true;};
 };
};
i32(i32,i32) opening_relay_request=fn(event_kind,fact){
 i32 menu=opening_components.initialized(3);i32 selector=opening_selector.runtime_exports();
 if(menu<=1||selector<=1||!opening_renderer_live||(event_kind!=1&&event_kind!=6)){0}else{
  i32 admitted=relay_asset_request(event_kind,fact);
  if(admitted==0){1}else{if(admitted<1||admitted>2){0}else{
   i32 slot=io.call1(menu,"relay_asset_native",io.scalar(0.0));
   f64 key=io.numeric(slot);io.release(slot);
   i32 duration=io.call1(menu,"relay_asset_native",io.scalar(1.0));
   f64 deadline=io.numeric(duration);io.release(duration);
   i32 url=if(key>=0.0&&key<=255.0){opening_resources.url(selector,core.float_to_sint_trunc<i32>(key))}else{0};
   relay_render_ready(0);
   opening_relay_pending=true;
   i32 accepted=relay.start_pinned(sky.sky_device(),url,deadline,admitted-1);
   io.release(url);
   if(accepted!=1){opening_relay_sync();};accepted
  }}
 }
};
i32(i32) relay_asset_native_receipt=fn(v0){opening_deferred.relay_asset_native_receipt(v0)};
f64(i32) apple_center=fn(v0){opening_deferred.apple_center(v0)};
i32(i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) scene_plaque_dismissal=fn(v0,v1,v2,v3,v4,v5,v6,v7,v8,v9,v10){opening_deferred.scene_plaque_dismissal(v0,v1,v2,v3,v4,v5,v6,v7,v8,v9,v10)};
i32(i32,i32) relay_live_observed=fn(v0,v1){opening_deferred.relay_live_observed(v0,v1)};
unit(i32,i32) bytes=fn(v0,v1){opening_deferred.bytes(v0,v1);};
unit(i32,i32,i32,i32,i32,i32) opening_field=fn(v0,v1,v2,v3,v4,v5){opening_deferred.opening_field(v0,v1,v2,v3,v4,v5);};
unit() opening_done=fn{opening_deferred.opening_done();};
opening_browser_facts=namespace orbital "single_browser_lifecycle_browser_facts.w";
opening_dom_effects=namespace orbital "single_browser_lifecycle_document_effects.w";
opening_phase=namespace orbital "single_browser_opening_phase.w";
opening_publish_frame=namespace orbital "single_browser_opening_frame_publication.w";
opening_presented_station=namespace orbital "single_browser_presented_view.w";
opening_projection=namespace orbital "single_browser_projection_receipt.w";
unit(f64,f64,f64,f64) opening_pointer_view=fn(x,y,a,b){opening_projection.supply(x,y,a,b);};
unit(f64,f64) opening_pointer_pick_point=fn(x,y){opening_presented_station.point(x,y);};
i32(i32,f64,f64) opening_pointer_select_visible=fn(event,x,y){
 if(!opening_menu_events.owns_receipt(event)||opening_native_ready()!=1||opening_redraw_pending||pinned_flight_activity(0)==0.0||pinned_flight_activity(7)==0.0){0}else{
  i32 pointer=opening_components.initialized(7);i32 mission=opening_components.initialized(1);i32 flight=engine.prepared_exports();
  i32 found=opening_presented_station.choose(pointer,sky.sky_canvas(),sky.sky_device(),x,y);
  if(found!=1){found}else{
   opening_presented_station.Ray ray=opening_presented_station.selected_ray();
   i32 accepted=if(!ray.available||mission<=1||flight<=1){0}else{
    i32 effect=io.call6(flight,"world_use_ray",io.scalar(ray.x),io.scalar(ray.y),io.scalar(ray.z),io.scalar(ray.dx),io.scalar(ray.dy),io.scalar(ray.dz));
    f64 physical=io.numeric(effect);io.release(effect);
    i32 receipt=io.call0(flight,"world_pick_blocked");f64 covered=io.numeric(receipt);io.release(receipt);
    if(physical!=0.0){
     i32 notice=io.call2(mission,"mission_fixture_receipt",io.scalar(physical),io.scalar(opening_browser_facts.now()));
     f64 result=io.numeric(notice);io.release(notice);core.float_to_sint_trunc<i32>(result)
    }else{if(covered!=0.0){0}else{
     i32 chosen=station.sample_presented();
     if(chosen>0){io.release(io.call1(flight,"equipment_activate",io.scalar(core.sint_to_float<f64>(chosen))));};
     chosen
    }}
   };
   opening_presented_station.consume_point();accepted
  }
 }
};
input_router=namespace orbital "single_browser_opening_input_router.w";
pointer_effects=namespace orbital "single_browser_pointer_presentation_effects.w";
canvas_lock=namespace orbital "single_browser_pointer_canvas_lock.w";
i32() opening_request_canvas_lock=fn{
 if(opening_native_ready()!=1||pinned_flight_activity(0)!=1.0||pinned_flight_activity(7)!=1.0){0}else{
  canvas_lock.request(sky.sky_canvas(),opening_menu_events.active_receipt())
 }
};
frame_quality=namespace orbital "single_browser_frame_quality.w";
station_shadow=namespace orbital "single_browser_station_shadow.w";
lifecycle_menu=namespace orbital "single_browser_lifecycle_menu_presentation.w";
# SOURCE: Non-lock receipts in the application's existing event lease. The
# SOURCE: multiplexed import stays uninstalled while lock-specific legs are absent.
i32(i32,i32,i32,f64,f64) opening_safe_pointer_output=fn(event,operation,word,x,y){
 if(!opening_menu_events.owns_receipt(event)||opening_native_ready()!=1){0}else{
  input_router.FlightInput state=input_router.interpret(opening_session.flight_exports(),opening_components.initialized(3),
   opening_components.initialized(7),opening_components.initialized(1),engine.prepared_exports());
  i32 answer=-1;
  if(operation==0&&(word==0||word==1)){opening_menu_events.effect(word);answer=1;};
  if(operation==1){answer=pointer_effects.gesture(state.session,word,x,y);};
  if(operation==2){answer=pointer_effects.lens(state,word,x,1);};
  if(operation==4){answer=pointer_effects.coast(state,word,x,y);};
  if(operation==5){
   i32 available=io.call2(state.pointer_policy,"fixture_effect",io.scalar(state.active),io.scalar(state.playing));
   f64 ok=io.numeric(available);io.release(available);
   if(ok==1.0){
    i32 action=io.call0(state.flight_engine,"context_action");f64 result=io.numeric(action);io.release(action);
    io.release(io.call2(state.active_mission,"mission_fixture_receipt",io.scalar(result),io.scalar(opening_browser_facts.now())));
   };
   answer=1;
  };
  if(operation==7){answer=mission_scope.hud(state.active_mission,state.live,opening_presented_station.same_mesh(),cargo.status()==2,opening_browser_facts.now());};
  if(operation==8){answer=mission_scope.touch(state.active_mission,state.menu,state.active,state.live,core.sint_to_float<f64>(relay_asset_ready()));};
  if(operation==9){
   i32 canvas=sky.sky_canvas();
   answer=if(opening_menu_events.event_pointer_type(0)==1){pointer_effects.hold_canvas_touch(event,canvas,word)}
   else{pointer_effects.hold_canvas_contact(event,canvas,word)};
  };
  if(operation==10){
   opening_presented_station.Rect view=opening_presented_station.bounds;
   answer=opening_pointer_select_visible(event,view.left+view.width*0.5,view.top+view.height*0.5);
  };
  if(operation==11){opening_pointer_failed=true;opening_check_error();answer=1;};
  if(operation==12){answer=opening_pointer_select_visible(event,x,y);};
  if(operation==13){answer=pointer_effects.capture_thumb(event,word,x);};
  if(operation==14){answer=pointer_effects.release_thumb(state,word);};
  if(operation==16){
   answer=opening_clear_input(state,1);
  };
  if(operation==17){answer=input_router.escape(state,3.0);};
  if(operation==19){opening_redraw_pending=true;answer=1;};
  answer
 }
};
# SOURCE: Browser lock notifications can arrive after the initiating event lease has ended.
unit(i32,i32,f64,f64) opening_canvas_pointer_output=fn(operation,word,x,y){
 if(opening_native_ready()==1){
  if(operation==15){if(canvas_lock.release(sky.sky_canvas())!=1){probe_exit(87);};}
  else{if(operation==18){opening_canvas_lock_hint();}
  else{if(operation==16||operation==17){
   input_router.FlightInput state=input_router.interpret(opening_session.flight_exports(),opening_components.initialized(3),
    opening_components.initialized(7),opening_components.initialized(1),engine.prepared_exports());
   i32 accepted=if(operation==16){opening_clear_input(state,1)}else{input_router.escape(state,3.0)};
   if(accepted!=1){probe_exit(87);};
  }else{
   i32 accepted=opening_safe_pointer_output(opening_menu_events.active_receipt(),operation,word,x,y);
   if(accepted<0){probe_exit(87);};
  }}};
 };
};
unit() opening_canvas_lock_hint=fn{
 i32 model=opening_components.initialized(7);i32 canvas=sky.sky_canvas();
 i32 hint=opening_dom_effects.node("desktop-mouse-hint");
 if(model>1&&canvas>1&&hint>1){
  i32 result=io.call3(model,"desktop_hint",io.scalar(core.sint_to_float<f64>(opening_actions.fine_pointer())),
   io.scalar(if(canvas_lock.locked(canvas)){1.0}else{0.0}),io.scalar(if(canvas_lock.available(canvas)){1.0}else{0.0}));
  io.set(hint,"hidden",if(io.numeric(result)==1.0){2}else{3});io.release(result);
 };
 io.release(hint);
};
i32(input_router.FlightInput,i32,i32,i32) opening_canvas_lock_input=fn(state,slot,op,event){
 i32 flag=io.get(event,"isTrusted");bool trusted=flag==3;io.release(flag);
 if(!trusted||state.pointer_policy<=1){0}else{
  i32 canvas=sky.sky_canvas();
  if(slot==8&&(op==1||op==2)){
   opening_canvas_lock_event(op,opening_browser_facts.now());1
  }else{if(slot==9&&op==0&&canvas_lock.locked(canvas)){
   i32 target=io.get(event,"currentTarget");bool local=canvas_lock.same_node(target,canvas);io.release(target);
   if(!local){0}else{
    io.release(io.call5(state.pointer_policy,"pointer_observe_desktop",io.scalar(state.active),io.scalar(state.playing),io.scalar(1.0),io.scalar(1.0),io.scalar(state.phase)));1
   }
  }else{0}}
 }
};
unit(i32,f64) opening_canvas_lock_event=fn(operation,at){
 i32 model=opening_components.initialized(7);i32 canvas=sky.sky_canvas();
 if(model>1&&opening_native_ready()==1&&canvas_lock.observe(canvas,operation)==1){
  io.release(io.call5(model,"desktop_capture_route",io.scalar(core.sint_to_float<f64>(operation)),
   io.scalar(if(canvas_lock.locked(canvas)){1.0}else{0.0}),io.scalar(if(canvas_lock.available(canvas)){1.0}else{0.0}),
   io.scalar(pinned_flight_activity(0)),io.scalar(at)));
 };
};
i32(input_router.FlightInput,i32) opening_clear_input=fn(state,engine_input){
 if(state.menu<=1||state.pointer_policy<=1||(engine_input==1&&state.flight_engine<=1)){0}else{
  if(engine_input==1){io.release(io.call0(state.flight_engine,"input_clear"));};
  io.release(io.call0(state.pointer_policy,"pointer_reset"));
  io.release(io.call4(state.menu,"flight_thumb_style",io.scalar(-1.0),io.scalar(0.0),io.scalar(0.0),io.scalar(0.0)));
  opening_presented_station.retire();opening_redraw_pending=true;1
 }
};
i32(i32,f64,f64) opening_lifecycle_flight_state=fn(op,a,b){
 i32 mission=opening_components.initialized(1);
 if(op==4){
  if(mission<=1||a-a!=0.0||a<(-2147483648.0)||a>2147483647.0||b<0.0||b-b!=0.0){0}else{
   i32 result=io.call2(mission,"mission_hud_notice",io.scalar(a),io.scalar(b));
   f64 code=io.numeric(result);io.release(result);
   if(code==0.0||code==1.0||code==2.0){opening_redraw_pending=true;1}else{0}
  }
 }else{if(op==23||(op==40&&(a==1.0||a==3.0))){
  opening_redraw_pending=true;1
 }else{if(op==40&&a==0.0){1
 }else{if(op==37){
  if(opening_renderer_live&&engine.engine_status()==2&&engine.prepared_exports()>1){1}else{0}
 }else{if(op==42){
  if(opening_session.flight_exports()>1&&pinned_flight_activity(3)==0.0&&pinned_flight_activity(0)==0.0){
   opening_presented_station.retire();opening_redraw_pending=true;1
  }else{0}
 }else{if(op==41){
  opening_presented_station.retire();opening_redraw_pending=true;1
 }else{if(op==12){
  if((a==0.0||a==1.0)&&opening_session.flight_exports()>1&&pinned_flight_activity(0)==a){1}else{0}
 }else{
  input_router.FlightInput state=input_router.interpret(opening_session.flight_exports(),opening_components.initialized(3),
   opening_components.initialized(7),mission,engine.prepared_exports());
  if(op==10){opening_clear_input(state,1)}else{if(op==28){opening_clear_input(state,0)}else{0}}
 }}}}}}}
};
i32(i32,f64,f64,f64) opening_lifecycle_document_settings=fn(op,a,b,c){
 opening_dom_effects.perform_startup_settings(opening_selector.runtime_exports(),op,a,b,c)
};
i32(i32,f64) opening_lifecycle_document_effect=fn(op,field){opening_dom_effects.perform(op,field)};
f64(i32,i32) opening_browser_lifecycle_fact=fn(canvas,lane){opening_browser_facts.lifecycle(canvas,lane)};
i32(i32) opening_browser_frame_fact=fn(lane){opening_browser_facts.frame(lane)};
i32(i32) opening_install_lifecycle=fn(provider){
 i32 accepted=opening_lifecycle.install(provider);
 if(accepted==1){opening_finish_startup();};accepted
};
f64(i32) pinned_flight_activity=fn(query){
 i32 session=opening_session.flight_exports();
 if(session<=1){0.0}else{
  i32 receipt=io.call1(session,"flight_activity",io.scalar(core.sint_to_float<f64>(query)));
  f64 state=io.numeric(receipt);io.release(receipt);state
 }
};
f64() pinned_menu_pause=fn{
 if(engine.engine_status()!=2){0.0}else{
  f64 paused=core.sint_to_float<f64>(interface_command(0));
  if(paused==0.0){0.0}else{1.0}
 }
};
f64(i32) opening_lifecycle_fact=fn(lane){
 i32 selector=opening_selector.runtime_exports();
 if(selector>1&&lane==8){if(boot_visor.status()==2){1.0}else{0.0}}
 else{if(selector>1&&lane==17){opening_boot_ink}
 else{if(selector>1&&lane==2){core.sint_to_float<f64>(opening_selector.current_route())}
 else{if(selector>1&&(lane==12||lane==19)){if(apollo.status()==2){1.0}else{0.0}}
 else{if(selector>1&&lane==13){core.sint_to_float<f64>(engine.view_words())}
 else{if(selector>1&&lane==14){if(engine.view_words()==64){engine.camera_field(42.0)}else{0.0}}
 else{if(selector>1&&(lane==0||lane==1||lane==3||lane==4||lane==5||lane==11||lane==15||lane==16)){
  if(lane==0){pinned_flight_activity(0)}else{if(lane==1){if(engine.prepared_exports()>1){1.0}else{0.0}}
  else{if(lane==3){pinned_flight_activity(7)}else{if(lane==4){engine.engine_state(32.0)}
  else{if(lane==5){engine.engine_state(15.0)}else{if(lane==11){pinned_menu_pause()}
  else{if(lane==15){core.sint_to_float<f64>(engine.hud_words())}
  else{if(engine.hud_words()>0){engine.flight_metric(15.0)}else{0.0}}
  }}}}}}
 }else{if(selector>1&&(lane==6||lane==7||lane==9||lane==10||lane==18)){
  i32 canvas=if(lane==6||lane==7){opening_resources.document_role(selector,0)}else{0};
  if((lane==6||lane==7)&&canvas<=1){probe_exit(87);};
  f64 result=opening_browser_facts.lifecycle(canvas,lane);io.release(canvas);result
 }else{opening_lifecycle.lifecycle_fact(lane)}}}}}}}}
};
bool opening_wall_held=false;
f64[5] opening_wall_pose=[0.0,0.0,0.0,0.0,0.0];
i32(f64,f64,f64) opening_wall_effect=fn(active,start,end){
 if((active!=0.0&&active!=1.0)||start!=0.0||end!=5.0||(active==1.0&&engine.engine_status()!=2)){0}else{
  i32 accepted=opening_dom_effects.perform(7,active);
  if(accepted==1){
   opening_wall_held=active==1.0;
   if(opening_wall_held){
    opening_wall_pose=[engine.engine_state(0.0),engine.engine_state(1.0),engine.engine_state(2.0),
     engine.engine_state(3.0),engine.engine_state(4.0)];
   };
  };
  accepted
 }
};
unit() opening_check_wall=fn{
 if(opening_wall_held&&opening_session.flight_exports()>1&&opening_components.initialized(11)>1){
  i32 camera_mode=if(input_router.query_one(engine.engine_exports(),"camera_mode",0.0)==1.0){1}else{0};
  i32 dismiss=opening_deferred.scene_plaque_dismissal(camera_mode,
   engine.engine_state(0.0),engine.engine_state(1.0),engine.engine_state(2.0),
   engine.engine_state(3.0),engine.engine_state(4.0),
   opening_wall_pose[0],opening_wall_pose[1],opening_wall_pose[2],opening_wall_pose[3],opening_wall_pose[4]);
  if(dismiss==1){
   io.release(io.call5(opening_session.flight_exports(),"flight_lifecycle",
    io.scalar(21.0),io.scalar(1.0),io.scalar(0.0),io.scalar(0.0),io.scalar(0.0)));
  };
 };
};
i32() opening_configure_shadow=fn{
 frame_quality.sample_device(sky.sky_device());
 i32 full=frame_quality.quality();
 if(full<0){0}else{station_shadow.configure(full,if(frame_quality.raster_class==2){1}else{0},mission_scope.coarse(),viewport.square_texture_limit())}
};
# SOURCE: Refresh the ordinary flight HUD immediately on start/resume/pause.
# SOURCE: The remainder of lifecycle op 14 still needs its real provider.
unit() opening_refresh_flight_readouts=fn{
 if(opening_renderer_live&&engine.engine_status()==2){
  telemetry.update();
  i32 mission=opening_components.initialized(1);i32 menu=opening_components.initialized(3);
  if(mission>1&&menu>1){
   f64 live=input_router.queried(opening_session.flight_exports(),"flight_input_live");
   f64 active=pinned_flight_activity(0);
   f64 playing=pinned_flight_activity(7);
   if(native_hud.status()==6&&playing==1.0){
    i32 display=native_hud.refresh(core.float_to_sint_trunc<i32>(active),1,if(pinned_menu_pause()==0.0){0}else{1},
     if(apollo.status()==2){1}else{0},mission_scope.coarse());
    if(display<0){probe_exit(87);};
    if(display==1){opening_redraw_pending=true;};
    i32 app=opening_dom_effects.node("wosy-application");i32 hud_attribute=io.string("data-wosy-hud-ready");
    if(app>1){io.release(io.call2(app,"toggleAttribute",io.handle(hud_attribute),io.handle(3)));};
    io.release(hud_attribute);io.release(app);
   };
   f64 now=opening_browser_facts.now();
   if(mission_scope.hud(mission,live,opening_presented_station.same_mesh(),cargo.status()==2,now)!=1||
      mission_scope.touch(mission,menu,active,live,core.sint_to_float<f64>(relay_asset_ready()))!=1){probe_exit(87);};
  };
 };
};
unit(i32,f64,f64,f64,f64) opening_lifecycle_effect=fn(op,a,b,c,d){
 if(op==14&&opening_selector.runtime_exports()>1){
  if(native_hud.status()!=6){probe_exit(87);}else{opening_refresh_flight_readouts();};
 }else{if(op==7&&opening_selector.runtime_exports()>1){
  if(opening_wall_effect(a,b,c)!=1){probe_exit(87);};
 }else{if(op==0&&opening_selector.runtime_exports()>1){
  if(opening_configure_shadow()!=1){probe_exit(87);};
 }else{if(opening_selector.runtime_exports()>1&&(op==4||op==10||op==12||op==23||op==28||op==37||op==40||op==41||op==42)){
  if(opening_lifecycle_flight_state(op,a,b)!=1){probe_exit(87);};
 }else{if(op==5&&opening_selector.runtime_exports()>1){
  if(drift_policy.clear()!=1){probe_exit(87);};
 }else{if(op==24&&opening_selector.runtime_exports()>1){
  i32 pointer_model=opening_components.initialized(7);i32 canvas=sky.sky_canvas();
  if(pointer_model<=1||a!=3.0){probe_exit(87);}else{
   io.release(io.call4(pointer_model,"desktop_capture",io.scalar(a),io.scalar(if(canvas_lock.locked(canvas)){1.0}else{0.0}),
    io.scalar(if(canvas_lock.available(canvas)){1.0}else{0.0}),io.scalar(pinned_flight_activity(0))));
  };
 }else{if(op==27&&opening_selector.runtime_exports()>1){
  if(canvas_lock.release(sky.sky_canvas())!=1){probe_exit(87);};
 }else{if(op==26&&opening_selector.runtime_exports()>1){
  # SOURCE: Only a canvas receipt can initiate a pointer lock; page/menu actions cannot.
  opening_request_canvas_lock();
 }else{if(op==16&&opening_selector.runtime_exports()>1){
  if(!(a>=0.0&&a<=1.0)||opening_dom_effects.perform(16,0.0)!=1||opening_commit_boot_frame(0.0,-1.0,a)!=1){probe_exit(87);};
 }else{if(op==34&&opening_selector.runtime_exports()>1){
  if(opening_commit_boot_frame(a,b,c)!=1){probe_exit(87);};
 }else{if(op==22||op==36||op==48||op==51){
  if(opening_lifecycle_document_settings(op,a,b,c)!=1){probe_exit(87);};
 }else{if(op==8||op==9||op==31||op==32){
  i32 menu=opening_components.initialized(3);i32 selector=opening_selector.runtime_exports();
  i32 accepted=if(op==8){lifecycle_menu.hide_zoom(menu)}
  else{if(op==32){lifecycle_menu.announce(menu,a,b)}else{
   input_router.FlightInput state=input_router.interpret(opening_session.flight_exports(),menu,
    opening_components.initialized(7),opening_components.initialized(1),engine.prepared_exports());
   if(op==9&&a>=0.0&&a<=3.0&&(c==0.0||c==1.0)){pointer_effects.lens(state,core.float_to_sint_trunc<i32>(a),b,core.float_to_sint_trunc<i32>(c))}
   else{if(op==31&&a>=21.0&&a<=24.0){lifecycle_menu.focus_panel(state,selector,core.float_to_sint_trunc<i32>(a))}
   else{0}}
  }};
  if(accepted!=1){probe_exit(87);};
 }else{if(op==3){
  if(audio.reset()!=1){probe_exit(87);};
 }else{if(op==6){
  if(a-a==0.0&&a>=0.0){opening_apple_elapsed=a;}else{probe_exit(87);};
 }else{if(op==39||op==43){
  if(audio.set_active(if(op==39&&a!=0.0){1}else{0})!=1){probe_exit(87);};
 }else{if(op==15){
  if(opening_relay_request(1,0)!=1){probe_exit(87);};
 }else{if(op==17){
  if(opening_phase.reflect(opening_session.flight_exports(),opening_components.initialized(3))!=1){probe_exit(87);};
 }else{if(op==13||op==19||op==21||op==25||op==30||op==47||op==49){
  if(opening_dom_effects.perform(op,a)!=1){probe_exit(87);};
 }else{opening_lifecycle.lifecycle_effect(op,a,b,c,d);};};};};};};};};};};};};};};};};};};
};
i32(i32) opening_frame_fact=fn(lane){
 if(opening_selector.runtime_exports()>1&&(lane==1||lane==6)){opening_browser_facts.frame(lane)}
 else{if(opening_selector.runtime_exports()>1&&(lane==0||lane==2||lane==3)){
  f64 value=if(lane==0){pinned_flight_activity(0)}else{if(lane==2){pinned_flight_activity(7)}else{pinned_menu_pause()}};
  core.float_to_sint_trunc<i32>(value)
 }else{opening_lifecycle.frame_fact(lane)}}
};
i32() opening_draw_boot_visor=fn{
 if(opening_boot_progress<0.0){1}else{
  i32 session=opening_session.flight_exports();
  i32 menu=opening_components.initialized(3);
  i32 engine_ref=engine.prepared_exports();
  if(session<=1||menu<=1||engine_ref<=1){0}else{
   f64 chase=input_router.query_one(engine_ref,"camera_mode",0.0);
   i32 requested=io.call4(session,"opening_overlay",io.scalar(1.0),io.scalar(if(boot_visor.status()==2){1.0}else{0.0}),
    io.scalar(chase),io.scalar(core.sint_to_float<f64>(opening_browser_facts.hidden())));
   bool visible=io.numeric(requested)==1.0;io.release(requested);
   if(!visible){1}else{if(boot_visor.draw(menu,sky.sky_canvas(),opening_boot_progress,mission_scope.coarse())!=1){0}else{
    io.release(io.call4(session,"session",io.scalar(6.0),io.scalar(0.0),io.scalar(0.0),io.scalar(0.0)));1
   }}
  }
 }
};
i32(f64) opening_draw_flight_visor=fn(now){
 if(!flight_visor.required()){1}else{
  i32 physical=engine.prepared_exports();i32 menu=opening_components.initialized(3);
  bool playing=pinned_flight_activity(7)==1.0&&pinned_menu_pause()==0.0;
  bool visible=physical>1&&playing&&opening_boot_progress<0.0&&(opening_projection.native_flags&1)==1&&
   input_router.query_one(physical,"camera_mode",0.0)==0.0&&opening_browser_facts.hidden()==0;
  if(!visible){flight_visor.visible(false);1}else{
   i32 result=flight_visor.draw(menu,sky.sky_canvas(),now,mission_scope.coarse());
   flight_visor.visible(result==1);
   if(result>0){1}else{0}
  }
 }
};
i32(f64) opening_draw_drift=fn(now){
 i32 relay_scene=opening_components.initialized(11);i32 physical=engine.prepared_exports();i32 canvas=sky.sky_canvas();
 if(relay_scene<=1||physical<=1||canvas<=1||drift_policy.status()!=3){0}else{
  i32 drift_flags=opening_projection.native_flags;
  f64 active=pinned_flight_activity(0);f64 playing=pinned_flight_activity(7);
  f64 station_visible=core.sint_to_float<f64>((drift_flags>>3)&1);f64 eva=core.sint_to_float<f64>(drift_flags&1);
  f64 hidden=core.sint_to_float<f64>(opening_browser_facts.hidden());
  f64 zoom=engine.lens(0.0,0.0);f64 chase=input_router.query_one(physical,"camera_mode",0.0);
  i32 visible=io.call9(relay_scene,"scene_visibility",io.scalar(active),io.scalar(playing),io.scalar(station_visible),io.scalar(1.0-hidden),
   io.scalar(if(opening_wall_held){1.0}else{0.0}),io.scalar(eva),io.scalar(1.0),io.scalar(if(celestial.ready()==2){1.0}else{0.0}),io.scalar(chase));
  f64 flags=io.numeric(visible);io.release(visible);
  if(!(flags>=0.0&&flags<16.0)){0}else{
   f64 tracked=if((core.float_to_sint_trunc<i32>(flags)&1)==0){0.0}else{
    i32 contact=io.call2(relay_scene,"scene_contact_observed",io.scalar(if(kenney_apple.status()==2){1.0}else{0.0}),
     io.scalar(core.sint_to_float<f64>(relay_asset_ready())));
    i32 result=io.call3(physical,"scan_contacts",io.scalar(opening_apple_elapsed),io.scalar(io.numeric(contact)),io.scalar(zoom));
    f64 finding=io.numeric(result);io.release(result);io.release(contact);finding
   };
   i32 width_css=io.get(canvas,"clientWidth");i32 width_gl=io.get(sky.sky_device(),"drawingBufferWidth");
   f64 display=io.numeric(width_css);f64 raster=io.numeric(width_gl);io.release(width_gl);io.release(width_css);
   if(!(display>0.0&&raster>0.0&&zoom>0.0&&tracked>=0.0)){0}else{
    drift_policy.draw(active,playing,station_visible,hidden,tracked,now,opening_projection.layout.depth_a,
     opening_projection.layout.depth_b,raster/display,zoom)
   }
  }
 }
};
f64(i32,f64,f64) opening_frame_effect=fn(op,a,b){
 if(op==10){
  if(opening_renderer_live&&opening_frame_scope&&opening_frame_verified){
   if(opening_publish_frame.publish(opening_selector.runtime_exports())==1){1.0}else{-1.0}
  }else{-1.0}
 }else{if(opening_renderer_live&&opening_frame_scope){
  if(op==8){
   opening_frame_drawn=draw_world(opening_frame_time,a)==1&&opening_draw_drift(opening_frame_time)==1&&opening_draw_boot_visor()==1&&opening_draw_flight_visor(opening_frame_time)==1;
   if(opening_frame_drawn){1.0}else{0.0}
  }else{if(op==9){presented_gpu_receipt()}
  else{if(op==0){
   frame_quality.sample_device(sky.sky_device());
   i32 full=frame_quality.quality();
   if(full<0||a-a!=0.0||b-b!=0.0||a<0.0||b<0.0){-1.0}else{
    opening_apple_elapsed=b;
    quality_adapt(a,if(pinned_flight_activity(0)!=0.0){1}else{0},full,if(frame_quality.raster_class==1){1}else{0});0.0
   }
  }else{if(op==7){
   if((opening_deferred.input_status()&8)!=0){opening_refresh_flight_readouts();};
   i32 model=opening_components.initialized(11);
   if(model<=1){-1.0}else{
    i32 receipt=io.call2(model,"relay_live_observed",io.scalar(pinned_flight_activity(0)),io.scalar(pinned_flight_activity(7)));
    f64 flags=io.numeric(receipt);io.release(receipt);audio.sample();
    if(flags-flags==0.0&&flags>=0.0&&flags<16.0){
     if((core.float_to_sint_trunc<i32>(flags)&4)!=0){opening_redraw_pending=true;};0.0
    }else{-1.0}
   }
  }else{if(op==1){
   if(audio.set_active(if(a!=0.0){1}else{0})==1){0.0}else{-1.0}
  }else{if(op==2){
   if(a>=0.0&&a-a==0.0){field_begin(a);0.0}else{-1.0}
  }else{if(op==4){
   core.sint_to_float<f64>(pointer_effects.gesture(opening_session.flight_exports(),7,0.0,a))
  }else{if(op==11){
   opening_relay_sync();
   if((opening_selected_options()&128)==0){0.0}else{
    i32 canvas=sky.sky_canvas();i32 width=io.get(canvas,"width");i32 height=io.get(canvas,"height");
    bool recorded=native_timing.sample(a,io.numeric(width),io.numeric(height),pinned_flight_activity(0)==1.0&&opening_frame_verified,engine.prepared_exports());
    io.release(height);io.release(width);if(recorded){0.0}else{-1.0}
   }
  }else{if(op==6){
   if(a>=0.0&&a<=3.0&&b>=0.0&&b-b==0.0){
    i32 motion=frame_camera_step(core.float_to_sint_trunc<i32>(a),b,opening_browser_facts.reduced_camera_motion());
    core.sint_to_float<f64>(motion)
   }else{-1.0}
  }else{opening_lifecycle.frame_effect(op,a,b)}}}}}}}}}
 }else{opening_lifecycle.frame_effect(op,a,b)}}
};
i32() opening_session_fetch_state=fn{opening_session_fetch.state()};
i32(i32,i32,i32,i32) opening_handoff_pinned_session=fn(flight_engine,flight_menu,flight_relay,trace){
 if(opening_selector.state()!=2||opening_session_fetch.state()!=4||!opening_lifecycle.available()){-1}else{
  i32 owner=io.root(18);
  i32 status=opening_session.begin(opening_session_fetch.compiled(),opening_selector.current_route(),
   flight_engine,flight_menu,flight_relay,trace,owner);
  io.release(owner);status
 }
};
i32(i32,i32,i32) opening_begin_selector=fn(module,owner,events){opening_selector.begin(module,owner,events)};
i32(i32,i32) opening_load_selector=fn(owner,events){opening_selector.load_from_document(owner,events)};
i32() opening_selector_state=fn{opening_selector.state()};
i32() opening_selector_route=fn{opening_selector.current_route()};
opening_resources=namespace orbital "single_browser_opening_resources.w";
opening_shaders=namespace orbital "single_browser_opening_shader_parts.w";
i32(i32,i32) opening_shader_register=fn(slot,source){opening_shaders.register(slot,source)};
unit() opening_shader_begin_concat=fn{opening_shaders.start();};
unit(i32) opening_shader_begin=fn(slot){opening_shaders.start_template(slot);};
i32(i32) opening_shader_compose=fn(slot){opening_shaders.compose(slot)};
unit(i32,i32,i32) opening_shader_include=fn(id,address,count){opening_shaders.include(id,address,count);};
unit(i32,i32,i32) opening_shader_packet_bind=fn(id,address,count){opening_shaders.packet_bind(id,address,count);};
i32(i32) opening_shader_bind=fn(slot){opening_shaders.bind(slot)};
unit(i32) opening_shader_native_bind=fn(slot){opening_shaders.bind(slot);};
unit(i32) opening_shader_native_compose=fn(slot){opening_shaders.compose(slot);};
unit(i32) opening_shader_native_concatenate=fn(slot){opening_shaders.finish(slot);};
i32(i32,i32) opening_shader_namespace=fn(imports,owner){if(opening_shaders.install(imports,owner)){1}else{0}};
unit(i32) opening_shader_append=fn(slot){opening_shaders.append(slot);};
i32(i32,i32) opening_shader_register_packet=fn(slot,packet){opening_shaders.register_packet(slot,packet)};
unit(i32,i32) opening_shader_append_decimal=fn(slot,lane){opening_shaders.append_decimal(slot,lane);};
unit() opening_shader_append_empty=fn{opening_shaders.append_empty();};
i32(i32) opening_shader_concatenate=fn(slot){opening_shaders.finish(slot)};
i32(i32) opening_shader_take=fn(slot){opening_shaders.take(slot)};
unit() opening_shader_clear=fn{opening_shaders.clear();};
opening_document=namespace orbital "single_browser_opening_document.w";
opening_events=namespace orbital "single_browser_opening_events.w";
i32(i32) opening_events_attach=fn(selector){opening_events.attach(selector)};
i32(i32) opening_events_consumer=fn(current){opening_events.select_consumer(current)};
i32() opening_events_end=fn{opening_events.end_group()};
unit() opening_events_clear=fn{opening_events.clear();};
unit(i32,i32,i32,i32,i32,i32) listen=fn(slot,operation,a,n,v,w){opening_events.listen(slot,operation,a,n,v,w);};
unit(i32,i32,i32,i32,i32,i32,i32) listen_options=fn(slot,operation,a,n,v,w,flags){opening_events.listen_options(slot,operation,a,n,v,w,flags);};
unit(i32,i32,i32,i32,i32,i32) listen_global_options=fn(scope,slot,operation,v,w,flags){opening_events.listen_global_options(scope,slot,operation,v,w,flags);};
unit(i32,i32,i32,i32,i32) listen_media=fn(id,slot,operation,v,w){opening_events.listen_media(id,slot,operation,v,w);};
unit(i32,i32,i32,i32) broadcast_pairs=fn(name,detail,first,count){opening_document.broadcast_pairs(name,detail,first,count);};
i32(i32,i32,i32) opening_document_namespace=fn(imports,owner,events){
 if(opening_document.install(imports,owner,events)){1}else{0}
};
unit(i32,i32,i32,i32) opening_document_stage=fn(channel,op,address,count){opening_document.stage_text(channel,op,address,count);};
unit(i32,i32,i32,i32) opening_document_present=fn(channel,op,address,count){opening_document.present_text(channel,op,address,count);};
unit(i32,i32,i32,i32) opening_write_data=fn(a,n,v,w){opening_document.write_data(a,n,v,w);};
unit(i32,i32) opening_erase_data=fn(a,n){opening_document.erase_data(a,n);};
i32(i32,i32,i32,i32) opening_data_equals=fn(a,n,v,w){opening_document.data_equals(a,n,v,w)};
unit(i32,i32,i32,i32,i32,i32) opening_set_aria=fn(t,z,a,n,v,w){opening_document.set_aria(t,z,a,n,v,w);};
unit(i32,i32) opening_document_title=fn(address,count){opening_document.title(address,count);};
unit(i32,i32,i32,i32) opening_document_text=fn(target,size,address,count){opening_document.set_text(target,size,address,count);};
i32(i32,i32) opening_document_has_text=fn(address,count){opening_document.has_text(address,count)};
unit(i32,i32,i32) opening_declare_media=fn(slot,address,count){opening_document.declare_media(slot,address,count);};
i32(i32) opening_media_matches=fn(slot){opening_document.media_matches(slot)};
unit(i32,i32) opening_resource_name=fn(address,count){opening_resources.resource_name(address,count);};
i32(i32,i32) opening_resource_url=fn(selector,slot){opening_resources.url(selector,slot)};
i32(i32,i32) opening_resource_namespace=fn(imports,owner){
 if(opening_resources.install(imports,owner)){1}else{0}
};
i32(i32,i32,i32,i32,i32,i32,i32) opening_begin_session=fn(module,route,flight_engine,flight_menu,flight_relay,trace,owner){
 opening_session.begin(module,route,flight_engine,flight_menu,flight_relay,trace,owner)
};
i32() opening_session_state=fn{opening_session.state()};
i32() opening_selected_options=fn{opening_session.selected_options()};
i32(i32,i32,i32,i32,i32) opening_bind_application=fn(imports,flight_engine,flight_menu,flight_relay,trace){
 if(opening_imports.bind_application(imports,flight_engine,flight_menu,flight_relay,trace)){1}else{0}
};
i32(i32,i32) opening_bind_lifecycle=fn(imports,provider){
 if(opening_imports.bind_lifecycle(imports,provider)){1}else{0}
};
i32(i32,i32) session_query_length=fn(address,count){opening_query.session_length(address,count)};
i32(i32,i32,i32) session_query_unit=fn(address,count,index){opening_query.session_unit(address,count,index)};
i32(i32,i32) session_query_namespace=fn(imports,host_exports){opening_link.session_namespace(imports,host_exports)};
i32(i32) opening_accept_session=fn(session_exports){opening_link.accept_session(session_exports)};
i32(i32,i32) opening_query_length=fn(address,count){opening_query.length(address,count)};
i32(i32,i32,i32) opening_query_unit=fn(address,count,index){opening_query.code_unit(address,count,index)};
i32(i32,i32) opening_query_namespace=fn(input_imports,host_exports){opening_link.query_namespace(input_imports,host_exports)};
i32(i32) opening_accept_selector=fn(opening_exports){
 if(opening_link.accept_selector(opening_exports)==1&&opening_resources.attach(opening_exports)==1&&opening_shaders.attach(opening_exports)){opening_document.attach(opening_exports)}else{0}
};
i32 animation_window=0;
i32 animation_callback=0;
f64 last_frame=-1.0;
unit() request_frame=fn{
 if(animation_callback>1){
  io.release(io.call1(animation_window,"requestAnimationFrame",io.handle(animation_callback)));
 };
};
unit(bool) start_frames=fn(pinned){
 animation_window=io.root(1);
 i32 method=io.get(animation_window,"requestAnimationFrame");
 if(method>1){
  viewport.start(sky.sky_device(),sky.sky_canvas(),animation_window,pinned);
  animation_callback=io.callback(80);
  request_frame();
 }else{
  io.release(animation_window);
  animation_window=0;
 };
 io.release(method);
};
bool() packaged_opening_renderer=fn{
 i32 document=io.root(0);i32 key=io.string("wosy-one-bridge-graphics");
 i32 marker_node=io.call1(document,"getElementById",io.handle(key));
 bool packaged=marker_node>1;
 io.release(marker_node);io.release(key);io.release(document);packaged
};
bool opening_renderer_live=false;
bool opening_renderer_attempted=false;
bool opening_renderer_failed=false;
unit(bool) setup_world=fn(pinned){
 sky.enable_planets();
 sky.browser_start();
 i32 surface=sky.sky_device();
 if(surface>1){
  celestial.start(surface);
  station.start(surface);
  if(!pinned){
   engine.use_device(surface);
   mouse.subscribe(sky.sky_canvas());
  };
  telemetry.start();
  labels.start();
  actions.start();
  marker.start();
  if(pinned){
   opening_renderer_live=engine.activate_prepared(surface)==1;
   if(opening_renderer_live){audio.start(engine.engine_exports());station_shadow.start(surface);boot_visor.start(opening_selector.runtime_exports(),surface);if(flight_visor.required()){flight_visor.start(opening_selector.runtime_exports(),surface);};drift_policy.start(opening_selector.runtime_exports(),surface,engine.prepared_exports());}
   else{opening_renderer_failed=true;};
  }
  else{engine.browser_start();};
  if(!pinned||opening_renderer_live){start_frames(pinned);};
 }else{if(pinned){opening_renderer_failed=true;};};
};
unit() start_world=fn{setup_world(false);};
unit() start_opening_renderer=fn{
 if(!opening_renderer_attempted&&packaged_opening_renderer()&&engine.engine_status()==4){opening_renderer_attempted=true;setup_world(true);};
};
unit() browser_start=fn{
 if(opening_selector.declared()==1){
  i32 owner=io.root(18);
  opening_selector.load_from_document(owner,owner);
  io.release(owner);
 }else{start_world();};
};
i32() world_ready=fn{
 i32 a=sky.sky_status();i32 b=engine.engine_status();i32 c=station.ready();i32 d=celestial.ready();i32 e=labels.ready();
 i32 shade=if(opening_renderer_live){station_shadow.status()}else{2};
 if(opening_renderer_failed||a<0||b<0||c<0||d<0||e<0||shade<0){-1}else{if(a==2&&b==2&&c==2&&d==2&&e==2&&shade==2){2}else{1}}
};
bool() world_interaction_ready=fn{
 world_ready()==2&&(opening_selector.state()==0||opening_native_ready()==1)
};
# OWNERSHIP: A canonical animation callback schedules Flight Session, which
# OWNERSHIP: drives simulation and returns the same actual drawn-frame receipt.
bool opening_frame_scope=false;
bool opening_frame_drawn=false;
bool opening_frame_verified=false;
f64 opening_frame_time=0.0;
f64 opening_station_field=0.0;
i32(f64,f64) draw_world=fn(now,alpha){
 audio.start(engine.engine_exports());
 if(opening_selector.state()==0){audio.sample();};
 bool opening_path=opening_selector.state()!=0;
 bool viewport_ready=if(opening_path){viewport.apply_pinned(opening_components.initialized(7))}else{viewport.apply();true};
 i32 surface=sky.sky_device();
 i32 horizontal=io.get(surface,"drawingBufferWidth");i32 vertical=io.get(surface,"drawingBufferHeight");
 f64 width=io.numeric(horizontal);f64 height=io.numeric(vertical);io.release(horizontal);io.release(vertical);
 if(!(viewport_ready&&width>0.0&&height>0.0&&alpha>=0.0&&alpha<=1.0)){0}else{
  apollo.start(surface);
  i32 have_apollo=if(apollo.status()==2){1}else{0};
  engine.project_camera(width,height,alpha);
  if(opening_path){opening_check_wall();};
  f64 lens=engine.lens(0.0,0.0);
  bool camera_ready=if(opening_path){
   opening_projection.collect(opening_components.initialized(7),width,height,lens,have_apollo,have_apollo)==1
  }else{opening_projection.legacy(width,height,0.82/lens);true};
  sky.globe_pose(engine.camera_field(49.0),engine.camera_field(50.0),engine.camera_field(51.0),engine.camera_field(52.0),engine.camera_field(48.0));
  f64 field=opening_projection.field();
  i32 ink=if(camera_ready){sky.sky_draw(engine.engine_state(3.0),engine.engine_state(4.0),field)}else{0};
  if(ink!=1){0}else{
   telemetry.update();
   bool supported_shadow=opening_path&&opening_configure_shadow()==1&&station_shadow.draw(width,height)==1;
   station.draw(field,!opening_path&&apollo.status()!=2,supported_shadow);
   bool apple_ok=!opening_path||opening_selector.current_route()!=1||kenney_apple.draw(opening_apple_elapsed,lens)==1;
   bool suit_drawn=apollo.draw();
   cargo.start(surface);cargo.draw(width,height,field);if(!opening_path){relay.start(surface);};relay.draw(width,height,field);
   if(!opening_path){objectives.start();objectives.paint(now,cargo.status()==2);};labels.paint();actions.paint();marker.paint();
   if(!opening_path||(suit_drawn&&apple_ok&&supported_shadow)){opening_station_field=field;1}else{0}
  }
 }
};
f64() presented_gpu_receipt=fn{
 if(!opening_frame_drawn){opening_presented_station.retire();-1.0}else{
  i32 surface=sky.sky_device();
  i32 lost=io.call0(surface,"isContextLost");i32 error=io.call0(surface,"getError");
  bool clean=lost==2&&error>1&&io.numeric(error)==0.0;
  io.release(error);io.release(lost);opening_frame_verified=clean;
  if(clean){
   i32 frame_view=opening_presented_station.commit(sky.sky_canvas(),surface,opening_station_field);
   i32 mission=opening_components.initialized(1);i32 menu=opening_components.initialized(3);
   mission_effects.Effects pending=mission_effects.take(mission);
   if(pending.redraw||pending.captions||pending.controls||pending.warning){opening_redraw_pending=true;};
   bool request_ok=!pending.relay||opening_relay_request(6,0)==1;
   if(!request_ok){opening_relay_failed=true;opening_check_error();};
   f64 live=input_router.queried(opening_session.flight_exports(),"flight_input_live");
   bool hud=mission_scope.hud(mission,live,frame_view==1,cargo.status()==2,opening_frame_time)==1;
   bool touch=mission_scope.touch(mission,menu,pinned_flight_activity(0),live,core.sint_to_float<f64>(relay_asset_ready()))==1;
   bool warning=mission_warning.render(pinned_flight_activity(0),
    if(pinned_menu_pause()==0.0){pinned_flight_activity(7)}else{0.0},opening_browser_facts.hidden()==0)==1;
   opening_frame_verified=frame_view==1&&hud&&touch&&warning&&request_ok;
   if(opening_frame_verified){opening_redraw_pending=false;};
  }
  else{
   # OWNERSHIP: A lost or dirty GPU invalidates the presented scene and stops the frame loop.
   # OWNERSHIP: A lock is released only if it belongs to this canvas.
   opening_presented_station.retire();
   opening_renderer_failed=true;
   canvas_lock.release(sky.sky_canvas());
   opening_check_error();
  };
  if(opening_frame_verified){1.0}else{-1.0}
 }
};
unit(f64) animation_frame=fn(now){
 i32 ready=world_ready();
 if(ready>=0){
  if(ready==2&&world_interaction_ready()){
   if(opening_selector.state()==0){
    if(last_frame>=0.0&&now>last_frame){engine.engine_step(now-last_frame);};
    last_frame=now;draw_world(now,1.0);
   }else{
    i32 session=opening_session.flight_exports();
    if(session>1&&!opening_frame_scope){
     opening_frame_scope=true;opening_frame_drawn=false;opening_frame_verified=false;opening_frame_time=now;
     io.release(io.call1(session,"flight_frame_dispatch",io.scalar(now)));
     opening_frame_scope=false;opening_frame_drawn=false;opening_frame_verified=false;
    };
   };
  };
  request_frame();
 }else{
  io.release(animation_callback);io.release(animation_window);
  animation_callback=0;animation_window=0;
 };
};
unit() opening_check_error=fn{
 i32 reason=if(opening_selector.state()<0){1}
 else{if(opening_session_fetch.state()<0||opening_session.state()<0){2}
 else{if(engine.engine_status()<0){3}
 else{if(opening_components.status(3)<0){4}
 else{if(opening_components.status(11)<0){5}
 else{if(opening_components.status(7)<0){6}
 else{if(opening_components.status(1)<0||mission_warning.status()<0||native_hud.status()<0){13}
 else{if(opening_renderer_attempted&&(world_ready()<0||boot_visor.status()<0||flight_visor.status()<0||drift_policy.status()<0)){7}
 else{if(opening_renderer_live&&apollo.status()<0){8}
 else{if(opening_renderer_live&&audio.status()<0){9}
 else{if(opening_relay_failed){10}else{if(opening_pointer_failed){11}else{if(kenney_apple.status()<0){12}else{if(native_timing.status()<0){14}else{0}}}}}}}}}}}}}};
 if(reason!=0){opening_document.fail_opening(opening_selector.runtime_exports(),opening_selector.current_route(),reason);};
};
unit(i32,i32) browser_event=fn(event,value){
 if(event==80){animation_frame(io.numeric(value));}else{
 if(event==729){opening_canvas_lock_event(1,opening_browser_facts.now());};
 if(event==10||event==11||event==20||event==21||event==90){
  sky.browser_event(event,value);
 }else{if(event==30||event==31||event==40||event==41||event==92){station.event(event,value);}
 else{if(event>=81&&event<=85){if(world_interaction_ready()){if(event==81||event==83){audio.activate(value);};mouse.event(event,value);};}
 else{if((event>=50&&event<=52)||(event>=60&&event<=62)||event==93){celestial.event(event,value);}
 else{if((event>=110&&event<=113)||event==94){labels.event(event,value);}
 else{if(event>=160&&event<=162){if(world_interaction_ready()){actions.event(event,value);};}
 else{if(event>=180&&event<=194){audio.event(event,value);}
 else{if(event>=200&&event<=219){cargo.event(event,value);}
 else{if(event>=230&&event<=240){station.finish_event(event,value);}
 else{if(event>=250&&event<=269){relay.event(event,value);opening_relay_sync();}
 else{if(event>=270&&event<=279){objectives.event(event,value);}
 else{if(event>=280&&event<=319){apollo.event(event,value);}
 else{if(event==321||event==322){
  opening_session.event(event,value);
  if(event==321&&opening_session.state()==2){
   if(opening_commit_initial_session()==1){
    opening_bind_trace_provider();opening_preload_engine();
    i32 selector=opening_selector.runtime_exports();i32 route=opening_selector.current_route();
    mission_warning.fetch_pin(selector);native_hud.fetch_pin(selector);
    opening_components.start(selector,route,0);opening_components.start(selector,route,1);opening_components.start(selector,route,2);opening_components.start(selector,route,3);
    opening_actions.start(selector);
   }else{opening_document.fail_opening(opening_selector.runtime_exports(),opening_selector.current_route(),2);};
  };
 }
 else{if(event>=323&&event<=328){opening_selector.event(event,value);}
 else{if(event>=400&&event<496){opening_events.event(event,value);}
 else{if(event==555){opening_menu_timer.event(value);}
 else{if(event>=560&&event<=565){opening_menu_document.click_event(event,value,opening_session.flight_exports(),opening_native_ready()==1);}
 else{if(event>=540&&event<=542){
  bool ready=opening_native_ready()==1;
  if(ready){audio.activate(value);};
  opening_actions.event(event,value,opening_session.flight_exports(),ready);
 }
 else{if((event>=528&&event<=531)||event==536||event==537||event==548||event==549){opening_component_instance(event,value);}
 else{if((event>=520&&event<=527)||(event>=532&&event<=535)||(event>=544&&event<=547)){opening_components.event(event,value);opening_link_component_engine();}
 else{if(event>=510&&event<=513){
  opening_session_fetch.event(event,value);
  if(event==512&&opening_session_fetch.state()==4){opening_initialize_pinned_session();};
 }
 else{
  if(event==70){audio.activate(value);};
  engine.browser_event(event,value);
  if(event==4&&engine.prepared_exports()>1){opening_deferred.attach(0,engine.prepared_exports());opening_link_component_engine();start_opening_renderer();};
 };};};};};};};};};};};};};};};};};};};};};
 };
 if(event>=600&&event<664&&opening_native_ready()==1){opening_menu_events.event(event,value);};
 if(event>=700&&event<=709){kenney_apple.event(event,value);};
 if(event>=720&&event<=724){station_shadow.receive(event,value);};
 if(event>=730&&event<=734){mission_warning.event(event,value);};
 if(event>=736&&event<=740){boot_visor.event(event,value);};
 if(event>=742&&event<=746){native_hud.event(event,value);};
 if(event>=748&&event<=760){drift_policy.event(event,value);};
 if(event>=761&&event<=765){flight_visor.event(event,value);};
 if(event>=782&&event<=786){native_timing.event(event,value,frame_quality.raster_class);};
 native_hud.link(engine.prepared_exports(),opening_components.initialized(3),opening_components.initialized(1),opening_session.flight_exports());
 mission_warning.link(engine.prepared_exports(),opening_components.initialized(1));
 if(opening_selector.state()!=0){
  if(opening_renderer_live&&opening_selector.current_route()==1){
   kenney_apple.start(sky.sky_device(),opening_components.initialized(11));
  };
  if((opening_selected_options()&128)!=0&&opening_deferred.complete()==1){native_timing.start(opening_session.flight_exports(),opening_components.initialized(3));};
  opening_check_error();enroll_native_noncanvas();opening_finish_startup();
 };
};
i32(f64,f64,f64) world_sky=fn(yaw,pitch,field){sky.sky_draw(yaw,pitch,field)};
i32() world_clicks=fn{mouse.clicks()};
f64(f64) world_state=fn(lane){engine.engine_state(lane)};
unit(f64) world_step=fn(millis){if(opening_selector.state()==0&&world_interaction_ready()){engine.engine_step(millis);};};
unit(i32,i32,i32) write_label=fn(a,b,c){labels.write_label(a,b,c);};
unit(i32,i32,i32,i32) document_label=fn(a,b,c,d){labels.document_label(a,b,c,d);};
unit(i32,i32) probe_rig=fn(a,b){engine.probe_rig(a,b);};
unit(i32,i32,i32,i32,i32,i32,i32) probe_indexed=fn(a,b,c,d,e,f,g){engine.probe_indexed(a,b,c,d,e,f,g);};
unit(i32,i32) probe_hands=fn(a,b){engine.probe_hands(a,b);};
unit(i32,i32) probe_frame=fn(a,b){engine.probe_frame(a,b);};
unit(i32,i32) probe_visual=fn(a,b){engine.probe_visual(a,b);};
unit(i32,i32) probe_tiles=fn(a,b){engine.probe_tiles(a,b);};
unit(i32,i32) probe_entry_data=fn(a,b){engine.probe_entry_data(a,b);};
unit(i32,i32) probe_hud=fn(a,b){engine.probe_hud(a,b);};
unit(i32,i32) probe_sky=fn(a,b){engine.probe_sky(a,b);};
unit(i32,i32) probe_material=fn(a,b){engine.probe_material(a,b);};
unit(i32) probe_exit=fn(a){engine.probe_exit(a);};
unit(i32,i32) sound_caption=fn(a,b){audio.caption(a,b);};
unit(i32,i32) sound_haptic_kind=fn(a,b){audio.haptic_kind(a,b);};
unit(f64) sound_continuous=fn(a){audio.continuous(a);};
i32() sound_count=fn{audio.count()};
f64() sound_clock=fn{audio.clock()};
i32(i32,f64,f64,f64,i32) sound_cue=fn(a,b,c,d,e){audio.cue(a,b,c,d,e)};
unit(i32,i32,i32) sound_pcm=fn(a,b,c){audio.pcm(a,b,c);};
unit(i32,i32) sound_switch_apply=fn(a,b){audio.switch_apply(a,b);};
unit() sound_switch_activate=fn{audio.switch_activate();};
unit(i32,i32) sound_preference_select=fn(a,b){audio.preference_select(a,b);};
i32() sound_preference_length=fn{audio.preference_length()};
i32(i32) sound_preference_at=fn(a){audio.preference_at(a)};
unit(i32,i32,i32,i32) sound_preference_write=fn(a,b,c,d){audio.preference_write(a,b,c,d);};
unit(i32,i32,f64) sound_loop_effect=fn(a,b,c){audio.loop_effect(a,b,c);};
unit(i32,i32,f64,f64) sound_voice_effect=fn(a,b,c,d){audio.voice_effect(a,b,c,d);};
i32(i32) sound_input_at=fn(a){audio.input_at(a)};
unit(i32,i32,i32) cargo_mesh_receipt=fn(a,b,c){cargo.upload(a,b,c);};
i32() world_cargo_status=fn{cargo.status()};
i32() world_debris_status=fn{relay.status()};
i32(i32) debris_word=fn(a){rock_mesh.word(a)};
f64(i32) debris_coordinate=fn(a){rock_mesh.coordinate(a)};
i32(i32) debris_index=fn(a){rock_mesh.index(a)};
unit(i32,i32,i32,i32,i32) debris_mesh_receipt=fn(a,b,c,d,e){rock_mesh.receive(a,b,c,d,e);};
i32() world_mission_status=fn{objectives.status()};
unit(i32) mission_begin_line=fn(a){objectives.begin_line(a);};
unit(i32,i32) mission_packet=fn(a,b){objectives.prompt(a,b);};
unit(i32,i32,i32) mission_chunk=fn(a,b,c){objectives.chunk(a,b,c);};
i32() world_apollo_status=fn{apollo.status()};
i32(i32,i32,i32,i32) apollo_joint_index=fn(a,b,c,d){apollo_link.named_joint(a,b,c,d)};
f64(i32,i32,i32) apollo_read=fn(a,b,c){apollo_rig.read(a,b,c)};
f64(i32,i32,i32,i32) apollo_pose_fact=fn(a,b,c,d){apollo_rig.fact(a,b,c,d)};
f64(i32,i32,i32) apollo_knuckle_row=fn(a,b,c){apollo_rig.knuckle(a,b,c)};
i32(i32) apollo_knuckle_count=fn(side){if(side>=0&&side<2){14}else{0}};
i32() apollo_select_contact=fn{probe_exit(2);0};
unit(i32,i32,f64,f64,f64) apollo_report_vector=fn(a,b,c,d,e){
 if(a<0||b<0||c-c!=0.0||d-d!=0.0||e-e!=0.0){probe_exit(2);};
};
unit(i32,i32,f64) apollo_report_scalar=fn(a,b,c){
 if(a<0||b<0||c-c!=0.0){probe_exit(2);};
};
unit(i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) apollo_mesh_joint=fn(i,a,b,c,d,e,f,g,h,j,k,l,m,n,o,p,q){
 f64 checksum=a+b+c+d+e+f+g+h+j+k+l+m+n+o+p+q;
 if(i<0||checksum-checksum!=0.0){probe_exit(2);};
};
unit(i32,i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) apollo_write=fn(kind,j,a,b,c,d,e,f,g,h,i,k,l,m,n,o,p,q){
 apollo_rig.Matrix mx={.words=[a,b,c,d,e,f,g,h,i,k,l,m,n,o,p,q];};apollo_rig.update(kind,j,mx);
};
%%end
