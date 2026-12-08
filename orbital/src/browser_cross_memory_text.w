%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
bytes=extern wasm "browser" {i32(i32,i32,i32,i32,i32) buffer;};
i32() decoder=fn{
 i32 constructor_handle=io.root(21);
 i32 result=io.construct0(constructor_handle);
 io.release(constructor_handle);result
};
i32(i32,i32,i32,i32) read=fn(text_decoder,memory,address,count){
 if(text_decoder<=1||memory<=1||address<0||count<0){0}else{
  i32 buffer=io.get(memory,"buffer");i32 extent=io.get(buffer,"byteLength");
  f64 length=io.numeric(extent);io.release(extent);io.release(buffer);
  f64 start=core.sint_to_float<f64>(address);f64 size=core.sint_to_float<f64>(count);
  if(start+size>length){0}else{
   # OWNERSHIP: The source bytes are read with an explicit extent and borrowed for one decoder call.
   i32 view=bytes.buffer(0,address,count,0,memory);
   i32 result=io.call1(text_decoder,"decode",io.handle(view));
   io.release(view);result
  }
 }
};
%%end
