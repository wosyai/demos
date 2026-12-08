%%start
mesh_source=namespace orbital "visor/suit_mesh_source.w";
camera_trig=namespace orbital "visor/camera_trig.w";
std=namespace std "bootstrap.w";
native_suit_gpu=extern wasm "native_webgl" {
 unit(i32,i32,f64,f64,f64,f64) execute;
 f64(i32) query;
 unit(i32,i32,i32,i32,i32,i32) attribute;
 unit(i32,i32,i32,i32,i32) integer_attribute;
 unsafe unit(*?u8,i32,i32) define_uniform;
 unsafe unit(*?u8,i32,i32) block_binding;
};
unit(i32,std.utf8) suit_view_uniform=fn(slot,name){
 unsafe{native_suit_gpu.define_uniform(name.data,core.int_trunc<i32>(name.length),slot);};
};
unit(i32) suit_view_locations=fn(stock){
 suit_view_uniform(0,"eye");suit_view_uniform(1,"basis");
 suit_view_uniform(2,"optics");suit_view_uniform(3,"roll");
 suit_view_uniform(4,"depthClip");suit_view_uniform(5,"sunDirection");
 suit_view_uniform(6,"activeGrip");suit_view_uniform(11,"baked");
 suit_view_uniform(12,"plume");suit_view_uniform(13,"interiorOptic");
 suit_view_uniform(14,"baseColor");suit_view_uniform(15,"mapped");
 suit_view_uniform(16,"pressureFabric");suit_view_uniform(17,"helmetInteriorPart");
 suit_view_uniform(18,"albedo");suit_view_uniform(19,"firstPerson");
 suit_view_uniform(20,"stockEyeSeat");suit_view_uniform(21,"helmetForward");
 suit_view_uniform(22,"stockVisorCenter");suit_view_uniform(23,"leftPressureGlove");
 suit_view_uniform(24,"rightPressureGlove");
 if(stock!=0){
  suit_view_uniform(7,"stationSun");suit_view_uniform(8,"sunMap");
  suit_view_uniform(9,"detailedShadow");suit_view_uniform(10,"earthLighting");
 };
};
unit(i32,i32,i32,i32,i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) suit_view_submit=fn(mode,stock,station,shadows,earth,ex,ey,ez,heading,tilt,ox,oy,rx,ry,near,far,sx,sy,sz,gx,gy,lx,ly,lz,lw){
 native_suit_gpu.execute(0,0,0.0,0.0,0.0,0.0);
 native_suit_gpu.execute(8,0,ex,ey,ez,0.0);
 native_suit_gpu.execute(39,6,suit_active_grip(mode,gx),suit_active_grip(mode,gy),0.0,0.0);
 if(stock!=0){
  native_suit_gpu.execute(1,8,2.0,0.0,0.0,0.0);
  native_suit_gpu.execute(1,7,core.sint_to_float<f64>(station),0.0,0.0,0.0);
  if(station!=0){
   native_suit_gpu.execute(1,9,core.sint_to_float<f64>(shadows),0.0,0.0,0.0);
   if(earth!=0){native_suit_gpu.execute(7,10,lx,ly,lz,lw);}
   else{native_suit_gpu.execute(7,10,suit_unlit_earth(0),suit_unlit_earth(1),suit_unlit_earth(2),suit_unlit_earth(3));};
  };
 };
 f64 ch,f64 sh=camera_trig.camera_basis(heading);
 f64 ct,f64 st=camera_trig.camera_basis(tilt);
 native_suit_gpu.execute(4,1,ch,sh,ct,st);
 native_suit_gpu.execute(2,4,near,far,0.0,0.0);
 native_suit_gpu.execute(2,2,ox,oy,0.0,0.0);
 native_suit_gpu.execute(2,3,rx,ry,0.0,0.0);
 native_suit_gpu.execute(8,5,sx,sy,sz,0.0);
};
# OWNERSHIP: Draw the registered interior visor only when the pose owns one.
unit(i32,i32,i32,f64,f64,f64,f64) suit_view_lens=fn(present,count,index_type,r,g,b,a){
 if(present!=0){
  native_suit_gpu.execute(0,0,0.0,0.0,0.0,0.0);
  native_suit_gpu.execute(1,11,0.0,0.0,0.0,0.0);
  native_suit_gpu.execute(6,12,0.0,0.0,0.0,0.0);
  native_suit_gpu.execute(10,0,0.0,0.0,0.0,0.0);
  native_suit_gpu.execute(11,0,3042.0,1.0,0.0,0.0);
  native_suit_gpu.execute(12,0,770.0,771.0,0.0,0.0);
  native_suit_gpu.execute(9,0,0.0,0.0,0.0,0.0);
  native_suit_gpu.execute(24,1,34963.0,0.0,0.0,0.0);
  native_suit_gpu.execute(1,13,1.0,0.0,0.0,0.0);
  native_suit_gpu.execute(7,14,r,g,b,a);
  native_suit_gpu.execute(14,0,4.0,core.sint_to_float<f64>(count),core.sint_to_float<f64>(index_type),0.0);
  native_suit_gpu.execute(11,0,3042.0,0.0,0.0,0.0);
  native_suit_gpu.execute(10,0,1.0,0.0,0.0,0.0);
  native_suit_gpu.execute(1,13,0.0,0.0,0.0,0.0);
  native_suit_gpu.execute(9,2,0.0,0.0,0.0,0.0);
 };
};
# OWNERSHIP: Issue the selected mesh's GPU commands; storage handles are native only.
i32(i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,f64,f64,f64,f64) suit_mesh_submit=fn(previous,mode,command,baked,texture,third,count,near_n,close_n,start,partial_n,index_type,r,g,b,a){
 i32 interior=command>>4;
 i32 fabric=if((command&4)!=0){1}else{0};
 if(interior!=(previous>>1)){native_suit_gpu.execute(1,17,core.sint_to_float<f64>(interior),0.0,0.0,0.0);};
 if(fabric!=(previous&1)){native_suit_gpu.execute(1,16,core.sint_to_float<f64>(fabric),0.0,0.0,0.0);};
 native_suit_gpu.execute(9,0,0.0,0.0,0.0,0.0);
 if(texture!=0){native_suit_gpu.execute(30,1,0.0,0.0,0.0,0.0);};
 native_suit_gpu.execute(1,15,core.sint_to_float<f64>(texture),0.0,0.0,0.0);
 native_suit_gpu.execute(1,11,core.sint_to_float<f64>(baked),0.0,0.0,0.0);
 if(baked!=0){
  native_suit_gpu.execute(22,4,1.0,0.0,0.0,0.0);
  bool add_cull=suit_cull(mode)!=0&&native_suit_gpu.query(1)==0.0;
  if(add_cull){native_suit_gpu.execute(11,0,2884.0,1.0,0.0,0.0);};
  i32 n=suit_baked_span(0,third,count,near_n,close_n,start,partial_n);
  i32 offset=suit_baked_bytes(third,count,near_n,close_n,start,partial_n);
  native_suit_gpu.execute(14,0,4.0,core.sint_to_float<f64>(n),5123.0,core.sint_to_float<f64>(offset));
  if(add_cull){native_suit_gpu.execute(11,0,2884.0,0.0,0.0,0.0);};
 }else{
  native_suit_gpu.execute(7,14,r,g,b,a);
  bool near=(command&8)!=0;
  native_suit_gpu.execute(24,if(near){3}else{4},34963.0,0.0,0.0,0.0);
  native_suit_gpu.execute(14,0,4.0,core.sint_to_float<f64>(if(near){near_n}else{count}),core.sint_to_float<f64>(index_type),0.0);
 };
 (interior<<1)+fabric
};
unit(i32,i32) suit_mesh_epoch=fn(finish,state){
 if(finish==0){native_suit_gpu.execute(1,16,0.0,0.0,0.0,0.0);}
 else{if((state>>1)!=0){native_suit_gpu.execute(1,17,0.0,0.0,0.0,0.0);};};
};
# OWNERSHIP: Use one persistent palette buffer; its updates borrow the native typed data only during the submission.
unit(i32,std.utf8) suit_palette_binding=fn(binding,name){
 unsafe{native_suit_gpu.block_binding(name.data,core.int_trunc<i32>(name.length),binding);};
};
unit(i32) suit_palette_prepare=fn(bytes){
 suit_palette_binding(3,"ApolloJoints");
 native_suit_gpu.execute(24,5,35345.0,0.0,0.0,0.0);
 native_suit_gpu.execute(45,0,35345.0,core.sint_to_float<f64>(bytes),35048.0,0.0);
};
unit() suit_palette_update=fn{
 native_suit_gpu.execute(24,5,35345.0,0.0,0.0,0.0);
 native_suit_gpu.execute(42,6,35345.0,0.0,0.0,0.0);
 suit_palette_use();
};
unit() suit_palette_use=fn{
 native_suit_gpu.execute(43,5,35345.0,3.0,0.0,0.0);
 native_suit_gpu.execute(44,0,8.0,0.0,0.0,0.0);
};
unit() suit_glove_submit=fn{
 native_suit_gpu.execute(0,0,0.0,0.0,0.0,0.0);
 native_suit_gpu.execute(46,23,7.0,0.0,0.0,0.0);
 native_suit_gpu.execute(46,24,8.0,0.0,0.0,0.0);
};
i32(i32,i32) suit_frame_shader=fn(stage,mode){
 i32 flags=suit_frame_flags(mode);
 if(stage==0){
  native_suit_gpu.execute(1,18,8.0,0.0,0.0,0.0);
  native_suit_gpu.execute(6,12,0.0,0.0,0.0,0.0);
  native_suit_gpu.execute(1,19,core.sint_to_float<f64>(flags&1),0.0,0.0,0.0);
  0
 }else{
  i32 inside=if((flags&2)!=0){1}else{0};
  native_suit_gpu.execute(1,20,core.sint_to_float<f64>(inside),0.0,0.0,0.0);
  native_suit_gpu.execute(1,13,0.0,0.0,0.0,0.0);
  native_suit_gpu.execute(1,17,0.0,0.0,0.0,0.0);
  inside
 }
};
unit(f64,f64,f64,f64,f64,f64) suit_helmet_shader=fn(fx,fy,fz,x,y,z){
 native_suit_gpu.execute(8,21,fx,fy,fz,0.0);
 native_suit_gpu.execute(8,22,x,y,z,0.0);
};
native_suit_palette=extern wasm "native_suit_palette" {f64(i32) read;};
f64(i32,i32,f64,f64,f64) suit_palette_project=fn(base,lane,x,y,z){
 native_suit_palette.read(base+lane)*x+native_suit_palette.read(base+lane+4)*y+
   native_suit_palette.read(base+lane+8)*z+native_suit_palette.read(base+lane+12)
};
unit(i32,f64,f64,f64) suit_helmet_pass=fn(mode,fx,fy,fz){
 if(suit_frame_shader(1,mode)!=0){
  i32 base=suit_helmet_palette_bound(0);
  f64 x=suit_helmet_anchor(1); f64 y=suit_helmet_anchor(2); f64 z=suit_helmet_anchor(3);
  suit_helmet_shader(fx,fy,fz,suit_palette_project(base,0,x,y,z),
   suit_palette_project(base,1,x,y,z),suit_palette_project(base,2,x,y,z));
 };
};
i32(i32,f64) suit_plume_shader=fn(stage,strength){
 if(stage==0){
  i32 present=suit_show_plume(strength);
  if(present!=0){
   native_suit_gpu.execute(10,0,0.0,0.0,0.0,0.0);
   native_suit_gpu.execute(11,0,3042.0,1.0,0.0,0.0);
   native_suit_gpu.execute(12,0,770.0,1.0,0.0,0.0);
   native_suit_gpu.execute(6,12,strength,0.0,0.0,0.0);
   native_suit_gpu.execute(1,11,0.0,0.0,0.0,0.0);
   native_suit_gpu.execute(22,4,1.0,0.0,0.0,0.0);
  };
  present
 }else{if(stage==1){
  native_suit_gpu.execute(11,0,3042.0,0.0,0.0,0.0);
  native_suit_gpu.execute(10,0,1.0,0.0,0.0,0.0);
  0
 }else{
  native_suit_gpu.execute(9,2,0.0,0.0,0.0,0.0);
  native_suit_gpu.execute(22,3,0.0,0.0,0.0,1.0);
  0
 }}
};
unit(i32,i32) suit_plume_draw=fn(joint,count){
 native_suit_gpu.execute(9,0,0.0,0.0,0.0,0.0);
 native_suit_gpu.execute(47,3,core.sint_to_float<f64>(joint),0.0,0.0,0.0);
 native_suit_gpu.execute(13,0,4.0,0.0,core.sint_to_float<f64>(count),0.0);
};
# OWNERSHIP: Baked suit and plume allocation sizes/attribute formats remain authored here.
unit(i32) suit_geometry_binding=fn(row){
 if(row<suit_vertex_binding(-1,0)){
  i32 stream=suit_vertex_binding(row,5);
  i32 slot=suit_vertex_binding(row,0);i32 width=suit_vertex_binding(row,1);
  i32 format=suit_vertex_binding(row,2);i32 stride=suit_vertex_binding(row,3);
  i32 offset=suit_vertex_binding(row,4);
  native_suit_gpu.execute(24,2+stream,34962.0,0.0,0.0,0.0);
  if(format==5126){native_suit_gpu.attribute(slot,width,format,0,stride,offset);}
  else{native_suit_gpu.integer_attribute(slot,width,format,stride,offset);};
  suit_geometry_binding(row+1);
 };
};
unit() suit_geometry_upload=fn{
 native_suit_gpu.execute(9,0,0.0,0.0,0.0,0.0);
 native_suit_gpu.execute(24,1,34963.0,0.0,0.0,0.0);
 native_suit_gpu.execute(41,4,34963.0,35044.0,0.0,0.0);
 native_suit_gpu.execute(24,2,34962.0,0.0,0.0,0.0);
 native_suit_gpu.execute(41,5,34962.0,35044.0,0.0,0.0);
 native_suit_gpu.execute(24,3,34962.0,0.0,0.0,0.0);
 native_suit_gpu.execute(41,6,34962.0,35044.0,0.0,0.0);
 suit_geometry_binding(0);
};
i32() suit_jet_upload=fn{
 native_suit_gpu.execute(9,0,0.0,0.0,0.0,0.0);
 native_suit_gpu.execute(24,1,34962.0,0.0,0.0,0.0);
 i32 count=plume.upload();
 native_suit_gpu.attribute(0,3,5126,0,20,0);
 native_suit_gpu.attribute(2,2,5126,0,20,12);
 count
};
view_math=extern wasm "apollo_camera_math" {unit(f64,f64,f64,f64) result;};
unit(f64,f64) suit_camera_basis=fn(heading,tilt){
 f64 heading_cos,f64 heading_sin=camera_trig.camera_basis(heading);
 f64 tilt_cos,f64 tilt_sin=camera_trig.camera_basis(tilt);
 view_math.result(heading_cos,heading_sin,tilt_cos,tilt_sin);
};
i32(i32,i32) suit_leg_step=fn(stage,lane){
 if(stage<0){3}else{if(lane==0){stage}else{if(lane==1){stage+1}
 else{if(lane==2){stage*3+1}else{stage*3+4}}}}
};
f64(i32) suit_helmet_anchor=fn(lane){
 if(lane==0){5.0}else{if(lane==1){0.215}else{if(lane==2){1.675}else{0.0}}}
};
batch=namespace orbital "visor/suit_batch.w";
i32(i32,i32) suit_vertex_binding=fn(row,lane){
 if(row<0){4}else{
  if(lane==0){if(row==2){5}else{row}}else{
   if(lane==1){if(row==2){4}else{if(row==3){1}else{3}}}else{
    if(lane==2){if(row==3){5121}else{5126}}else{
     if(lane==3){if(row==3){1}else{40}}else{
      if(lane==4){if(row==3){0}else{12*row}}else{if(row==3){1}else{0}}
     }
    }
   }
  }
 }
};
i32(i32) suit_batch=fn(n){batch.pack(null,n,0)};
i32(i32) suit_batch_upload=fn(n){
 i32 status=batch.pack(null,n,1);
 if(status!=0){suit_geometry_binding(0);};
 status
};
shell=namespace orbital "visor/suit_shell.w";
unit(i32,i32,i32) suit_tube=fn(c,s,p){shell.tube_surface(null,0,c,s,p);};
unit(f64,f64,f64,f64,f64,f64,f64) suit_box=fn(x,y,z,a,b,c,r){shell.box_surface(null,x,y,z,a,b,c,r);};
# OWNERSHIP: Exact draw inputs belong to the GPU palette submitted for the accepted frame.
f64[20] snap_initial_view=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
f64[20][4] snap_views=[snap_initial_view,snap_initial_view,snap_initial_view,snap_initial_view];
i32[7] snap_initial_flags=[0,0,0,0,0,0,0];
i32[7][4] snap_flags=[snap_initial_flags,snap_initial_flags,snap_initial_flags,snap_initial_flags];
f64[7] snap_initial_pose=[0.0,0.0,0.0,0.0,0.0,0.0,0.0];
f64[7][4] snap_pose=[snap_initial_pose,snap_initial_pose,snap_initial_pose,snap_initial_pose];
bool[4] snap_ready=[false,false,false,false];
i32(i32,i32) suit_snap_slot=fn(stock,slot){
 if(slot<1||slot>2){-1}else{(if(stock==0){0}else{2})+slot-1}
};
i32(i32) suit_snap_buffer=fn(id){if(id>=0&&id<4){id&1}else{-1}};
i32(i32) suit_snap_check=fn(i){if(i>=0&&i<4){if(snap_ready[core.int_extend<u64>(i)]){1}else{0}}else{0}};
unit(i32,i32,i32,i32,i32,i32,i32,i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) suit_snap_view=
 fn(slot,mode,stock,station,shadow,earth,third,hand,ex,ey,ez,heading,tilt,ox,oy,rx,ry,near,far,sx,sy,sz,gx,gy,lx,ly,lz,lw){
 if(slot>=0&&slot<4){
  u64 i=core.int_extend<u64>(slot);
  snap_ready[i]=false;
  snap_flags[i]=[mode,stock,station,shadow,earth,third,hand];
  snap_views[i]=[ex,ey,ez,heading,tilt,ox,oy,rx,ry,near,far,sx,sy,sz,gx,gy,lx,ly,lz,lw];
  suit_view_submit(mode,stock,station,shadow,earth,ex,ey,ez,heading,tilt,ox,oy,rx,ry,near,far,sx,sy,sz,gx,gy,lx,ly,lz,lw);
  suit_frame_shader(0,mode);
 };
};
unit(i32,f64,f64,f64,f64) suit_snap_pose=fn(slot,fx,fy,fz,strength){
 if(slot>=0&&slot<4){
  u64 i=core.int_extend<u64>(slot);
  if(suit_frame_shader(1,snap_flags[i][0])!=0){
   i32 base=suit_helmet_palette_bound(0);
   f64 x=suit_helmet_anchor(1);f64 y=suit_helmet_anchor(2);f64 z=suit_helmet_anchor(3);
   f64 ax=suit_palette_project(base,0,x,y,z);
   f64 ay=suit_palette_project(base,1,x,y,z);
   f64 az=suit_palette_project(base,2,x,y,z);
   snap_pose[i]=[fx,fy,fz,ax,ay,az,strength];
   suit_helmet_shader(fx,fy,fz,ax,ay,az);
  }else{snap_pose[i]=[fx,fy,fz,0.0,0.0,0.0,strength];};
  snap_ready[i]=true;
 };
};
unit(i32) suit_snap_resume=fn(slot){
 if(suit_snap_check(slot)!=0){
  u64 i=core.int_extend<u64>(slot);
  suit_view_submit(snap_flags[i][0],snap_flags[i][1],snap_flags[i][2],snap_flags[i][3],snap_flags[i][4],
   snap_views[i][0],snap_views[i][1],snap_views[i][2],snap_views[i][3],snap_views[i][4],snap_views[i][5],snap_views[i][6],
   snap_views[i][7],snap_views[i][8],snap_views[i][9],snap_views[i][10],snap_views[i][11],snap_views[i][12],snap_views[i][13],
   snap_views[i][14],snap_views[i][15],snap_views[i][16],snap_views[i][17],snap_views[i][18],snap_views[i][19]);
  suit_frame_shader(0,snap_flags[i][0]);
  suit_palette_use();
  if(suit_frame_shader(1,snap_flags[i][0])!=0){
   suit_helmet_shader(snap_pose[i][0],snap_pose[i][1],snap_pose[i][2],snap_pose[i][3],snap_pose[i][4],snap_pose[i][5]);
  };
 };
};
i32(i32,i32) suit_snap_mesh=fn(slot,count){
 if(suit_snap_check(slot)!=0){
  u64 i=core.int_extend<u64>(slot);
  suit_mesh_batch(count,snap_flags[i][0],snap_flags[i][5],snap_flags[i][6])
 }else{-1}
};
unit(i32,i32) suit_snap_plume=fn(slot,count){
 if(suit_snap_check(slot)!=0){suit_plume_pass(snap_pose[core.int_extend<u64>(slot)][6],count);};
};
unit(i32,f64,f64,f64,f64,f64,f64) suit_shell=fn(j,x,y,z,a,b,c){shell.surface(null,j,x,y,z,a,b,c);};
unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) avatar_local_trs=fn(tx,ty,tz,x,y,z,w,a,b,c){arm.local_trs(tx,ty,tz,x,y,z,w,a,b,c);};
suit=namespace orbital "visor/suit_pass.w";
# OWNERSHIP: Draw setup follows the WOSY pose; non-stock poses have no pressure grips.
f64(i32) suit_draw_defaults=fn(lane){if(lane==0){0.5674}else{if(lane==1){0.611}else{if(lane==2){0.5521}else{if(lane==3){1.0}else{if(lane==4){0.0}else{if(lane==5){1.002}else{0.10}}}}}}};
i32(i32) suit_frame_flags=fn(mode){if(mode==2){0}else{if(mode==1){3}else{1}}};
i32(i32) suit_skeleton_size=fn(stock){if(stock!=0){84}else{89}};
i32() suit_palette_floats=fn{suit_skeleton_size(0)*16};
i32(i32,i32,i32) suit_grip_lane=fn(stock,flags,lane){if(stock!=0){(flags>>(lane+1))&1}else{0}};
i32(i32,i32,i32,f64) suit_seat_mode=fn(third,transfer,stock,seat){
 suit.mode(third,transfer,stock,if(seat==1.0){1}else{0})
};
i32(i32) suit_add_equipment=fn(already_equipped){if(already_equipped==0){1}else{0}};
i32(i32) suit_plume_joints=fn(lane){if(lane<0){2}else{87+lane}};
unit(i32,i32) suit_plume_walk=fn(at,count){
 if(at<suit_plume_joints(-1)){
  suit_plume_draw(suit_plume_joints(at),count);
  suit_plume_walk(at+1,count);
 };
};
unit(f64,i32) suit_plume_pass=fn(strength,count){
 if(suit_plume_shader(0,strength)!=0){
  suit_plume_walk(0,count);
  suit_plume_shader(1,0.0);
 };
 suit_plume_shader(2,0.0);
};
f64(i32,f64) suit_active_grip=fn(mode,weight){if(mode==2){weight}else{0.0}};
i32(i32) suit_cull=fn(mode){if(mode==2){1}else{0}};
i32(i32,i32,i32,i32) suit_pass_mode=fn(a,b,c,d){suit.mode(a,b,c,d)};
i32(i32,i32,i32,i32) suit_pass_mesh=fn(a,b,c,d){suit.mesh(a,b,c,d)};
i32(i32,i32) suit_detail_range=fn(a,b){suit.detail_range(a,b)};
suit_mesh_view=extern wasm "suit_mesh_view" {
 i32(i32,i32) integer;
 i32(i32,i32,i32) range;
 f64(i32,i32) color;
 unit(i32) bind;
};
# OWNERSHIP: Each mesh row is a native handle and its facts. WOSY owns the entire draw sequence.
i32(i32,i32,i32,i32,i32,i32,i32) suit_mesh_walk=fn(at,count,mode,third,range,state,lens){
 if(at>=count){suit_mesh_epoch(1,state);lens}else{
  i32 command=suit_pass_mesh(mode,suit_mesh_view.integer(at,0),suit_mesh_view.integer(at,1),suit_mesh_view.integer(at,2));
  if(command==1){suit_mesh_walk(at+1,count,mode,third,range,state,at)}
  else{if(command==0){suit_mesh_walk(at+1,count,mode,third,range,state,lens)}else{
   suit_mesh_view.bind(at);
   i32 updated=suit_mesh_submit(state,mode,command,suit_mesh_view.integer(at,3),suit_mesh_view.integer(at,4),third,
    suit_mesh_view.integer(at,5),suit_mesh_view.integer(at,6),suit_mesh_view.integer(at,7),
    suit_mesh_view.range(at,range,0),suit_mesh_view.range(at,range,1),suit_mesh_view.integer(at,8),
    suit_mesh_view.color(at,0),suit_mesh_view.color(at,1),suit_mesh_view.color(at,2),suit_mesh_view.color(at,3));
   suit_mesh_walk(at+1,count,mode,third,range,updated,lens)
  }}
 }
};
i32(i32,i32,i32,i32) suit_mesh_batch=fn(count,mode,third,hand){
 suit_mesh_epoch(0,0);
 suit_mesh_walk(0,count,mode,third,suit_detail_range(mode,hand),0,-1)
};
i32(i32,i32,i32,i32,i32,i32,i32) suit_baked_span=fn(l,t,n,a,b,s,c){suit.baked_span(l,t,n,a,b,s,c)};
i32(i32,i32,i32,f64) suit_wrist_route=fn(stock,route,object,reach){
 if(stock==0&&object!=0){0}else{if(route==1){1}else{if(stock==0){3}else{if(route==2){2}else{if(reach!=0.0){3}else{0}}}}}
};
i32(f64,f64,f64) suit_direction_present=fn(x,y,z){
 if((x!=0.0&&x==x)||(y!=0.0&&y==y)||(z!=0.0&&z==z)){1}else{0}
};
i32(i32,i32) suit_contact_option=fn(provided,nonnull){if(provided==0){0}else{if(nonnull==0){1}else{2}}};
i32(i32,i32,i32) suit_pose_binding=fn(lane,side,operation){
 if(lane==0){if(operation!=0){1}else{0}}
 else{if(lane==1){if(side==0){-1}else{1}}
 else{if(lane==2){if(operation==0){0}else{16}}
 else{if(lane==3){(4+3*side+operation-1)*16}else{if(side!=0){0}else{if(operation!=0){1}else{2}}}}}}
};
f64(i32) suit_arm_extent=fn(lane){if(lane==0){0.276}else{if(lane==1){0.232}else{0.052}}};
# OWNERSHIP: Apollo joints and procedural palette records are solved parent first.
i32(i32,i32,i32,i32) suit_pose_step=fn(stage,slot,rail,mmu){
 if(slot<0){if(stage==0){2}else{6}}else{if(stage==0){if(slot==0){1}else{if(slot==1){2}else{0}}}
 else{if(slot==0){1}else{if(slot==1&&rail!=0){2}else{
 if(slot==2&&mmu!=0){3}else{if(slot==3){4}else{if(slot==4&&mmu!=0){5}else{if(slot==5){6}else{0}}}}
 }}}}
};
i32(i32,i32,i32) suit_direction=fn(rail,custom,contact){
 if(rail!=0&&contact!=0){1}else{if(custom!=0){2}else{3}}
};
i32(i32) suit_reach_step=fn(slot){if(slot<8){slot+1}else{0}};
i32(i32,i32,i32) suit_refit_step=fn(slot,side,shift){
 if(slot<=3){slot+1}else{if(side!=0){0}else{
 if(slot==4){5}else{if(shift==0){0}else{if(slot<=8){slot+1}else{0}}}
 }}
};
i32(i32,i32) suit_arm_step=fn(path,step){
 if(step<0){if(path==0){3}else{2}}else{if(step==0){1}else{if(step==1){2}else{if(path==0&&step==2){3}else{0}}}}
};
i32(i32,i32,i32) suit_pose_choice=fn(op,a,b){
 if(op==0){if(a!=0){1}else{if(b!=0){2}else{0}}}
 else{if(op==1){if(a!=0&&b==0){1}else{0}}
 else{if(op==2){if(a==0){1}else{0}}
 else{if(a!=0||b!=0){1}else{0}}}}
};
f64(i32,f64,f64,f64) suit_pose_blend=fn(op,first,second,third){
 if(op==0){if(second>0.0){1.0}else{third}}
 else{if(op==1){first+second}else{first*second}}
};
i32(i32,f64) suit_rig_control=fn(op,value){
 if(op==0){if(value>0.0){1}else{0}}
 else{if(op==1){if(value==0.0){1}else{0}}
 else{if(op==2){if(value==0.0){1}else{0}}else{if(op==4||value!=0.0){1}else{0}}}}
};
i32(f64) suit_show_plume=fn(a){suit.show_plume(a)};
plume=namespace orbital "visor/plume_mesh.w";
arm=namespace orbital "arm_pose.w";
unit(i32) avatar_world_basis=fn(k){arm.world_basis(k);};
unit() avatar_leg_aim=fn{arm.leg_aim();};
f64(f64) avatar_grip_strength=fn(value){arm.strength(value)};
unit(i32,i32,f64,f64) avatar_carry_target=fn(a,b,c,d){arm.carry_target(a,b,c,d);};
unit(i32,i32,f64,f64) avatar_carry_direction=fn(a,b,c,d){arm.carry_direction(a,b,c,d);};
unit() arm_wire=fn{arm.arm_wire();};
unit(i32,f64,f64,f64) arm_matrix=fn(k,p,q,r){arm.arm_matrix(k,p,q,r);};
unit(i32,f64,f64,f64) arm_vector=fn(k,p,q,r){arm.arm_vector(k,p,q,r);};
unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) arm_affine=fn(x,y,z,a,b,c,d,e,f,g,h,i){
 arm.emit(arm.packet(rig.v(x,y,z),rig.v(a,b,c),rig.v(d,e,f),rig.v(g,h,i)));
};
f64(i32) arm_measure=fn(kind){arm.arm_measure(kind)};
f64(i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) arm_span_error=fn(enabled,a,b,c,d,e,f,g,h,i,j,k,l){
 arm.span_error(enabled,a,b,c,d,e,f,g,h,i,j,k,l)
};
rig = namespace orbital "avatar_kinematics.w";
math = namespace orbital "presentation.w";
source = extern wasm "apollo_hand_input" {f64(i32,i32) field;};
scene = extern wasm "apollo_hand_scene" {f64(i32) visual_record_value;f64(i32,i32) eva_leg_sample;f64(i32) avatar_station_value;f64(i32,i32) field_grip;f64(i32) avatar_object_motion;f64(i32) debris_status;unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) avatar_object_pose;};
out = extern wasm "apollo_hand_view" {
    unit(i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) joint;
    unit(f64,f64,f64,f64,f64,f64,f64,f64,f64) motion;
    unit(f64,f64,f64,f64) debris;
    unit(f64,f64,f64) shift;
    unit(f64,f64,f64,f64,f64,f64) basis;
    unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,i32) grip;
};
rig.Vec rail_x=rig.v(-1.0,0.0,0.0);
rig.Vec world_y=rig.v(0.0,1.0,0.0);
rig.Vec world_x=rig.v(1.0,0.0,0.0);
rig.Vec zero=rig.v(0.0,0.0,0.0);
rig.Vec(i32,i32) vector=fn(group,index){rig.v(source.field(group,index),source.field(group,index+1),source.field(group,index+2))};
rig.Vec(rig.Vec,rig.Vec,f64) blend=fn(a,b,t){rig.mix(a,b,t)};
rig.Vec(rig.Vec,rig.Vec) tangent=fn(a,n){rig.normalized(rig.sub(a,rig.mul(n,rig.dot(a,n))))};
rig.Vec(rig.Vec,rig.Vec,f64) radial=fn(center,local,radius){rig.add(center,rig.v(local.x,radius*math.cos(local.z),radius*math.sin(local.z)))};
f64(f64) asin=fn(x){math.atan2(x,math.root_scaled(math.clamp(1.0-x*x,0.0,1.0),1.0))};
struct copy Contact {rig.Vec center;rig.Vec wrist;rig.Vec upward;rig.Vec forward;f64 radius;f64 theta;f64 progress;bool directional;}
struct copy Matrix {rig.Vec x;rig.Vec y;rig.Vec z;rig.Vec at;}
struct copy Segment {f64 y;f64 z;f64 dy;f64 dz;f64 start;f64 end;f64 radius;}
Segment empty={.y=0.0;.z=0.0;.dy=0.0;.dz=0.0;.start=0.0;.end=0.0;.radius=0.0;};
Segment[14] segments=[empty,empty,empty,empty,empty,empty,empty,empty,empty,empty,empty,empty,empty,empty];
f64(f64) f32_value=fn(x){core.float_extend<f64>(core.float_trunc<f32>(x))};
rig.Vec(Matrix,rig.Vec) transform=fn(m,p){rig.add(rig.add(rig.add(rig.mul(m.x,p.x),rig.mul(m.y,p.y)),rig.mul(m.z,p.z)),m.at)};
rig.Vec(Contact,rig.Vec,rig.Vec) local_fit=fn(c,from,to){
    rig.Vec delta=rig.sub(to,c.wrist);
    blend(from,rig.v(rig.dot(delta,rail_x),rig.dot(delta,c.upward),rig.dot(delta,c.forward)),c.progress)
};
unit(i32,Matrix,rig.Vec,rig.Vec,f64,f64,f64) assign=fn(j,m,a0,b0,start,end,radius){
    rig.Vec a=transform(m,a0);rig.Vec b=transform(m,b0);
    rig.Vec z=rig.normalized(rig.sub(b,a));
    rig.Vec x=rig.normalized(rig.cross(if(math.abs(z.y)>0.94){world_x}else{world_y},z));
    rig.Vec y=rig.cross(z,x);
    out.joint((12+j)*16,x.x,x.y,x.z,0.0,y.x,y.y,y.z,0.0,z.x,z.y,z.z,0.0,a.x,a.y,a.z,1.0);
    segments[core.int_extend<u64>(j)]={.y=f32_value(a.y);.z=f32_value(a.z);.dy=f32_value(z.y);.dz=f32_value(z.z);.start=start;.end=end;.radius=radius;};
};
f64[5][4] authored=[[-0.033,0.0,0.047,0.041,0.032],[-0.011,0.035,0.050,0.044,0.034],[0.012,0.025,0.047,0.042,0.033],[0.035,-0.02,0.041,0.038,0.029]];
f64(i32,i32) procedural_digit=fn(segment,field){
    if(segment==-1){12.0}else{
        if(segment<0||segment>=12){0.0}else{
            i32 digit=segment/3;i32 section=segment%3;
            if(field==0){authored[core.int_extend<u64>(digit)][core.int_extend<u64>(section+2)]}
            else{0.0124-core.sint_to_float<f64>(section)*0.0016-core.sint_to_float<f64>(digit)*0.0004}
        }
    }
};
catalog=namespace orbital "visor/suit_catalog.w";
unit(*!mesh_source.Tape,i32) catalog_digits=fn(t,i){
 if(i<12){
  catalog.digit_surface(if(t==null){null}else{&!(*t)},i,procedural_digit(i,0),procedural_digit(i,1));
  catalog_digits(if(t==null){null}else{&!(*t)},i+1);
 };
};
unit(*!mesh_source.Tape) catalog_body=fn(t){
 catalog.catalog_begin(if(t==null){null}else{&!(*t)});
 catalog.body_front(if(t==null){null}else{&!(*t)});
 catalog.digit_material(if(t==null){null}else{&!(*t)});
 catalog_digits(if(t==null){null}else{&!(*t)},0);
 catalog.body_tail(if(t==null){null}else{&!(*t)});
};
unit(*!mesh_source.Tape) catalog_equipment=fn(t){
 catalog.catalog_begin(if(t==null){null}else{&!(*t)});
 catalog.equipment(if(t==null){null}else{&!(*t)});
};
unit() suit_equipment_catalog=fn{catalog_equipment(null);};
unit() suit_body_catalog=fn{catalog_body(null);};
unit(*!mesh_source.Tape,i32) catalog_append=fn(t,body){
 if(body!=0){catalog_body(&!(*t));};
 catalog_equipment(&!(*t));
};
f64[4] blank_pigment=[0.0,0.0,0.0,0.0];
f64[4][11] blank_pigments=[blank_pigment,blank_pigment,blank_pigment,blank_pigment,blank_pigment,blank_pigment,
 blank_pigment,blank_pigment,blank_pigment,blank_pigment,blank_pigment];
