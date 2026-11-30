%%start
io=extern wasm "debris_asset_buffer" {i32(i32) word;};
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
%%end
