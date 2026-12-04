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
*?u8 output=null;
i64 count=0;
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
i32(i64) start=fn(capacity){
 count=0;
 output=if(capacity>0&&capacity<=536870911){unsafe{core.alloc(core.int_extend<u64>(core.int_trunc<u32>(capacity))*8,8)}}else{null};
 if(output!=null){1}else{0}
};
f64(*?u8,i64) read_lane=fn(storage,i){
 unsafe{core.load<f64>(core.pointer_cast<*?f64>(core.offset<u8>(storage,i*8)))}
};
unit(f64) append=fn(value){
 *!f64 destination=unsafe{core.pointer_cast<*!f64>(core.offset<u8>(output,count*8))};
 *destination=value;count=count+1;
};
i32(i32,i32) integer_lane=fn(field,i){core.float_to_sint_trunc<i32>(input.lane(field,i))};
unit(i32,i32,i32) append_utf16=fn(field,at,end){
 if(at<end){append(input.lane(field,at));append_utf16(field,at+1,end);};
};
i32(i32,i32,i32) array_items=fn(field,at,remaining){
 if(remaining==0){append(8.0);at}else{array_items(field,value(field,at),remaining-1)}
};
i32(i32,i32,i32) object_items=fn(field,at,remaining){
 if(remaining==0){append(8.0);at}else{
  i32 end_key=at+2+integer_lane(field,at+1);
  i32 next=if(integer_lane(field,end_key)==0){end_key+1}else{
   value(field,at);value(field,end_key)
  };
  object_items(field,next,remaining-1)
 }
};
i32(i32,i32) value=fn(field,at){
 i32 tag=integer_lane(field,at);
 if(tag<=3){append(if(tag==0){1.0}else{core.sint_to_float<f64>(tag)});at+1}
 else{if(tag==4){
  f64 n=input.lane(field,at+1);
  if(n-n!=0.0){append(1.0);}else{append(4.0);append(n);};
  at+2
 }else{if(tag==5){
  i32 width=integer_lane(field,at+1);
  append(5.0);append(core.sint_to_float<f64>(width));
  append_utf16(field,at+2,at+2+width);at+2+width
 }else{
  append(core.sint_to_float<f64>(tag));
  if(tag==6){array_items(field,at+2,integer_lane(field,at+1))}
  else{object_items(field,at+2,integer_lane(field,at+1))}
 }}}
};
i64(i32) capacity=fn(field){core.int_extend<i64>(input.length(field))};
unit(i32) field=fn(id){value(id,0);};
bool(Observation,Observation,i64) same=fn(first,second,i){
 if(i>=first.count){true}else{
  read_lane(first.storage,i)==read_lane(second.storage,i)&&same(first,second,i+1)
 }
};
Observation() take=fn{
 Observation result={.storage=output;.count=count;};
 output=null;count=0;result
};
i32(i32,Observation) changed=fn(group,record){
 Observation previous=read_memo(group);
 if(previous.storage==null||previous.count!=record.count||!same(previous,record,0)){1}else{0}
};
i32(i32,i32) knob_delta=fn(field,i){
 if(i>=6){0}else{
  u64 slot=core.int_extend<u64>(i);
  f64 next=input.lane(field,i);
  bool moved=prev_knobs[slot]!=next;prev_knobs[slot]=next;
  (if(moved){1}else{0})|knob_delta(field,i+1)
 }
};
i32() prepare_menu=fn{
 dispose(pending);pending={.storage=null;.count=0;};
 if(start(capacity(0))==0){-1}else{
  field(0);pending=take();
  changed(4,pending)|(knob_delta(1,0)<<1)
 }
};
unit() publish_menu=fn{
 write_memo(4,pending);pending={.storage=null;.count=0;};
};
i32() prepare_boot=fn{
 dispose(boot_pending);boot_pending={.storage=null;.count=0;};
 if(start(capacity(0))==0){-1}else{
  field(0);boot_pending=take();
  if(changed(5,boot_pending)==0){
   dispose(boot_pending);boot_pending={.storage=null;.count=0;};1
  }else{0}
 }
};
unit() publish_boot=fn{
 write_memo(5,boot_pending);boot_pending={.storage=null;.count=0;};
};
%%end
