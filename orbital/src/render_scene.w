%%start
std=namespace std "bootstrap.w";
shadow_bias=namespace orbital "station_shadow_bias.w";
browser=extern wasm "render_scene_browser" {
 i32(i32) renderer_char;
 i32(i32) earth_css_char;
 unsafe i32(*?u8,i32) css_property;
 unit(i32,i32,i32) css_range;
 i32(i32) color_command;
 i32(i32) overlay_command;
 unit(i32,i32) replace_surface;
 unit(i32,i32,i32) frame_prepare_effect;
 unit(i32,i32,i32,i32,i32) frame_prepare_result;
 i32(i32) frame_color_stage;
 i32(i32,i32,i32) pick_command;
 unit() backdrop_binding;
 i32(i32,i32) replace_target;
 f64(i32) indexed_motion;
 i32(i32) indexed_ready;
 unit(i32,i32,i32,i32,i32) indexed_plan;
 i32(i32,i32,f64,f64) selection_event;
};
native_gl=extern wasm "native_webgl" {
 unit(i32,i32,f64,f64,f64,f64) execute;
 unit(i32,i32,i32,i32,i32,i32) attribute;
 f64(i32) query;
 i32(i32,i32,i32,i32,i32) pixel_byte;
 unit(i32,i32,i32,i32,i32,i32,i32,i32,i32,i32) volume_define;
 unsafe unit(*?u8,i32,i32) define_uniform;
 unsafe unit(i32,*?u8,i32,i32) uniform_float_span;
};
native_history=extern wasm "native_url_history" {
 unsafe unit(*?u8,i32,*?u8,i32,i32) replace_query;
};
u8[21] camera_uniform_names=[101,121,101,98,97,115,105,115,111,112,116,105,99,115,101,118,97,114,111,108,108];
unit() scene_camera_locations=fn{
 unsafe{
  native_gl.define_uniform(&?camera_uniform_names[0],3,0);
  native_gl.define_uniform(&?camera_uniform_names[3],5,1);
  native_gl.define_uniform(&?camera_uniform_names[8],6,2);
  native_gl.define_uniform(&?camera_uniform_names[14],3,3);
  native_gl.define_uniform(&?camera_uniform_names[17],4,4);
 };
};
u8[9] pick_depth_clip_name=[100,101,112,116,104,67,108,105,112];
unit() scene_pick_locations=fn{
 scene_camera_locations();
 unsafe{native_gl.define_uniform(&?pick_depth_clip_name[0],9,5);};
};
unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) scene_pick_camera=fn(x,y,z,a,b,c,d,ox,oy,rx,ry,near,far){
 native_gl.execute(3,0,x,y,z,0.0);
 native_gl.execute(4,1,a,b,c,d);
 native_gl.execute(2,2,ox,oy,0.0,0.0);
 native_gl.execute(2,4,rx,ry,0.0,0.0);
 native_gl.execute(2,5,near,far,0.0,0.0);
};
i32() scene_pick_target=fn{
 native_gl.execute(16,0,0.0,0.0,0.0,0.0);
 native_gl.execute(34,2,0.0,0.0,0.0,0.0);
 native_gl.execute(35,0,32856.0,1.0,1.0,0.0);
 native_gl.execute(36,2,36064.0,0.0,0.0,0.0);
 native_gl.execute(34,3,0.0,0.0,0.0,0.0);
 native_gl.execute(35,0,33190.0,1.0,1.0,0.0);
 native_gl.execute(36,3,36096.0,0.0,0.0,0.0);
 bool complete=native_gl.query(4)==36053.0;
 native_gl.execute(16,1,0.0,0.0,0.0,0.0);
 if(complete){1}else{0}
};
unit(i32,i32,i32,i32,i32) scene_pick_pass=fn(stage,x,y,w,h){
 f64 width=core.sint_to_float<f64>(w);
 f64 height=core.sint_to_float<f64>(h);
 if(stage==0){
  native_gl.execute(16,0,0.0,0.0,0.0,0.0);
  native_gl.execute(17,0,core.sint_to_float<f64>(x),core.sint_to_float<f64>(y),width,height);
  native_gl.execute(10,0,1.0,0.0,0.0,0.0);
  native_gl.execute(11,0,2929.0,1.0,0.0,0.0);
  native_gl.execute(31,0,0.0,0.0,0.0,0.0);
  native_gl.execute(32,0,1.0,0.0,0.0,0.0);
  native_gl.execute(0,0,0.0,0.0,0.0,0.0);
  native_gl.execute(33,0,0.0,0.0,0.0,0.0);
 }else{
  native_gl.execute(33,0,1.0,1.0,1.0,1.0);
  if(stage==1){native_gl.execute(0,0,0.0,0.0,0.0,0.0);};
  if(stage==2){
   native_gl.execute(16,1,0.0,0.0,0.0,0.0);
   native_gl.execute(17,0,0.0,0.0,width,height);
  };
 };
};
# OWNERSHIP: Run the offscreen pick transaction from its two authored draw callbacks.
i32(i32,i32,i32,i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) scene_pick_draw=fn(dx,dy,w,h,x,y,z,a,b,c,d,ox,oy,rx,ry,near,far){
 scene_pick_pass(0,-dx,-dy,w,h);
 scene_pick_camera(x,y,z,a,b,c,d,ox,oy,rx,ry,near,far);
 browser.pick_command(0,0,0);
 scene_pick_pass(1,0,0,w,h);
 i32 id=browser.pick_command(1,0,0);
 browser.pick_command(2,native_gl.pixel_byte(0,0,6408,5121,0),id)
};
u8[61] orbit_uniform_names=[101,97,114,116,104,77,97,112,112,104,111,116,111,109,111,111,110,77,97,112,109,111,111,110,82,101,97,100,121,117,112,103,114,97,100,101,100,83,107,121,101,97,114,116,104,65,110,103,108,101,111,114,98,105,116,67,101,110,116,101,114];
unit() scene_orbit_locations=fn{
 unsafe{
  native_gl.define_uniform(&?orbit_uniform_names[0],8,0);
  native_gl.define_uniform(&?orbit_uniform_names[8],5,1);
  native_gl.define_uniform(&?orbit_uniform_names[13],7,2);
  native_gl.define_uniform(&?orbit_uniform_names[20],9,3);
  native_gl.define_uniform(&?orbit_uniform_names[29],11,4);
  native_gl.define_uniform(&?orbit_uniform_names[40],10,5);
  native_gl.define_uniform(&?orbit_uniform_names[50],11,6);
 };
};
u8[95] equipment_uniform_names=[101,113,117,105,112,109,101,110,116,73,100,101,113,117,105,112,109,101,110,116,82,97,105,108,67,117,101,101,113,117,105,112,109,101,110,116,83,117,114,102,97,99,101,69,112,115,105,108,111,110,101,113,117,105,112,109,101,110,116,83,117,114,102,97,99,101,84,97,103,115,101,113,117,105,112,109,101,110,116,76,111,119,101,113,117,105,112,109,101,110,116,72,105,103,104];
unit() scene_equipment_locations=fn{
 unsafe{
  native_gl.define_uniform(&?equipment_uniform_names[0],11,0);
  native_gl.define_uniform(&?equipment_uniform_names[11],16,1);
  native_gl.define_uniform(&?equipment_uniform_names[27],23,2);
  native_gl.define_uniform(&?equipment_uniform_names[50],20,3);
  native_gl.define_uniform(&?equipment_uniform_names[70],12,4);
  native_gl.define_uniform(&?equipment_uniform_names[82],13,5);
 };
};
u8[238] station_uniform_names=[100,101,112,116,104,67,108,105,112,114,97,99,107,76,105,103,104,116,77,97,115,107,112,114,97,99,116,105,99,97,108,76,105,103,104,116,105,110,103,108,105,103,104,116,105,110,103,85,112,103,114,97,100,101,101,97,114,116,104,76,105,103,104,116,105,110,103,103,114,105,112,67,111,110,116,97,99,116,103,114,105,112,82,97,100,105,117,115,114,111,117,116,101,76,101,110,115,99,97,114,103,111,82,101,97,100,121,114,111,117,116,101,82,101,97,99,104,115,117,110,77,97,112,100,101,116,97,105,108,101,100,83,104,97,100,111,119,115,117,114,102,97,99,101,84,105,108,101,97,114,109,83,117,114,102,97,99,101,82,101,97,100,121,112,97,110,101,108,83,116,97,109,112,82,101,97,100,121,112,114,101,115,115,117,114,101,83,116,97,109,112,82,101,97,100,121,102,97,115,99,105,97,83,116,97,109,112,82,101,97,100,121,104,117,108,108,67,111,97,116,82,101,97,100,121,115,116,97,116,105,111,110,70,105,110,105,115,104];
unit() scene_station_locations=fn{
 unsafe{
  native_gl.define_uniform(&?station_uniform_names[0],9,0);
  native_gl.define_uniform(&?station_uniform_names[9],13,1);
  native_gl.define_uniform(&?station_uniform_names[22],17,2);
  native_gl.define_uniform(&?station_uniform_names[39],15,3);
  native_gl.define_uniform(&?station_uniform_names[54],13,4);
  native_gl.define_uniform(&?station_uniform_names[67],11,5);
  native_gl.define_uniform(&?station_uniform_names[78],10,6);
  native_gl.define_uniform(&?station_uniform_names[88],9,7);
  native_gl.define_uniform(&?station_uniform_names[97],10,8);
  native_gl.define_uniform(&?station_uniform_names[107],10,9);
  native_gl.define_uniform(&?station_uniform_names[117],6,10);
  native_gl.define_uniform(&?station_uniform_names[123],14,11);
  native_gl.define_uniform(&?station_uniform_names[137],11,12);
  native_gl.define_uniform(&?station_uniform_names[148],15,13);
  native_gl.define_uniform(&?station_uniform_names[163],15,14);
  native_gl.define_uniform(&?station_uniform_names[178],18,15);
  native_gl.define_uniform(&?station_uniform_names[196],16,16);
  native_gl.define_uniform(&?station_uniform_names[212],13,17);
  native_gl.define_uniform(&?station_uniform_names[225],13,18);
 };
};
# OWNERSHIP: WOSY emits an ordered program bind and uniforms. Native reads
# OWNERSHIP: opcodes and location slots; the values are already complete at the ABI.
unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,i32,f64,f64) scene_camera_commands=fn(x,y,z,bx,by,bz,bw,ox,oy,eva,rx,ry){
 native_gl.execute(0,0,0.0,0.0,0.0,0.0);
 native_gl.execute(3,0,x,y,z,0.0);
 native_gl.execute(4,1,bx,by,bz,bw);
 native_gl.execute(2,2,ox,oy,0.0,0.0);
 native_gl.execute(1,3,core.sint_to_float<f64>(eva),0.0,0.0,0.0);
 native_gl.execute(2,4,rx,ry,0.0,0.0);
};
unit(i32,i32,i32,f64,f64,f64,f64,f64) scene_orbit_commands=fn(photo,moon,upgraded,spin,cx,cy,cz,radius){
 native_gl.execute(5,0,1.0,0.0,0.0,0.0);
 native_gl.execute(1,0,1.0,0.0,0.0,0.0);
 native_gl.execute(1,1,core.sint_to_float<f64>(photo),0.0,0.0,0.0);
 native_gl.execute(5,1,9.0,0.0,0.0,0.0);
 native_gl.execute(1,2,9.0,0.0,0.0,0.0);
 native_gl.execute(1,3,core.sint_to_float<f64>(moon),0.0,0.0,0.0);
 native_gl.execute(1,4,core.sint_to_float<f64>(upgraded),0.0,0.0,0.0);
 native_gl.execute(6,5,spin,0.0,0.0,0.0);
 native_gl.execute(7,6,cx,cy,cz,radius);
};
# OWNERSHIP: The depth target recipe and order are scene policy.
# OWNERSHIP: Slots are the supplied texture, framebuffer and the native default framebuffer.
i32() scene_sky_target=fn{
 native_gl.execute(30,0,0.0,0.0,0.0,0.0);
 native_gl.execute(26,0,10241.0,9729.0,0.0,0.0);
 native_gl.execute(26,0,10240.0,9729.0,0.0,0.0);
 native_gl.execute(26,0,10242.0,33071.0,0.0,0.0);
 native_gl.execute(26,0,10243.0,33071.0,0.0,0.0);
 native_gl.execute(23,0,1.0,1.0,32856.0,6408.0);
 native_gl.execute(16,1,0.0,0.0,0.0,0.0);
 native_gl.execute(27,0,36064.0,0.0,0.0,0.0);
 bool complete=native_gl.query(4)==36053.0;
 native_gl.execute(16,2,0.0,0.0,0.0,0.0);
 if(complete){1}else{0}
};
i32(i32) scene_shadow_target=fn(size){
 if(size<=0){0}else{
  f64 d=core.sint_to_float<f64>(size);
  native_gl.execute(30,0,0.0,0.0,0.0,0.0);
  native_gl.execute(25,0,d,d,33190.0,1.0);
  native_gl.execute(26,0,10241.0,9729.0,0.0,0.0);
  native_gl.execute(26,0,10240.0,9729.0,0.0,0.0);
  native_gl.execute(26,0,10242.0,33071.0,0.0,0.0);
  native_gl.execute(26,0,10243.0,33071.0,0.0,0.0);
  native_gl.execute(26,0,34892.0,34894.0,0.0,0.0);
  native_gl.execute(26,0,34893.0,515.0,0.0,0.0);
  native_gl.execute(16,1,0.0,0.0,0.0,0.0);
  native_gl.execute(27,0,36096.0,0.0,0.0,0.0);
  native_gl.execute(28,0,0.0,0.0,0.0,0.0);
  native_gl.execute(29,0,0.0,0.0,0.0,0.0);
  bool complete=native_gl.query(4)==36053.0;
  native_gl.execute(16,2,0.0,0.0,0.0,0.0);
  if(complete){1}else{0}
 }
};
unit(i32,i32,i32,i32,i32) scene_shadow_pass=fn(begin,detailed,size,width,height){
 if(begin!=0){
  native_gl.execute(16,0,0.0,0.0,0.0,0.0);
  f64 dimension=core.sint_to_float<f64>(size);
  native_gl.execute(17,0,0.0,0.0,dimension,dimension);
  native_gl.execute(11,0,2929.0,1.0,0.0,0.0);
  native_gl.execute(18,0,256.0,0.0,0.0,0.0);
  native_gl.execute(0,0,0.0,0.0,0.0,0.0);
  native_gl.execute(11,0,32823.0,1.0,0.0,0.0);
  shadow_bias.Bias bias=shadow_bias.for_detail(detailed!=0);
  native_gl.execute(19,0,bias.factor,bias.units,0.0,0.0);
 }else{
  native_gl.execute(11,0,32823.0,0.0,0.0,0.0);
  native_gl.execute(16,1,0.0,0.0,0.0,0.0);
  native_gl.execute(17,0,0.0,0.0,core.sint_to_float<f64>(width),core.sint_to_float<f64>(height));
 };
};
u8[8] backdrop_uniform_name=[98,97,99,107,100,114,111,112];
unit() scene_backdrop_locations=fn{
 unsafe{native_gl.define_uniform(&?backdrop_uniform_name[0],8,0);};
};
unit(i32,i32,i32) scene_backdrop_commands=fn(phase,cached,interior){
 if(phase==0){
  native_gl.execute(10,0,0.0,0.0,0.0,0.0);
  if(cached!=0){
   native_gl.execute(0,0,0.0,0.0,0.0,0.0);
   native_gl.execute(5,0,3.0,0.0,0.0,0.0);
   native_gl.execute(1,0,3.0,0.0,0.0,0.0);
  };
 }else{
  if(interior!=0){
   native_gl.execute(20,0,1.0,1.0,0.0,0.0);
   native_gl.execute(21,0,515.0,0.0,0.0,0.0);
  };
  native_gl.execute(9,1,0.0,0.0,0.0,0.0);
  native_gl.execute(13,0,4.0,0.0,3.0,0.0);
  native_gl.execute(10,0,1.0,0.0,0.0,0.0);
  if(interior!=0){
   native_gl.execute(20,0,0.0,1.0,0.0,0.0);
   native_gl.execute(21,0,513.0,0.0,0.0,0.0);
  };
 };
};
i32() scene_spark_count=fn{96};
f64(i32,f64,f64) scene_spark=fn(edge,pixels,css){
 f64 width=if(css==0.0||!(css==css)){pixels}else{css};
 f64 density=pixels/(if(width<1.0){1.0}else{width});
 (if(edge!=0){1.55}else{0.65})*density
};
# OWNERSHIP: The GPU adapter receives attributes and state from this exact effect layout.
i32(i32,i32,i32) scene_fx_layout=fn(role,ordinal,lane){
 if(ordinal<0){
  if(lane==0){if(role==0){1}else{if(role==1){2}else{if(role==2){4}else{if(role==3){3}else{0}}}}}
  else{if(role==0){16}else{if(role==1){24}else{if(role==2){40}else{if(role==3){36}else{0}}}}}
 }else{
  if(lane==0){ordinal}else{if(lane==1){if(role==0){4}else{if(role==2&&ordinal==3){1}else{3}}}else{ordinal*12}}
 }
};
# OWNERSHIP: Native geometry objects and the borrowed data are selected by numeric slots.
unit(i32,i32,i32,i32) scene_fx_attributes=fn(role,i,total,stride){
 if(i<total){
  native_gl.attribute(scene_fx_layout(role,i,0),scene_fx_layout(role,i,1),5126,0,stride,scene_fx_layout(role,i,2));
  scene_fx_attributes(role,i+1,total,stride);
 };
};
unit(i32,i32,i32) scene_fx_mesh=fn(role,has_vertices,has_indices){
 native_gl.execute(9,0,0.0,0.0,0.0,0.0);
 if(has_vertices!=0){
  native_gl.execute(24,1,34962.0,0.0,0.0,0.0);
  native_gl.execute(41,2,34962.0,35044.0,0.0,0.0);
  i32 stride=scene_fx_layout(role,-1,1);
  i32 total=scene_fx_layout(role,-1,0);
  scene_fx_attributes(role,0,total,stride);
 };
 if(has_indices!=0){
  native_gl.execute(24,3,34963.0,0.0,0.0,0.0);
  native_gl.execute(41,4,34963.0,35044.0,0.0,0.0);
 };
 native_gl.execute(9,5,0.0,0.0,0.0,0.0);
};
# OWNERSHIP: Uniform declaration order and shader argument meanings are application data.
unit(i32,std.utf8) effect_location=fn(slot,name){
 unsafe{native_gl.define_uniform(name.data,core.int_trunc<i32>(name.length),slot);};
};
unit(i32) scene_effect_locations=fn(role){
 if(role==0){
  effect_location(0,"origin");
  effect_location(1,"axis");
  effect_location(2,"crossX");
  effect_location(3,"crossY");
  effect_location(4,"basis");
  effect_location(5,"optics");
  effect_location(6,"roll");
  effect_location(7,"heat");
  effect_location(8,"clock");
 };
 if(role==1){
  effect_location(0,"center");
  effect_location(1,"halfExtent");
  effect_location(2,"sun");
  effect_location(3,"reachable");
 };
 if(role==2){
  effect_location(0,"center");
  effect_location(1,"dimensions");
  effect_location(2,"turn");
  effect_location(3,"sun");
  effect_location(4,"reachable");
  effect_location(5,"fillLevel");
 };
 if(role==3){
  effect_location(0,"center");
  effect_location(1,"bodyAxes");
  effect_location(2,"radius");
  effect_location(3,"sun");
  effect_location(4,"reachable");
 };
 if(role==4){
  effect_location(2,"knots[0]");
  effect_location(3,"rasterSize");
  effect_location(4,"strength");
  effect_location(1,"width");
  effect_location(0,"edge");
 };
 if(role>=1&&role<=4){effect_location(9,"depthClip");};
};
unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) scene_fx_reentry=fn(x,y,z,ax,ay,az,xx,xy,xz,yx,yy,yz,heat,time,a,b,c,d,ox,oy,rx,ry){
 native_gl.execute(0,0,0.0,0.0,0.0,0.0);
 native_gl.execute(8,0,x,y,z,0.0);
 native_gl.execute(8,1,ax,ay,az,0.0);
 native_gl.execute(8,2,xx,xy,xz,0.0);
 native_gl.execute(8,3,yx,yy,yz,0.0);
 native_gl.execute(7,4,a,b,c,d);
 native_gl.execute(2,5,ox,oy,0.0,0.0);
 native_gl.execute(2,6,rx,ry,0.0,0.0);
 native_gl.execute(6,7,heat,0.0,0.0,0.0);
 native_gl.execute(6,8,time,0.0,0.0,0.0);
};
unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) scene_fx_power=fn(x,y,z,w,h,d,sx,sy,sz,reach,clip_scale,clip_offset){
 native_gl.execute(2,9,clip_scale,clip_offset,0.0,0.0);
 native_gl.execute(8,0,x,y,z,0.0);
 native_gl.execute(8,1,w,h,d,0.0);
 native_gl.execute(8,2,sx,sy,sz,0.0);
 native_gl.execute(1,3,reach,0.0,0.0,0.0);
};
unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) scene_fx_cartridge=fn(x,y,z,w,h,d,cosine,sine,sx,sy,sz,reach,fill,clip_scale,clip_offset){
 native_gl.execute(2,9,clip_scale,clip_offset,0.0,0.0);
 native_gl.execute(8,0,x,y,z,0.0);
 native_gl.execute(8,1,w,h,d,0.0);
 native_gl.execute(2,2,cosine,sine,0.0,0.0);
 native_gl.execute(8,3,sx,sy,sz,0.0);
 native_gl.execute(6,4,reach,0.0,0.0,0.0);
 native_gl.execute(6,5,fill,0.0,0.0,0.0);
};
unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) scene_fx_debris=fn(x,y,z,reach,radius,sx,sy,sz,clip_scale,clip_offset){
 native_gl.execute(2,9,clip_scale,clip_offset,0.0,0.0);
 native_gl.execute(8,0,x,y,z,0.0);
 native_gl.execute(37,1,1.0,0.0,0.0,0.0);
 native_gl.execute(1,4,reach,0.0,0.0,0.0);
 native_gl.execute(6,2,radius,0.0,0.0,0.0);
 native_gl.execute(8,3,sx,sy,sz,0.0);
};
unit(f64,f64,f64) scene_fx_sparks=fn(strength,clip_scale,clip_offset){
 native_gl.execute(2,9,clip_scale,clip_offset,0.0,0.0);
 native_gl.execute(38,2,1.0,0.0,0.0,0.0);
 native_gl.execute(39,3,native_gl.query(2),native_gl.query(5),0.0,0.0);
 native_gl.execute(6,4,strength,0.0,0.0,0.0);
};
# OWNERSHIP: These commands specify native depth, blend, cull and draw effects. The host restores state only on request.
i32(i32,i32) scene_fx_step=fn(role,step){
 if(step<0){if(role==0){5}else{if(role==1){3}else{if(role==2||role==3){1}else{6}}}}else{if(role==0){
  if(step==0){1}else{if(step==1){2}else{if(step==2){3}else{if(step==3){4}else{5}}}}
 }else{if(role==1){
  if(step==0){6}else{if(step==1){3}else{7}}
 }else{if(role==2){3}else{if(role==3){8}else{
  if(step==0){1}else{if(step==1){6}else{if(step==2){9}else{if(step==3){10}else{if(step==4){11}else{7}}}}}
 }}}}}
};
# OWNERSHIP: The application selects the complete native state/draw sequence.
unit(f64) effect_triangles=fn(count){native_gl.execute(13,0,4.0,0.0,count,0.0);};
unit(i32,f64) effect_spark=fn(edge,count){
 native_gl.execute(1,0,core.sint_to_float<f64>(edge),0.0,0.0,0.0);
 native_gl.execute(6,1,scene_spark(edge,native_gl.query(2),native_gl.query(3)),0.0,0.0,0.0);
 effect_triangles(count);
};
unit(i32,i32,i32,f64,f64,f64) effect_commands=fn(role,slot,end,count,depth,cull){
 if(slot<end){
  i32 command=scene_fx_step(role,slot);
  f64 old_depth=if(command==1){native_gl.query(0)}else{depth};
  f64 old_cull=if(command==6){native_gl.query(1)}else{cull};
  if(command==1){native_gl.execute(10,0,0.0,0.0,0.0,0.0);};
  if(command==2){
   native_gl.execute(11,0,3042.0,1.0,0.0,0.0);
   native_gl.execute(12,0,770.0,1.0,0.0,0.0);
  };
  if(command==3){effect_triangles(count);};
  if(command==4){native_gl.execute(11,0,3042.0,0.0,0.0,0.0);};
  if(command==5){native_gl.execute(10,0,1.0,0.0,0.0,0.0);};
  if(command==6&&old_cull!=0.0){native_gl.execute(11,0,2884.0,0.0,0.0,0.0);};
  if(command==7&&old_cull!=0.0){native_gl.execute(11,0,2884.0,1.0,0.0,0.0);};
  if(command==8){native_gl.execute(14,0,4.0,count,5123.0,0.0);};
  if(command==9){effect_spark(1,count);};
  if(command==10){effect_spark(0,count);};
  if(command==11){native_gl.execute(10,0,old_depth,0.0,0.0,0.0);};
  effect_commands(role,slot+1,end,count,old_depth,old_cull);
 };
};
unit(i32,i32) scene_effect_commands=fn(role,count){
 native_gl.execute(9,0,0.0,0.0,0.0,0.0);
 effect_commands(role,0,scene_fx_step(role,-1),core.sint_to_float<f64>(count),0.0,0.0);
};
# OWNERSHIP: inspect native frame inputs and submit uniforms/geometry on the WOSY draw plan.
i32(i32) scene_effect_input_width=fn(role){
 if(role==0){22}else{if(role==1){12}else{if(role==2){15}else{if(role==3){10}else{if(role==4){3}else{-1}}}}}
};
unit(i32,i32,i32) scene_effect_frame=fn(role,count,width){
 if(width>0&&width==scene_effect_input_width(role)){
  if(role==0){scene_fx_reentry(render_record.float_at(0),render_record.float_at(1),render_record.float_at(2),render_record.float_at(3),render_record.float_at(4),render_record.float_at(5),render_record.float_at(6),render_record.float_at(7),render_record.float_at(8),render_record.float_at(9),render_record.float_at(10),render_record.float_at(11),render_record.float_at(12),render_record.float_at(13),render_record.float_at(14),render_record.float_at(15),render_record.float_at(16),render_record.float_at(17),render_record.float_at(18),render_record.float_at(19),render_record.float_at(20),render_record.float_at(21));};
  if(role==1){scene_fx_power(render_record.float_at(0),render_record.float_at(1),render_record.float_at(2),render_record.float_at(3),render_record.float_at(4),render_record.float_at(5),render_record.float_at(6),render_record.float_at(7),render_record.float_at(8),render_record.float_at(9),render_record.float_at(10),render_record.float_at(11));};
  if(role==2){scene_fx_cartridge(render_record.float_at(0),render_record.float_at(1),render_record.float_at(2),render_record.float_at(3),render_record.float_at(4),render_record.float_at(5),render_record.float_at(6),render_record.float_at(7),render_record.float_at(8),render_record.float_at(9),render_record.float_at(10),render_record.float_at(11),render_record.float_at(12),render_record.float_at(13),render_record.float_at(14));};
  if(role==3){scene_fx_debris(render_record.float_at(0),render_record.float_at(1),render_record.float_at(2),render_record.float_at(3),render_record.float_at(4),render_record.float_at(5),render_record.float_at(6),render_record.float_at(7),render_record.float_at(8),render_record.float_at(9));};
  if(role==4){scene_fx_sparks(render_record.float_at(0),render_record.float_at(1),render_record.float_at(2));};
  scene_effect_commands(role,if(role==4){scene_spark_count()}else{count});
 };
};
f64 previous_shade=-1.0;
i32(f64) scene_shade=fn(fraction){
 if(!(fraction==previous_shade)){previous_shade=fraction;1}else{0}
};
bool apple_was_visible=false;
f64 apple_last_draw_age=-1.0;
i32(i32,f64) scene_apple_dirty=fn(visible,age){
 if((visible!=0)!=apple_was_visible||(visible!=0&&!(age==apple_last_draw_age))){1}else{0}
};
unit(i32,f64) scene_apple_drawn=fn(visible,age){
 apple_was_visible=visible!=0;
 apple_last_draw_age=age;
};
i32(i32,i32,f64,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32) scene_plan=fn(viewport,shadow,heat,model,practical,sky,wall,relay,relay_pose,sparks,fx,power,cargo_art,cargo_located){
 bool eva=(viewport&1)!=0;
 bool entry=(viewport&2)!=0;
 bool station=(viewport&8)!=0;
 bool body=(viewport&16)!=0;
 (if(eva&&shadow!=0){1}else{0})+
 (if(heat>0.01){2}else{0})+
 (if(body&&(model==0||practical!=0)){4}else{0})+
 (if(station&&wall!=0){8}else{0})+
 (if(station&&relay!=0&&relay_pose!=0){16}else{0})+
 (if(station&&relay!=0){32}else{0})+
 (if(station&&sparks!=0&&fx!=0){64}else{0})+
 (if(power!=0){128}else{0})+
 (if(cargo_art!=0&&cargo_located!=0){256}else{0})+
 (if(body&&model!=0&&!entry){512}else{0})+
 (if(body&&sky!=0){1024}else{0})
};
i32(i32,i32,i32,i32,i32,i32) scene_color_step=fn(slot,passes,apple,body,power_pose,pick){
 i32 command=0;
 if(slot<0){command=17;};
 if(slot==0){command=1;};
 if(slot==1&&(passes&8)!=0){command=2;};
 if(slot==2&&apple!=0){command=3;};
 if(slot==3){command=4;};
 if(slot==4&&(passes&16)!=0){command=5;};
 if(slot==5){command=6;};
 if(slot==6&&(passes&64)!=0){command=7;};
 if(slot==7){command=8;};
 if(slot==8&&(passes&128)!=0&&power_pose!=0){command=9;};
 if(slot==9&&(passes&256)!=0){command=10;};
 if(slot==10){command=11;};
 if(slot==11&&body!=0){command=12;};
 if(slot==12){command=if((passes&8)!=0){13}else{14};};
 if(slot==13&&pick!=0){command=15;};
 if(slot==14){command=16;};
 if(slot==15&&body!=0){command=17;};
 if(slot==16&&(passes&2)!=0){command=18;};
 command
};
i32(i32,i32) scene_overlay_step=fn(slot,ink){
 i32 command=0;
 if(slot<0){command=6;};
 if(slot==0){command=1;};
 if(slot==1){command=2;};
 if(slot==2&&(ink&1)!=0){command=3;};
 if(slot==3&&(ink&2)!=0){command=4;};
 if(slot==4){command=5;};
 if(slot==5){command=6;};
 command
};
i32(i32,i32,i32,i32,i32,i32,f64) render_color=fn(slot,passes,apple,body,power,pick,age){
 if(slot>=scene_color_step(-1,passes,apple,body,0,pick)){0}else{
  i32 cmd=scene_color_step(slot,passes,apple,body,power,pick);
  if(cmd==4){scene_apple_drawn(apple,age);};
  i32 fact=if(cmd!=0&&cmd!=4){browser.color_command(cmd)}else{0};
  render_color(slot+1,passes,apple,body,if(cmd==8){fact}else{power},pick,age)
 }
};
i32(i32,i32,i32,i32,f64) scene_render_color=fn(passes,apple,body,pick,age){render_color(0,passes,apple,body,0,pick,age)};
i32(i32,i32) render_overlays=fn(slot,ink){
 if(slot>=scene_overlay_step(-1,0)){0}else{
  i32 cmd=scene_overlay_step(slot,ink);
  i32 fact=if(cmd!=0){browser.overlay_command(cmd)}else{0};
  render_overlays(slot+1,if(cmd==2){fact}else{ink})
 }
};
i32() scene_render_overlays=fn{render_overlays(0,0)};
f64[38] suit=[
 0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,
 0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0
];
f64[3] eye=[0.0,0.0,0.0];
i32(i32,f64) scene_suit_packet=fn(viewport,transfer){
 bool body=(viewport&16)!=0;
 bool chase=(viewport&4)!=0;
 bool rebase=body&&(viewport&2)!=0;
 (if(rebase){1}else{0})+(if(chase){2}else{0})+(if(transfer==1.0&&!chase){4}else{0})
};
suit_buffer=extern wasm "native_buffer_exchange" {
 unsafe unit(i32,i32,*?u8,i32) publish;
};
unit(i32) scene_suit_record_load=fn(lane){
 if(lane<38){suit[core.int_extend<u64>(lane)]=scene_runtime.visual_record_value(lane);scene_suit_record_load(lane+1);};
};
i32(i32) scene_suit_prepare=fn(viewport){
 i32 result=scene_suit_packet(viewport,scene_runtime.visual_record_value(53));
 if((result&1)!=0){
  scene_suit_record_load(0);
  eye[0]=scene_runtime.visual_record_value(38)-suit[0];
  eye[1]=scene_runtime.visual_record_value(39)-suit[1];
  eye[2]=scene_runtime.visual_record_value(40)-suit[2];
  suit[0]=0.0;suit[1]=0.0;suit[2]=0.0;
  unsafe{
   suit_buffer.publish(0,1,core.pointer_cast<*?u8>(&?suit[0]),38);
   suit_buffer.publish(1,1,core.pointer_cast<*?u8>(&?eye[0]),3);
  };
 };
 result
};
i32(i32,i32,i32) scene_pick=fn(active,equipment_target,world_target){
 if(active!=0&&(equipment_target!=0||world_target!=0)){1}else{0}
};
i32 shown_slot=0;
i32 pending_slot=0;
bool frame_visible=false;
i32() scene_next_slot=fn{if(shown_slot==2){1}else{2}};
scene_runtime=extern wasm "render_scene_engine" {
 f64(i32) visual_record_value;
 f64(i32) hud_record_value;
 unit(i32) avatar_station_grip;
 f64(i32) avatar_station_value;
 f64(i32) flight_record_value;
 i32(i32,i32,i32,i32,i32) draw_plan;
 unit(f64,f64,f64,i32) project_viewport;
 i32(i32,i32,i32,i32,i32,i32) sky_plan;
 unit(f64,f64,f64,i32) quality_plan;
 f64(i32) quality_raster_value;
 i32(i32) camera_mode;
 i32(i32) interface_command;
 i32() mission_message;
 f64(i32,i32) field_grip;
 f64(i32) interception_guidance;
 f64(i32) debris_pose;
 i32(f64,i32,f64) scan_contacts;
 i32() reentry_visual;
 f64(i32) reentry_record_value;
};
surface_input=extern wasm "render_scene_pointer" {
 f64(f64,f64,f64,f64,f64,f64,f64) viewport_density;
 i32(f64,i32,i32) render_view_observed;
 f64(i32) view_field;
 i32(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) presented_ray;
 i32(f64,i32) equipment_pixel;
};
i32(f64,i32,i32,i32,i32) scene_project=fn(alpha,w,h,avatar,stock_eye){
 scene_runtime.project_viewport(alpha,core.sint_to_float<f64>(w),core.sint_to_float<f64>(h),scene_avatar_view(avatar,stock_eye));
 surface_input.render_view_observed(scene_lens_value(),avatar,stock_eye)
};
i32(f64,f64,f64,f64,f64,f64,f64,i32,i32,i32) scene_prepare_surface=fn(css_w,css_h,dpr,max_w,max_h,texture,fbo,full,bound_w,bound_h){
 scene_runtime.quality_plan(css_w,css_h,surface_input.viewport_density(css_w,css_h,dpr,max_w,max_h,texture,fbo),full);
 i32 w=scene_raster_value(0);i32 h=scene_raster_value(1);
 scene_backing(w,h,bound_w,bound_h)+4*scene_shade(scene_runtime.quality_raster_value(2))
};
unit(i32,i32,i32) scene_apply_surface=fn(backing,w,h){
 if((backing&4)!=0){scene_epoch(1);};
 if((backing&1)!=0){
  browser.replace_surface(w,h);
  if(scene_frame(2,0,0,0)!=0){scene_epoch(1);};
 };
 scene_main_viewport(w,h);
};
i32(f64,f64,f64,f64,f64,f64,f64,i32,i32,i32) scene_surface_observed=fn(css_w,css_h,dpr,max_w,max_h,texture,fbo,full,bound_w,bound_h){
 i32 backing=scene_prepare_surface(css_w,css_h,dpr,max_w,max_h,texture,fbo,full,bound_w,bound_h);
 scene_apply_surface(backing,scene_raster_value(0),scene_raster_value(1));
 backing
};
i32(i32) scene_raster_value=fn(lane){core.float_to_sint_trunc<i32>(scene_runtime.quality_raster_value(lane))};
presentation_ui=extern wasm "render_scene_menu" {
 unit() visor_gpu_spans;
 i32(i32,i32,i32,i32,i32,i32,i32,i32) interface_document_packet;
 i32(i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,f64,f64) visor_display;
};
i32(i32,i32,i32,i32,i32,i32) scene_menu_observed=fn(foreground,playing,coarse,quality,audio,active){
 presentation_ui.interface_document_packet(scene_runtime.interface_command(0),foreground,playing,coarse,scene_runtime.camera_mode(0),quality,audio,active)
};
i32(i32,i32,i32,i32,i32,i32) scene_visor_observed=fn(active,playing,show,coarse,width,height){
 presentation_ui.visor_display(active,playing,show,scene_runtime.mission_message(),coarse,scene_runtime.camera_mode(0),
  core.float_to_sint_trunc<i32>(scene_runtime.field_grip(2,0)),core.float_to_sint_trunc<i32>(scene_runtime.field_grip(0,0)),
  core.float_to_sint_trunc<i32>(scene_runtime.field_grip(1,0)),width,height,scene_runtime.interception_guidance(0),scene_runtime.debris_pose(0))
};
i32(i32,i32,i32,i32,i32,i32,i32,i32) scene_visibility_observed=fn(active,playing,station,visible,intro,eva,sky,earth){
 effect_cargo.scene_visibility(active,playing,station,visible,intro,eva,sky,earth,scene_runtime.camera_mode(0))
};
i32(i32,f64,i32,i32) scene_scanner_observed=fn(scan,age,apple,asset){
 if(scan!=0){scene_runtime.scan_contacts(age,effect_cargo.scene_contact_observed(apple,asset),scene_lens_value())}else{0}
};
effect_cargo=extern wasm "render_scene_cargo" {
 i32(i32,i32,i32,i32,i32,i32,i32,i32,i32) scene_visibility;
 i32(i32,i32) scene_contact_observed;
 f64(i32) cargo_render_value;
 f64(i32) relay_spark_state;
 i32() relay_rock_visible;
 unit(i32) relay_spark_render;
 i32(i32,f64,f64,f64) apple_render_observed;
 i32(i32,i32,i32) cargo_render_observed;
};
# OWNERSHIP: WOSY chooses the effects and their order; each host operation only touches its native surface.
unit(i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,f64,f64) scene_prepare_frame=
 fn(viewport,active,playing,visible,intro,practical,sky,wall,relay,sparks,power,cartridge,apple_asset,flight_live,stock,age,radius){
 i32 station=(viewport>>3)&1; i32 eva=viewport&1;
 i32 apple_live=effect_cargo.apple_render_observed(apple_asset,age,radius,scene_lens_value());
 if(scene_apple_dirty(apple_live,age)!=0){scene_epoch(1);};
 i32 photos=scene_photo_status(0);
 i32 show=scene_visibility_observed(active,playing,station,visible,intro,eva,sky,photos&1);
 if((show&4)!=0){browser.frame_prepare_effect(0,scene_raster_value(1),0);};
 browser.frame_prepare_effect(1,(show>>1)&1,(show>>3)&1);
 browser.frame_prepare_effect(2,0,0);
 if(effect_cargo.cargo_render_observed(station,cartridge,flight_live)!=0){scene_epoch(1);};
 i32 passes=scene_plan_observed(viewport,scene_epoch(6),stock,practical,sky,wall,relay,sparks,power,cartridge);
 i32 tracked=scene_scanner_observed(show&1,age,apple_live,relay);
 browser.frame_prepare_result(passes,apple_live,show,tracked,photos);
};
unit(i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) scene_debris_observed=
 fn(count,sx,sy,sz,near,far,x,y,z,reach,radius,a,b,c,d,e,f,g,h,i){
  f32[9] basis=[core.float_trunc<f32>(a),core.float_trunc<f32>(b),core.float_trunc<f32>(c),
   core.float_trunc<f32>(d),core.float_trunc<f32>(e),core.float_trunc<f32>(f),
   core.float_trunc<f32>(g),core.float_trunc<f32>(h),core.float_trunc<f32>(i)];
  native_gl.execute(2,9,near,far,0.0,0.0);
  native_gl.execute(8,0,x,y,z,0.0);
  unsafe{native_gl.uniform_float_span(1,core.pointer_cast<*?u8>(&?basis[0]),9,9);};
  native_gl.execute(1,4,reach,0.0,0.0,0.0);
  native_gl.execute(6,2,radius,0.0,0.0,0.0);
  native_gl.execute(8,3,sx,sy,sz,0.0);
  scene_effect_commands(3,count);
};
unit(i32,f64,f64) scene_sparks_observed=fn(count,clip_scale,clip_offset){
 if(effect_cargo.relay_spark_state(-2)==1.0){
  native_gl.execute(2,9,clip_scale,clip_offset,0.0,0.0);
  effect_cargo.relay_spark_render(2);
  native_gl.execute(39,3,native_gl.query(2),native_gl.query(5),0.0,0.0);
  native_gl.execute(6,4,effect_cargo.relay_spark_state(-1),0.0,0.0,0.0);
  scene_effect_commands(4,count);
 };
};
effect_parts=extern wasm "render_scene_parts" {f64(i32) power_value; f64(f64,i32) cartridge_turn_value;};
unit(i32,f64,f64,f64,f64,f64) scene_power_observed=fn(count,sx,sy,sz,clip_scale,clip_offset){
 scene_fx_power(effect_parts.power_value(0),effect_parts.power_value(1),effect_parts.power_value(2),
  effect_parts.power_value(3),effect_parts.power_value(4),effect_parts.power_value(5),sx,sy,sz,effect_parts.power_value(6),clip_scale,clip_offset);
 scene_effect_commands(1,count);
};
unit(i32,f64,f64,f64,f64,f64) scene_cartridge_observed=fn(count,sx,sy,sz,clip_scale,clip_offset){
 f64 turn=effect_cargo.cargo_render_value(6);
 scene_fx_cartridge(effect_cargo.cargo_render_value(0),effect_cargo.cargo_render_value(1),effect_cargo.cargo_render_value(2),
  effect_cargo.cargo_render_value(3),effect_cargo.cargo_render_value(4),effect_cargo.cargo_render_value(5),
  effect_parts.cartridge_turn_value(turn,0),effect_parts.cartridge_turn_value(turn,1),sx,sy,sz,
  effect_cargo.cargo_render_value(7),effect_cargo.cargo_render_value(8),clip_scale,clip_offset);
 scene_effect_commands(2,count);
};
unit(i32) scene_reentry_observed=fn(count){
 if(scene_runtime.reentry_visual()!=0){
  f64 zoom=scene_lens_value();
  scene_fx_reentry(scene_runtime.reentry_record_value(0),scene_runtime.reentry_record_value(1),scene_runtime.reentry_record_value(2),
   scene_runtime.reentry_record_value(3),scene_runtime.reentry_record_value(4),scene_runtime.reentry_record_value(5),
   scene_runtime.reentry_record_value(6),scene_runtime.reentry_record_value(7),scene_runtime.reentry_record_value(8),
   scene_runtime.reentry_record_value(9),scene_runtime.reentry_record_value(10),scene_runtime.reentry_record_value(11),
   scene_runtime.reentry_record_value(12),scene_runtime.reentry_record_value(13),
   scene_runtime.visual_record_value(54),scene_runtime.visual_record_value(55),scene_runtime.visual_record_value(56),scene_runtime.visual_record_value(57),
   scene_runtime.visual_record_value(44)*zoom,scene_runtime.visual_record_value(45)*zoom,
   scene_runtime.visual_record_value(46),scene_runtime.visual_record_value(47));
  scene_effect_commands(0,count);
 };
};
render_record=extern wasm "native_numeric_record" {f64(i32) float_at;};
i32() scene_equipment_record_id=fn{core.float_to_sint_trunc<i32>(render_record.float_at(8))};
i32(i32,i32) scene_pick_record=fn(active,world_target){
 scene_pick(active,scene_equipment_record_id(),world_target)
};
i32() observed_equipment=fn{core.float_to_sint_trunc<i32>(scene_runtime.hud_record_value(8))};
i32(i32,i32) scene_pick_observed=fn(active,world_target){scene_pick(active,observed_equipment(),world_target)};
unit(i32,i32) scene_orbit_record=fn(photos,upgraded){
 scene_orbit_commands(photos&1,(photos>>2)&1,upgraded,render_record.float_at(48),render_record.float_at(49),
  render_record.float_at(50),render_record.float_at(51),render_record.float_at(52));
};
unit(f64,f64,i32) scene_camera_record=fn(ox,oy,eva){
 scene_camera_commands(render_record.float_at(38),render_record.float_at(39),render_record.float_at(40),
  render_record.float_at(54),render_record.float_at(55),render_record.float_at(56),render_record.float_at(57),
  ox,oy,eva,render_record.float_at(46),render_record.float_at(47));
};
unit(i32,i32) scene_orbit_observed=fn(photos,upgraded){
 scene_orbit_commands(photos&1,(photos>>2)&1,upgraded,scene_runtime.visual_record_value(48),scene_runtime.visual_record_value(49),
  scene_runtime.visual_record_value(50),scene_runtime.visual_record_value(51),scene_runtime.visual_record_value(52));
};
unit(i32) scene_camera_observed=fn(eva){
 f64 zoom=scene_lens_value();
 scene_camera_commands(scene_runtime.visual_record_value(38),scene_runtime.visual_record_value(39),scene_runtime.visual_record_value(40),
  scene_runtime.visual_record_value(54),scene_runtime.visual_record_value(55),scene_runtime.visual_record_value(56),scene_runtime.visual_record_value(57),
  scene_runtime.visual_record_value(44)*zoom,scene_runtime.visual_record_value(45)*zoom,eva,
  scene_runtime.visual_record_value(46),scene_runtime.visual_record_value(47));
};
i32(i32,i32,i32,i32) scene_backing=fn(width,height,bound_width,bound_height){
 (if(width!=bound_width||height!=bound_height){1}else{0})+
 (if(width>0&&height>0){2}else{0})
};
i32(i32,i32,i32,i32) scene_frame=fn(op,w,h,lost){
 if(op==0){pending_slot=scene_next_slot();capture_pick_equipment(pending_slot,0);pending_slot}
 else{if(op==1){
  if(pending_slot!=0&&w>0&&h>0&&lost==0){shown_slot=pending_slot;pending_slot=0;frame_visible=true;shown_slot}
  else{pending_slot=0;0}
 }else{if(op==2){bool was=frame_visible;frame_visible=false;if(was){1}else{0}}else{0}}}
};
i32(i32,i32,i32,i32,i32) scene_station_draw=fn(lane,indexed,present,camera,test_result){
 if(lane==0){
  if(indexed==0){1}else{if(camera==0||test_result!=0){2}else{0}}
 }else{if(present!=0&&(camera==0||test_result!=0)){1}else{0}}
};
# OWNERSHIP: Frame observers consume only the successfully presented camera;
# OWNERSHIP: the pending row can be populated without changing an earlier click.
f64[13] blank_pick_view=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
f64[13][2] pick_camera_rows=[blank_pick_view,blank_pick_view];
f64(f64) screen_view_f32=fn(v){core.float_extend<f64>(core.float_trunc<f32>(v))};
i32[2] pick_view_width=[0,0];i32[2] pick_view_height=[0,0];
i32(i32,i32) scene_capture=fn(w,h){
 i32 slot=scene_frame(0,0,0,0);
 u64 i=core.int_extend<u64>(slot-1);
 pick_view_width[i]=w;pick_view_height[i]=h;
 pick_camera_rows[i]=[
  screen_view_f32(scene_runtime.visual_record_value(38)),
  screen_view_f32(scene_runtime.visual_record_value(39)),
  screen_view_f32(scene_runtime.visual_record_value(40)),
  screen_view_f32(scene_runtime.visual_record_value(54)),
  screen_view_f32(scene_runtime.visual_record_value(55)),
  screen_view_f32(scene_runtime.visual_record_value(56)),
  screen_view_f32(scene_runtime.visual_record_value(57)),
  screen_view_f32(surface_input.view_field(0)),screen_view_f32(surface_input.view_field(1)),
  screen_view_f32(scene_runtime.visual_record_value(46)),screen_view_f32(scene_runtime.visual_record_value(47)),
  surface_input.view_field(2),surface_input.view_field(3)];
 slot
};
f64(i32) scene_presented_view=fn(lane){
 if(!frame_visible||shown_slot==0||lane<0||lane>=13){0.0}
 else{pick_camera_rows[core.int_extend<u64>(shown_slot-1)][core.int_extend<u64>(lane)]}
};
i32(f64,f64) scene_presented_ray=fn(x,y){
 if(!frame_visible||shown_slot==0){0}else{
  surface_input.presented_ray(x,y,scene_presented_view(0),scene_presented_view(1),scene_presented_view(2),
   scene_presented_view(3),scene_presented_view(4),scene_presented_view(5),scene_presented_view(6),
   scene_presented_view(7),scene_presented_view(8),scene_presented_view(9),scene_presented_view(10))
 }
};
i32(f64,f64) scene_presented_pick=fn(x,y){
 if(!frame_visible||shown_slot==0){0}else{
  u64 i=core.int_extend<u64>(shown_slot-1);
  i32 w=pick_view_width[i];i32 h=pick_view_height[i];
  scene_pick_draw(surface_input.equipment_pixel(x,w),surface_input.equipment_pixel(y,h),w,h,
   scene_presented_view(0),scene_presented_view(1),scene_presented_view(2),scene_presented_view(3),scene_presented_view(4),
   scene_presented_view(5),scene_presented_view(6),scene_presented_view(7),scene_presented_view(8),scene_presented_view(9),
   scene_presented_view(10),scene_presented_view(11),scene_presented_view(12))
 }
};
i32(i32,i32,i32,i32,i32,i32,i32) scene_mesh=fn(eva,hull,hatch,network,view,static_only,imported_arm){
 (if(eva!=0&&hull!=0){1}else{0})+
 (if(eva!=0&&hatch!=0){2}else{0})+
 (if(eva!=0&&network!=0){if(view!=0){4}else{8}}else{0})+
 (if(static_only==0){if(eva!=0&&imported_arm!=0){16}else{32}}else{0})
};
unit() scene_batch_commands=fn{
 native_gl.execute(9,0,0.0,0.0,0.0,0.0);
 native_gl.execute(24,1,34962.0,0.0,0.0,0.0);
 native_gl.attribute(0,3,5126,0,32,0);
 native_gl.attribute(1,3,5126,0,32,12);
 native_gl.attribute(2,2,5126,0,32,24);
};
u8[7] mesh_uniform_name=[97,114,109,80,111,115,101];
unit() scene_mesh_locations=fn{
 unsafe{native_gl.define_uniform(&?mesh_uniform_name[0],7,0);};
};
unit(i32,i32,i32) draw_indexed_mesh=fn(slot,count,offset){
 native_gl.execute(9,slot,0.0,0.0,0.0,0.0);
 native_gl.execute(14,0,4.0,core.sint_to_float<f64>(count),5123.0,core.sint_to_float<f64>(offset));
};
unit(i32,i32,i32,i32,i32,i32) scene_mesh_commands=fn(room_mode,mask,room_count,hull_count,hatch_count,network_count){
 # OWNERSHIP: The shared float shader still reads generic joint slot 3 when its array is disabled.
 native_gl.execute(22,3,0.0,0.0,0.0,1.0);
 native_gl.execute(4,0,0.0,0.0,0.0,-1.0);
 if(room_mode==2){draw_indexed_mesh(0,room_count,0);}else{
  native_gl.execute(9,0,0.0,0.0,0.0,0.0);
  if(room_mode==1){native_gl.execute(13,0,4.0,0.0,core.sint_to_float<f64>(room_count),0.0);};
 };
 if((mask&1)!=0){draw_indexed_mesh(1,hull_count,0);};
 if((mask&2)!=0){draw_indexed_mesh(2,hatch_count,0);};
 if((mask&4)!=0){native_gl.execute(9,3,0.0,0.0,0.0,0.0);}
 else{if((mask&8)!=0){draw_indexed_mesh(3,network_count,0);};};
};
i32 rack_mask=0;
bool(i64,i64,i64,i64) rack_bank=fn(tick,period,offset,on){
 i64 shifted=tick%period+offset;
 i64 phase_slot=shifted%period;
 phase_slot<on
};
i32(i32,f64) scene_rack_lights=fn(op,seconds){
 if(op==1){rack_mask}
 else{if(!(seconds>=0.0&&seconds<2305843009213693952.0)){0}else{
  i64 tick=core.float_to_sint_trunc<i64>(seconds*4.0);
  i32 next=(if(rack_bank(tick,8,0,5)){1}else{0})+
   (if(rack_bank(tick,11,3,4)){2}else{0})+
   (if(rack_bank(tick,7,1,4)){4}else{0})+
   (if(rack_bank(tick,13,6,5)){8}else{0});
  if(next!=rack_mask){rack_mask=next;1}else{0}
 }}
};
i32 sky_width=0;i32 sky_height=0;
bool backdrop_valid=false;
i32() scene_rack_observed=fn{scene_rack_lights(0,scene_runtime.flight_record_value(37))};
i32(i32,i32,i32,i32) scene_draw_observed=fn(w,h,body,sky){
 scene_runtime.draw_plan(scene_epoch(0),w,h,body,sky)
};
# OWNERSHIP: The host realizes the selected depth target or backdrop; WOSY controls when and in what order.
i32(i32,i32,i32,i32,i32) scene_color_begin=fn(w,h,body,sky,passes){
 if(scene_draw_observed(w,h,body,sky)==0){-2}else{
  if((passes&1)!=0){scene_epoch(5);browser.frame_color_stage(0);};
  i32 backdrop=browser.frame_color_stage(1);
  if(backdrop<0){-1}else{
   scene_main_depth();
   browser.frame_color_stage(2);
   backdrop
  }
 }
};
i32(i32,i32,i32) scene_sky=fn(plan,width,height){
 if(plan<0){backdrop_valid=false;0}else{
  if(plan==0){if(backdrop_valid){1}else{0}}else{
   bool allocate=sky_width!=width||sky_height!=height;
   if(allocate){sky_width=width;sky_height=height;};
   if(allocate){3}else{2}
  }
 }
};
i32(i32,i32,i32,i32) scene_sky_commands=fn(phase,plan,width,height){
 if(phase==0){
  native_gl.execute(5,0,3.0,0.0,0.0,0.0);
  if(plan==3){native_gl.execute(23,0,core.sint_to_float<f64>(width),core.sint_to_float<f64>(height),32856.0,6408.0);};
  native_gl.execute(16,1,0.0,0.0,0.0,0.0);
  if(native_gl.query(4)!=36053.0){native_gl.execute(16,2,0.0,0.0,0.0,0.0);0}
  else{native_gl.execute(11,0,2929.0,0.0,0.0,0.0);1}
 }else{
  native_gl.execute(9,2,0.0,0.0,0.0,0.0);
  native_gl.execute(13,0,4.0,0.0,3.0,0.0);
  native_gl.execute(16,2,0.0,0.0,0.0,0.0);
  backdrop_valid=true;
  1
 }
};
i32(i32,i32,i32) scene_backdrop_bake=fn(plan,w,h){
 if(plan<2){plan}else{
  if(scene_sky_commands(0,plan,w,h)==0){-1}else{
   browser.backdrop_binding();
   scene_sky_commands(1,plan,w,h)
  }
 }
};
i32(i32,i32,i32,i32) scene_backdrop_observed=fn(w,h,upgraded,photos){
 i32 previous=scene_runtime.sky_plan(w,h,upgraded,photos&1,(photos>>2)&1,scene_epoch(2));
 scene_backdrop_bake(scene_sky(previous,w,h),w,h)
};
unit(i32,i32) scene_backdrop_draw=fn(cached,interior){
 scene_backdrop_commands(0,cached,interior);
 if(cached==0){browser.backdrop_binding();};
 scene_backdrop_commands(1,cached,interior);
};
unit() scene_sky_drawn=fn{backdrop_valid=true;};
i32(i32,i32) scene_photo=fn(fallback,sky){
 (if(fallback!=0){1}else{0})+(if(sky!=0){2}else{0})
};
bool(i32) css_edge_space=fn(c){
 (c>=9&&c<=13)||c==32||c==160||c==5760||(c>=8192&&c<=8202)||c==8232||
 c==8233||c==8239||c==8287||c==12288||c==65279
};
i32(i32,i32,i32) css_url_edge=fn(note,stop,step){
 if(note==stop){note}else{if(css_edge_space(browser.earth_css_char(note))){css_url_edge(note+step,stop,step)}else{note}}
};
unit(i32) scene_earth_asset=fn(sky){
 i32 n=scene_css_property_length("--earth-fallback");
 i32 left=css_url_edge(0,n,1);
 i32 right=css_url_edge(n-1,left-1,-1);
 bool valid=false;
 if(right-left>=7){
  i32 quote=browser.earth_css_char(left+4);
  valid=browser.earth_css_char(left)==117&&browser.earth_css_char(left+1)==114&&
   browser.earth_css_char(left+2)==108&&browser.earth_css_char(left+3)==40&&
   (quote==34||quote==39)&&browser.earth_css_char(right-1)==quote&&browser.earth_css_char(right)==41;
 };
 if(valid){browser.css_range(scene_photo(right-left-6,sky),left+5,right-1);}
 else{browser.css_range(scene_photo(0,sky),0,0);};
};
bool(i32) css_digit=fn(c){c>=48&&c<=57};
(i32,f64)(i32,i32,f64) css_digits=fn(at,end,value){
 if(at<end){
  i32 c=browser.earth_css_char(at);
  if(css_digit(c)){
   i32 digit_code=c-48;
   f64 next_value=value*10.0+core.sint_to_float<f64>(digit_code);
   css_digits(at+1,end,next_value)
  }else{at,value}
 }else{at,value}
};
f64(i32) css_pow10=fn(exp){
 if(exp==0){1.0}else{
  f64 half=css_pow10(exp/2);
  f64 base=if(exp<0){0.1}else{10.0};
  if(exp%2==0){half*half}else{half*half*base}
 }
};
f64(i32) scene_css_inset=fn(n){
 i32 left=css_url_edge(0,n,1);
 if(left==n){0.0}else{
  i32 sign=browser.earth_css_char(left);
  i32 start=if(sign==43||sign==45){left+1}else{left};
  i32 at, f64 magnitude=css_digits(start,n,0.0);
  i32 int_digits=at-start;
  i32 fractional=0;
  if(at<n&&browser.earth_css_char(at)==46){
   i32 fraction_start=at+1;
   at,magnitude=css_digits(fraction_start,n,magnitude);
   fractional=at-fraction_start;
  };
  if(int_digits+fractional==0){0.0}else{
   i32 exponent=0;
   if(at<n&&(browser.earth_css_char(at)==69||browser.earth_css_char(at)==101)){
    i32 exp_start=at+1;
    i32 exp_sign=if(exp_start<n){browser.earth_css_char(exp_start)}else{0};
    if(exp_sign==43||exp_sign==45){exp_start=exp_start+1;};
    i32 exp_end, f64 exp_value=css_digits(exp_start,n,0.0);
    if(exp_end>exp_start){
     i32 bounded=if(exp_value>=2147483647.0){2147483647}else{core.float_to_sint_trunc<i32>(exp_value)};
     exponent=if(exp_sign==45){-bounded}else{bounded};
    };
   };
   i64 shift=core.int_extend<i64>(exponent)-core.int_extend<i64>(fractional);
   f64 scaled=if(shift< -2147483647||magnitude==0.0){0.0}else{
    if(shift>=0){magnitude*css_pow10(core.int_trunc<i32>(shift))}
    else{
     i64 shift_zero=0;
     i64 shift_magnitude=shift_zero-shift;
     magnitude/css_pow10(core.int_trunc<i32>(shift_magnitude))
    }
   };
   f64 max_finite=1.7976931348623157e308;
   if(scaled>0.0&&scaled<=max_finite){if(sign==45){0.0-scaled}else{scaled}}else{0.0}
  }
 }
};
i32(std.utf8) scene_css_property_length=fn(name){
 unsafe{browser.css_property(name.data,core.int_trunc<i32>(name.length))}
};
f64(i32) scene_css_inset_field=fn(lane){
 if(lane>=0&&lane<4){
  std.utf8 name=if(lane==0){"--ink-left"}else{if(lane==1){"--ink-right"}else{if(lane==2){"--ink-top"}else{"--ink-bottom"}}};
  scene_css_inset(scene_css_property_length(name))
 }else{0.0}
};
i32(i32,i32) scene_photo_seed=fn(asset,lane){
 if(asset!=3){0}else{if(lane==0){150}else{if(lane==3){255}else{128}}}
};
i32(i32,i32,i32) scene_celestial_load=fn(row,lane,effects){
 if(row<0){if(lane==0){2}else{3}}else{if(lane==0){
  if(row==0){effects&1}else{if(row==1){1}else{if(row==2){(effects>>1)&1}else{0}}}
 }else{if(lane==1){if(row==2){1}else{0}}
 else{if(lane==2){if(row==0){-1}else{if(row==1){39}else{40}}}
 else{if(lane==3){if(row==2){13}else{11}}
 else{if(lane==4){if(row==2){0}else{row+1}}else{0}}}}}}
};
i32(i32,i32) scene_celestial_seed=fn(slot,lane){
 if(lane<0){if(slot==0){3}else{4}}else{scene_photo_seed(if(slot==0){1}else{3},lane)}
};
unit(i32,i32) scene_celestial_transfer=fn(slot,operation){
 bool alpha=slot!=0;
 f64 format=if(alpha){6408.0}else{6407.0};
 native_gl.execute(5,0,if(alpha){9.0}else{1.0},0.0,0.0,0.0);
 if(operation==0){
  native_gl.execute(50,1,format,format,1.0,1.0);
  native_gl.execute(26,0,10241.0,9729.0,0.0,0.0);
  if(alpha){
   native_gl.execute(26,0,10240.0,9729.0,0.0,0.0);
   native_gl.execute(26,0,10242.0,33071.0,0.0,0.0);
   native_gl.execute(26,0,10243.0,33071.0,0.0,0.0);
  };
 }else{
  native_gl.execute(48,1,format,format,5121.0,0.0);
  if(!alpha){
   native_gl.execute(49,0,0.0,0.0,0.0,0.0);
   native_gl.execute(26,0,10241.0,9987.0,0.0,0.0);
   native_gl.execute(26,0,10243.0,33071.0,0.0,0.0);
  };
 };
};
i32 celestial_ready=0;
i32(i32) scene_photo_status=fn(uploaded){
 if(uploaded==1||uploaded==3){celestial_ready=celestial_ready|(1<<(uploaded-1));};
 celestial_ready
};
i32 world_epoch=0;
i32 sky_epoch=0;
bool shadow_pending=true;
i32(i32) scene_epoch=fn(op){
 if(op==1||op==3||op==4){
  world_epoch=if(world_epoch==2147483647){-2147483647-1}else{world_epoch+1};
 };
 if(op==3){sky_epoch=if(sky_epoch==2147483647){-2147483647-1}else{sky_epoch+1};};
 if(op==4){shadow_pending=true;};
 if(op==5){shadow_pending=false;};
 if(op==2){sky_epoch}else{if(op==6){if(shadow_pending){1}else{0}}else{world_epoch}}
};
unit(i32) scene_celestial_commit=fn(slot){
 scene_photo_status(1+2*slot);
 scene_epoch(if(slot==0){3}else{1});
};
i32(i32,i32,i32,i32,i32) scene_selection=fn(op,a,b,c,gpu){
 if(op==0){if(a!=0&&b!=0&&c!=0){1}else{0}}else{
 if(op==1){if(a!=0){1}else{if(b!=0){0}else{if(c!=0&&gpu!=0){2}else{0}}}}
 else{if(op==2){if(a!=0){1}else{0}}else{0}}}
};
unit(i32,i32,i32,i32,i32,f64,f64) scene_dispatch_selection=fn(active,playing,present,ready,gpu,x,y){
 if(scene_selection(0,active,playing,present,0)!=0){
  i32 point=browser.selection_event(0,0,x,y);
  if(point<0){browser.selection_event(1,0,0.0,0.0);}
  else{if(point>0){
   i32 physical=browser.selection_event(2,0,0.0,0.0);
   i32 blocked=browser.selection_event(3,0,0.0,0.0);
   i32 action=scene_selection(1,physical,blocked,ready,gpu);
   if(action==1){browser.selection_event(4,physical,0.0,0.0);}
   else{if(action==2){
    i32 selected=browser.selection_event(5,0,0.0,0.0);
    if(scene_selection(2,selected,0,0,0)!=0){browser.selection_event(6,selected,0.0,0.0);};
   };};
  };};
 };
};
i32 material_mip_levels=10;
i32 atlas_side=0;
i32 atlas_ready=0;
i32[44] atlas_seed=[211,204,193,255,143,142,139,255,216,207,189,255,207,150,82,255,84,83,83,255,117,136,150,255,128,128,128,200,128,128,128,200,217,216,212,255,213,212,209,255,207,211,210,255];
i32(i32,i32) scene_material_shape=fn(lane,mip){
 if(lane==0){11}else{if(lane==1){12}else{if(lane==2){2}else{if(lane==3){3}
 else{if(lane==4){2}else{if(lane==5){512}
 else{if(lane==6){if(mip>=0&&mip<material_mip_levels){512>>mip}else{0}}else{if(lane==7){5}else{0}}}}}}}}
};
i32(i32,i32) scene_material=fn(op,asset){
 if(op==4){atlas_ready}
 else{if(op==5){if(asset>=0&&asset<44){atlas_seed[core.int_extend<u64>(asset)]}else{0}}
 else{if(op==6){if(asset==0){6}else{7+asset}}else{0}}}
};
i32 material_observed=0;
i32 material_transfer_active=-1;
i32(i32,i32,i32,i32) scene_material_transfer=fn(op,id,w,h){
 if(op==0){
  if(id<0||id>=6){0}else{
   if(h!= (if(id==0){1024}else{512})||w!=(if(id==0){1536}else{if(id==1){1024}else{512}})){0}else{
    bool already_uploaded=if(id==0){atlas_side==512}else{(atlas_ready&(1<<(id-1)))!=0};
    if(!already_uploaded){
    material_observed=material_observed|(1<<id);
    };
    1
   }
  }
 }else{if(op==1){
  if(material_transfer_active>=0){-1}else{
   i32 waiting=material_observed;
   i32 next=if(atlas_side==0){if((waiting&1)!=0){0}else{-1}}
    else{if((waiting&2)!=0){1}else{if((waiting&4)!=0){2}else{if((waiting&8)!=0){3}
    else{if((atlas_ready&7)!=7){-1}else{if((waiting&16)!=0){4}else{if((waiting&32)!=0){5}else{-1}}}}}}};
   material_transfer_active=next;
   next
  }
 }else{if(op==2){
  if(id<0||id>=6||material_transfer_active!=id){0}else{
   if(id==0){atlas_side=512;}else{atlas_ready=atlas_ready|(1<<(id-1));};
   material_observed=material_observed-(1<<id);
   material_transfer_active=-1;
   1
  }
 }else{if(op==3){
  if(id<0||id>=6||material_transfer_active!=id){0}else{
   if(w==0){if(id==0){7}else{if(id==1){10}else{if(id<=3){2}else{0}}}}
   else{if(w==1){if(id==0){scene_material_shape(5,0)}else{0}}else{if(w==2){scene_material_shape(1,0)}else{0}}}
  }
 }else{0}}}}
};
i32(i32,i32,i32) scene_material_tile=fn(id,ordinal,lane){
 i32 asset=if(id>=0&&id<scene_material_asset_count()){id-1}else{-2};
 i32 side=scene_material_shape(5,0);
 i32 columns=if(asset<0){scene_material_shape(3,0)}else{if(asset==0){scene_material_shape(4,0)}else{1}};
 i32 tiles=if(asset< -1||asset>=scene_material_shape(7,0)){0}else{if(asset== -1){scene_material_shape(2,0)*columns}else{if(asset==0){columns}else{if(asset<3){1}else{material_mip_levels}}}};
 if(lane==0){tiles}else{
  if(ordinal<0||ordinal>=tiles){0}else{
   i32 transfer_size=if(asset>=3){scene_material_shape(6,ordinal)}else{side};
   i32 output_level=if(asset>=3){ordinal}else{0};
   i32 output_layer=if(asset== -1){ordinal}else{scene_material(6,asset)+(if(asset==0){ordinal}else{0})};
   i32 output=0;
   if(lane==1&&asset<3){output=(ordinal%columns)*side;};
   if(lane==2&&asset<3){output=(ordinal/columns)*side;};
   if(lane==3||lane==4){output=side;};
   if(lane==5){output=transfer_size;};
   if(lane==6){output=output_layer;};
   if(lane==7){output=output_level;};
   output
  }
 }
};
# OWNERSHIP: A native pixel span is supplied only for the initial one-texel-per-layer texture.
unit(i32,i32,i32,i32) scene_material_storage=fn(stage,flags,side,layers){
 if(stage==0||stage==1){
  native_gl.execute(15,0,4.0,0.0,0.0,0.0);
  if(stage==0){
   native_gl.volume_define(1,35866,0,32856,1,1,scene_material_shape(0,0),0,6408,5121);
   native_gl.execute(52,35866,10241.0,9729.0,0.0,0.0);
  }else{
   if((flags&1)!=0){
    native_gl.volume_define(-1,35866,0,32856,side,side,layers,0,6408,5121);
   };
  };
 }else{
  if((flags&2)!=0){native_gl.execute(57,35866,0.0,0.0,0.0,0.0);};
  if((flags&4)!=0){native_gl.execute(52,35866,10241.0,9987.0,0.0,0.0);};
 };
};
i32() scene_material_seed_size=fn{44};
i32() scene_material_asset_count=fn{6};
i32(i32,i32) scene_draw_records=fn(kind,words){
 i32 stride=if(kind==0){4}else{if(kind==1){7}else{10}};
 if(words<0||words%stride!=0){0}else{words/stride}
};
# OWNERSHIP: The boot draw recipe sends the program layout and WebGL state through the generic native port.
unit() scene_boot_setup=fn{
 effect_location(0,"viewport");effect_location(1,"progress");
 native_gl.execute(9,0,0.0,0.0,0.0,0.0);
 native_gl.execute(24,1,34962.0,0.0,0.0,0.0);
 native_gl.attribute(0,2,5126,0,28,0);
 native_gl.attribute(1,2,5126,0,28,8);
 native_gl.attribute(2,3,5126,0,28,16);
 native_gl.execute(9,2,0.0,0.0,0.0,0.0);
};
i32(f64,f64,f64,i32) scene_boot_draw=fn(w,h,phase,count){
 if(count>0){
  native_gl.execute(0,0,0.0,0.0,0.0,0.0);
  native_gl.execute(39,0,w,h,0.0,0.0);
  native_gl.execute(6,1,phase,0.0,0.0,0.0);
  native_gl.execute(11,0,2929.0,0.0,0.0,0.0);
  native_gl.execute(10,0,0.0,0.0,0.0,0.0);
  native_gl.execute(11,0,3042.0,1.0,0.0,0.0);
  native_gl.execute(53,0,770.0,771.0,1.0,771.0);
  native_gl.execute(9,0,0.0,0.0,0.0,0.0);
  native_gl.execute(13,0,4.0,0.0,core.sint_to_float<f64>(count),0.0);
  native_gl.execute(11,0,3042.0,0.0,0.0,0.0);
  native_gl.execute(10,0,1.0,0.0,0.0,0.0);
  native_gl.execute(11,0,2929.0,1.0,0.0,0.0);
  1
 }else{0}
};
# OWNERSHIP: Hologram drawing keeps the prior native blend, depth and cull state.
unit() scene_ink_setup=fn{
 effect_location(0,"ink");effect_location(1,"dusk");
 effect_location(2,"layoutSize");effect_location(3,"knobs[0]");
 native_gl.execute(5,1,8.0,0.0,0.0,0.0);
 native_gl.execute(26,0,10241.0,9729.0,0.0,0.0);
 native_gl.execute(26,0,10240.0,9729.0,0.0,0.0);
 native_gl.execute(26,0,10242.0,33071.0,0.0,0.0);
 native_gl.execute(26,0,10243.0,33071.0,0.0,0.0);
};
unit() scene_ink_upload=fn{
 native_gl.execute(5,1,8.0,0.0,0.0,0.0);
 native_gl.execute(48,2,6408.0,6408.0,5121.0,0.0);
};
unit(i32,f64,f64,f64) scene_ink_draw=fn(enabled,fade,w,h){
 if(enabled!=0){
  f64 had_depth=native_gl.query(6);f64 had_cull=native_gl.query(1);
  f64 had_blend=native_gl.query(7);f64 previous_mask=native_gl.query(0);
  f64 src_rgb=native_gl.query(8);f64 dst_rgb=native_gl.query(9);
  f64 src_alpha=native_gl.query(10);f64 dst_alpha=native_gl.query(11);
  native_gl.execute(11,0,2884.0,0.0,0.0,0.0);
  native_gl.execute(11,0,2929.0,0.0,0.0,0.0);
  native_gl.execute(10,0,0.0,0.0,0.0,0.0);
  native_gl.execute(11,0,3042.0,1.0,0.0,0.0);
  native_gl.execute(12,0,770.0,771.0,0.0,0.0);
  native_gl.execute(0,0,0.0,0.0,0.0,0.0);
  native_gl.execute(5,1,8.0,0.0,0.0,0.0);
  native_gl.execute(1,0,8.0,0.0,0.0,0.0);
  native_gl.execute(6,1,fade,0.0,0.0,0.0);
  native_gl.execute(39,2,w,h,0.0,0.0);
  native_gl.execute(38,3,3.0,0.0,0.0,0.0);
  native_gl.execute(9,0,0.0,0.0,0.0,0.0);
  native_gl.execute(13,0,4.0,0.0,3.0,0.0);
  native_gl.execute(9,4,0.0,0.0,0.0,0.0);
  native_gl.execute(53,0,src_rgb,dst_rgb,src_alpha,dst_alpha);
  native_gl.execute(10,0,previous_mask,0.0,0.0,0.0);
  if(had_blend==0.0){native_gl.execute(11,0,3042.0,0.0,0.0,0.0);};
  if(had_depth!=0.0){native_gl.execute(11,0,2929.0,1.0,0.0,0.0);};
  if(had_cull!=0.0){native_gl.execute(11,0,2884.0,1.0,0.0,0.0);};
 };
};
# OWNERSHIP: The native visor atlas holds only the bytes and graphics objects selected by WOSY.
unit() scene_visor_setup=fn{
 effect_location(0,"viewport");effect_location(1,"zones[0]");effect_location(2,"texCoords[0]");
 effect_location(3,"motion[0]");effect_location(4,"visorInk");effect_location(5,"detached");
 effect_location(6,"inkReveal");
 scene_visor_bind();
 native_gl.execute(26,0,10241.0,9729.0,0.0,0.0);
 native_gl.execute(26,0,10240.0,9729.0,0.0,0.0);
 native_gl.execute(26,0,10242.0,33071.0,0.0,0.0);
 native_gl.execute(26,0,10243.0,33071.0,0.0,0.0);
};
unit() scene_visor_bind=fn{native_gl.execute(5,1,6.0,0.0,0.0,0.0);};
unit(f64,f64) scene_visor_allocate=fn(w,h){native_gl.execute(23,0,w,h,32856.0,6408.0);};
unit(f64,f64) scene_visor_upload=fn(x,y){native_gl.execute(56,2,x,y,6408.0,5121.0);};
unit(f64,f64,f64,i32) scene_visor_draw=fn(w,h,reveal,detached){
 native_gl.execute(0,0,0.0,0.0,0.0,0.0);
 native_gl.execute(1,4,6.0,0.0,0.0,0.0);
 native_gl.execute(6,6,reveal,0.0,0.0,0.0);
 native_gl.execute(1,5,core.sint_to_float<f64>(detached),0.0,0.0,0.0);
 native_gl.execute(39,0,w,h,0.0,0.0);
 presentation_ui.visor_gpu_spans();
 native_gl.execute(9,0,0.0,0.0,0.0,0.0);
 native_gl.execute(11,0,2929.0,0.0,0.0,0.0);
 native_gl.execute(10,0,0.0,0.0,0.0,0.0);
 native_gl.execute(11,0,3042.0,1.0,0.0,0.0);
 native_gl.execute(53,0,770.0,771.0,1.0,771.0);
 native_gl.execute(13,0,4.0,0.0,216.0,0.0);
 native_gl.execute(11,0,3042.0,0.0,0.0,0.0);
 native_gl.execute(10,0,1.0,0.0,0.0,0.0);
 native_gl.execute(11,0,2929.0,1.0,0.0,0.0);
};
i32(i32) lowercase=fn(c){if(c>=65&&c<=90){c+32}else{c}};
struct copy Token { u8[19] data; u64 length; }
Token basic_render_driver_token={.data=[98,97,115,105,99,32,114,101,110,100,101,114,32,100,114,105,118,101,114];.length=19;};
Token llvmpipe_token={.data=[108,108,118,109,112,105,112,101,0,0,0,0,0,0,0,0,0,0,0];.length=8;};
Token software_token={.data=[115,111,102,116,119,97,114,101,0,0,0,0,0,0,0,0,0,0,0];.length=8;};
Token swiftshader_token={.data=[115,119,105,102,116,115,104,97,100,101,114,0,0,0,0,0,0,0,0];.length=11;};
Token swrast_token={.data=[115,119,114,97,115,116,0,0,0,0,0,0,0,0,0,0,0,0,0];.length=6;};
Token warp_token={.data=[119,97,114,112,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];.length=4;};
bool(Token,i32,i32,i32) renderer_prefix=fn(token,n,at,lane){
 if(core.int_extend<u64>(lane)==token.length){true}else{
  if(at+lane>=n){false}else{
   i32 c=core.int_extend<i32>(token.data[core.int_extend<u64>(lane)]);
   if(c==lowercase(browser.renderer_char(at+lane))){renderer_prefix(token,n,at,lane+1)}else{false}
  }
 }
};
bool(i32,i32) software_renderer=fn(n,at){
 if(at>=n){false}else{
  if(renderer_prefix(swiftshader_token,n,at,0)||renderer_prefix(llvmpipe_token,n,at,0)||
   renderer_prefix(swrast_token,n,at,0)||renderer_prefix(software_token,n,at,0)||
   renderer_prefix(warp_token,n,at,0)||renderer_prefix(basic_render_driver_token,n,at,0)){true}
  else{software_renderer(n,at+1)}
 }
};
i32(i32) scene_renderer=fn(n){if(n==0){0}else{if(software_renderer(n,0)){1}else{2}}};
bool ink_visible=false;
i32(i32,i32) scene_ink=fn(display,layout){
 bool next=(display&16)!=0&&layout!=0;
 bool changed=next!=ink_visible;
 ink_visible=next;
 (if(next){1}else{0})+(if(changed){2}else{0})
};
i32 shadow_profile=0;
i32(i32,i32) scene_shadow=fn(op,profile){
 if(op==1){shadow_profile=profile;scene_epoch(4)}
 else{if(profile!=shadow_profile){1}else{0}}
};
i32(i32) scene_shadow_replace=fn(profile){
 if(profile==shadow_profile){0}else{
  i32 received=browser.replace_target(profile>>1,profile&1);
  if(received!=0){scene_shadow(1,profile);1}else{0}
 }
};
unit(i32,i32,i32,i32) scene_motion=fn(camera,ephemera,active,probe){
 if(camera!=0){scene_epoch(1);};
 if(ephemera!=0){scene_epoch(1);};
 if(active!=0&&probe!=0){scene_epoch(1);};
};
f64(i32,f64) scene_lens=fn(playing,lens){if(playing!=0){lens}else{0.0}};
i32(f64,f64) scene_lens_update=fn(previous_zoom,next_zoom){if(previous_zoom==next_zoom){0}else{1}};
f64 lens_presented=1.0;
i32(f64) scene_lens_apply=fn(next){
 i32 changed=scene_lens_update(lens_presented,next);if(changed!=0){lens_presented=next;scene_epoch(3);};changed
};
f64() scene_lens_value=fn{lens_presented};
i32(i32,i32) scene_equipment_id=fn(visible,selected){if(visible!=0){selected}else{0}};
f64(i32,i32) scene_equipment_surface=fn(selected,lane){
 if(lane==0){0.0002}
 else{if(lane==4){if(selected==2||selected==3){core.sint_to_float<f64>(selected-1)}else{0.0}}
 else{if(selected==1){if(lane==1){0.0}else{0.34}}
 else{if(selected<=3){0.6205}
 else{if(selected==4){0.62}
 else{if(selected==5){if(lane==1){0.62}else{0.61}}
 else{if(lane==1){0.62}else{if(lane==2){0.34}else{0.71}}}}}}}}
};
i32(i32,i32,f64,f64,f64,f64,f64,f64) scene_equipment_commands=fn(visible,selected,low_x,low_y,low_z,high_x,high_y,high_z){
 i32 id=scene_equipment_id(visible,selected);
 native_gl.execute(1,0,core.sint_to_float<f64>(id),0.0,0.0,0.0);
 native_gl.execute(1,1,scene_equipment_surface(id,4),0.0,0.0,0.0);
 if(id!=0){
  native_gl.execute(6,2,scene_equipment_surface(id,0),0.0,0.0,0.0);
  native_gl.execute(3,3,scene_equipment_surface(id,1),scene_equipment_surface(id,2),scene_equipment_surface(id,3),0.0);
  native_gl.execute(8,4,low_x,low_y,low_z,0.0);
  native_gl.execute(8,5,high_x,high_y,high_z,0.0);
 };
 id
};
i32(i32) scene_equipment_record=fn(visible){
 scene_equipment_commands(visible,scene_equipment_record_id(),
  render_record.float_at(9),render_record.float_at(10),render_record.float_at(11),
  render_record.float_at(12),render_record.float_at(13),render_record.float_at(14))
};
# OWNERSHIP: Preserve the shader bound precision of the compatible HUD record without
# OWNERSHIP: materializing that record in JS before drawing the live highlight.
f64(i32) equipment_gpu_lane=fn(lane){core.float_extend<f64>(core.float_trunc<f32>(scene_runtime.hud_record_value(lane)))};
i32(i32) scene_equipment_observed=fn(visible){
 scene_equipment_commands(visible,observed_equipment(),equipment_gpu_lane(9),equipment_gpu_lane(10),
  equipment_gpu_lane(11),equipment_gpu_lane(12),equipment_gpu_lane(13),equipment_gpu_lane(14))
};
# OWNERSHIP: The capture belongs to the frame which supplied the pixels, not the
# OWNERSHIP: latest simulation row: clicks can arrive after another physics tick.
f32[7][2] pick_equipment_rows=[[0.0,0.0,0.0,0.0,0.0,0.0,0.0],[0.0,0.0,0.0,0.0,0.0,0.0,0.0]];
unit(i32,i32) capture_pick_equipment=fn(slot,lane){
 if(lane<7){
  pick_equipment_rows[core.int_extend<u64>(slot-1)][core.int_extend<u64>(lane)]=core.float_trunc<f32>(scene_runtime.hud_record_value(lane+8));
  capture_pick_equipment(slot,lane+1);
 };
};
f64(i32) shown_equipment_lane=fn(lane){
 if(!frame_visible||shown_slot==0){0.0}else{
  core.float_extend<f64>(pick_equipment_rows[core.int_extend<u64>(shown_slot-1)][core.int_extend<u64>(lane)])
 }
};
i32() scene_equipment_presented_id=fn{core.float_to_sint_trunc<i32>(shown_equipment_lane(0))};
i32(i32) scene_equipment_presented=fn(visible){
 scene_equipment_commands(visible,scene_equipment_presented_id(),shown_equipment_lane(1),shown_equipment_lane(2),
  shown_equipment_lane(3),shown_equipment_lane(4),shown_equipment_lane(5),shown_equipment_lane(6))
};
unit(i32,i32) station_uniform_int=fn(slot,value){native_gl.execute(1,slot,core.sint_to_float<f64>(value),0.0,0.0,0.0);};
unit(f64,f64,i32,i32,f64,f64,f64,f64,i32,f64,f64,f64,f64,f64,f64,i32,f64,i32,f64,i32,i32,i32) scene_station_commands=fn(lo,hi,practical,sky,cx,cy,cz,r,passes,valid,x,y,z,progress,radius,playing,lens,cargo,reach,detailed,materials,finish){
 native_gl.execute(2,0,lo,hi,0.0,0.0);
 station_uniform_int(1,scene_rack_lights(1,0.0));
 station_uniform_int(2,practical);
 station_uniform_int(3,sky);
 native_gl.execute(7,4,cx,cy,cz,r);
 if((passes&4)!=0&&valid!=0.0){
  native_gl.execute(4,5,x,y,z,progress);
  native_gl.execute(6,6,radius,0.0,0.0,0.0);
 }else{
  native_gl.execute(4,5,0.0,0.0,0.0,0.0);
  native_gl.execute(6,6,0.0,0.0,0.0,0.0);
 };
 native_gl.execute(1,7,scene_lens(playing,lens),0.0,0.0,0.0);
 station_uniform_int(8,cargo);
 native_gl.execute(1,9,reach,0.0,0.0,0.0);
 native_gl.execute(5,0,2.0,0.0,0.0,0.0);
 station_uniform_int(10,2);
 station_uniform_int(11,detailed);
 native_gl.execute(15,1,4.0,0.0,0.0,0.0);
 station_uniform_int(12,4);
 station_uniform_int(13,materials&1);
 station_uniform_int(14,materials>>1&1);
 station_uniform_int(15,materials>>2&1);
 station_uniform_int(16,materials>>3&1);
 station_uniform_int(17,materials>>4&1);
 station_uniform_int(18,finish);
};
f64(i32) scene_camera_orientation=fn(lane){if(lane>=0&&lane<2){scene_runtime.visual_record_value(41+lane)}else{0.0}};
station_contact=extern wasm "native_contact_record" {f64(i32) float_at;};
i32(i32,i32,i32,i32,i32,i32,i32,i32,i32,i32) scene_plan_observed=fn(viewport,shadow,model,practical,sky,wall,relay,sparks,power,cargo_art){
 scene_plan(viewport,shadow,scene_runtime.visual_record_value(58),model,practical,sky,wall,relay,effect_cargo.relay_rock_visible(),sparks,if(effect_cargo.relay_spark_state(-2)==1.0){1}else{0},power,cargo_art,
  if(effect_cargo.cargo_render_value(9)!=0.0){1}else{0})
};
unit(f64,f64,i32,i32,i32,i32,i32,i32,i32) scene_station_observed=fn(lo,hi,practical,sky,passes,playing,detailed,finish,emit_grip){
 scene_runtime.avatar_station_grip(emit_grip);
 scene_station_commands(lo,hi,practical,sky,scene_runtime.visual_record_value(49),scene_runtime.visual_record_value(50),
  scene_runtime.visual_record_value(51),scene_runtime.visual_record_value(52),passes,
  scene_runtime.avatar_station_value(0),scene_runtime.avatar_station_value(1),scene_runtime.avatar_station_value(2),scene_runtime.avatar_station_value(3),
  scene_runtime.avatar_station_value(12),scene_runtime.avatar_station_value(4),playing,scene_runtime.visual_record_value(20),
  core.float_to_sint_trunc<i32>(effect_cargo.cargo_render_value(10)),scene_runtime.visual_record_value(10),
  detailed,scene_material(4,0),finish);
};
unit(f64,f64,i32,i32,f64,f64,f64,f64,i32,i32,i32,i32,i32) scene_station_record=fn(lo,hi,practical,sky,cx,cy,cz,r,passes,playing,cargo,detailed,finish){
 scene_station_commands(lo,hi,practical,sky,cx,cy,cz,r,passes,
  station_contact.float_at(0),station_contact.float_at(1),station_contact.float_at(2),station_contact.float_at(3),
  station_contact.float_at(12),station_contact.float_at(4),playing,render_record.float_at(20),cargo,
  render_record.float_at(10),detailed,scene_material(4,0),finish);
};
i32(i32,i32) scene_avatar_view=fn(available,stock_view){if(stock_view!=0){2}else{if(available!=0){1}else{0}}};
i32(i32) scene_upload_batch=fn(mesh_kind){
 if(mesh_kind==7){3}else{if(mesh_kind==8){2}else{if(mesh_kind==0){1}else{0}}}
};
i32(i32) scene_upload_actuator=fn(mesh_kind){
 if(mesh_kind>=2&&mesh_kind<=6){mesh_kind-2}else{-1}
};
i32 room_upload_vertices=0;
i32 room_upload_indices=0;
i32(i32,i32,i32,i32,i32) scene_upload_header=fn(words,indices,kind,base,start){
 if(words<0||words%8!=0||indices<=0||indices%3!=0||indices/3>=6680||kind<0||kind>8||base<0||start<0){0}
 else{if(scene_upload_actuator(kind)<0&&(base!=0||start!=0)){-1}else{1}}
};
i32(i32,i32) scene_upload_motion=fn(kind,lane){
 i32 actuator=scene_upload_actuator(kind);
 if(actuator<0){-1}else{if(lane==0){11+actuator}else{2*actuator+lane-1}}
};
i32(i32,i32,i32,i32,i32,i32,i32,i32,f64,f64,f64) scene_upload_receipt=fn(words,indices,kind,base,start,buffer_ready,lane,motion_present,motion_base,motion_start,motion_size){
 i32 actuator=scene_upload_actuator(kind);
 i32 slot=scene_upload_batch(kind);
 if(lane==0){
  if(actuator<0){if(motion_present==0){1}else{0}}else{
   i32 vertices=words/8;
   i64 vertex_end=core.int_extend<i64>(base)+core.int_extend<i64>(vertices);
   i64 index_end=core.int_extend<i64>(start)+core.int_extend<i64>(indices);
   if(motion_present!=1||buffer_ready==0||core.sint_to_float<f64>(base)!=motion_base||vertices>indices||
      vertex_end>core.int_extend<i64>(room_upload_vertices)||
      core.sint_to_float<f64>(start)*8.0!=motion_start||core.sint_to_float<f64>(indices)*8.0!=motion_size||
      index_end>core.int_extend<i64>(room_upload_indices)){0}else{2}
  }
 }else{if(lane==1){slot}else{if(lane==2){actuator}else{if(lane==3){indices}else{
  if(lane==4){if(actuator>=0){3}else{if(slot==0){1}else{if(slot==1){2}else{0}}}}else{
   if(lane==5){if(slot==3){1}else{0}}else{0}
  }
 }}}}
};
i32(i32,i32,i32,i32,i32) scene_indexed_plan=fn(words,indices,kind,base,start){
 i32 header=scene_upload_header(words,indices,kind,base,start);
 if(header<=0){header}else{
  i32 slot=scene_upload_batch(kind);
  i32 actuator=scene_upload_actuator(kind);
  i32 ready=browser.indexed_ready(slot);
  i32 mode=if(actuator<0){scene_upload_receipt(words,indices,kind,base,start,ready,0,0,0.0,0.0,0.0)}else{
   scene_upload_receipt(words,indices,kind,base,start,ready,0,1,
    browser.indexed_motion(scene_upload_motion(kind,0)),
    browser.indexed_motion(scene_upload_motion(kind,1)),
    browser.indexed_motion(scene_upload_motion(kind,2)))
  };
  if(mode==0){-2}else{
   i32 capture=if(actuator>=0){3}else{if(slot==0){1}else{if(slot==1){2}else{0}}};
   browser.indexed_plan(slot,mode,actuator,capture,if(slot==3){1}else{0});
   1
  }
 }
};
f64(i32,i32) scene_upload_offset=fn(lane,entry){core.sint_to_float<f64>(entry)*(if(lane==0){32.0}else{2.0})};
# OWNERSHIP: The domain producer chooses full storage versus actuator ranges;
# OWNERSHIP: native resources 0–2 are handles and 3–4 are synchronous byte views.
unit(i32,i32,i32) scene_buffer_transfer=fn(mode,base,start){
 if(mode==1||mode==2){
  native_gl.execute(9,0,0.0,0.0,0.0,0.0);
  native_gl.execute(24,1,34962.0,0.0,0.0,0.0);
  if(mode==1){
   native_gl.execute(41,3,34962.0,35044.0,0.0,0.0);
   native_gl.execute(40,2,0.0,0.0,0.0,0.0);
   native_gl.execute(24,2,34963.0,0.0,0.0,0.0);
   native_gl.execute(41,4,34963.0,35044.0,0.0,0.0);
  }else{
   native_gl.execute(42,3,34962.0,scene_upload_offset(0,base),0.0,0.0);
   native_gl.execute(24,2,34963.0,0.0,0.0,0.0);
   native_gl.execute(42,4,34963.0,scene_upload_offset(1,start),0.0,0.0);
  };
 };
};
unit(i32,i32) scene_main_viewport=fn(width,height){
 native_gl.execute(17,0,0.0,0.0,core.sint_to_float<f64>(width),core.sint_to_float<f64>(height));
};
unit() scene_main_depth=fn{
 native_gl.execute(18,0,256.0,0.0,0.0,0.0);
 native_gl.execute(11,0,2929.0,1.0,0.0,0.0);
};
unit(i32,i32) scene_mesh_range=fn(count,start){
 native_gl.execute(14,0,4.0,core.sint_to_float<f64>(count),5123.0,scene_upload_offset(1,start));
};
unit(i32,i32,i32) scene_upload_commit=fn(kind,words,indices){
 if(scene_upload_actuator(kind)<0&&scene_upload_batch(kind)==0){
  room_upload_vertices=words/8;room_upload_indices=indices;
 };
};
i32(i32,i32) scene_quality=fn(quality_event,quality_option){
 if(quality_event==1){if(quality_option==1){0}else{1}}
 else{if(quality_option==1){1}else{0}}
};
u8[11] quality_query_bytes=[113,117,97,108,105,116,121,102,117,108,108];
i32(i32) scene_update_quality=fn(option){
 i32 full=scene_quality(0,option);
 unsafe{native_history.replace_query(&?quality_query_bytes[0],7,&?quality_query_bytes[7],4,full);};
 full
};
i32(i32,i32) scene_timing_renderer=fn(reported,software){
 if(reported==0){0}else{if(software!=0){1}else{2}}
};
%%end