i32(*mesh_source.Tape,mesh_source.Shape,i32) extent_shape=fn(t,v,bone){
 if(v.kind==0){
  if(bone==1){1584}else{if(bone==0){504}else{if(v.bounds[3]>=0.07){960}else{360}}}
 }else{if(v.kind==1){180}else{
  i32 n=v.point_count; i32 k=v.sides;
  if(n<=0||k<3){0}else{
   i32 cap0=if(v.caps!=0&&(*t).points[mesh_source.at(v.point_begin)*4+3]>0.0){(k-2)*3}else{0};
   i32 cap1=if(v.caps!=0&&(*t).points[mesh_source.at(v.point_begin+n-1)*4+3]>0.0){(k-2)*3}else{0};
   (n-1)*k*6+cap0+cap1
  }
 }}
};
unit(*!mesh_source.Tape,i32) geometry_extent=fn(t,i){
 if(i<(*t).shape_count){
  mesh_source.Shape v=mesh_source.shape_at(&(*t),i);
  u64 g=mesh_source.group_fields(v.group);
  (*t).groups[g+4]=(*t).groups[g+4]+extent_shape(&(*t),v,(*t).groups[g]);
  geometry_extent(&!(*t),i+1);
 };
};
i32(*!mesh_source.Tape,i32,i32) geometry_offsets=fn(t,i,offset){
 if(i>=(*t).group_count){offset}else{
  u64 g=mesh_source.group_fields(i);(*t).groups[g+5]=offset;
  geometry_offsets(&!(*t),i+1,offset+(*t).groups[g+4])
 }
};
unit(*!mesh_source.Product,i32,i32) geometry_write=fn(p,i,shape_count){
 if(i<shape_count){
  mesh_source.Shape v=mesh_source.product_shape_at(&(*p),i);u64 g=mesh_source.group_fields(v.group);
  i32 start=(*p).groups[g+5]+(*p).groups[g+6];
  (*p).vertex=start;
  if(v.kind==0){shell.surface(&!(*p),(*p).groups[g],v.bounds[0],v.bounds[1],v.bounds[2],v.bounds[3],v.bounds[4],v.bounds[5]);}
  else{if(v.kind==1){shell.box_surface(&!(*p),v.bounds[0],v.bounds[1],v.bounds[2],v.bounds[3],v.bounds[4],v.bounds[5],v.bounds[6]);}
  else{shell.tube_surface(&!(*p),v.point_begin,v.point_count,v.sides,v.caps);};};
  (*p).groups[g+6]=(*p).groups[g+6]+(*p).vertex-start;
  geometry_write(&!(*p),i+1,shape_count);
 };
};
bool(*mesh_source.Product,i32,i32) geometry_complete=fn(p,i,group_count){
 if(i>=group_count){true}else{
  u64 g=mesh_source.group_fields(i);
  (*p).groups[g+6]==(*p).groups[g+4]&&geometry_complete(p,i+1,group_count)
 }
};
i32(i32) suit_catalog_upload=fn(body){
 i32[1] empty_groups;i32[1] empty_headers;f64[1] empty_colors;f64[1] empty_bounds;f64[1] empty_points;
 mesh_source.Tape scan={.phase=0;.shape_count=0;.group_count=0;.group_base=0;.point_count=0;.open_shape=0;
  .groups=empty_groups;.colors=empty_colors;.headers=empty_headers;.bounds=empty_bounds;.points=empty_points;.palette=blank_pigments;};
 catalog_append(&!scan,body);
 u64 commands=mesh_source.at(scan.shape_count);
 u64 group_lanes=commands*7;u64 color_lanes=commands*4;
 u64 header_lanes=commands*6;u64 bound_lanes=commands*7;
 u64 point_lanes=mesh_source.at(scan.point_count)*4;
 i32[group_lanes] groups;f64[color_lanes] colors;i32[header_lanes] headers;f64[bound_lanes] bounds;f64[point_lanes] points;
 mesh_source.Tape tape={.phase=1;.shape_count=0;.group_count=0;.group_base=0;.point_count=0;.open_shape=0;
  .groups=groups;.colors=colors;.headers=headers;.bounds=bounds;.points=points;.palette=blank_pigments;};
 catalog_append(&!tape,body);
 geometry_extent(&!tape,0);
 u64 vertex_lanes=mesh_source.at(geometry_offsets(&!tape,0,0))*6;
 f64[vertex_lanes] rows;
 i32 groups_used=tape.group_count; i32 shapes_used=tape.shape_count;
 mesh_source.Product product={.groups=tape.groups;.colors=tape.colors;.headers=tape.headers;.bounds=tape.bounds;.rows=rows;.points=tape.points;.vertex=0;};
 geometry_write(&!product,0,shapes_used);
 if(!geometry_complete(&product,0,groups_used)){0}else{
  i32 status=batch.pack(&product,groups_used,1);
  if(status!=0){suit_geometry_binding(0);};
  status
 }
};
unit(i32,i32,Matrix,Contact,rig.Vec,f64,f64) finger=fn(d,j,m,c,local,angle,t){
    if(j<3){
        u64 i=core.int_extend<u64>(d);u64 k=core.int_extend<u64>(j);
        f64 l=authored[i][k+2];f64 splay=authored[i][0];f64 r=c.radius+0.019;
        rig.Vec next=rig.add(local,rig.v(0.0,-math.sin(angle)*l,math.cos(angle)*l));
        f64 dt=if(c.progress>0.0){2.0*asin(l/(2.0*r))}else{0.0};
        rig.Vec a=if(c.progress>0.0){local_fit(c,local,radial(c.center,rig.v(0.023-splay,0.0,t),r))}else{local};
        rig.Vec b=if(c.progress>0.0){local_fit(c,next,radial(c.center,rig.v(0.023-splay,0.0,t-dt),r))}else{next};
        assign(d*3+j,m,a,b,-0.05*l,1.05*l,procedural_digit(d*3+j,1));
        finger(d,j+1,m,c,next,angle+0.38,t-dt);
    };
};
unit(i32,Matrix,Contact) fingers=fn(d,m,c){
    if(d<4){
        u64 i=core.int_extend<u64>(d);
        f64 s=authored[i][0];f64 bias=authored[i][1];
        finger(d,0,m,c,rig.v(s,0.003,0.067),0.19-bias,c.theta+bias);
        fingers(d+1,m,c);
    };
};
unit(Matrix,Contact) fit_digits=fn(m,c){
    fingers(0,m,c);
    rig.Vec a=rig.v(-0.039,-0.018,0.032);rig.Vec b=rig.v(-0.051,-0.031,0.056);rig.Vec d=rig.v(-0.049,-0.069,0.072);
    if(c.progress>0.0){
        f64 r=c.radius+0.022;
        a=local_fit(c,a,radial(c.center,rig.v(0.076,0.0,0.58),r));
        b=local_fit(c,b,radial(c.center,rig.v(0.076,0.0,0.91),r));
        d=local_fit(c,d,radial(c.center,rig.v(0.076-0.007,0.0,1.59),r));
    };
    assign(12,m,a,b,-0.005,0.041,0.015);
    assign(13,m,b,d,-0.005,0.037,0.013);
};
bool(i32,rig.Vec,rig.Vec,f64,f64) clear=fn(j,center,normal,radius,shift){
    if(j>=14){true}else{
        Segment s=segments[core.int_extend<u64>(j)];
        f64 y=s.y-center.y+normal.y*shift;f64 z=s.z-center.z+normal.z*shift;
        f64 d=s.dy*s.dy+s.dz*s.dz;
        f64 t=math.clamp(if(d!=0.0){-(y*s.dy+z*s.dz)/d}else{s.start},s.start,s.end);
        f64 rr=radius+s.radius+0.0022;
        f64 cy=y+s.dy*t;f64 cz=z+s.dz*t;
        if(cy*cy+cz*cz>=rr*rr){clear(j+1,center,normal,radius,shift)}else{false}
    }
};
f64(i32,rig.Vec,rig.Vec,f64,f64,f64) bisect=fn(pass,center,normal,radius,a,b){
    if(pass>=9){b}else{
        f64 m=(a+b)*0.5;
        if(clear(0,center,normal,radius,m)){bisect(pass+1,center,normal,radius,a,m)}else{bisect(pass+1,center,normal,radius,m,b)}
    }
};
struct copy HandFit {bool shifted;rig.Vec delta;}
HandFit(arm.M,Contact,rig.Vec,bool,i32,bool,f64) fit_hand=fn(matrix,c,eye,known,rail,refit,reach){
    Matrix m={.x=matrix.x;.y=matrix.y;.z=matrix.z;.at=matrix.at;};
    HandFit result={.shifted=false;.delta=zero;};
    if(known||refit){fit_digits(m,c);};
    if(!refit&&(known||rail==1||rail==2)&&reach<0.70&&math.abs(m.at.x-c.center.x)<0.55){
        rig.Vec delta=rig.sub(m.at,c.center);
        if(math.norm(0.0,delta.y,delta.z)<0.31){
            if(!known){fit_digits(m,c);};
            rig.Vec near=rig.sub(if(known){c.wrist}else{eye},c.center);
            rig.Vec normal=rig.normalized(rig.v(0.0,near.y,near.z));
            f64 r=if(known){c.radius}else{0.087};
            if(!clear(0,c.center,normal,r,0.0)){
                result={.shifted=true;.delta=rig.mul(normal,bisect(0,c.center,normal,r,0.0,0.245));};
            };
        };
    };
    result
};
unit(i32,i32,i32,f64,f64,f64,f64) rail_hand=fn(known,rail,refit,reach,theta,radius,weight){
    arm.M matrix=arm.packet(vector(0,0),vector(0,4),vector(0,8),vector(0,12));
    rig.Vec center=if(known!=0){vector(1,0)}else{rig.v(-0.18,-0.57,if(rail==1){-1.59}else{-3.43})};
    Contact c={.center=center;.wrist=if(known!=0){vector(2,0)}else{zero};.upward=if(known!=0){vector(3,0)}else{zero};.forward=if(known!=0){vector(4,0)}else{zero};.radius=radius;.theta=theta;.progress=if(known!=0){weight}else{0.0};.directional=false;};
    HandFit result=fit_hand(matrix,c,vector(5,0),known!=0,rail,refit!=0,reach);
    if(result.shifted){out.shift(result.delta.x,result.delta.y,result.delta.z);};
};
i32(f64,f64,i32,f64,f64) rail_valid=fn(eva,entry,apollo,stage,leg){rig.rail_valid(eva,entry,apollo,stage,leg)};
rig_frame=extern wasm "native_numeric_record" {f64(i32) number_at;i32(i32) present;};
rig_result=extern wasm "apollo_rig_record" {unit(i32,f64,f64,f64,f64,f64,f64,f64,f64,f64) lanes;};
f64(i32) rig_number=fn(i){rig_frame.number_at(i)};
f64(i32) rig_control_input=fn(i){
 f64 value=rig_number(i);
 if(value==value&&value!=0.0){value}else{0.0}
};
f64(i32,f64) asset_optional_lane=fn(i,fallback){
 if(rig_frame.present(i)!=0){rig_number(i)}else{fallback}
};
unit(i32) avatar_asset_transform=fn(explicit){
 if(explicit!=0){
  arm.emit_matrix(rig_number(0),rig_number(1),rig_number(2),rig_number(3),rig_number(4),rig_number(5),rig_number(6),rig_number(7),
   rig_number(8),rig_number(9),rig_number(10),rig_number(11),rig_number(12),rig_number(13),rig_number(14),rig_number(15));
 }else{
  arm.local_trs(asset_optional_lane(0,0.0),asset_optional_lane(1,0.0),asset_optional_lane(2,0.0),
   asset_optional_lane(3,0.0),asset_optional_lane(4,0.0),asset_optional_lane(5,0.0),asset_optional_lane(6,1.0),
   asset_optional_lane(7,1.0),asset_optional_lane(8,1.0),asset_optional_lane(9,1.0));
 };
};
unit(i32,i32) suit_rig_frame=fn(family,variant){
 if(family==0){
  i32 rail=rail_valid(rig_number(15),rig_number(29),variant,rig_number(19),rig_number(16));
  rig_result.lanes(9,rig_number(0),rig_number(1),rig_number(2),rig_number(12),rig_number(13),rig_number(14),rig_number(8),rig_number(19),core.sint_to_float<f64>(rail));
 };
 if(family==1){
  f64 yaw=rig_number(3);f64 pitch=rig_number(4);
  rig_result.lanes(4,if(rig_frame.present(21)!=0){rig_number(21)}else{yaw},if(rig_frame.present(22)!=0){rig_number(22)}else{pitch},yaw,pitch,0.0,0.0,0.0,0.0,0.0);
 };
 if(family==2){
  rig_result.lanes(5,rig_control_input(33),rig_control_input(34),rig_control_input(35),rig_control_input(36),rig_control_input(8),0.0,0.0,0.0,0.0);
 };
};
f64(f64,f64,f64,f64,f64,f64,f64) rail_roll=fn(ax,ay,az,fx,fy,fz,swing){
    rig.Vec forward=rig.v(fx,fy,fz);
    rig.Vec along=tangent(rig.v(ax,ay,az),forward);rig.Vec normal=tangent(rail_x,forward);
    if(rig.length(along)>0.1&&rig.length(normal)>0.1){math.atan2(rig.dot(rig.cross(along,normal),forward),rig.dot(along,normal))*swing}else{0.0}
};
unit(f64,f64,f64,f64,f64,f64,f64) rail_palm=fn(ox,oy,oz,fx,fy,fz,alignment){
    rig.Vec hand=rig.v(fx,fy,fz);rig.Vec x=tangent(blend(rig.v(ox,oy,oz),rail_x,alignment),hand);rig.Vec y=rig.cross(hand,x);
    out.basis(x.x,x.y,x.z,y.x,y.y,y.z);
};
i32(i32,f64) ambient_grip=fn(side,palm_depth){
    if(scene.field_grip(side,0)!=1.0){0}else{
        f64 id=scene.field_grip(2,0);
        rig.Vec handle=rig.v(scene.field_grip(side,1),scene.field_grip(side,2),scene.field_grip(side,3));
        rig.Vec normal=rig.v(scene.field_grip(side,4),scene.field_grip(side,5),scene.field_grip(side,6));
        f64 depth=if(id==8013.0&&palm_depth>0.0){palm_depth}else{0.052};
        rig.Vec at=rig.add(handle,rig.mul(normal,depth));
        rig.Vec inward=rig.mul(normal,-1.0);
        out.grip(handle.x,handle.y,handle.z,at.x,at.y,at.z,inward.x,inward.y,inward.z,1.0,scene.field_grip(side,7),2);
        1
    }
};
f64(i32,f64,f64) apple_collar=fn(side,requested,chain){
    if(scene.field_grip(2,0)==8013.0&&scene.field_grip(side,0)==1.0&&requested>chain-0.0005){
        math.clamp((requested-chain+0.001)*1.6,0.0,0.028)
    }else{0.0}
};

