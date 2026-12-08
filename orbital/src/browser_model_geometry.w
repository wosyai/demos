%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
scene=namespace orbital "browser_model_container.w";
struct copy Accessor {
 f64 offset;f64 bytes;f64 count;f64 arity;f64 format;
 bool normalized;
}
Accessor() no_accessor=fn{{.offset=0.0;.bytes=0.0;.count=0.0;.arity=0.0;.format=0.0;.normalized=false;}};
f64(i32,std.utf8) number_zero=fn(document,key){
 i32 value=io.get(document,key);
 f64 result=if(value<=1){0.0}else{io.numeric(value)};
 io.release(value);result
};
i32(i32,std.utf8,f64) at=fn(document,key,index){
 i32 collection=io.get(document,key);
 i32 row=if(collection<=1){0}else{
  if(index>=0.0&&index<scene.numeric(collection,"length")){io.call1(collection,"at",io.scalar(index))}else{0}
 };
 io.release(collection);row
};
f64(i32) shape=fn(row){
 i32 name=io.get(row,"type");
 u8[16] value=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
 i32 extent=if(name>1){io.utf8_length(name)}else{0};
 i32 length=if(extent>0&&extent<=16){io.utf8_encode(name,&!value,extent)}else{0};io.release(name);
 if(length==6&&value[0]==83&&value[1]==67&&value[2]==65&&value[3]==76&&value[4]==65&&value[5]==82){1.0}else{
  if(length==4&&value[0]==86&&value[1]==69&&value[2]==67&&value[3]>=50&&value[3]<=52){
   core.sint_to_float<f64>(core.int_extend<i32>(value[3])-48)
  }else{
   if(length==4&&value[0]==77&&value[1]==65&&value[2]==84&&value[3]==52){16.0}else{0.0}
  }
 }
};
f64(f64) value_size=fn(format){
 if(format==5126.0){4.0}else{if(format==5123.0){2.0}else{if(format==5121.0){1.0}else{0.0}}}
};
Accessor(*scene.Model,f64) accessor=fn(asset,id){
 i32 row=at((*asset).document,"accessors",id);
 if(row<=1){no_accessor()}else{
  i32 view=at((*asset).document,"bufferViews",scene.numeric(row,"bufferView"));
  f64 count=scene.numeric(row,"count");
  f64 format=scene.numeric(row,"componentType");
  f64 arity=shape(row);
  f64 width=value_size(format)*arity;
  f64 extent=count*width;f64 row_start=number_zero(row,"byteOffset");
  f64 view_start=if(view>1){number_zero(view,"byteOffset")}else{-1.0};
  f64 view_bytes=if(view>1){scene.numeric(view,"byteLength")}else{0.0};
  f64 stride=if(view>1){number_zero(view,"byteStride")}else{0.0};
  i32 normalize_value=io.get(row,"normalized");bool normalized=normalize_value==3;
  io.release(normalize_value);io.release(view);io.release(row);
  if(count>0.0&&extent>0.0&&row_start>=0.0&&view_start>=0.0&&(stride==0.0||stride==width)&&
     row_start+extent<=view_bytes&&view_start+view_bytes<=(*asset).binary_length){
   {.offset=(*asset).binary_offset+view_start+row_start;.bytes=extent;.count=count;.arity=arity;.format=format;.normalized=normalized;}
  }else{no_accessor()}
 }
};
i32(*scene.Model,Accessor) data_view=fn(asset,span){
 if(span.bytes<=0.0){0}else{
  i32 array=io.root(20);
  i32 bytes=io.construct3(array,io.handle((*asset).binary),io.scalar(span.offset),io.scalar(span.bytes));
  io.release(array);bytes
 }
};
%%end
