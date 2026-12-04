%%start
io=extern wasm "debris_asset_buffer" {i32(i32) word;};
model=extern wasm "apple_asset_buffer" {f64(i32,i32) node_value;f64(i32) triangle_index;};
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
f64(i32,f64,f64,f64,f64,i32,f64,i32,f64,f64,f64) checked_accessor=
fn(lane,size,base,component,count,offset_set,offset,stride_set,stride,arity,component_width){
 f64 width=arity*component_width;
 f64 relative=if(offset_set!=0){offset}else{0.0};
 f64 step=if(stride_set!=0){stride}else{width};
 if(component_width<=0.0||accessor(size,count,width,step,relative)==0){-1.0}else{
  if(lane==0){base+relative}else{if(lane==1){step}else{if(lane==2){count*arity}else{count}}}
 }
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
        model.node_value(which,lane)==expected&&known_transform(which,n,lane+1)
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
