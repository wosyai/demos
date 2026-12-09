%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
cross=namespace orbital "browser_cross_memory_text.w";
wasm=namespace orbital "browser_wasm.w";
port=extern wasm "browser" { unsafe i32(*?u8,i32) list; };
# OWNERSHIP: Captures only typed outputs from the existing art policy. No renderer or input.
i32 memory=0;
i32 decoder=0;
i32 rows=0;
i32 caption=0;
bool failed=false;
i32(i32) begin=fn(source){
 if(memory>1||source<=1){0}else{
  i32 view=io.get(source,"memory");i32 codec=cross.decoder();
  if(view<=1||codec<=1){io.release(view);io.release(codec);0}else{
   memory=view;decoder=codec;rows=unsafe{port.list(null,0)};caption=io.string("");failed=false;1
  }
 }
};
unit(i32,i32) label=fn(address,count){
 if(memory>1&&!failed){
  if(count<0){failed=true;}else{
   i32 result=cross.read(decoder,memory,address,count);
   if(result<=1){failed=true;}else{io.release(caption);caption=result;};
  };
 };
};
bool(f64) finite=fn(value){value-value==0.0};
unit(i32,f64,f64,f64,f64,f64) number=fn(index,a,b,c,d,e){
 if(memory>1&&!failed){
  if(!finite(a)||!finite(b)||!finite(c)||!finite(d)||!finite(e)){failed=true;}else{
   i32 tuple=unsafe{port.list(null,0)};
   io.release(io.call6(tuple,"push",io.scalar(core.sint_to_float<f64>(index)),io.scalar(a),io.scalar(b),io.scalar(c),io.scalar(d),io.scalar(e)));
   io.release(io.call1(rows,"push",io.handle(tuple)));io.release(tuple);
  };
 };
};
i32() finish=fn{
 if(memory<=1){0}else{
  i32 result=if(failed){0}else{
   i32 packet=unsafe{port.list(null,0)};
   io.release(io.call2(packet,"push",io.handle(caption),io.handle(rows)));packet
  };
  io.release(caption);io.release(rows);io.release(decoder);io.release(memory);
  caption=0;rows=0;decoder=0;memory=0;failed=false;result
 }
};
bool(i32,i32) bind=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 view=wasm.import_object();
  bool linked=wasm.export_install(view,"number",owner,"opening_art_record_number")&&
   wasm.export_install(view,"label",owner,"opening_art_record_label")&&
   wasm.namespace_install(imports,"visor_art_view",view);
  io.release(view);linked
 }
};
%%end
