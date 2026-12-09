%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
types=extern wasm "browser" { i32(i32) kind; };
wasi=extern wasm "wasi_snapshot_preview1" { unit(i32) proc_exit; };
# SOURCE: The record is passed synchronously from the actual producer; no default samples.
i32 record=0;
i32 count=0;
i32(i32) begin=fn(values){
 if(record>1||values<=1||(types.kind(values)!=4&&types.kind(values)!=7)){0}else{
  i32 length=io.get(values,"length");
  f64 reading=if(types.kind(length)==2){io.numeric(length)}else{-1.0};io.release(length);
  if(reading>=1.0&&reading<=2147483647.0){
   i32 size=core.float_to_sint_trunc<i32>(reading);
   if(core.sint_to_float<f64>(size)!=reading){0}else{record=io.retain(values);count=size;1}
  }else{0}
 }
};
unit() finish=fn{
 io.release(record);record=0;count=0;
};
f64(i32) float_at=fn(index){
 if(record<=1||index<0||index>=count){wasi.proc_exit(87);0.0}else{
  i32 string=io.root(25);
  i32 key=io.invoke1(string,io.scalar(core.sint_to_float<f64>(index)));
  i32 value=io.property(record,key);
  i32 kind=types.kind(value);
  f64 result=if(kind==2||kind==10){io.numeric(value)}else{0.0};
  io.release(value);io.release(key);io.release(string);
  if(kind!=2&&kind!=10){wasi.proc_exit(87);0.0}else{result}
 }
};
bool(i32,i32) bind=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 view=wasm.import_object();
  bool ok=wasm.export_install(view,"float_at",owner,"opening_numeric_float_at")&&
   wasm.namespace_install(imports,"native_numeric_record",view);
  io.release(view);ok
 }
};
%%end
