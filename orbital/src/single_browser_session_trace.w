%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
text=namespace orbital "browser_cross_memory_text.w";
rows=namespace orbital "single_browser_relay_hierarchy.w";
types=extern wasm "browser" {i32(i32) kind;};
view=extern wasm "browser" {i32(i32,i32,i32,i32,i32) buffer;};

# SOURCE: Collect exactly the byte spans emitted by the canonical session.
# OWNERSHIP: The retained source is the session memory; copies and receipts
# OWNERSHIP: are private to an explicit capture and released on the next one.
i32 memory=0;
i32 decoder=0;
i32 bytes_rows=0;
i32 field_rows=0;
i32 complete_rows=0;
i32 byte_count=0;
i32 row_count=0;
bool failed=false;
i32(i32) attach=fn(session){
 if(session<=1||memory>1){0}else{
  i32 view_handle=io.get(session,"memory");i32 codec=text.decoder();
  if(view_handle<=1||codec<=1){io.release(codec);io.release(view_handle);0}
  else{memory=view_handle;decoder=codec;1}
 }
};
i32 frame_input=0;
i32 opening_input=0;
i32 native_frame_source=0;
unit() end_observations=fn{
 io.release(frame_input);io.release(opening_input);io.release(native_frame_source);
 frame_input=0;opening_input=0;native_frame_source=0;
};
i32(i32,i32) begin_observations=fn(frame,banks){
 if(frame_input>1||opening_input>1||native_frame_source>1||frame<=1||banks<=1){0}else{
  frame_input=io.retain(frame);opening_input=io.retain(banks);1
 }
};
i32(i32) observe_native_frame=fn(source){
 if(frame_input>1||opening_input>1||native_frame_source>1||source<=1){0}else{native_frame_source=io.retain(source);1}
};
bool(i32) native_lane=fn(lane){lane==9||lane==15||lane==16||lane==17};
i32(i32) frame_present=fn(lane){
 if(native_frame_source>1){if(native_lane(lane)){1}else{0}}else{
  i32 entry=rows.item(frame_input,lane);
  i32 result=if(types.kind(entry)==2){1}else{0};io.release(entry);result
 }
};
f64(i32) frame_lane=fn(lane){
 if(native_frame_source>1&&native_lane(lane)){
  i32 entry=io.call1(native_frame_source,"flight_record_value",io.scalar(core.sint_to_float<f64>(lane)));
  f64 result=io.numeric(entry);io.release(entry);result
 }else{
  i32 entry=rows.item(frame_input,lane);
  f64 result=if(types.kind(entry)==2){io.numeric(entry)}else{0.0};io.release(entry);result
 }
};
i32(i32) opening_length=fn(bank){
 i32 group=rows.item(opening_input,bank);i32 length=if(group>1){io.get(group,"length")}else{0};
 i32 result=if(types.kind(length)==2){core.float_to_sint_trunc<i32>(io.numeric(length))}else{-1};
 io.release(length);io.release(group);result
};
i32(i32,i32) opening_present=fn(bank,lane){
 i32 group=rows.item(opening_input,bank);i32 entry=rows.item(group,lane);
 i32 form=types.kind(entry);i32 result=if(form==2||form==5||form==6){1}else{0};
 io.release(entry);io.release(group);result
};
f64(i32,i32) opening_value=fn(bank,lane){
 i32 group=rows.item(opening_input,bank);i32 entry=rows.item(group,lane);
 i32 form=types.kind(entry);f64 result=if(form==2||form==5||form==6){io.numeric(entry)}else{0.0};
 io.release(entry);io.release(group);result
};
i32() empty_list=fn{
 i32 list=io.list1(io.handle(0));io.release(io.call0(list,"pop"));list
};
unit() reset=fn{
 io.release(bytes_rows);io.release(field_rows);io.release(complete_rows);
 bytes_rows=0;field_rows=0;complete_rows=0;byte_count=0;row_count=0;failed=false;
};
i32() begin=fn{
 if(memory<=1){0}else{
  reset();bytes_rows=empty_list();field_rows=empty_list();
  if(bytes_rows>1&&field_rows>1){1}else{failed=true;0}
 }
};
bool(i32,i32,i32) bounded=fn(address,count,width){
 if(memory<=1||address<0||count<0||count>16777216){false}else{
  i32 raw=io.get(memory,"buffer");i32 bytes_size=io.get(raw,"byteLength");
  f64 limit=io.numeric(bytes_size);
  io.release(bytes_size);io.release(raw);
  core.sint_to_float<f64>(address)+core.sint_to_float<f64>(count)*core.sint_to_float<f64>(width)<=limit
 }
};
unit(i32,i32) bytes=fn(address,count){
 if(bytes_rows<=1||failed||!bounded(address,count,1)||byte_count>16777216-count){failed=true;}else{
  i32 bytes_copy=view.buffer(0,address,count,1,memory);
  io.release(io.call1(bytes_rows,"push",io.handle(bytes_copy)));io.release(bytes_copy);byte_count=byte_count+count;
 };
};
i32(i32,i32,i32) field_data=fn(kind,address,count){
 if(kind==0||kind==1){kind}else{if(kind==5){
  if(count<=65536&&bounded(address,count,1)){text.read(decoder,memory,address,count)}else{0}
 }else{if(kind>=2&&kind<=4&&count>=1&&count<=32&&(address&7)==0&&bounded(address,count,8)){
  view.buffer(5,address,count,1,memory)
 }else{0}}}
};
unit(i32,i32,i32,i32,i32,i32) opening_field=fn(key_address,key_count,kind,address,count,present){
 if(field_rows<=1||complete_rows>1||failed||row_count>=64||key_count<1||key_count>128||!bounded(key_address,key_count,1)){failed=true;}else{
  i32 key=text.read(decoder,memory,key_address,key_count);i32 value=field_data(kind,address,count);
  bool complete=key>1&&(value>1||kind==0||kind==1);
  if(!complete){failed=true;}else{
   i32 row=io.list1(io.handle(key));
   io.release(io.call3(row,"push",io.scalar(core.sint_to_float<f64>(kind)),io.handle(value),io.scalar(core.sint_to_float<f64>(present))));
   io.release(io.call1(field_rows,"push",io.handle(row)));io.release(row);row_count=row_count+1;
  };
  io.release(key);io.release(value);
 };
};
unit() opening_done=fn{
 if(field_rows<=1||complete_rows>1||failed){failed=true;}else{complete_rows=field_rows;field_rows=0;};
};
i32() take_fields=fn{
 if(failed){0}else{
  i32 value=complete_rows;complete_rows=0;value
 }
};
i32() take_bytes=fn{
 if(failed){0}else{
  i32 value=bytes_rows;bytes_rows=0;value
 }
};
%%end
