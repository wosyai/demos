%%start
std=namespace std "bootstrap.w";
canvas=extern wasm "visor_text_canvas" {
    unsafe unit(*?u8,u32) fill_source;
    unsafe f64(*?u8,u32) width;
    unsafe unit(*?u8,u32) line;
};
std.utf8 ellipsis="…";
u8(*?u8,i64) byte=fn(p,i){unsafe{core.load<u8>(core.offset<u8>(p,i))}};
unit(*?u8,i64,u8) set=fn(p,i,b){
    *!u8 w=unsafe{core.pointer_cast<*!u8>(core.offset<u8>(p,i))};
    *w=b;
};
i64(u8) scalar_len=fn(b){if(b<128){1}else{if(b<224){2}else{if(b<240){3}else{4}}}};
i64(*?u8,i64,i64,i64) scalar_tail=fn(p,i,end,code){
    if(i<end){i64 part=core.int_extend<i64>(byte(p,i));scalar_tail(p,i+1,end,code*64+part-128)}else{code}
};
i64(*?u8,i64,i64) scalar=fn(p,i,c){
    i64 b=core.int_extend<i64>(byte(p,i));
    i64 prefix=if(c==2){192}else{if(c==3){224}else{240}};
    if(c==1){b}else{scalar_tail(p,i+1,i+c,b-prefix)}
};
bool(i64) space=fn(c){
    (c>=9&&c<=13)||c==32||c==160||c==5760||(c>=8192&&c<=8202)||c==8232||c==8233||c==8239||c==8287||c==12288||c==65279
};
unit(*?u8,i64,*?u8,i64,i64) copy=fn(dst,at,src,offset,n){
    if(n>0){set(dst,at,byte(src,offset));copy(dst,at+1,src,offset+1,n-1);};
};
i64(*?u8,i64,i64,i64,bool) normalize=fn(p,at,n,written,pending){
    if(at>=n){written}else{
        i64 c=scalar_len(byte(p,at));
        if(space(scalar(p,at,c))){normalize(p,at+c,n,written,written>0)}else{
            i64 dst=if(pending){written+1}else{written};
            if(pending){set(p,written,32);};
            copy(p,dst,p,at,c);
            normalize(p,at+c,n,dst+c,false)
        }
    }
};
f64(*?u8,i64) measure=fn(p,n){unsafe{canvas.width(p,core.int_trunc<u32>(n))}};
unit(*?u8,i64) emit=fn(p,n){if(n>0){unsafe{canvas.line(p,core.int_trunc<u32>(n));};};};
i64(*?u8,i64,i64) token_end=fn(p,i,n){if(i>=n){i}else{if(byte(p,i)==32){i}else{token_end(p,i+1,n)}}};
i64(*?u8,i64) previous_scalar=fn(p,i){
    if(i<=0){0}else{
        u8 b=byte(p,i-1);
        if(b>=128&&b<192){previous_scalar(p,i-1)}else{i-1}
    }
};
bool(*?u8,i64) has_suffix=fn(p,n){
    n>=3&&byte(p,n-3)==byte(ellipsis.data,0)&&byte(p,n-2)==byte(ellipsis.data,1)&&byte(p,n-1)==byte(ellipsis.data,2)
};
i64(*?u8,i64,f64) ellipsize=fn(p,n,max){
    copy(p,n,ellipsis.data,0,3);
    if(measure(p,n+3)<=max){n+3}else{
        if(n>0){ellipsize(p,previous_scalar(p,n),max)}else{0}
    }
};
unit(*?u8,i64,*?u8,i64,i64,i32,i32,f64) wrap=fn(source,n,draft,pos,written,index,limit,max){
    if(pos>=n){emit(draft,written);}else{
        i64 end=token_end(source,pos,n);
        i64 offset=if(written>0){written+1}else{0};
        if(written>0){set(draft,written,32);};
        copy(draft,offset,source,pos,end-pos);
        i64 joined=offset+end-pos;
        if(measure(draft,joined)<=max){
            wrap(source,n,draft,end+1,joined,index,limit,max);
        }else{
            if(written>0&&index+1>=limit){
                emit(draft,if(has_suffix(draft,written)){written}else{ellipsize(draft,written,max)});
            }else{
                if(written>0){emit(draft,written);};
                i32 next=if(written>0){index+1}else{index};
                copy(draft,0,source,pos,end-pos);
                i64 count=if(measure(draft,end-pos)<=max){end-pos}else{ellipsize(draft,end-pos,max)};
                wrap(source,n,draft,end+1,count,next,limit,max);
            };
        };
    };
};
i32(i32,f64,f64,i32) lines_for=fn(role,height,start,prompt){
    if(role==1){if(height>=95.0){2}else{1}}else{
        f64 threshold=if(prompt!=0){30.0}else{15.0};
        if(role==2&&height-7.0-start>=threshold){2}else{1}
    }
};
unit(u32,f64,i32,f64,f64,i32) visor_text=fn(length,max,role,height,start,prompt){
    if(length>0){
        i64 n=core.int_extend<i64>(length);u64 size=core.int_extend<u64>(length);
        *?u8 bytes=unsafe{core.alloc(size,1)};
        if(bytes!=null){
            unsafe{canvas.fill_source(bytes,length);};
            if(role==0&&measure(bytes,n)<=max){emit(bytes,n);}
            else{
                i64 clean=normalize(bytes,0,n,0,false);
                if(clean>0){
                    *?u8 draft=unsafe{core.alloc(size+8,1)};
                    if(draft!=null){
                        wrap(bytes,clean,draft,0,0,0,lines_for(role,height,start,prompt),max);
                        unsafe{core.free(draft);};
                    };
                };
            };
            unsafe{core.free(bytes);};
        };
    };
};
%%end
