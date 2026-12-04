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
unit(*?u8,*?u8,i64,i64,i64,i64,i64) copy_accessor=
fn(source,target,start,stride,row_size,begin,end){
 if(end-begin>1){
  i64 mid=begin+(end-begin)/2;
  copy_accessor(source,target,start,stride,row_size,begin,mid);
  copy_accessor(source,target,start,stride,row_size,mid,end);
 }else{if(end>begin){
  i64 from=start+(begin/row_size)*stride+begin%row_size;
  u8 value=unsafe{core.load<u8>(core.offset<u8>(source,from))};
  *!u8 dest=unsafe{core.pointer_cast<*!u8>(core.offset<u8>(target,begin))};
  *dest=value;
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
  i32 len=core.float_to_sint_trunc<i32>(extent);
  *?u8 source=unsafe{core.alloc(core.int_extend<u64>(bytes),4)};
  if(source==null){0}else{
   *?u8 output=unsafe{core.alloc(core.int_extend<u64>(len),4)};
   if(output!=null){
    unsafe{wire.input(source,core.float_to_sint_trunc<i32>(base),bytes);};
    copy_accessor(source,output,core.float_to_sint_trunc<i64>(start),core.float_to_sint_trunc<i64>(step),
     core.float_to_sint_trunc<i64>(arity*width),0,core.int_extend<i64>(len));
    unsafe{wire.output(output,core.float_to_sint_trunc<i32>(count*arity),tag);core.free(output);};
   };
   unsafe{core.free(source);};
   if(output!=null){1}else{0}
  }
  }
 }
};
i32(i32) blank_uv=fn(position_lanes){
 i32 len=uv_span(0,position_lanes);
 if(len<=0){0}else{
  u64 bytes=core.int_extend<u64>(len)*4;
  *?u8 result=unsafe{core.alloc(bytes,4)};
  if(result==null){0}else{
   # OWNERSHIP: The untextured glTF case is the zero-filled UV array.
   zero(result,0,core.int_extend<i64>(bytes));
   unsafe{wire.output(result,len,5126);core.free(result);};
   1
  }
 }
};
unit(*?u8,i64,i64) zero=fn(address,begin,end){
 if(end-begin>1){i64 mid=begin+(end-begin)/2;zero(address,begin,mid);zero(address,mid,end);}
 else{if(begin<end){*!u8 dest=unsafe{core.pointer_cast<*!u8>(core.offset<u8>(address,begin))};*dest=0;};};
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
