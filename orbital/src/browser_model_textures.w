%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
gpu=namespace orbital "single_webgl.w";
doc=namespace orbital "browser_model_container.w";
geometry=namespace orbital "browser_model_geometry.w";
maps=namespace orbital "browser_wasm.w";
i32(*doc.Model,f64) image_blob=fn(asset,id){
 i32 entry=geometry.at((*asset).document,"images",id);
 if(entry<=1){0}else{
  i32 kind=io.get(entry,"mimeType");
  i32 view=geometry.at((*asset).document,"bufferViews",doc.numeric(entry,"bufferView"));
  f64 offset=if(view>1){geometry.number_zero(view,"byteOffset")}else{-1.0};
  f64 length=if(view>1){doc.numeric(view,"byteLength")}else{0.0};
  i32 result=if(offset>=0.0&&length>0.0&&offset+length<=(*asset).binary_length&&kind>1){
   i32 bytes=io.root(20);
   i32 buffer=io.construct3(bytes,io.handle((*asset).binary),io.scalar((*asset).binary_offset+offset),io.scalar(length));
   i32 list=io.list1(io.handle(buffer));i32 options=maps.import_object();
   io.set(options,"type",kind);
   i32 Blob=io.root(11);
   i32 image=io.construct2(Blob,io.handle(list),io.handle(options));
   io.release(Blob);io.release(options);io.release(list);io.release(buffer);io.release(bytes);
   image
  }else{0};
  io.release(view);io.release(kind);io.release(entry);
  result
 }
};
i32(i32) decode=fn(blob){
 i32 bitmap=io.root(8);i32 options=maps.import_object();
 i32 no_conversion=io.string("none");io.set(options,"colorSpaceConversion",no_conversion);
 i32 receipt=io.invoke2(bitmap,io.handle(blob),io.handle(options));
 io.release(no_conversion);io.release(options);io.release(bitmap);
 receipt
};
i32(i32,i32) upload=fn(device,bitmap){
 i32 texture=gpu.new_texture(device);
 if(texture>1){
  gpu.bind_texture(device,3553.0,texture);
  io.release(io.call6(device,"texImage2D",io.scalar(3553.0),io.scalar(0.0),io.scalar(6408.0),io.scalar(6408.0),io.scalar(5121.0),io.handle(bitmap)));
  gpu.parameter(device,3553.0,10240.0,9729.0);
  gpu.parameter(device,3553.0,10241.0,9987.0);
  io.release(io.call1(device,"generateMipmap",io.scalar(3553.0)));
 };
 io.release(io.call0(bitmap,"close"));
 texture
};
%%end
