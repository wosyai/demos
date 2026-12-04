%%start
std=namespace std "bootstrap.w";
view=extern wasm "flight_trace_view" {
 i32(i32,i32) opening_present;
 f64(i32,i32) opening_value;
 i32(i32) opening_length;
 unsafe unit(*?u8,i32,i32,*?u8,i32,i32) opening_field;
 unit() opening_done;
};
struct copy OpeningRow { u64 present; f64[36] values; }
struct OpeningHistory { OpeningRow[] rows; }
OpeningRow[] history=[];
i32 opening_count=0;
i32() size=fn{opening_count};
i32(i32) lane_bank=fn(lane){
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
i32(i32,i32) lane_index=fn(lane,bank){
 i32 index=lane;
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
u64(*!OpeningRow,i32) capture=fn(record,lane){
 if(lane>=36){0}else{
  i32 bank=lane_bank(lane);i32 index=lane_index(lane,bank);
  bool present=if(index<0){true}else{view.opening_present(bank,index)!=0};
  (*record).values[core.int_extend<u64>(lane)]=if(index<0){if(view.opening_length(bank)>=0){1.0}else{0.0}}else{if(present){view.opening_value(bank,index)}else{0.0}};
  u64 bit=if(present){1}else{0};
  u64 shift=core.int_extend<u64>(lane);
  (bit<<shift)|capture(&!(*record),lane+1)
 }
};
unit(std.utf8,i32,*?u8,i32) field=fn(key,kind,data,count){
 unsafe{view.opening_field(key.data,core.int_trunc<i32>(key.length),kind,data,count,-1);};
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
i32(u64,i32,i32) lanes=fn(present,lane,count){
 u64 width=core.int_extend<u64>(count);
 u64 shift=core.int_extend<u64>(lane);
 u64 one=1;
 u64 mask=(one<<width)-one;
 u64 selected=(present>>shift)&mask;
 core.int_trunc<i32>(selected)
};
unit(std.utf8,i32,*OpeningRow,i32,i32) numeric_field=fn(key,kind,record,lane,count){
 i32 mask=lanes((*record).present,lane,count);
 i32 wire_kind=if(kind==3&&mask==0){1}else{kind};
 unsafe{view.opening_field(key.data,core.int_trunc<i32>(key.length),wire_kind,core.pointer_cast<*?u8>(&?(*record).values[core.int_extend<u64>(lane)]),count,mask);};
};
unit(*OpeningRow) project=fn(record){
  numeric_field("reportedAt",3,record,0,1);
  numeric_field("tracedAppleSeconds",3,record,1,1);
  numeric_field("appleDraw",2,record,2,1);
  numeric_field("appleCenter",if((*record).values[3]!=0.0){4}else{1},record,4,3);
  numeric_field("stockEyeSeat",2,record,7,1);
  numeric_field("viewport",4,record,8,4);
  numeric_field("wallTexture",if((*record).values[12]!=0.0){4}else{0},record,13,2);
  numeric_field("eye",4,record,15,3);
  numeric_field("basis",4,record,18,4);
  numeric_field("optics",4,record,22,2);
  numeric_field("roll",4,record,24,2);
  numeric_field("pose",4,record,26,5);
  numeric_field("hudHeld",2,record,31,1);
  phase_field("openingPhase",if(lanes((*record).present,32,1)!=0){(*record).values[32]}else{-1.0});
  numeric_field("oxygen",3,record,33,1);
  numeric_field("fuel",3,record,34,1);
  numeric_field("leg",3,record,35,1);
 view.opening_done();
};
unit(*!OpeningHistory,i32,i32) keep_history=fn(next,start,end){
 if(end-start>1){
  i32 middle=start+(end-start)/2;
  keep_history(&!(*next),start,middle);keep_history(&!(*next),middle,end);
 }else{if(start<end){
  u64 slot=core.int_extend<u64>(start);
  (*next).rows[slot]=history[slot];
 };};
};
unit(u64) reserve_history=fn(capacity){
 OpeningRow[capacity] rows;
 OpeningHistory next={.rows=rows;};
 keep_history(&!next,0,opening_count);
 history=next.rows;
};
i32() append=fn{
 OpeningRow record={.present=0;.values=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];};
 record.present=capture(&!record,0);
 u64 slot=core.int_extend<u64>(opening_count);
 if(slot==core.array_len(&history)){reserve_history(slot*2+1);};
 history[slot]=record;opening_count=opening_count+1;
 project(&record);1
};
%%end
