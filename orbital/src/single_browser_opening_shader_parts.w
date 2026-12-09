%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
named=namespace orbital "single_browser_opening_shader_binding.w";
wasm=namespace orbital "browser_wasm.w";

# SOURCE: Concatenation for the canonical opening shader composition port.
# OWNERSHIP: Browser handles are retained at registration and released
# OWNERSHIP: with their source/output; incomplete transactions never publish.
i32[256] sources=[
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
];
i32[256] results=[
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
];
i32[256] packets=[
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
];
i32 rows=0;
i32 template=0;
i32 parts=0;
bool failed=false;
i32(i32,i32) register=fn(slot,input){
 if(slot<0||slot>=256||input<=1){0}else{
  u64 lane=core.int_extend<u64>(slot);
  if(sources[lane]>1){0}else{sources[lane]=io.retain(input);1}
 }
};
unit() start=fn{
 if(rows>1){failed=true;}else{
  named.clear();
  i32 empty=io.string("");rows=io.list1(io.handle(empty));
  io.release(empty);parts=0;failed=rows<=1;
 };
};
i32(i32) source=fn(id){
 if(id>=0&&id<256){sources[core.int_extend<u64>(id)]}
 else{if(id<0&&id>=-256){results[core.int_extend<u64>(-1-id)]}else{0}}
};
unit(i32) append_value=fn(value){
 if(rows<=1||parts>=64||value<=1){failed=true;}else{
  io.release(io.call1(rows,"push",io.handle(value)));parts=parts+1;
 };
};
unit(i32) append=fn(id){append_value(source(id));};
unit(i32) start_template=fn(id){
 start();
 if(!failed&&template<=1){
  i32 input=source(id);
  if(input<=1){failed=true;}else{
   i32 strings=io.root(25);
   if(strings>1){template=io.construct1(strings,io.handle(input));}else{failed=true;};
   io.release(strings);
  };
 }else{failed=true;};
};
i32(i32,i32) register_packet=fn(id,packet){
 if(id<0||id>=256||packet<=1){0}else{
  u64 lane=core.int_extend<u64>(id);
  i32 buffers=io.root(27);
  i32 view=if(buffers>1){io.call1(buffers,"isView",io.handle(packet))}else{0};
  bool typed=view==3;
  io.release(view);io.release(buffers);
  i32 extent=if(typed){io.get(packet,"length")}else{0};
  f64 size=io.numeric(extent);io.release(extent);
  if(!typed||packets[lane]>1||!(size>=0.0&&size<=65536.0)){0}
  else{packets[lane]=io.retain(packet);1}
 }
};
unit(i32,i32) append_decimal=fn(id,lane){
 if(rows<=1||id<0||id>=256||lane<0){failed=true;}else{
  i32 packet=packets[core.int_extend<u64>(id)];
  if(packet<=1){failed=true;}else{
   i32 raw=io.call1(packet,"at",io.scalar(core.sint_to_float<f64>(lane)));
   i32 numbers=io.root(26);
   i32 finite=if(numbers>1&&raw>3){io.call1(numbers,"isFinite",io.handle(raw))}else{0};
   if(finite!=3){failed=true;}else{
    i32 value=io.construct1(numbers,io.handle(raw));
    i32 integer=io.call1(numbers,"isInteger",io.handle(raw));
    bool whole=integer==3;io.release(integer);
    i32 rendered=if(whole){io.call1(value,"toFixed",io.scalar(1.0))}else{io.call0(value,"toString")};
    append_value(rendered);io.release(rendered);io.release(value);
   };
   io.release(finite);io.release(numbers);io.release(raw);
  };
 };
};
unit() append_empty=fn{
 i32 empty=io.string("");append_value(empty);io.release(empty);
};
unit(i32,i32,i32) append_slice=fn(output,from,to){
 i32 slice=io.call2(template,"slice",io.scalar(core.sint_to_float<f64>(from)),io.scalar(core.sint_to_float<f64>(to)));
 io.release(io.call1(output,"push",io.handle(slice)));io.release(slice);
};
i32(i32,i32,i32) find=fn(needle,cursor_at,limit){
 i32 raw=io.call2(template,"indexOf",io.handle(needle),io.scalar(core.sint_to_float<f64>(cursor_at)));
 f64 index=io.numeric(raw);io.release(raw);
 if(index>=0.0&&index<=core.sint_to_float<f64>(limit)){core.float_to_sint_trunc<i32>(index)}else{-1}
};
i32(i32,i32,i32,i32) slot_at=fn(cursor_at,last,read,digits){
 if(cursor_at==last){read}else{
  if(cursor_at>last||digits>=3){-1}else{
   i32 raw=io.call1(template,"charCodeAt",io.scalar(core.sint_to_float<f64>(cursor_at)));
   f64 code=io.numeric(raw);io.release(raw);
   if(code<48.0||code>57.0){-1}else{slot_at(cursor_at+1,last,read*10+core.float_to_sint_trunc<i32>(code)-48,digits+1)}
  }
 }
};
bool(i32,i32,i32,i32,i32,i32) substitute=fn(output,open,close,cursor,limit,holes){
 i32 left=find(open,cursor,limit);
 if(left<0){append_slice(output,cursor,limit);true}else{
  if(holes>=64){false}else{
   i32 right=find(close,left+3,limit);
   i32 slot=if(right>left+3){slot_at(left+3,right,0,0)}else{-1};
   if(slot<0||slot>=parts){false}else{
    i32 arg=io.call1(rows,"at",io.scalar(core.sint_to_float<f64>(slot+1)));
    append_slice(output,cursor,left);io.release(io.call1(output,"push",io.handle(arg)));io.release(arg);
    substitute(output,open,close,right+2,limit,holes+1)
   }
  }
 }
};
i32(i32) compose=fn(id){
 if(rows<=1){0}else{
  i32 accepted=0;
  if(!failed&&template>1&&id>=0&&id<256&&results[core.int_extend<u64>(id)]<=1){
   i32 extent=io.get(template,"length");f64 count=io.numeric(extent);io.release(extent);
   if(count>=0.0&&count<=65536.0){
    i32 empty=io.string("");i32 out=io.list1(io.handle(empty));
    i32 open=io.string("{{@");i32 close=io.string("}}");
    if(substitute(out,open,close,0,core.float_to_sint_trunc<i32>(count),0)){
     results[core.int_extend<u64>(id)]=io.call1(out,"join",io.handle(empty));
     accepted=1;
    };
    io.release(close);io.release(open);io.release(out);io.release(empty);
   };
  };
  io.release(template);io.release(rows);template=0;rows=0;parts=0;failed=false;accepted
 }
};
bool(i32) attach=fn(selector){named.attach(selector)==1};
unit(i32,i32,i32) include=fn(id,address,count){
 if(rows<=1||template<=1||!named.declare(address,count,source(id),false)){failed=true;};
};
unit(i32,i32,i32) packet_bind=fn(id,address,count){
 if(rows<=1||template<=1||id<0||id>=256){failed=true;}else{
  if(!named.declare(address,count,packets[core.int_extend<u64>(id)],true)){failed=true;};
 };
};
i32(i32) bind=fn(id){
 if(rows<=1){0}else{
  i32 accepted=0;
  if(!failed&&template>1&&id>=0&&id<256&&results[core.int_extend<u64>(id)]<=1){
   i32 result=named.render(template);
   if(result>1){results[core.int_extend<u64>(id)]=result;accepted=1;}else{io.release(result);};
  };
  named.clear();io.release(template);io.release(rows);template=0;rows=0;parts=0;failed=false;accepted
 }
};
bool(i32,i32) install=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 port=wasm.import_object();
  bool linked=wasm.export_install(port,"begin",owner,"opening_shader_begin")&&
   wasm.export_install(port,"begin_concat",owner,"opening_shader_begin_concat")&&
   wasm.export_install(port,"include",owner,"opening_shader_include")&&
   wasm.export_install(port,"packet",owner,"opening_shader_packet_bind")&&
   wasm.export_install(port,"append",owner,"opening_shader_append")&&
   wasm.export_install(port,"append_empty",owner,"opening_shader_append_empty")&&
   wasm.export_install(port,"append_decimal",owner,"opening_shader_append_decimal")&&
   wasm.export_install(port,"bind",owner,"opening_shader_native_bind")&&
   wasm.export_install(port,"compose",owner,"opening_shader_native_compose")&&
   wasm.export_install(port,"concatenate",owner,"opening_shader_native_concatenate")&&
   wasm.namespace_install(imports,"native_shader",port);
  io.release(port);linked
 }
};
i32(i32) finish=fn(id){
 if(rows<=1){0}else{
  i32 accepted=0;
  if(!failed&&template<=1&&id>=0&&id<256){
   u64 lane=core.int_extend<u64>(id);
   if(results[lane]<=1){
    i32 gap=io.string("");i32 composed=io.call1(rows,"join",io.handle(gap));io.release(gap);
    if(composed>1){results[lane]=composed;accepted=1;}else{io.release(composed);};
   };
  };
  io.release(template);io.release(rows);template=0;rows=0;parts=0;failed=false;accepted
 }
};
i32(i32) take=fn(id){
 if(id<0||id>=256){0}else{
  u64 lane=core.int_extend<u64>(id);
  i32 value=results[lane];results[lane]=0;value
 }
};
unit(u64) clear_slots=fn(slot){
 if(slot<256){
  io.release(sources[slot]);io.release(results[slot]);io.release(packets[slot]);
  sources[slot]=0;results[slot]=0;packets[slot]=0;clear_slots(slot+1);
 };
};
unit() clear=fn{
 named.clear();io.release(template);io.release(rows);template=0;rows=0;parts=0;failed=false;clear_slots(0);
};
%%end
