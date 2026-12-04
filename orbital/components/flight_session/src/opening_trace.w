%%start
view=extern wasm "flight_trace_view" {
 f64(i32,i32) opening_value;
 i32(i32) opening_length;
 unsafe unit(*?u8,i32,i32,*?u8,i32) opening_field;
 unit() opening_done;
};
struct OpeningLink { *?u8 previous; }
*?u8 opening_latest=null;
i32 opening_count=0;
i32() size=fn{opening_count};
*?u8(*?u8,i64) opening_address=fn(p,lane){unsafe{core.offset<u8>(p,8+8*lane)}};
f64(*?u8,i64) get=fn(p,lane){unsafe{core.load<f64>(core.pointer_cast<*?f64>(opening_address(p,lane)))}};
i32[2][36] observation_lanes=[[0,0],[0,1],[0,2],[1,-1],[1,0],[1,1],[1,2],[0,3],[2,0],[2,1],[2,2],[2,3],[3,-1],[3,0],[3,1],[4,0],[4,1],[4,2],[5,0],[5,1],[5,2],[5,3],[6,0],[6,1],[7,0],[7,1],[8,0],[8,1],[8,2],[8,3],[8,4],[9,0],[9,1],[9,2],[9,3],[8,16]];
unit(*?u8,i64) capture=fn(bytes,lane){
 if(lane<36){
  *!f64 at=unsafe{core.pointer_cast<*!f64>(opening_address(bytes,lane))};
  u64 ordinal=core.int_extend<u64>(core.int_trunc<u32>(lane));
  i32 bank=observation_lanes[ordinal][0];i32 index=observation_lanes[ordinal][1];
  *at=if(index<0){if(view.opening_length(bank)>=0){1.0}else{0.0}}else{view.opening_value(bank,index)};
  capture(bytes,lane+1);
 };
};
unit(*?u8,i32,i32,*?u8,i32) field=fn(key,key_len,kind,data,count){
 unsafe{view.opening_field(key,key_len,kind,data,count);};
};
u8[5] phase_ready=[114,101,97,100,121];
u8[8] phase_starting=[115,116,97,114,116,105,110,103];
u8[7] phase_playing=[112,108,97,121,105,110,103];
u8[10] key_reported_at=[114,101,112,111,114,116,101,100,65,116];
u8[18] key_traced_apple_seconds=[116,114,97,99,101,100,65,112,112,108,101,83,101,99,111,110,100,115];
u8[9] key_apple_draw=[97,112,112,108,101,68,114,97,119];
u8[11] key_apple_center=[97,112,112,108,101,67,101,110,116,101,114];
u8[12] key_stock_eye_seat=[115,116,111,99,107,69,121,101,83,101,97,116];
u8[8] key_viewport=[118,105,101,119,112,111,114,116];
u8[11] key_wall_texture=[119,97,108,108,84,101,120,116,117,114,101];
u8[3] key_eye=[101,121,101];
u8[5] key_basis=[98,97,115,105,115];
u8[6] key_optics=[111,112,116,105,99,115];
u8[4] key_roll=[114,111,108,108];
u8[4] key_pose=[112,111,115,101];
u8[7] key_hud_held=[104,117,100,72,101,108,100];
u8[12] key_opening_phase=[111,112,101,110,105,110,103,80,104,97,115,101];
u8[6] key_oxygen=[111,120,121,103,101,110];
u8[4] key_fuel=[102,117,101,108];
u8[3] key_leg=[108,101,103];
unit(*?u8,i32,f64) phase_field=fn(key,n,phase){
 unsafe{
  if(phase==0.0){field(key,n,5,core.pointer_cast<*?u8>(&?phase_ready[0]),5);}
  else{if(phase==1.0){field(key,n,5,core.pointer_cast<*?u8>(&?phase_starting[0]),8);}
  else{if(phase==2.0){field(key,n,5,core.pointer_cast<*?u8>(&?phase_playing[0]),7);}
  else{field(key,n,5,core.pointer_cast<*?u8>(&?phase_ready[0]),0);};};};
 };
};
unit(*?u8) project=fn(bytes){
 unsafe{
  field(core.pointer_cast<*?u8>(&?key_reported_at[0]),10,3,opening_address(bytes,0),1);
  field(core.pointer_cast<*?u8>(&?key_traced_apple_seconds[0]),18,3,opening_address(bytes,1),1);
  field(core.pointer_cast<*?u8>(&?key_apple_draw[0]),9,2,opening_address(bytes,2),1);
  field(core.pointer_cast<*?u8>(&?key_apple_center[0]),11,if(get(bytes,3)!=0.0){4}else{1},opening_address(bytes,4),3);
  field(core.pointer_cast<*?u8>(&?key_stock_eye_seat[0]),12,2,opening_address(bytes,7),1);
  field(core.pointer_cast<*?u8>(&?key_viewport[0]),8,4,opening_address(bytes,8),4);
  field(core.pointer_cast<*?u8>(&?key_wall_texture[0]),11,if(get(bytes,12)!=0.0){4}else{0},opening_address(bytes,13),2);
  field(core.pointer_cast<*?u8>(&?key_eye[0]),3,4,opening_address(bytes,15),3);
  field(core.pointer_cast<*?u8>(&?key_basis[0]),5,4,opening_address(bytes,18),4);
  field(core.pointer_cast<*?u8>(&?key_optics[0]),6,4,opening_address(bytes,22),2);
  field(core.pointer_cast<*?u8>(&?key_roll[0]),4,4,opening_address(bytes,24),2);
  field(core.pointer_cast<*?u8>(&?key_pose[0]),4,4,opening_address(bytes,26),5);
  field(core.pointer_cast<*?u8>(&?key_hud_held[0]),7,2,opening_address(bytes,31),1);
  phase_field(core.pointer_cast<*?u8>(&?key_opening_phase[0]),12,get(bytes,32));
  field(core.pointer_cast<*?u8>(&?key_oxygen[0]),6,3,opening_address(bytes,33),1);
  field(core.pointer_cast<*?u8>(&?key_fuel[0]),4,3,opening_address(bytes,34),1);
  field(core.pointer_cast<*?u8>(&?key_leg[0]),3,3,opening_address(bytes,35),1);
 };
 view.opening_done();
};
i32() append=fn{
 *?u8 bytes=unsafe{core.alloc(296,8)};
 if(bytes==null){0}else{
  *!OpeningLink link=unsafe{core.pointer_cast<*!OpeningLink>(bytes)};
  (*link).previous=opening_latest;capture(bytes,0);
  opening_latest=bytes;opening_count=opening_count+1;
  project(bytes);1
 }
};
%%end
