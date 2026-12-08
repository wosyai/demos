%%start
math=namespace orbital "presentation.w";
scene=extern wasm "relay_parts_scene" {
 i32() mission_message;
 f32(i32,i32,i32) network_shape;
 f32(f32,f32,f32,f32,f32,f32) camera_clip;
};
f64[4] result=[0.0,0.0,0.0,0.0];
unit(f64,f64,f64,f64) publish=fn(route,x,y,edge){result[0]=route;result[1]=x;result[2]=y;result[3]=edge;};
f64(i32) read=fn(lane){if(lane>=0&&lane<4){result[core.int_extend<u64>(lane)]}else{0.0}};
f64(i32,i32,i32) shape=fn(site,row,lane){core.float_extend<f64>(scene.network_shape(site,row,lane))};
i32(i32,i32,i32,i32) fixture_row=fn(site,id,at,end){
 if(at>=end){-1}else{
  if(shape(site,at,0)==core.sint_to_float<f64>(id)){at}else{fixture_row(site,id,at+1,end)}
 }
};
i32(i32) next_fixture=fn(packet){
 i32 step=(packet>>12)&3;i32 code=packet&255;
 if(((packet>>8)&3)==2&&step<2&&(code==4||code==6)){202+step}else{0}
};
unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) waypoint=fn(
 ex,ey,ez,a,b,c,d,r,s,ox,oy,zoom,old_route,old_x,old_y,old_edge){
 i32 packet=scene.mission_message();
 i32 code=packet&255;
 i32 target=(packet>>10)&3;
 bool approach=old_route==0.0&&((packet>>8)&3)==0&&target>0&&(code==15||code==16||code==17);
 i32 site=if(approach){target}else{2};
 i32 id=if(approach){site*100+1}else{next_fixture(packet)};
 i32 row=if(id==0){-1}else{fixture_row(site,id,0,core.float_to_sint_trunc<i32>(shape(site,-1,0)))};
 if(row<0){publish(old_route,old_x,old_y,old_edge);}
 else{
  f64 x=shape(site,row,1);f64 y=shape(site,row,2);
  f64 fixture_z=shape(site,row,3);
  f64 z=fixture_z+shape(site,row,6)+0.004;
  f64 dx=x-ex;f64 dy=y-ey;f64 dz=z-ez;
  f64 qx=a*dx+b*dz;f64 qz=0.0-b*dx+a*dz;
  f64 up=c*dy+d*qz;f64 depth=d*dy-c*qz;
  f64 px=(r*qx+s*up)*ox*zoom;f64 py=(0.0-s*qx+r*up)*oy*zoom;
  f64 ax=math.abs(px);f64 ay=math.abs(py);
  bool horizontal=ax>=ay;f64 extent=if(horizontal){ax}else{ay};
  bool in_view=depth>=0.05&&extent<=depth;
  bool front=!approach||ez>=fixture_z;
  bool clear=front&&(in_view||approach)&&scene.camera_clip(core.float_trunc<f32>(ex),core.float_trunc<f32>(ey),core.float_trunc<f32>(ez),
    core.float_trunc<f32>(x),core.float_trunc<f32>(y),core.float_trunc<f32>(z))>=0.97;
  f64 route=core.sint_to_float<f64>(if(approach&&code==15){1000+site}else{id});
  if(in_view&&clear){publish(route,px/depth,py/depth,0.0);}
  else{if(approach&&!clear){publish(old_route,old_x,old_y,old_edge);}
  else{
   f64 edge=if(horizontal){if(px>=0.0){1.0}else{2.0}}else{if(py>=0.0){3.0}else{4.0}};
   if(extent>0.00000001){publish(route,0.86*px/extent,0.86*py/extent,edge);}
   else{publish(route,0.86,0.0,edge);};
  };};
 };
};
%%end
