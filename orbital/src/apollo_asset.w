%%start
std=namespace std "bootstrap.w";
data=extern wasm "apollo_asset_buffer" {
 i32(i32) latin;
 i32(i32) word;
 i32(i32) joint;
 f32(i32) weight;
 unit(i32,i32) vertex;
 i32(i32) triangle_index;
 i32(i32) covered;
 unit(i32,i32,i32) keep;
};
std.utf8 left="Left";
std.utf8 right="Right";
std.utf8 lower="ArmLower";
std.utf8 upper="ArmUpper";
std.utf8 hand="Hand";
bool(std.utf8,i32,i32,i32) prefix_at=fn(prefix,offset,length,lane){
 if(core.int_extend<u64>(lane)>=prefix.length){true}else{
  offset+lane<length&&data.latin(offset+lane)==core.int_extend<i32>(
    unsafe{core.load<u8>(core.offset<u8>(prefix.data,core.int_extend<i64>(lane)))}
  )&&prefix_at(prefix,offset,length,lane+1)
 }
};
i32(i32) arm_joint=fn(length){
 i32 offset=if(prefix_at(left,0,length,0)){4}else{if(prefix_at(right,0,length,0)){5}else{0}};
 if(offset!=0&&(prefix_at(lower,offset,length,0)||prefix_at(upper,offset,length,0)||prefix_at(hand,offset,length,0))){1}else{0}
};
f32(i32,f32) add_weight=fn(index,total){if(data.joint(index)!=0){total+data.weight(index)}else{total}};
unit(i32,i32) vertices=fn(start,end){
 if(end-start>1){
  i32 mid=start+(end-start)/2;
  vertices(start,mid);vertices(mid,end);
 }else{if(start<end){
  i32 i=start*4;
  f32 weight=add_weight(i+3,add_weight(i+2,add_weight(i+1,add_weight(i,0.0))));
  data.vertex(start,if(core.float_extend<f64>(weight)>0.6){1}else{0});
 };};
};
unit(i32,i32) faces=fn(start,end){
 if(end-start>1){
  i32 mid=start+(end-start)/2;
  faces(start,mid);faces(mid,end);
 }else{if(start<end){
  i32 i=start*3;
  i32 a=data.triangle_index(i);i32 b=data.triangle_index(i+1);i32 c=data.triangle_index(i+2);
  if(data.covered(a)!=0&&data.covered(b)!=0&&data.covered(c)!=0){data.keep(a,b,c);};
 };};
};
i32(i32,i32,i32) sleeve=fn(joints,weights,indices){
 if(joints<0||weights!=joints||joints%4!=0||indices<0||indices%3!=0){0}else{
  vertices(0,joints/4);faces(0,indices/3);1
 }
};
bool(f64) integer=fn(x){
 x>=0.0&&x<=4294967295.0&&core.sint_to_float<f64>(core.float_to_sint_trunc<i64>(x))==x
};
f64(f64) word=fn(at){
 i32 offset=core.float_to_sint_trunc<i32>(if(at>2147483647.0){at-4294967296.0}else{at});
 i32 value=data.word(offset);
 if(value<0){4294967296.0+core.sint_to_float<f64>(value)}else{core.sint_to_float<f64>(value)}
};
f64(f64) glb_json_length=fn(size){
 if(!integer(size)||size<28.0){-1.0}else{
  if(word(0.0)!=1179937895.0||word(4.0)!=2.0||word(8.0)!=size||word(16.0)!=1313821514.0){-1.0}else{
   f64 json_length=word(12.0);
   if(json_length<4.0||json_length>size-28.0){-1.0}else{
    f64 header=json_length+20.0;
    if(word(header+4.0)!=5130562.0||word(header)>size-header-8.0){-1.0}else{json_length}
   }
  }
 }
};
i32(f64,f64,f64) byte_range=fn(size,offset,length){
 if(integer(offset)&&integer(length)&&offset<=size&&length<=size-offset){1}else{0}
};
i32(f64,f64,f64,f64,f64,f64,f64) access=fn(bin_size,view_offset,view_size,offset,count,element_size,stride){
 if(byte_range(bin_size,view_offset,view_size)==0||!integer(offset)||!integer(count)
   ||!integer(element_size)||element_size==0.0||(stride!=0.0&&stride!=element_size)){0}else{
  byte_range(view_size,offset,count*element_size)
 }
};
%%end