f64(i32,f64) arm_reach=fn(side,value){if(side==0){math.clamp(value,0.0,1.0)}else{0.0}};
i32(i32,i32,i32,f64,f64) arm_route=fn(stock,side,contact,reach,deck){
 i32 rail=if(contact!=0&&((stock==1&&reach>0.0)||(stock==0&&side==0))){1}else{
  if(stock==1&&reach>0.0&&deck==0.0){2}else{0}
 };
 rail+(if(side==0&&reach==0.0&&stock==1){4}else{0})+(if(reach==0.0&&deck==1.0){8}else{0})
     +(if(side==0&&reach==0.0&&deck==1.0){16}else{0})
};
i32(i32,i32,f64,f64) pose_contact=fn(stock,option,grip,deck){
 if(stock!=0&&grip>0.0&&deck==1.0&&option!=1){2}else{if(option==0){1}else{0}}
};
i32(i32,i32,i32,i32,f64) pose_grip=fn(route,ambient,debris,mounted,fit){
 (if((route&16)!=0&&ambient==0&&debris==0){1}else{0})+
 (if(mounted!=0&&fit>0.0){2}else{0})+
 (if(ambient!=0){4}else{0})
};
i32(i32,i32,f64,f64) pose_rail=fn(contact,side,reach,stage){
 (if(contact!=0&&reach!=0.0){1}else{0})+
 (if(contact!=0&&side==0){2}else{0})+
 (if(stage==3.0){4}else{0})
};
i32(i32,i32,i32,i32,i32) mmu_thumb_find=fn(i,count,wanted,seen,thumb){
 if(i>=count){if(seen==16383){thumb}else{-1}}else{
  i32 flags=core.float_to_sint_trunc<i32>(source.field(0,i));
  if((flags&3)!=wanted){mmu_thumb_find(i+1,count,wanted,seen,thumb)}else{
   i32 bend=(flags>>5)&15;
   if((flags&8192)!=0){
    if(thumb>=0){-1}else{mmu_thumb_find(i+1,count,wanted,seen,i)}
   }else{if(bend==0){mmu_thumb_find(i+1,count,wanted,seen,thumb)}else{
    i32 mask=1<<(bend-1);
    if((seen&mask)!=0){-1}else{mmu_thumb_find(i+1,count,wanted,seen|mask,thumb)}
   }}
  }
 }
};
i32(i32,i32,i32) mmu_thumb=fn(count,side,profile){
 if(profile==14){mmu_thumb_find(0,count,side+1,0,-1)}else{-1}
};
unit() object_grip=fn{
 f64 w=scene.avatar_object_motion(7);
 if(w>0.002){out.motion(scene.avatar_object_motion(0),scene.avatar_object_motion(1),scene.avatar_object_motion(2),
   scene.avatar_object_motion(3),scene.avatar_object_motion(4),scene.avatar_object_motion(5),scene.avatar_object_motion(6),w,scene.avatar_object_motion(8));};
};
unit() debris_reach=fn{
 f64 w=scene.debris_status(11);
 if(w>0.0){out.debris(scene.debris_status(8),scene.debris_status(10),scene.debris_status(9),w);};
};
f64(f64,f64,f64,f64,f64) finger_bend=fn(open,rail,closure,controller,fit){open+rail+0.58*closure+controller*fit};
i32(i32,i32,i32) suit_joint_route=fn(op,tag,skin){
 if(op==0){(tag&3)-1}else{if(op==1){if((tag/4&7)!=0){1}else{0}}
 else{if(op==2){skin/32}else{1<<(skin%32)}}}
};
# OWNERSHIP: The port provides read-only tags, indices and inverse-bind matrix lanes.
rig.Vec(i32,i32) stock_joint_axis=fn(skin,offset){
 rig.Vec raw=rig.v(source.field(skin+2,offset),source.field(skin+2,offset+1),source.field(skin+2,offset+2));
 f64 square=rig.dot(raw,raw);
 if(square>0.0&&square-square==0.0){rig.normalized(raw)}else{rig.v(0.0,0.0,0.0)}
};
unit(i32,i32,i32,rig.Vec) stock_joint_row=fn(group,kind,skin,axis){
 rig_result.lanes(6,core.sint_to_float<f64>(group),source.field(1,skin),core.sint_to_float<f64>(kind),
   axis.x,axis.y,axis.z,0.0,0.0,0.0);
};
unit(i32,i32) stock_knuckle_rows=fn(i,count){
 if(i<count){
  i32 tag=core.float_to_sint_trunc<i32>(source.field(0,i));
  i32 side=suit_joint_route(0,tag,i);
  if(side>=0&&suit_joint_route(1,tag,i)!=0){stock_joint_row(side+1,tag,i,stock_joint_axis(i,0));};
  stock_knuckle_rows(i+1,count);
 };
};
i32(i32) suit_stock_hand_plan=fn(count){
 if(count!=suit_skeleton_size(1)){0}else{
  i32 a=mmu_thumb(count,0,14);i32 b=mmu_thumb(count,1,14);
  if(a<0||b<0){0}else{
   rig.Vec aa=stock_joint_axis(a,4);rig.Vec bb=stock_joint_axis(b,4);
   if(suit_direction_present(aa.x,aa.y,aa.z)==0||suit_direction_present(bb.x,bb.y,bb.z)==0){0}else{
    stock_joint_row(0,0,a,aa);stock_joint_row(0,1,b,bb);
    stock_knuckle_rows(0,count);
    1
   }
  }
 }
};
glove_view=extern wasm "apollo_glove_view" {
 i32(i32) tag;
 unit(i32,i32,i32,i32) words;
};
i32(i32,i32,i32) pressure_word=fn(side,ix,end){
 if(ix>=end){0}else{
  i32 tag=glove_view.tag(ix);
  i32 bit=if(suit_joint_route(0,tag,ix)==side){suit_joint_route(3,tag,ix)}else{0};
  bit|pressure_word(side,ix+1,end)
 }
};
i32(i32,i32,i32) pressure_part=fn(side,word,count){
 i32 begin=word*32;
 i32 end=if(count<begin+32){count}else{begin+32};
 pressure_word(side,begin,end)
};
unit(i32,i32) suit_glove_masks=fn(stock,count){
 if(stock!=0){
  glove_view.words(0,pressure_part(0,0,count),pressure_part(0,1,count),pressure_part(0,2,count));
  glove_view.words(1,pressure_part(1,0,count),pressure_part(1,1,count),pressure_part(1,2,count));
 }else{
  glove_view.words(0,0,0,0);glove_view.words(1,0,0,0);
 };
};
i32(i32,i32) suit_hand_asset=fn(stock,count){
 if(stock!=0&&suit_stock_hand_plan(count)==0){0}else{
  suit_glove_masks(stock,count);
  1
 }
};
i32(i32) suit_helmet_palette_bound=fn(edge){
 i32 joint=core.float_to_sint_trunc<i32>(suit_helmet_anchor(0));
 (joint+edge)*16
};
i32(i32,i32,i32,i32,i32,i32) suit_baked_bytes=fn(t,n,a,b,s,c){suit.baked_span(1,t,n,a,b,s,c)*2};
f64[4] unlit_earth_lanes=[0.0,0.0,0.0,0.0];
f64(i32) suit_unlit_earth=fn(lane){
 if(lane>=0&&lane<4){unlit_earth_lanes[core.int_extend<u64>(lane)]}else{0.0}
};
digit_input=extern wasm "apollo_digit_input" {f64(i32,i32) sample;};
f64(i32,i32,f64,f64) suit_digit_input=fn(tag,mounted,closure,fit){
 i32 joint=tag/4%8-1;
 i32 bend=tag/32%16;
 i32 held_index=tag/512%16;
 f64 opened=digit_input.sample(0,joint);
 f64 held=if(held_index==0){0.0}else{digit_input.sample(1,held_index-1)};
 f64 controller=if(mounted!=0&&bend!=0){digit_input.sample(2,bend-1)}else{0.0};
 finger_bend(opened,held,closure,controller,fit)
};

