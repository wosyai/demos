%%start
io=extern wasm "debris_asset_buffer" {i32(i32) word;};
wire=extern wasm "apple_packed_browser" {
 unsafe unit(*?u8,i32,i32) input;
 unsafe unit(*?u8,i32,i32) output;
};
model=extern wasm "apple_asset_buffer" {i32(i32,i32) node_finite;f64(i32,i32) node_value;f64(i32) triangle_index;};
i32 glb_header=1179937895;
i32 json_header=1313821514;
i32 binary_header=5130562;
i32(f64) inspect=fn(length){
    if(!(length>=32.0&&length<=2000000.0)){-1}else{
        i32 size=core.float_to_sint_trunc<i32>(length);
        if(io.word(0)!=glb_header||io.word(4)!=2||io.word(8)!=size||io.word(16)!=json_header){-1}else{
            i32 n=io.word(12);
            if(n<0||n>size-28){-1}else{
                i32 head=n+20;i32 end=n+28;
                if(io.word(head+4)!=binary_header||io.word(head)!=size-end){-1}else{n}
            }
        }
    }
};
f64(f64,f64,i32) section=fn(total,length,lane){if(lane==0){20.0}else{if(lane==1){length+28.0}else{total-length-28.0}}};
i32(i32,i32) uv_span=fn(lane,position_values){if(lane==0){(2*position_values)/3}else{0}};
f64(i32,f64,f64,f64,i32,f64,i32,f64,f64,f64) checked_accessor=
fn(lane,size,base,count,offset_set,offset,stride_set,stride,arity,component_width){
 f64 width=arity*component_width;
 f64 relative=if(offset_set!=0){offset}else{0.0};
 f64 step=if(stride_set!=0){stride}else{width};
 if(component_width<=0.0||accessor(size,count,width,step,relative)==0){-1.0}else{
  if(lane==0){base+relative}else{if(lane==1){step}else{if(lane==2){count*arity}else{count}}}
 }
};
struct PackedInput { u8[] bytes; }
struct PackedOutput { u32[] words; }
struct BlankUV { f32[] lanes; }
u32(*PackedInput,i64,i64,i64,i64,i64) packed_word=fn(source,start,stride,row_size,begin,count){
 u32 result=0;
 if(begin<count){
  i64 at=start+(begin/row_size)*stride+begin%row_size;
  result=core.int_extend<u32>((*source).bytes[core.bitcast<u64>(at)]);
 };
 if(begin+1<count){
  i64 i=begin+1;i64 at=start+(i/row_size)*stride+i%row_size;
  result=result|(core.int_extend<u32>((*source).bytes[core.bitcast<u64>(at)])<<8);
 };
 if(begin+2<count){
  i64 i=begin+2;i64 at=start+(i/row_size)*stride+i%row_size;
  result=result|(core.int_extend<u32>((*source).bytes[core.bitcast<u64>(at)])<<16);
 };
 if(begin+3<count){
  i64 i=begin+3;i64 at=start+(i/row_size)*stride+i%row_size;
  result=result|(core.int_extend<u32>((*source).bytes[core.bitcast<u64>(at)])<<24);
 };
 result
};
unit(*PackedInput,*!PackedOutput,i64,i64,i64,i64,i64,i64) copy_accessor=
fn(source,target,start,stride,row_size,begin,end,count){
 if(end-begin>1){
  i64 mid=begin+(end-begin)/2;
  copy_accessor(source,&!(*target),start,stride,row_size,begin,mid,count);
  copy_accessor(source,&!(*target),start,stride,row_size,mid,end,count);
 }else{if(end>begin){
  (*target).words[core.bitcast<u64>(begin)]=packed_word(source,start,stride,row_size,begin*4,count);
 };};
};
i32(f64,f64,f64,f64,i32,f64,i32,f64,f64,i32) decode_accessor=
fn(size,base,count,width,offset_set,offset,stride_set,stride,arity,tag){
 f64 start=checked_accessor(0,size,0.0,count,offset_set,offset,stride_set,stride,arity,width);
 f64 step=checked_accessor(1,size,0.0,count,offset_set,offset,stride_set,stride,arity,width);
 f64 extent=count*width*arity;
 if(start<0.0||size>2147483647.0||!natural(base)||base+size>2147483647.0||extent>2147483647.0){0}else{
  i64 alignment=core.float_to_sint_trunc<i64>(width);
  i64 absolute=core.float_to_sint_trunc<i64>(base+start);
  i64 step_bytes=core.float_to_sint_trunc<i64>(step);
  if(absolute%alignment!=0||(count>1.0&&step_bytes%alignment!=0)){0}else{
   i32 bytes=core.float_to_sint_trunc<i32>(size);
   i64 output_bytes=core.float_to_sint_trunc<i64>(extent);
   i64 words=(output_bytes+3)/4;
   u64 input_capacity=core.int_extend<u64>(bytes);
   u64 output_capacity=core.bitcast<u64>(words);
   u8[input_capacity] source_bytes;
   PackedInput source={.bytes=source_bytes;};
   u32[output_capacity] output_words;
   PackedOutput output={.words=output_words;};
   unsafe{wire.input(&?source.bytes[0],core.float_to_sint_trunc<i32>(base),bytes);};
   copy_accessor(&source,&!output,core.float_to_sint_trunc<i64>(start),step_bytes,
    core.float_to_sint_trunc<i64>(arity*width),0,words,output_bytes);
   unsafe{wire.output(core.pointer_cast<*?u8>(&?output.words[0]),core.float_to_sint_trunc<i32>(count*arity),tag);};
   1
  }
 }
};
i32(i32) blank_uv=fn(position_lanes){
 i32 len=uv_span(0,position_lanes);
 if(len<=0){0}else{
  u64 capacity=core.int_extend<u64>(len);
  f32[capacity] lanes;
  BlankUV uv={.lanes=lanes;};
  zero(&!uv,0,capacity);
  unsafe{wire.output(core.pointer_cast<*?u8>(&?uv.lanes[0]),len,5126);};
  1
 }
};
unit(*!BlankUV,u64,u64) zero=fn(buffer,begin,end){
 if(end-begin>1){u64 mid=begin+(end-begin)/2;zero(&!(*buffer),begin,mid);zero(&!(*buffer),mid,end);}
 else{if(begin<end){(*buffer).lanes[begin]=0.0;};};
};
f64(f64,f64,i32,f64,f64,i32) embedded_start=fn(base,size,reported,offset,length,embedded){
 f64 local=if(reported!=0){offset}else{0.0};
 if(embedded==0||view(size,local,length)==0){-1.0}else{base+local}
};
f64(f64,f64,f64,f64,f64,i32) accessor_lane=fn(base,offset,step,index,arity,lane){
 if(lane==0){base+offset+index*step}else{index*arity}
};
bool(f64) natural=fn(x){
    x>=0.0&&x<=9007199254740991.0&&core.sint_to_float<f64>(core.float_to_sint_trunc<i64>(x))==x
};
i32(f64,f64,f64) view=fn(size,offset,length){
    if(natural(offset)&&natural(length)&&offset+length<=size){1}else{0}
};
i32(f64,f64,f64,f64,f64) accessor=fn(size,count,width,stride,offset){
    if(count>=1.0&&count<=120000.0&&natural(count)&&width>0.0&&natural(width)&&stride>=width&&natural(stride)&&natural(offset)
        &&offset+(count-1.0)*stride+width<=size){1}else{0}
};
bool(i32,i32,i32) known_transform=fn(which,n,lane){
    if(lane==n){true}else{
        f64 expected=if(which==1||(which==0&&lane==3)){1.0}else{0.0};
        model.node_finite(which,lane)!=0&&model.node_value(which,lane)==expected&&known_transform(which,n,lane+1)
    }
};
i32(i32,i32,i32,i32,i32,i32,i32) node=fn(nodes,mesh,children,matrix,q,s,t){
    if(nodes==1&&mesh==1&&children==0&&matrix==0
        &&(q==0||(q==4&&known_transform(0,4,0)))
        &&(s==0||(s==3&&known_transform(1,3,0)))
        &&(t==0||(t==3&&known_transform(2,3,0)))){1}else{0}
};
i32(f64,f64) primitive=fn(mode,indices){
    if(mode==4.0&&natural(indices)){1}else{0}
};
i32(f64,i32,f64,i32,i32) access_shape=fn(component,arity,count,sparse,normalized){
    if((component==5121.0||component==5123.0||component==5125.0||component==5126.0)
        &&arity>=1&&arity<=4&&natural(count)&&sparse==0&&normalized==0){1}else{0}
};
bool(i32,i32,f64) check_indices=fn(at,n,count){
    if(n==1){model.triangle_index(at)<count}else{
        i32 k=n/2;check_indices(at,k,count)&&check_indices(at+k,n-k,count)
    }
};
i32(i32,i32,i32,i32,i32,i32) attributes=fn(p,n,uv,indices,coordinate_types,index_type){
    if(coordinate_types!=0&&index_type!=0&&p>0&&p%3==0&&p==n&&uv*3==p*2&&indices>0&&indices%3==0
        &&check_indices(0,indices,core.sint_to_float<f64>(p)/3.0)){1}else{0}
};
%%end
