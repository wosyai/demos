%%start
input=extern wasm "menu_observation_view" {
 i32(i32) length;
 f64(i32,i32) lane;
};
struct copy Observation { *?u8 storage; i64 count; }
Observation route_memo={.storage=null;.count=0;};
Observation status_memo={.storage=null;.count=0;};
Observation alert_memo={.storage=null;.count=0;};
Observation pose_memo={.storage=null;.count=0;};
Observation menu_memo={.storage=null;.count=0;};
Observation boot_memo={.storage=null;.count=0;};
Observation boot_pending={.storage=null;.count=0;};
Observation pending={.storage=null;.count=0;};
f64[6] prev_knobs=[0.0,0.0,0.0,0.0,0.0,0.0];
Observation scratch={.storage=null;.count=0;};
Observation(i32) read_memo=fn(group){
 if(group==0){route_memo}else{if(group==1){status_memo}else{if(group==2){alert_memo}else{if(group==3){pose_memo}else{if(group==4){menu_memo}else{boot_memo}}}}}
};
unit(Observation) dispose=fn(record){
 if(record.storage!=null){unsafe{core.free(record.storage);};};
};
unit(i32,Observation) write_memo=fn(group,record){
 dispose(read_memo(group));
 if(group==0){route_memo=record;}
 else{if(group==1){status_memo=record;}
 else{if(group==2){alert_memo=record;}
 else{if(group==3){pose_memo=record;}else{if(group==4){menu_memo=record;}else{boot_memo=record;};};};};};
};
unit() clear_menu=fn{
 write_memo(4,{.storage=null;.count=0;});
 dispose(pending);pending={.storage=null;.count=0;};
};
i32(i64) begin_observation=fn(capacity){
 *?u8 buffer=if(capacity>0&&capacity<=536870911){unsafe{core.alloc(core.int_extend<u64>(core.int_trunc<u32>(capacity))*8,8)}}else{null};
 scratch={.storage=buffer;.count=0;};
 if(buffer!=null){1}else{0}
};
f64(*?u8,i64) read_lane=fn(storage,i){
 unsafe{core.load<f64>(core.pointer_cast<*?f64>(core.offset<u8>(storage,i*8)))}
};
unit(f64) append_lane=fn(value){
 *!f64 destination=unsafe{core.pointer_cast<*!f64>(core.offset<u8>(scratch.storage,scratch.count*8))};
 *destination=value;scratch.count=scratch.count+1;
};
i32(i32,i32) integer_at=fn(field,i){core.float_to_sint_trunc<i32>(input.lane(field,i))};
unit(i32,i32,i32) emit_utf16=fn(field,at,end){
 if(at<end){append_lane(input.lane(field,at));emit_utf16(field,at+1,end);};
};
i32(i32,i32,i32) normalize_array=fn(field,at,remaining){
 if(remaining==0){append_lane(8.0);at}else{normalize_array(field,normalize_value(field,at),remaining-1)}
};
i32(i32,i32,i32) normalize_object=fn(field,at,remaining){
 if(remaining==0){append_lane(8.0);at}else{
  i32 end_key=at+2+integer_at(field,at+1);
  i32 next=if(integer_at(field,end_key)==0){end_key+1}else{
   normalize_value(field,at);normalize_value(field,end_key)
  };
  normalize_object(field,next,remaining-1)
 }
};
i32(i32,i32) normalize_value=fn(field,at){
 i32 tag=integer_at(field,at);
 if(tag<=3){append_lane(if(tag==0){1.0}else{core.sint_to_float<f64>(tag)});at+1}
 else{if(tag==4){
  f64 n=input.lane(field,at+1);
  u64 exponent=9218868437227405312;
  if((core.bitcast<u64>(n)&exponent)==exponent){append_lane(1.0);}else{append_lane(4.0);append_lane(n);};
  at+2
 }else{if(tag==5){
  i32 width=integer_at(field,at+1);
  append_lane(5.0);append_lane(core.sint_to_float<f64>(width));
  emit_utf16(field,at+2,at+2+width);at+2+width
 }else{
  append_lane(core.sint_to_float<f64>(tag));
  if(tag==6){normalize_array(field,at+2,integer_at(field,at+1))}
  else{normalize_object(field,at+2,integer_at(field,at+1))}
 }}}
};
i64(i32) requested_capacity=fn(field){core.int_extend<i64>(input.length(field))};
unit(i32) record_field=fn(id){normalize_value(id,0);};
bool(Observation,Observation,i64) same=fn(first,second,i){
 if(i>=first.count){true}else{
  read_lane(first.storage,i)==read_lane(second.storage,i)&&same(first,second,i+1)
 }
};
Observation() take_observation=fn{
 Observation result=scratch;
 scratch={.storage=null;.count=0;};result
};
i32(i32,Observation) changed=fn(group,record){
 Observation previous=read_memo(group);
 if(previous.storage==null||previous.count!=record.count||!same(previous,record,0)){1}else{0}
};
bool(f64,f64) same_knob=fn(first,second){
 u64 magnitude_bits=9223372036854775807;
 u64 infinity_bits=9218868437227405312;
 u64 first_bits=core.bitcast<u64>(first);u64 second_bits=core.bitcast<u64>(second);
 u64 first_mag=first_bits&magnitude_bits;u64 second_mag=second_bits&magnitude_bits;
 if(first_mag>infinity_bits||second_mag>infinity_bits){false}else{
  first_bits==second_bits||(first_mag==0&&second_mag==0)
 }
};
i32(i32,i32) knob_delta=fn(field,i){
 if(i>=6){0}else{
  u64 slot=core.int_extend<u64>(i);
  f64 next=input.lane(field,i);
  bool moved=!same_knob(prev_knobs[slot],next);prev_knobs[slot]=next;
  (if(moved){1}else{0})|knob_delta(field,i+1)
 }
};
i32() prepare_menu=fn{
 dispose(pending);pending={.storage=null;.count=0;};
 if(begin_observation(requested_capacity(0))==0){-1}else{
  record_field(0);pending=take_observation();
  changed(4,pending)|(knob_delta(1,0)<<1)
 }
};
unit() publish_menu=fn{
 write_memo(4,pending);pending={.storage=null;.count=0;};
};
i32() prepare_boot=fn{
 dispose(boot_pending);boot_pending={.storage=null;.count=0;};
 if(begin_observation(requested_capacity(0))==0){-1}else{
  record_field(0);boot_pending=take_observation();
  if(changed(5,boot_pending)==0){
   dispose(boot_pending);boot_pending={.storage=null;.count=0;};1
  }else{0}
 }
};
unit() publish_boot=fn{
 write_memo(5,boot_pending);boot_pending={.storage=null;.count=0;};
};
%%end