pose_io=extern wasm "apollo_solve_view" {
 f64(i32,i32,i32) read;
 f64(i32,i32,i32,i32) pose_fact;
 unsafe i32(*?u8,i32,*?u8,i32) joint_index;
 i32() select_contact;
 i32(i32) knuckle_count;
 f64(i32,i32,i32) knuckle_row;
 unit(i32,i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) write;
 unit(i32,i32,f64,f64,f64) report_vector;
 unit(i32,i32,f64) report_scalar;
};
joint_std=namespace std "bootstrap.w";
joint_std.utf8[12] joint_names=["Neck","UpperLeg","LowerLeg","FootAnkle","FootBall","ArmUpper","ArmLower","HandWrist","HandPalm","Shoulder","HandIndexMetacarpal","HandLittleMetacarpal"];
i32(i32,i32) joint_index=fn(side,part){
 joint_std.utf8 prefix=if(side==0){"Left"}else{if(side==1){"Right"}else{""}};
 joint_std.utf8 suffix=joint_names[core.int_extend<u64>(part)];
 unsafe{pose_io.joint_index(prefix.data,core.int_trunc<i32>(prefix.length),suffix.data,core.int_trunc<i32>(suffix.length))}
};
i32 native_rig_frame=0;
f64(i32,i32,i32) rig_read=fn(kind,side,lane){
 if(kind==0&&native_rig_frame!=0){if(native_rig_frame==2&&lane>=0&&lane<3){0.0}else{scene.visual_record_value(lane)}}
 else{if(kind==11){
  if(lane<2){pose_io.pose_fact(2,side,lane,0)}else{if(lane==5){rig.mmu_grasp_fact(side,21)}else{pose_io.pose_fact(2,side,2,lane-2)}}
 }else{pose_io.read(kind,side,lane)}}
};
arm.M(i32) native_grasp_mount=fn(side){
 rig.Vec origin=rig.v(rig.mmu_grasp_fact(side,0),rig.mmu_grasp_fact(side,1),rig.mmu_grasp_fact(side,2));
 rig.Vec authored_rotation=rig.v(rig.mmu_grasp_fact(side,3),rig.mmu_grasp_fact(side,4),rig.mmu_grasp_fact(side,5));
 arm.M orientation=arm.rotation(authored_rotation,rig.mmu_grasp_fact(side,6));
 arm.packet(orientation.x,orientation.y,orientation.z,origin)
};
rig.Vec(i32,i32,i32) pose_vec=fn(kind,side,start){rig.v(rig_read(kind,side,start),rig_read(kind,side,start+1),rig_read(kind,side,start+2))};
arm.M(i32,i32,i32) pose_matrix=fn(kind,side,start){
 arm.packet(pose_vec(kind,side,start),pose_vec(kind,side,start+4),pose_vec(kind,side,start+8),pose_vec(kind,side,start+12))
};
f64(i32) frame_lane=fn(i){rig_read(0,0,i)};
arm.M(i32) joint_matrix=fn(j){pose_matrix(8,j,0)};
rig.Vec(i32) joint_origin=fn(j){pose_vec(8,j,12)};
unit(i32,rig.Vec) publish_head=fn(lane,p){pose_io.report_vector(2,lane,p.x,p.y,p.z);};
unit(i32,i32,rig.Vec) pose_report=fn(side,lane,p){pose_io.report_vector(side,lane,p.x,p.y,p.z);};
unit(i32,i32,arm.M) pose_write=fn(kind,j,m){pose_io.write(kind,if(kind==2){j*16}else{j},m.x.x,m.x.y,m.x.z,0.0,m.y.x,m.y.y,m.y.z,0.0,m.z.x,m.z.y,m.z.z,0.0,m.at.x,m.at.y,m.at.z,1.0);};
suit_equipment=namespace orbital "apollo_equipment.w";
struct copy PoseControl {rig.Vec stem;rig.Vec handle;arm.M mount;f64 fit;}
PoseControl(arm.M,i32) pose_control=fn(gear,side){
 i32 lane=33+side*2;
 rig.Control control=suit_equipment.station_control(side,frame_lane(lane),frame_lane(lane+1));
 f64 g=math.clamp(frame_lane(8)/0.22,0.0,1.0);
 PoseControl result={.stem=control.stem;.handle=control.handle;.mount=suit_equipment.mount(gear,control);.fit=if(side==0){1.0-g*g*(3.0-2.0*g)}else{1.0};};result
};
f64(arm.M,arm.M,arm.M) pose_equip=fn(gear,left,right){
 suit_equipment.Exhaust exhaust=suit_equipment.exhaust_pose(gear,frame_lane(23),frame_lane(24),frame_lane(25));
 pose_write(2,84,gear);
 if(exhaust.visible){pose_write(2,87,exhaust.left);pose_write(2,88,exhaust.right);};
 pose_write(2,85,left);pose_write(2,86,right);
 exhaust.intensity
};
f64 plume_after_pose=0.0;
f64() suit_solution_plume=fn{plume_after_pose};
f64(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) suit_equipment_probe=fn(ax,ay,az,bx,by,bz,cx,cy,cz,x,y,z){
 arm.M gear=arm.packet(rig.v(ax,ay,az),rig.v(bx,by,bz),rig.v(cx,cy,cz),rig.v(x,y,z));
 PoseControl left=pose_control(gear,0);PoseControl right=pose_control(gear,1);
 pose_equip(gear,left.mount,right.mount)
};
rig.Grip(Contact,bool) pose_grip_data=fn(c,known){
 rig.Grip g={.active=known;.center=c.center;.radius=c.radius;.theta=c.theta;.wrist=c.wrist;.inward=c.forward;.progress=c.progress;};g
};
bool(i32) pose_select_contact=fn(choice){
 if(choice==0){pose_io.select_contact()!=0}else{if(choice==3){scene.avatar_station_value(0)!=0.0}else{
  i32 variant=if(choice==2){1}else{0};
  i32 valid=rig.rail_valid(frame_lane(15),frame_lane(29),variant,frame_lane(19),frame_lane(16));
  rig.compute_grip(frame_lane(0),frame_lane(1),frame_lane(2),frame_lane(12),frame_lane(13),frame_lane(14),frame_lane(8),frame_lane(19),valid);
  rig.grip_value(0)!=0.0
 }}
};
f64(i32,i32) contact_record_lane=fn(choice,lane){if(choice==3){scene.avatar_station_value(lane)}else{rig.grip_value(lane)}};
rig.Vec(i32,i32) native_contact_vector=fn(choice,lane){
 rig.v(contact_record_lane(choice,lane),contact_record_lane(choice,lane+1),contact_record_lane(choice,lane+2))
};
rig.Vec(i32) external_contact_vector=fn(field){rig.v(pose_io.pose_fact(0,0,field,0),pose_io.pose_fact(0,0,field,1),pose_io.pose_fact(0,0,field,2))};
Contact(bool,i32,i32) pose_contact_data=fn(known,rail,choice){
 if(!known){
  Contact c={.center=rig.v(-0.18,-0.57,if(rail==1){-1.59}else{-3.43});.wrist=zero;.upward=zero;
   .forward=zero;.radius=0.0;.theta=0.0;.progress=0.0;.directional=false;};c
 }else{if(choice==0){
  Contact c={.center=external_contact_vector(0);.wrist=external_contact_vector(1);.upward=external_contact_vector(2);
   .forward=external_contact_vector(3);.radius=pose_io.pose_fact(0,0,4,0);.theta=pose_io.pose_fact(0,0,5,0);
   .progress=pose_io.pose_fact(0,0,6,0);.directional=pose_io.pose_fact(0,0,7,0)!=0.0;};c
 }else{
  Contact c={.center=native_contact_vector(choice,1);.wrist=native_contact_vector(choice,6);.upward=native_contact_vector(choice,13);
   .forward=native_contact_vector(choice,9);.radius=contact_record_lane(choice,4);.theta=contact_record_lane(choice,5);
   .progress=contact_record_lane(choice,12);.directional=true;};c
 }}
};
struct copy Carry {bool shown;rig.Vec wrist;rig.Vec palm;f64 weight;f64 closure;}
Carry empty_carry={.shown=false;.wrist=zero;.palm=zero;.weight=0.0;.closure=0.0;};
Carry(i32,f64) pose_ambient=fn(side,palm_depth){
 if(scene.field_grip(side,0)!=1.0){
  f64 weight=scene.field_grip(side,8);
  if(weight<=0.0){empty_carry}else{
   rig.Vec anchor=rig.v(scene.field_grip(side,9),scene.field_grip(side,10),scene.field_grip(side,11));
   rig.Vec outward=rig.v(scene.field_grip(side,12),scene.field_grip(side,13),scene.field_grip(side,14));
   Carry released={.shown=true;.wrist=rig.add(anchor,rig.mul(outward,0.052));.palm=rig.mul(outward,-1.0);.weight=weight;.closure=0.96*weight;};released
  }
 }else{
  f64 id=scene.field_grip(2,0);
  rig.Vec handle=rig.v(scene.field_grip(side,1),scene.field_grip(side,2),scene.field_grip(side,3));
  rig.Vec normal=rig.v(scene.field_grip(side,4),scene.field_grip(side,5),scene.field_grip(side,6));
  f64 depth=if(id==8013.0&&palm_depth>0.0){palm_depth}else{0.052};
  Carry m={.shown=true;.wrist=rig.add(handle,rig.mul(normal,depth));.palm=rig.mul(normal,-1.0);.weight=1.0;.closure=scene.field_grip(side,7);};m
 }
};
Carry(rig.Vec,rig.Vec,rig.Vec,rig.Vec) pose_object=fn(a,rest,pole,forward){
 scene.avatar_object_pose(a.x,a.y,a.z,rest.x,rest.y,rest.z,pole.x,pole.y,pole.z,forward.x,forward.y,forward.z);
 f64 weight=scene.avatar_object_motion(7);
 if(weight<=0.002||!(weight==weight)){empty_carry}else{
  Carry m={.shown=true;.wrist=rig.v(scene.avatar_object_motion(0),scene.avatar_object_motion(1),scene.avatar_object_motion(2));
   .palm=rig.v(scene.avatar_object_motion(3),scene.avatar_object_motion(4),scene.avatar_object_motion(5));
   .weight=weight;.closure=scene.avatar_object_motion(6);};m
 }
};
Carry(Carry,Carry) pose_acquire_blend=fn(prior,arriving){
 f64 w=arriving.weight+prior.weight*(1.0-arriving.weight);
 if(w<=0.0){empty_carry}else{
  f64 acquire_part=arriving.weight/w;
  Carry mixed={.shown=true;.wrist=rig.mix(prior.wrist,arriving.wrist,acquire_part);.palm=rig.normalized(rig.mix(prior.palm,arriving.palm,acquire_part));
    .weight=w;.closure=prior.closure*(1.0-arriving.weight)+arriving.closure;};mixed
 }
};
rig.Vec(rig.Vec,Carry,rig.Vec,bool,f64) pose_forward=fn(controller,motion,rail,align,weight){
 if(motion.shown){rig.normalized(rig.mix(controller,motion.palm,motion.weight))}
 else{if(align){rig.normalized(rig.mix(controller,rail,weight))}else{controller}}
};
rig.Vec(rig.Vec,Carry,rig.Vec,f64) pose_target=fn(rest,motion,debris,weight){
 if(motion.shown){rig.mix(rest,motion.wrist,motion.weight)}else{if(weight>0.0){rig.mix(rest,debris,weight)}else{rest}}
};
rig.Vec(rig.Axes,rig.Vec) pose_leg_axes=fn(axes,p){rig.add(rig.add(rig.mul(axes.right,p.x),rig.mul(axes.up,p.y)),rig.mul(axes.forward,p.z))};
rig.Vec(i32,i32) pose_leg_sample=fn(side,lane){
 rig.v(scene.eva_leg_sample(side,lane),scene.eva_leg_sample(side,lane+1),scene.eva_leg_sample(side,lane+2))
};
unit(i32,i32,rig.Axes,rig.Vec) pose_leg_step=fn(side,slot,axes,first){
 if(slot<3){
  i32 joint_id=joint_index(side,slot+1);i32 child_id=joint_index(side,slot+2);
  arm.M m=joint_matrix(joint_id);
  rig.Vec second=pose_leg_axes(axes,pose_leg_sample(side,slot*3+4));
  pose_write(1,joint_id,arm.align(m,rig.sub(joint_origin(child_id),m.at),rig.sub(second,first)));
  pose_leg_step(side,slot+1,axes,second);
 };
};
unit(i32,rig.Axes,bool) pose_leg=fn(side,axes,observe){
 pose_leg_step(side,0,axes,pose_leg_axes(axes,pose_leg_sample(side,1)));
 if(observe){
 pose_report(side+3,0,joint_origin(joint_index(side,1)));
 pose_report(side+3,1,joint_origin(joint_index(side,2)));
 pose_report(side+3,2,joint_origin(joint_index(side,3)));
 pose_report(side+3,3,joint_origin(joint_index(side,4)));
 pose_io.report_scalar(side+3,0,scene.eva_leg_sample(side,0));
 };
};
struct copy GraspFrame { f64 reach; f64 span; i32 registered; i32 side; i32 phase; i32 rail; }
f64(*GraspFrame,i32) grasp_at=fn(g,lane){rig.grasp_lane((*g).reach,(*g).span,(*g).registered,(*g).side,(*g).phase,(*g).rail,lane)};
unit(i32,i32,i32,bool,f64,f64,*GraspFrame) pose_digits=fn(side,i,count,mmu,closure,fit,grasp){
 if(i<count){
  i32 joint_id=core.float_to_sint_trunc<i32>(pose_io.knuckle_row(side,i,0));
  i32 tag=core.float_to_sint_trunc<i32>(pose_io.knuckle_row(side,i,1));
  i32 kind=tag/4%8-1;
  i32 bend=tag/32%16;i32 held=tag/512%16;
  f64 open=grasp_at(grasp,3+kind);
  f64 fore=if(held!=0){grasp_at(grasp,8+held-1)}else{0.0};
  f64 stock=if(mmu&&bend!=0){rig.mmu_grasp_fact(side,bend+6)}else{0.0};
  rig.Vec axis=rig.v(pose_io.knuckle_row(side,i,2),pose_io.knuckle_row(side,i,3),pose_io.knuckle_row(side,i,4));
  f64 angle=finger_bend(open,fore,closure,stock,fit);
  pose_write(1,joint_id,arm.prod(joint_matrix(joint_id),arm.turn(axis,angle+0.0+0.0)));
  pose_digits(side,i+1,count,mmu,closure,fit,grasp);
 };
};
i32(i32,rig.Axes,rig.Axes,arm.M,Contact,bool,rig.Vec,bool,bool,*PoseControl) solve_stock_arm=fn(side,body,head,gear,c,known,endpoint,custom,observe,pose_controller){
 i32 upper=joint_index(side,5);i32 lower=joint_index(side,6);
 i32 wrist=joint_index(side,7);i32 palm=joint_index(side,8);
 rig.Vec a=joint_origin(upper);rig.Vec b=joint_origin(lower);rig.Vec d=joint_origin(wrist);
 rig.Vec stem=(*pose_controller).stem;rig.Vec handle=(*pose_controller).handle;
 rig.Vec controller=rig.normalized(rig.sub(arm.transform(gear,handle),arm.transform(gear,stem)));
 rig.Vec original=arm.control_rest(arm.transform(gear,handle),controller,true);
 bool equipped=rig_read(11,side,0)!=0.0;
 arm.M mounted=if(equipped){arm.prod((*pose_controller).mount,native_grasp_mount(side))}else{arm.packet(zero,zero,zero,original)};
 rig.Vec rest=mounted.at;
 f64 reach=arm_reach(side,arm.strength(frame_lane(8)));
 i32 route=arm_route(1,side,if(known){1}else{0},reach,frame_lane(15));
 i32 rail=pose_rail(if(known){1}else{0},side,reach,frame_lane(9));
 i32 wrist_kind=suit_wrist_route(1,route&3,0,reach);
 rig.Vec rail_target=if(wrist_kind==0){rest}else{
  if(wrist_kind==1){rig.approach(rest,pose_grip_data(c,known),reach,(rail&4)!=0)}
  else{if(wrist_kind==2){rig.training_wrist(rest,endpoint,body.up,reach)}else{rig.mix(rest,endpoint,reach)}}
 };
 f64 debris_weight=if((route&4)!=0){scene.debris_status(11)}else{0.0};
 rig.Vec debris=if(debris_weight>0.0){rig.v(scene.debris_status(8),scene.debris_status(10),scene.debris_status(9))}else{zero};
 i32 phase=core.float_to_sint_trunc<i32>(frame_lane(9));
 f64 lift=rig.grasp_clearance(reach,phase,0);f64 slide=rig.grasp_clearance(reach,phase,1);
 rig.Vec clear_target=rig.add(rail_target,rig.add(rig.mul(body.up,lift),rig.mul(body.right,-slide)));
 rig.Vec pole=arm.elbow_pole(body,core.sint_to_float<f64>(suit_pose_binding(1,side,0)),true);
 Carry ambient=if((route&8)!=0){pose_ambient(side,rig.length(rig.sub(joint_origin(palm),d)))}else{empty_carry};
 f64 fit=(*pose_controller).fit;
 i32 held=pose_grip(route,if(scene.field_grip(side,0)==1.0){1}else{0},if(debris_weight>0.0){1}else{0},if(equipped){1}else{0},fit);
 Carry arm_approach=if((held&1)!=0){pose_object(a,rest,pole,body.forward)}else{empty_carry};
 Carry motion=if(scene.field_grip(side,15)>0.0){pose_acquire_blend(arm_approach,ambient)}else{if(ambient.shown){ambient}else{arm_approach}};
 bool mmu=(held&2)!=0&&!motion.shown;
 rig.Vec target=pose_target(clear_target,motion,debris,debris_weight);
 f64 span=if(reach!=0.0){rig.length(rig.sub(target,a))-(rig.length(rig.sub(a,b))+rig.length(rig.sub(b,d)))}else{0.0};
 GraspFrame grasp={.reach=reach;.span=span;.registered=if(known){1}else{0};.side=if(side==0){1}else{0};.phase=phase;.rail=core.float_to_sint_trunc<i32>(frame_lane(16));};
 f64 lift_collar=grasp_at(&grasp,0);f64 blend_collar=grasp_at(&grasp,1);f64 swing=grasp_at(&grasp,2);
 f64 apple_lift=if(ambient.shown){apple_collar(side,rig.length(rig.sub(target,a)),rig.length(rig.sub(a,b))+rig.length(rig.sub(b,d)))}else{0.0};
 if(lift_collar>0.0||apple_lift>0.0){
  i32 collar=joint_index(side,9);
  pose_write(1,collar,arm.collar_basis(joint_matrix(collar),a,target,suit_pose_blend(1,lift_collar,apple_lift,0.0),suit_pose_blend(0,lift_collar,apple_lift,blend_collar)));
  a=joint_origin(upper);b=joint_origin(lower);d=joint_origin(wrist);
 };
 rig.Arm solved=rig.elbow(a,target,rig.length(rig.sub(b,a)),rig.length(rig.sub(d,b)),pole);
 pose_write(1,upper,arm.align(joint_matrix(upper),rig.sub(b,a),rig.sub(solved.elbow,a)));
 rig.Vec after_lower=joint_origin(lower);rig.Vec after_wrist=joint_origin(wrist);
 pose_write(1,lower,arm.align(joint_matrix(lower),rig.sub(after_wrist,after_lower),rig.sub(solved.wrist,solved.elbow)));
 rig.Vec authored_direction=if(known&&c.directional){c.forward}else{if(custom){pose_vec(2,0,0)}else{head.forward}};
 rig.Vec forward=pose_forward(controller,motion,authored_direction,reach!=0.0,swing);
 arm.M wrist_rest=joint_matrix(wrist);
 arm.M m=arm.align(wrist_rest,rig.sub(joint_origin(palm),wrist_rest.at),forward);
 if((rail&1)!=0){
  i32 index_joint=joint_index(0,10);i32 last_joint=joint_index(0,11);
  rig.Vec across=arm.spread_direction(wrist_rest,m,rig.sub(joint_origin(last_joint),joint_origin(index_joint)));
  f64 roll=rail_roll(across.x,across.y,across.z,forward.x,forward.y,forward.z,swing);
  if(roll!=0.0){m=arm.pre_rotate(m,arm.turn(forward,roll));};
 };
 if(mmu){m=arm.mount_basis(m,mounted,fit);};
 pose_write(1,wrist,m);
 if(mmu){
  i32 thumb=core.float_to_sint_trunc<i32>(rig_read(11,side,1));
  rig.Vec axis=pose_vec(11,side,2);
  f64 opposition=rig_read(11,side,5);
  pose_write(1,thumb,arm.prod(joint_matrix(thumb),arm.turn(axis,opposition*fit+0.0+0.0)));
 };
 pose_digits(side,0,pose_io.knuckle_count(side),mmu,motion.closure,fit,&grasp);
 if(observe){
 pose_report(side,0,a);pose_report(side,1,joint_origin(lower));pose_report(side,2,joint_origin(wrist));
 pose_report(side,3,joint_origin(palm));pose_report(side,4,target);pose_io.report_scalar(side,0,solved.error);
 };
 (held>>2)&1
};
i32(i32,rig.Axes,rig.Axes,arm.M,Contact,bool,rig.Vec,bool,rig.Vec,bool,*PoseControl) solve_procedural_arm=fn(side,body,head,gear,c,known,endpoint,custom,eye,observe,pose_controller){
 f64 sign=core.sint_to_float<f64>(suit_pose_binding(1,side,0));
 rig.Vec shoulder=arm.transform(gear,rig.v(sign*0.228,-0.177,-0.076));
 rig.Vec stem=(*pose_controller).stem;rig.Vec handle=(*pose_controller).handle;
 rig.Vec controller=rig.normalized(rig.sub(arm.transform(gear,handle),arm.transform(gear,stem)));
 rig.Vec rest=arm.control_rest(arm.transform(gear,handle),controller,false);
 f64 reach=arm_reach(side,arm.strength(frame_lane(8)));
 i32 route=arm_route(0,side,if(known){1}else{0},reach,frame_lane(15));
 rig.Vec pole=arm.elbow_pole(body,sign,false);
 f64 depth=suit_arm_extent(2);
 Carry ambient=if((route&8)!=0){pose_ambient(side,depth)}else{empty_carry};
 i32 rail=pose_rail(if(known){1}else{0},side,reach,frame_lane(9));
 i32 held=pose_grip(route,if(scene.field_grip(side,0)==1.0){1}else{0},0,0,0.0);
 Carry arm_approach=if((held&1)!=0){pose_object(shoulder,rest,pole,body.forward)}else{empty_carry};
 Carry motion=if(scene.field_grip(side,15)>0.0){pose_acquire_blend(arm_approach,ambient)}else{if(ambient.shown){ambient}else{arm_approach}};
 i32 wrist_kind=suit_wrist_route(0,route&3,if(motion.shown){1}else{0},reach);
 rig.Vec reach_target=if(wrist_kind==0){rest}else{
  if(wrist_kind==1){rig.approach(rest,pose_grip_data(c,known),reach,(rail&4)!=0)}else{rig.mix(rest,endpoint,reach)}
 };
 rig.Vec target=pose_target(reach_target,motion,zero,0.0);
 shoulder=arm.extend_shoulder(shoulder,target,reach,known,frame_lane(19));
 f64 upper=suit_arm_extent(0);f64 fore=suit_arm_extent(1);
 rig.Arm solved=rig.elbow(shoulder,target,upper,fore,pole);
 f64 alignment=rig.grasp_lane(reach,0.0,if((rail&2)!=0){1}else{0},if(side==0){1}else{0},0,0,2);
 rig.Vec direction=if((rail&2)!=0&&known){c.forward}else{if(custom){pose_vec(2,0,0)}else{head.forward}};
 rig.Vec hand=pose_forward(controller,motion,direction,true,alignment);
 arm.M palm=arm.palm_basis(solved.wrist,hand,body.up,body.right,alignment,(rail&2)!=0);
 bool shifted=false;
 if(side==0){
  i32 stage=core.float_to_sint_trunc<i32>(frame_lane(20));
  HandFit shift=fit_hand(palm,c,eye,known,stage,false,reach);
  if(shift.shifted){
   shifted=true;
   solved=rig.elbow(shoulder,rig.add(solved.wrist,rig.mul(shift.delta,1.0)),upper,fore,pole);
   palm=arm.palm_basis(solved.wrist,hand,body.up,body.right,alignment,(rail&2)!=0);
   fit_hand(palm,c,eye,known,stage,true,reach);
  };
 };
 pose_write(2,suit_pose_binding(3,side,1)/16,arm.aim_basis(shoulder,solved.elbow,body.up,body.right));
 pose_write(2,suit_pose_binding(3,side,2)/16,arm.aim_basis(solved.elbow,solved.wrist,body.up,body.right));
 pose_write(2,suit_pose_binding(3,side,3)/16,palm);
 if(observe){
 pose_report(side,0,shoulder);pose_report(side,1,solved.elbow);pose_report(side,2,solved.wrist);
 pose_report(side,3,rig.add(solved.wrist,rig.mul(hand,depth)));pose_report(side,4,target);pose_io.report_scalar(side,0,solved.error);
 };
 if(shifted){1}else{0}
};
i32(i32,i32,i32,i32,i32,i32) evaluate_pose=fn(stock,options_contact,custom_wrist,custom_forward,count,diagnostic){
 bool observe=diagnostic!=0;
 rig.Vec eye=pose_vec(0,0,0);
 rig.Axes body=rig.facing(if(count>21){frame_lane(21)}else{frame_lane(3)},if(count>22){frame_lane(22)}else{frame_lane(4)});
 rig.Axes head=rig.facing(frame_lane(3),frame_lane(4));
 arm.M gear=arm.placed_body(1,eye,body);
 rig.Vec endpoint=if(custom_wrist!=0){pose_vec(1,0,0)}else{rig.add(pose_vec(0,0,12),rig.v(0.068,0.154,0.077))};
 i32 option=if(options_contact==3){if(scene.avatar_station_value(0)!=0.0){2}else{1}}else{options_contact};
 i32 contact_mode=pose_contact(stock,if(stock!=0){option}else{if(option==0){0}else{1}},arm.strength(frame_lane(8)),frame_lane(15));
 i32 choice=if(contact_mode==0&&options_contact==3){3}else{contact_mode};
 bool known=false;
 if(stock!=0){known=pose_select_contact(choice);};
 if(stock!=0){
  pose_write(0,0,arm.placed_body(0,eye,body));
  i32 neck=joint_index(2,0);
  pose_write(1,neck,arm.align(joint_matrix(neck),body.forward,head.forward));
  pose_leg(0,body,observe);pose_leg(1,body,observe);
 }else{
  pose_write(2,suit_pose_binding(2,0,0)/16,gear);
  pose_write(2,suit_pose_binding(2,0,1)/16,arm.placed_body(1,eye,head));
 };
 PoseControl left_control=pose_control(gear,0);PoseControl right_control=pose_control(gear,1);
 plume_after_pose=pose_equip(gear,left_control.mount,right_control.mount);
 if(stock==0){known=pose_select_contact(choice);};
 Contact c=pose_contact_data(known,core.float_to_sint_trunc<i32>(frame_lane(20)),choice);
 publish_head(0,head.forward);
 if(stock!=0){
  i32 left=solve_stock_arm(0,body,head,gear,c,known,endpoint,custom_forward!=0,observe,&left_control);
  i32 right=solve_stock_arm(1,body,head,gear,c,known,endpoint,custom_forward!=0,observe,&right_control);
  left*2+right*4
 }else{
  i32 left=solve_procedural_arm(0,body,head,gear,c,known,endpoint,custom_forward!=0,eye,observe,&left_control);
  i32 right=solve_procedural_arm(1,body,head,gear,c,known,endpoint,custom_forward!=0,eye,observe,&right_control);
  if(known||left!=0||right!=0){1}else{0}
 }
};
i32(i32,i32,i32,i32,i32,i32) suit_solve=fn(stock,contact,wrist,forward,count,diagnostic){
 native_rig_frame=0;
 evaluate_pose(stock,contact,wrist,forward,count,diagnostic)
};
i32(i32,i32) suit_solve_observed=fn(stock,rebase){
 native_rig_frame=if((rebase&1)!=0){2}else{1};
 i32 result=evaluate_pose(stock,3,0,0,38,0);
 native_rig_frame=0;
 result
};
i32(i32,i32,i32) suit_seat_observed=fn(third,transfer,stock){
 suit_seat_mode(third,transfer,stock,scene.visual_record_value(32))
};
f64(i32,i32) native_suit_eye=fn(native_flags,lane){
 scene.visual_record_value(38+lane)-(if((native_flags&1)!=0){scene.visual_record_value(lane)}else{0.0})
};
f64(i32,i32) native_suit_earth=fn(enabled,lane){if(enabled!=0){scene.visual_record_value(49+lane)}else{0.0}};
unit(i32,i32,i32,i32,i32,i32,f64,f64,f64,f64,f64,f64,f64) suit_snap_observed=
 fn(slot,stock,native_flags,world_passes,shadow,solve_flags,ox,oy,near,far,sx,sy,sz){
 i32 third=if((native_flags&2)!=0){1}else{0};
 i32 transfer=if((native_flags&4)!=0){1}else{0};
 i32 hand=if(stock==0&&(solve_flags&1)!=0){1}else{0};
 i32 station=if((world_passes&512)!=0){1}else{0};
 i32 earth=if((world_passes&1024)!=0){1}else{0};
 suit_snap_view(slot,suit_seat_observed(third,transfer,stock),stock,station,shadow,earth,third,hand,
  native_suit_eye(native_flags,0),native_suit_eye(native_flags,1),native_suit_eye(native_flags,2),
  scene.visual_record_value(41),scene.visual_record_value(42),ox,oy,scene.visual_record_value(46),scene.visual_record_value(47),
  near,far,sx,sy,sz,core.sint_to_float<f64>(suit_grip_lane(stock,solve_flags,0)),core.sint_to_float<f64>(suit_grip_lane(stock,solve_flags,1)),
  native_suit_earth(earth,0),native_suit_earth(earth,1),native_suit_earth(earth,2),native_suit_earth(earth,3));
};
%%end
