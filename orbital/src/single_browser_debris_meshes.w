%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
gpu=namespace orbital "single_webgl.w";
wasm=namespace orbital "browser_wasm.w";
i32 storage=0;
i32 read_view=0;
i32 device=0;
f64 bytes=0.0;
i32[7] arrays=[0,0,0,0,0,0,0];
i32[7] buffers=[0,0,0,0,0,0,0];
i32[7] indices=[0,0,0,0,0,0,0];
i32[7] sizes=[0,0,0,0,0,0,0];
i32 rows=0;
bool failed=false;
f64(i32) to_number=fn(n){core.sint_to_float<f64>(n)};
bool(i32,f64) contains=fn(address,length){
 address>=0&&length>=0.0&&to_number(address)+length<=bytes
};
unit(i32,i32) begin=fn(context,body){
 storage=io.retain(body);device=context;
 i32 layout=io.get(storage,"byteLength");bytes=io.numeric(layout);io.release(layout);
 i32 kind=io.root(19);read_view=io.construct1(kind,io.handle(storage));io.release(kind);
};
unit() finish=fn{
 io.release(storage);io.release(read_view);storage=0;read_view=0;bytes=0.0;
};
f64() extent=fn{bytes};
f64(i32,std.utf8) read=fn(address,method){
 i32 value=io.call2(read_view,method,io.scalar(to_number(address)),io.handle(3));
 f64 result=io.numeric(value);io.release(value);result
};
i32(i32) word=fn(address){
 if(contains(address,4.0)){
  f64 raw=read(address,"getUint32");
  if(raw>2147483647.0){-1}else{core.float_to_sint_trunc<i32>(raw)}
 }else{-1}
};
f64(i32) coordinate=fn(address){
 if(contains(address,4.0)){read(address,"getFloat32")}else{0.0}
};
i32(i32) index=fn(address){
 if(contains(address,2.0)){core.float_to_sint_trunc<i32>(read(address,"getUint16"))}else{65535}
};
unit(i32,i32,i32,i32,i32) receive=fn(id,start,words,element_start,count){
 if(id<1||id>7||count<=0||words<=0||words%9!=0||count%3!=0||start%4!=0||element_start%2!=0||
    !contains(start,4.0*to_number(words))||!contains(element_start,2.0*to_number(count))){
  failed=true;
 }else{
  u64 slot=core.int_extend<u64>(id-1);
  if(sizes[slot]>0){failed=true;}else{
   i32 vertex_array=io.root(23);i32 element_array=io.root(24);
   i32 points=io.construct3(vertex_array,io.handle(storage),io.scalar(to_number(start)),io.scalar(to_number(words)));
   i32 order=io.construct3(element_array,io.handle(storage),io.scalar(to_number(element_start)),io.scalar(to_number(count)));
   io.release(vertex_array);io.release(element_array);
   arrays[slot]=gpu.new_array(device);buffers[slot]=gpu.new_buffer(device);indices[slot]=gpu.new_buffer(device);
   gpu.vertex_array(device,arrays[slot]);gpu.bind_buffer(device,34962.0,buffers[slot]);
   gpu.buffer_data(device,34962.0,points,35044.0);
   gpu.vertex_attribute(device,0.0,3.0,5126.0,false,36.0,0.0);
   gpu.vertex_attribute(device,1.0,3.0,5126.0,false,36.0,12.0);
   gpu.vertex_attribute(device,2.0,3.0,5126.0,false,36.0,24.0);
   gpu.bind_buffer(device,34963.0,indices[slot]);gpu.buffer_data(device,34963.0,order,35044.0);
   io.release(points);io.release(order);sizes[slot]=count;rows=rows+1;
  };
 };
};
bool() ready=fn{!failed&&rows==7};
unit(i32) draw=fn(id){
 if(id>=1&&id<=7&&!failed){
  u64 slot=core.int_extend<u64>(id-1);
  if(sizes[slot]>0){
   gpu.vertex_array(device,arrays[slot]);
   gpu.draw_elements(device,4.0,to_number(sizes[slot]),5123.0,0.0);
  };
 };
};
# SOURCE: Both opening Relay and the independent mission use the same checked mesh receiver.
bool(i32,i32) bind=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 port=wasm.import_object();
  bool linked=wasm.export_install(port,"word",owner,"debris_word")&&
   wasm.export_install(port,"coordinate",owner,"debris_coordinate")&&
   wasm.export_install(port,"index",owner,"debris_index")&&
   wasm.export_install(port,"mesh",owner,"debris_mesh_receipt")&&
   wasm.namespace_install(imports,"debris_asset_buffer",port);
  io.release(port);linked
 }
};
%%end
