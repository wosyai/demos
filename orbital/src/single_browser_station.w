%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
gpu=namespace orbital "single_webgl.w";
shader=namespace orbital "single_browser_shader.w";
engine=namespace orbital "browser_engine_probe.w";
camera_layout=namespace orbital "single_browser_projection_receipt.w";
tags=namespace orbital "equipment_surface_tags.w";
presented=namespace orbital "single_browser_presented_view.w";
pixel=namespace orbital "single_browser_pick_pixel.w";
apollo=namespace orbital "single_browser_apollo_draw.w";
finish=namespace orbital "single_browser_hull_finish.w";
shadow=namespace orbital "single_browser_station_shadow.w";
i32 device=0;
i32 station_state=0;
i32 program=0;
i32 eye_uniform=0;
i32 angles_uniform=0;
i32 raster_uniform=0;
i32 field_uniform=0;
i32 depth_clip=0;
i32 cue_uniform=0;
i32 cue_bounds_min=0;
i32 cue_bounds_max=0;
i32 cue_tags=0;
i32 cargo_control=0;
i32 equipment_mask=0;
i32 shadow_live=0;
i32 shadow_map=0;
i32[2] texts=[0,0];
unit() release_texts=fn{
 io.release(texts[0]);io.release(texts[1]);texts=[0,0];
};
unit() fail=fn{
 release_texts();station_state=-1;
};
unit() install=fn{
 program=shader.link_pair(device,texts[0],texts[1]);
 release_texts();
 if(program<=1){fail();}else{
  finish.locate(0,program);
  eye_uniform=gpu.locate(device,program,"eye");
  angles_uniform=gpu.locate(device,program,"viewAngles");
  raster_uniform=gpu.locate(device,program,"rasterSize");
  field_uniform=gpu.locate(device,program,"viewField");depth_clip=gpu.locate(device,program,"depthClip");
  cue_uniform=gpu.locate(device,program,"targetReceipt");
  cue_bounds_min=gpu.locate(device,program,"targetLow");
  cue_bounds_max=gpu.locate(device,program,"targetHigh");
  cue_tags=gpu.locate(device,program,"targetTags");
  cargo_control=gpu.locate(device,program,"cargoControl");equipment_mask=gpu.locate(device,program,"equipmentMask");
  shadow_live=gpu.locate(device,program,"stationShadowLive");shadow_map=gpu.locate(device,program,"stationShadow");
  if(shadow_live<=1||shadow_map<=1||depth_clip<=1||equipment_mask<=1||cargo_control<=1||cue_uniform<=1||cue_bounds_min<=1||cue_bounds_max<=1||cue_tags<=1||eye_uniform<=1||angles_uniform<=1||raster_uniform<=1||field_uniform<=1){
   io.release(io.call1(device,"deleteProgram",io.handle(program)));io.release(program);
   io.release(depth_clip);io.release(eye_uniform);io.release(angles_uniform);io.release(raster_uniform);io.release(field_uniform);
   io.release(shadow_live);io.release(shadow_map);io.release(equipment_mask);io.release(cargo_control);io.release(cue_uniform);io.release(cue_bounds_min);io.release(cue_bounds_max);io.release(cue_tags);
   fail();
  }else{station_state=2;};
 };
};
unit(i32,i32) event=fn(callback,value){
 if(station_state==1){
  if(callback==92){fail();}else{if(callback==30||callback==40){
   i32 field=io.get(value,"ok");
   bool ok=field==3;io.release(field);
   if(!ok){fail();}else{
    i32 pending=io.call0(value,"text");io.settle(pending,callback+1,92);io.release(pending);
   };
  }else{if(callback==31||callback==41){
   u64 lane=if(callback==31){0}else{1};
   if(texts[lane]!=0){fail();}else{
    texts[lane]=io.retain(value);
    if(texts[0]!=0&&texts[1]!=0){install();};
   };
  };};};
 };
};
unit(i32,std.utf8,i32) fetch_shader=fn(fetch,path,on_read){
 i32 address=io.string(path);
 i32 pending=io.invoke1(fetch,io.handle(address));
 io.settle(pending,on_read,92);
 io.release(pending);io.release(address);
};
unit(i32) start=fn(context){
 if(context<=1){fail();}else{
  device=io.retain(context);station_state=1;
  finish.start(device);
  i32 fetch=io.root(16);
  fetch_shader(fetch,"./station-vertex.glsl",30);
  fetch_shader(fetch,"./station-fragment.glsl",40);
  io.release(fetch);
 };
};
i32() ready=fn{
 i32 texture_state=finish.ready();
 if(texture_state<0||station_state<0){-1}else{if(texture_state==2&&station_state==2){2}else{1}}
};
unit(i32,i32) finish_event=fn(callback,message){finish.event(callback,message);};
unit() interaction=fn{
 gpu.uniform1i(device,cargo_control,engine.cargo_cue());
 i32 selected=core.float_to_sint_trunc<i32>(engine.flight_metric(8.0));
 if(selected<=0){
  gpu.uniform2f(device,cue_uniform,0.0,0.0);
 }else{
  gpu.uniform2f(device,cue_uniform,1.0,tags.field(selected,0));
  gpu.uniform3f(device,cue_tags,tags.field(selected,1),tags.field(selected,2),tags.field(selected,3));
  gpu.uniform3f(device,cue_bounds_min,engine.flight_metric(9.0),engine.flight_metric(10.0),engine.flight_metric(11.0));
  gpu.uniform3f(device,cue_bounds_max,engine.flight_metric(12.0),engine.flight_metric(13.0),engine.flight_metric(14.0));
 };
};
unit(f64,bool,bool) draw=fn(field,glove_landmark,lit_shadow){
 if(station_state==2){
  i32 x=io.get(device,"drawingBufferWidth");i32 y=io.get(device,"drawingBufferHeight");
  f64 width=io.numeric(x);f64 height=io.numeric(y);io.release(x);io.release(y);
  if(width>0.0&&height>0.0){
   gpu.depth_mask(device,true);gpu.clear(device,256.0);
   gpu.state(device,2929.0,true);gpu.activate(device,program);finish.bind();
   if(lit_shadow){shadow.bind();};
   gpu.uniform1i(device,shadow_map,3.0);
   gpu.uniform1i(device,shadow_live,if(lit_shadow){1.0}else{0.0});
   gpu.uniform3f(device,eye_uniform,engine.engine_state(0.0),engine.engine_state(1.0),engine.engine_state(2.0));
   gpu.uniform2f(device,angles_uniform,engine.engine_state(3.0),engine.engine_state(4.0));
   gpu.uniform2f(device,raster_uniform,width,height);gpu.uniform1f(device,field_uniform,field);
   gpu.uniform2f(device,depth_clip,camera_layout.layout.depth_a,camera_layout.layout.depth_b);interaction();engine.draw_stock(glove_landmark);
   gpu.state(device,2929.0,false);
  };
 };
};
# OWNERSHIP: The caller has bound and cleared a separate one-pixel buffer and
# OWNERSHIP: drawn the presented occluders. Never call this on the visible target.
i32() mask_presented=fn{
 if(station_state!=2||!presented.same_mesh()||presented.equipment.id<=0){0}else{
  presented.Camera pose=presented.camera;presented.PresentedEquipment target=presented.equipment;
  gpu.activate(device,program);
  gpu.uniform3f(device,eye_uniform,pose.eye_x,pose.eye_y,pose.eye_z);
  gpu.uniform2f(device,angles_uniform,pose.yaw,pose.pitch);
  gpu.uniform2f(device,raster_uniform,presented.raster_width,presented.raster_height);
  gpu.uniform1f(device,field_uniform,presented.raster_field);
  gpu.uniform2f(device,depth_clip,presented.depth_a,presented.depth_b);
  gpu.uniform2f(device,cue_uniform,1.0,target.epsilon);
  gpu.uniform3f(device,cue_tags,target.tag_a,target.tag_b,target.tag_c);
  gpu.uniform3f(device,cue_bounds_min,target.low_x,target.low_y,target.low_z);
  gpu.uniform3f(device,cue_bounds_max,target.high_x,target.high_y,target.high_z);
  gpu.uniform1i(device,equipment_mask,1.0);engine.draw_stock(false);
  gpu.uniform1i(device,equipment_mask,0.0);1
 }
};
f64(f64,f64) address_pixel=fn(ndc,extent){
 f64 raw=(ndc+1.0)*extent*0.5;
 if(raw<=0.0){0.0}else{
  if(raw>=extent-1.0){extent-1.0}else{core.sint_to_float<f64>(core.float_to_sint_trunc<i32>(raw))}
 }
};
i32() sample_presented=fn{
 if(station_state!=2||!presented.has_point()||presented.equipment.id<=0){0}else{
  f64 w=presented.raster_width;f64 h=presented.raster_height;
  bool usable=pixel.ready||pixel.setup(device)==1;
  if(!usable||pixel.begin(address_pixel(presented.x_ndc,w),address_pixel(presented.y_ndc,h),w,h)!=1){-1}else{
   if(!apollo.draw_presented_depth()||mask_presented()!=1||pixel.color_pass()!=1||mask_presented()!=1){
    pixel.cancel();-1
   }else{
    i32 mask=pixel.finish();if(mask<0){-1}else{if(mask==255){presented.equipment.id}else{0}}
   }
  }
 }
};
%%end
