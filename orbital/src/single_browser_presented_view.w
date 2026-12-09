%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
trig=namespace orbital "presentation.w";
engine=namespace orbital "browser_engine_probe.w";
camera_layout=namespace orbital "single_browser_projection_receipt.w";
equipment_tags=namespace orbital "equipment_surface_tags.w";
batches=namespace orbital "single_browser_station_batches.w";

# OWNERSHIP: Picking consumes the actual presented station projection. CSS
# OWNERSHIP: geometry is compared to the same canvas before asking Pointer to
# OWNERSHIP: normalize a client point; a resize retires the previous view.
struct copy Rect {
 f64 left;f64 top;f64 width;f64 height;
}
struct copy Camera {
 f64 eye_x;f64 eye_y;f64 eye_z;f64 yaw;f64 pitch;
 f64 yaw_cos;f64 yaw_sin;f64 pitch_cos;f64 pitch_sin;
 f64 optics_x;f64 optics_y;
}
struct copy Ray {
 bool available;
 f64 x;f64 y;f64 z;f64 dx;f64 dy;f64 dz;
}
struct copy PresentedEquipment {
 i32 id;
 f64 low_x;f64 low_y;f64 low_z;f64 high_x;f64 high_y;f64 high_z;
 f64 epsilon;f64 tag_a;f64 tag_b;f64 tag_c;
}
PresentedEquipment empty_fixture={.id=0;.low_x=0.0;.low_y=0.0;.low_z=0.0;.high_x=0.0;.high_y=0.0;.high_z=0.0;.epsilon=0.0;.tag_a=0.0;.tag_b=0.0;.tag_c=0.0;};
PresentedEquipment equipment=empty_fixture;
Rect bounds={.left=0.0;.top=0.0;.width=0.0;.height=0.0;};
Camera camera={.eye_x=0.0;.eye_y=0.0;.eye_z=0.0;.yaw=0.0;.pitch=0.0;.yaw_cos=0.0;.yaw_sin=0.0;.pitch_cos=0.0;.pitch_sin=0.0;.optics_x=0.0;.optics_y=0.0;};
f64 depth_a=1.0;f64 depth_b=0.0;
f64 raster_width=0.0;f64 raster_height=0.0;f64 raster_field=0.0;
bool published=false;u64 mesh_revision=0;
bool() same_mesh=fn{published&&mesh_revision==batches.revision()};
bool picking=false;bool addressed=false;
f64 x_ndc=0.0;f64 y_ndc=0.0;
bool() has_point=fn{addressed&&same_mesh()};
bool(f64) finite=fn(value){value-value==0.0};
f64(i32,std.utf8) field=fn(obj,key){
 i32 value=io.get(obj,key);f64 out=io.numeric(value);io.release(value);out
};
Rect(i32) viewport=fn(canvas){
 i32 box=io.call0(canvas,"getBoundingClientRect");
 Rect row={.left=field(box,"left");.top=field(box,"top");.width=field(box,"width");.height=field(box,"height");};
 io.release(box);row
};
unit() retire=fn{published=false;addressed=false;equipment=empty_fixture;};
f64(f64) f32_metric=fn(lane){core.float_extend<f64>(core.float_trunc<f32>(engine.flight_metric(lane)))};
PresentedEquipment() equipment_from_frame=fn{
 f64 target=f32_metric(8.0);
 if(!finite(target)||target<=0.0||target>2147483647.0){empty_fixture}else{
  i32 id=core.float_to_sint_trunc<i32>(target);
  f64 x0=f32_metric(9.0);f64 y0=f32_metric(10.0);f64 z0=f32_metric(11.0);
  f64 x1=f32_metric(12.0);f64 y1=f32_metric(13.0);f64 z1=f32_metric(14.0);
  if(!finite(x0)||!finite(y0)||!finite(z0)||!finite(x1)||!finite(y1)||!finite(z1)||x0>x1||y0>y1||z0>z1){empty_fixture}else{
   {.id=id;.low_x=x0;.low_y=y0;.low_z=z0;.high_x=x1;.high_y=y1;.high_z=z1;
    .epsilon=equipment_tags.field(id,0);.tag_a=equipment_tags.field(id,1);
    .tag_b=equipment_tags.field(id,2);.tag_c=equipment_tags.field(id,3);}
  }
 }
};
i32(i32,i32,f64) commit=fn(canvas,surface,view_field){
 retire();
 if(canvas<=1||surface<=1||!(view_field>0.0&&finite(view_field))){0}else{
  Rect here=viewport(canvas);
  f64 w=field(surface,"drawingBufferWidth");f64 h=field(surface,"drawingBufferHeight");
  if(!finite(here.left)||!finite(here.top)||!(here.width>0.0&&here.height>0.0&&w>0.0&&h>0.0&&finite(w)&&finite(h))){0}else{
   f64 yaw=engine.engine_state(3.0);f64 pitch=engine.engine_state(4.0);
   f64 eye_x=engine.engine_state(0.0);f64 eye_y=engine.engine_state(1.0);f64 eye_z=engine.engine_state(2.0);
   if(!finite(yaw)||!finite(pitch)||!finite(eye_x)||!finite(eye_y)||!finite(eye_z)){0}else{
   camera={.eye_x=eye_x;.eye_y=eye_y;.eye_z=eye_z;.yaw=yaw;.pitch=pitch;
    .yaw_cos=trig.cos(yaw);.yaw_sin=trig.sin(yaw);.pitch_cos=trig.cos(pitch);.pitch_sin=trig.sin(pitch);
    .optics_x=1.0/view_field;.optics_y=w/h/view_field;};
   equipment=equipment_from_frame();mesh_revision=batches.revision();bounds=here;raster_width=w;raster_height=h;raster_field=view_field;
   depth_a=camera_layout.layout.depth_a;depth_b=camera_layout.layout.depth_b;published=true;1
   }
  }
 }
};
unit(f64,f64) point=fn(x,y){
 if(picking&&finite(x)&&finite(y)&&x>= -1.0&&x<=1.0&&y>= -1.0&&y<=1.0){addressed=true;x_ndc=x;y_ndc=y;};
};
i32(i32,i32,i32,f64,f64) choose=fn(policy,canvas,surface,x,y){
 if(!same_mesh()||picking||policy<=1||canvas<=1||surface<=1){0}else{
  Rect now=viewport(canvas);
  f64 width=field(surface,"drawingBufferWidth");f64 height=field(surface,"drawingBufferHeight");
  i32 lost=io.call0(surface,"isContextLost");
  f64[15] packet=[if(lost==2){0.0}else{1.0},raster_width,raster_height,width,height,
   bounds.left,bounds.top,bounds.width,bounds.height,now.left,now.top,now.width,now.height,x,y];
  io.release(lost);
  addressed=false;picking=true;
  i32 receipt=io.call_numeric_row(policy,"pick_from_presented",&packet);
  picking=false;
  f64 state=io.numeric(receipt);io.release(receipt);
  if(state<0.0){retire();-1}else{if(state==1.0&&addressed){1}else{addressed=false;0}}
 }
};
unit() consume_point=fn{addressed=false;};
Ray() selected_ray=fn{
 if(!published||!addressed){
  {.available=false;.x=0.0;.y=0.0;.z=0.0;.dx=0.0;.dy=0.0;.dz=0.0;}
 }else{
  f64 local_x=x_ndc/camera.optics_x;f64 local_y=y_ndc/camera.optics_y;
  f64 world_y=camera.pitch_cos*local_y+camera.pitch_sin;
  f64 depth=camera.pitch_sin*local_y-camera.pitch_cos;
  {.available=true;.x=camera.eye_x;.y=camera.eye_y;.z=camera.eye_z;
   .dx=camera.yaw_cos*local_x-camera.yaw_sin*depth;.dy=world_y;.dz=camera.yaw_sin*local_x+camera.yaw_cos*depth;}
 }
};
%%end
