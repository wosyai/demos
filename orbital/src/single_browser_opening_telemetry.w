%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
cross=namespace orbital "browser_cross_memory_text.w";
wasm=namespace orbital "browser_wasm.w";
port=extern wasm "browser" { unsafe i32(*?u8,i32) list; };
# OWNERSHIP: One scoped snapshot from the canonical numeric and text producer.
i32 memory=0;
i32 decoder=0;
i32[7] lines=[0,0,0,0,0,0,0];
i32[7] sizes=[0,0,0,0,0,0,0];
f64 fuel=-1.0;
bool failed=false;
i32(i32) begin=fn(menu){
 if(menu<=1||memory>1){0}else{
  i32 view=io.get(menu,"memory");i32 codec=cross.decoder();
  if(view<=1||codec<=1){io.release(view);io.release(codec);0}else{
   memory=view;decoder=codec;failed=false;fuel=-1.0;1
  }
 }
};
unit(i32,i32,i32) append=fn(slot,value,bytes){
 if(memory>1&&!failed){
  if(slot<0||slot>=7||value<=1||bytes<0){failed=true;}else{
   u64 lane=core.int_extend<u64>(slot);
   if(bytes>16384-sizes[lane]){failed=true;}else{
    if(lines[lane]<=1){lines[lane]=unsafe{port.list(null,0)};};
    io.release(io.call1(lines[lane],"push",io.handle(value)));
    sizes[lane]=sizes[lane]+bytes;
   }
  };
 };
};
unit(i32,i32,i32) text=fn(slot,address,bytes){
 if(memory>1&&!failed){
  if(bytes<0||bytes>16384){failed=true;}else{
   i32 value=cross.read(decoder,memory,address,bytes);
   append(slot,value,bytes);io.release(value);
  };
 };
};
unit(i32,i32) integer=fn(slot,value){
 if(memory>1&&!failed){
  i32 factory=io.root(25);i32 piece=io.invoke1(factory,io.scalar(core.sint_to_float<f64>(value)));
  append(slot,piece,io.utf8_length(piece));io.release(piece);io.release(factory);
 };
};
unit(f64) fuel_ratio=fn(value){
 if(memory>1&&!failed){
  if(value>=0.0&&value<=1.0){fuel=value;}else{failed=true;};
 };
};
unit(i32,i32,u64) collect=fn(packet,empty,index){
 if(index<7){
  i32 line=if(lines[index]>1){io.call1(lines[index],"join",io.handle(empty))}else{io.retain(empty)};
  io.release(io.call1(packet,"push",io.handle(line)));io.release(line);
  collect(packet,empty,index+1);
 };
};
unit(u64) clear=fn(index){
 if(index<7){io.release(lines[index]);lines[index]=0;sizes[index]=0;clear(index+1);};
};
i32() finish=fn{
 if(memory<=1){0}else{
  i32 result=if(failed){0}else{
   i32 packet=unsafe{port.list(null,0)};i32 empty=io.string("");
   collect(packet,empty,0);io.release(empty);
   io.release(io.call1(packet,"push",io.scalar(fuel)));packet
  };
  clear(0);io.release(decoder);io.release(memory);decoder=0;memory=0;fuel=-1.0;failed=false;result
 }
};
# OWNERSHIP: Only a complete Menu-produced packet replaces the live snapshot.
i32 snapshot=0;
i32(i32,f64,f64) observe=fn(menu,active,far){
 if(menu<=1||(active!=0.0&&active!=1.0)||(far!=0.0&&far!=1.0)||begin(menu)!=1){0}else{
  io.release(io.call2(menu,"telemetry_observed",io.scalar(active),io.scalar(far)));
  i32 latest=finish();
  if(latest<=1){0}else{io.release(snapshot);snapshot=latest;1}
 }
};
i32() retained_snapshot=fn{if(snapshot>1){io.retain(snapshot)}else{0}};
bool(i32,i32) bind=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 view=wasm.import_object();
  bool ready=wasm.export_install(view,"text",owner,"opening_telemetry_text")&&
   wasm.export_install(view,"integer",owner,"opening_telemetry_integer")&&
   wasm.export_install(view,"fuel_ratio",owner,"opening_telemetry_fuel_ratio")&&
   wasm.namespace_install(imports,"telemetry_view",view);
  io.release(view);ready
 }
};
%%end
