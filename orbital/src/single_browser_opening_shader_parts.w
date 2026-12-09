%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";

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
i32 rows=0;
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
unit() append_empty=fn{
 i32 empty=io.string("");append_value(empty);io.release(empty);
};
i32(i32) finish=fn(id){
 if(rows<=1){0}else{
  i32 accepted=0;
  if(!failed&&id>=0&&id<256){
   u64 lane=core.int_extend<u64>(id);
   if(results[lane]<=1){
    i32 gap=io.string("");i32 composed=io.call1(rows,"join",io.handle(gap));io.release(gap);
    if(composed>1){results[lane]=composed;accepted=1;}else{io.release(composed);};
   };
  };
  io.release(rows);rows=0;parts=0;failed=false;accepted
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
  io.release(sources[slot]);io.release(results[slot]);
  sources[slot]=0;results[slot]=0;clear_slots(slot+1);
 };
};
unit() clear=fn{
 io.release(rows);rows=0;parts=0;failed=false;clear_slots(0);
};
%%end
