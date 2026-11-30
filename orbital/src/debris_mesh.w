%%start
asset=extern wasm "debris_asset_buffer" {
    i32(i32) word;
    f64(i32) coordinate;
    i32(i32) index;
    unit(i32,i32,i32,i32,i32) mesh;
};
bool(i32,i32) finite=fn(at,n){
    if(n==1){f64 v=asset.coordinate(at);v-v==0.0}
    else{i32 k=n/2;finite(at,k)&&finite(at+k*4,n-k)}
};
bool(i32,i32,i32) within=fn(at,n,count){
    if(n==1){asset.index(at)<count}
    else{i32 k=n/2;within(at,k,count)&&within(at+k*2,n-k,count)}
};
i32(i32,i32,i32,f64,bool) parse=fn(expected,last,at,size,emit){
    if(expected>last){
        if(core.sint_to_float<f64>(at)==size){1}else{6}
    }else{if(core.sint_to_float<f64>(at+16)>size){3}else{
        i32 id=asset.word(at);i32 count=asset.word(at+4);i32 elements=asset.word(at+8);
        if(id!=expected||count<1||count>2048||elements<1||elements>4096||elements%3!=0){4}else{
            i32 start=at+16;i32 indices=start+count*36;i32 end=indices+elements*2;
            if(core.sint_to_float<f64>(end)>size){3}else{
                if(!emit&&(!finite(start,count*9)||!within(indices,elements,count))){5}else{
                    if(emit){asset.mesh(id,start,count*9,indices,elements);};
                    parse(expected+1,last,((end+3)/4)*4,size,emit)
                }
            }
        }
    }}
};
i32 archive_tag=1145197135;
i32 schema_tag=12610;
i32(f64) decode=fn(size){
    if(size<12.0||asset.word(0)!=archive_tag||asset.word(4)!=schema_tag){2}else{
        i32 rows=asset.word(8);
        if(rows!=2&&rows!=7){2}else{
            i32 result=parse(1,rows,12,size,false);
            if(result==1){parse(1,rows,12,size,true)}else{result}
        }
    }
};
%%end
