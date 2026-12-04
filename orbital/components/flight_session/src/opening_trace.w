%%start
std=namespace std "bootstrap.w";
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
i32(i64) lane_bank=fn(lane){
 i32 bank=0;
 if(lane>=3&&lane<7){bank=1;};
 if(lane>=8&&lane<12){bank=2;};
 if(lane>=12&&lane<15){bank=3;};
 if(lane>=15&&lane<18){bank=4;};
 if(lane>=18&&lane<22){bank=5;};
 if(lane>=22&&lane<24){bank=6;};
 if(lane>=24&&lane<26){bank=7;};
 if((lane>=26&&lane<31)||lane==35){bank=8;};
 if(lane>=31&&lane<35){bank=9;};
 bank
};
i32(i64,i32) lane_index=fn(lane,bank){
 i32 index=core.int_trunc<i32>(lane);
 if(bank==0&&lane==7){index=3;};
 if(bank==1){index=index-4;};
 if(bank==2){index=index-8;};
 if(bank==3){index=index-13;};
 if(bank==4){index=index-15;};
 if(bank==5){index=index-18;};
 if(bank==6){index=index-22;};
 if(bank==7){index=index-24;};
 if(bank==8){if(lane==35){index=16;}else{index=index-26;};};
 if(bank==9){index=index-31;};
 index
};
unit(*?u8,i64) capture=fn(bytes,lane){
 if(lane<36){
  *!f64 at=unsafe{core.pointer_cast<*!f64>(opening_address(bytes,lane))};
  i32 bank=lane_bank(lane);i32 index=lane_index(lane,bank);
  *at=if(index<0){if(view.opening_length(bank)>=0){1.0}else{0.0}}else{view.opening_value(bank,index)};
  capture(bytes,lane+1);
 };
};
unit(std.utf8,i32,*?u8,i32) field=fn(key,kind,data,count){
 unsafe{view.opening_field(key.data,core.int_trunc<i32>(key.length),kind,data,count);};
};
unit(std.utf8,std.utf8) text_field=fn(key,value){
 field(key,5,value.data,core.int_trunc<i32>(value.length));
};
unit(std.utf8,f64) phase_field=fn(key,phase){
 if(phase==0.0){text_field(key,"ready");}
 else{if(phase==1.0){text_field(key,"starting");}
 else{if(phase==2.0){text_field(key,"playing");}
 else{text_field(key,"");};};};
};
unit(*?u8) project=fn(bytes){
 unsafe{
  field("reportedAt",3,opening_address(bytes,0),1);
  field("tracedAppleSeconds",3,opening_address(bytes,1),1);
  field("appleDraw",2,opening_address(bytes,2),1);
  field("appleCenter",if(get(bytes,3)!=0.0){4}else{1},opening_address(bytes,4),3);
  field("stockEyeSeat",2,opening_address(bytes,7),1);
  field("viewport",4,opening_address(bytes,8),4);
  field("wallTexture",if(get(bytes,12)!=0.0){4}else{0},opening_address(bytes,13),2);
  field("eye",4,opening_address(bytes,15),3);
  field("basis",4,opening_address(bytes,18),4);
  field("optics",4,opening_address(bytes,22),2);
  field("roll",4,opening_address(bytes,24),2);
  field("pose",4,opening_address(bytes,26),5);
  field("hudHeld",2,opening_address(bytes,31),1);
  phase_field("openingPhase",get(bytes,32));
  field("oxygen",3,opening_address(bytes,33),1);
  field("fuel",3,opening_address(bytes,34),1);
  field("leg",3,opening_address(bytes,35),1);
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
