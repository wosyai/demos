%%start
input=extern wasm "menu_observation_view" {
 i32(i32) length;
 f64(i32,i32) lane;
};
*?u8 route_ptr=null;
i64 route_len=0;
*?u8 status_ptr=null;
i64 status_len=0;
*?u8 alert_ptr=null;
i64 alert_len=0;
*?u8 pose_ptr=null;
i64 pose_len=0;
*?u8 menu_ptr=null;
i64 menu_len=0;
*?u8 boot_ptr=null;
i64 boot_len=0;
*?u8 next_menu_ptr=null;
i64 next_menu_len=0;
*?u8 next_boot_ptr=null;
i64 next_boot_len=0;
*?u8 scratch_ptr=null;
i64 scratch_len=0;
f64[6] prev_knobs=[0.0,0.0,0.0,0.0,0.0,0.0];
*?u8(i32) storage_lane=fn(which){
 if(which==0){route_ptr}else{if(which==1){status_ptr}else{if(which==2){alert_ptr}else{if(which==3){pose_ptr}else{if(which==4){menu_ptr}else{if(which==5){boot_ptr}else{if(which==6){next_menu_ptr}else{if(which==7){next_boot_ptr}else{scratch_ptr}}}}}}}}
};
i64(i32) count_lane=fn(which){
 if(which==0){route_len}else{if(which==1){status_len}else{if(which==2){alert_len}else{if(which==3){pose_len}else{if(which==4){menu_len}else{if(which==5){boot_len}else{if(which==6){next_menu_len}else{if(which==7){next_boot_len}else{scratch_len}}}}}}}}
};
unit(i32,*?u8,i64) install_lanes=fn(which,bytes,extent){
 if(which==0){route_ptr=bytes;route_len=extent;};
 if(which==1){status_ptr=bytes;status_len=extent;};
 if(which==2){alert_ptr=bytes;alert_len=extent;};
 if(which==3){pose_ptr=bytes;pose_len=extent;};
 if(which==4){menu_ptr=bytes;menu_len=extent;};
 if(which==5){boot_ptr=bytes;boot_len=extent;};
 if(which==6){next_menu_ptr=bytes;next_menu_len=extent;};
 if(which==7){next_boot_ptr=bytes;next_boot_len=extent;};
 if(which==8){scratch_ptr=bytes;scratch_len=extent;};
};
unit(i32) dispose_slot=fn(which){
 *?u8 bytes=storage_lane(which);
 install_lanes(which,null,0);
 if(bytes!=null){unsafe{core.free(bytes);};};
};
unit(i32,i32) transfer_slot=fn(dst,src){
 *?u8 bytes=storage_lane(src);
 i64 extent=count_lane(src);
 install_lanes(src,null,0);
 dispose_slot(dst);
 install_lanes(dst,bytes,extent);
};
unit() clear_menu=fn{dispose_slot(4);dispose_slot(6);};
i32(i64) begin_observation=fn(capacity){
 *?u8 buffer=if(capacity>0&&capacity<=536870911){unsafe{core.alloc(core.int_extend<u64>(core.int_trunc<u32>(capacity))*8,8)}}else{null};
 install_lanes(8,buffer,0);
 if(buffer!=null){1}else{0}
};
f64(*?u8,i64) read_lane=fn(storage,i){
 unsafe{core.load<f64>(core.pointer_cast<*?f64>(core.offset<u8>(storage,i*8)))}
};
unit(f64) append_lane=fn(value){
 *!f64 destination=unsafe{core.pointer_cast<*!f64>(core.offset<u8>(scratch_ptr,scratch_len*8))};
 *destination=value;scratch_len=scratch_len+1;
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
bool(*?u8,*?u8,i64,i64) same=fn(first,second,i,extent){
 if(i>=extent){true}else{
  read_lane(first,i)==read_lane(second,i)&&same(first,second,i+1,extent)
 }
};
i32(i32,i32) changed_slots=fn(group,candidate){
 *?u8 previous=storage_lane(group);
 i64 extent=count_lane(candidate);
 if(previous==null||count_lane(group)!=extent||!same(previous,storage_lane(candidate),0,extent)){1}else{0}
};
i32(i32) changed_scratch=fn(group){changed_slots(group,8)};
unit(i32) publish_scratch=fn(group){transfer_slot(group,8);};
unit() discard_scratch=fn{dispose_slot(8);};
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
 dispose_slot(6);
 if(begin_observation(requested_capacity(0))==0){-1}else{
  record_field(0);transfer_slot(6,8);
  changed_slots(4,6)|(knob_delta(1,0)<<1)
 }
};
unit() publish_menu=fn{transfer_slot(4,6);};
i32() prepare_boot=fn{
 dispose_slot(7);
 if(begin_observation(requested_capacity(0))==0){-1}else{
  record_field(0);transfer_slot(7,8);
  if(changed_slots(5,7)==0){dispose_slot(7);1}else{0}
 }
};
unit() publish_boot=fn{transfer_slot(5,7);};
%%end
