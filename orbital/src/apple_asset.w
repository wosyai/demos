%%start
io=extern wasm "apple_asset_buffer" {
    i32(i32) position_words;
    f64(i32,i32,i32) read;
    unit(i32,i32,f64,f64,f64) write;
};
math=namespace orbital "presentation.w";
struct copy Bounds {
    bool empty;bool finite;
    f64 lx;f64 ly;f64 lz;
    f64 hx;f64 hy;f64 hz;
}
Bounds zero={.empty=true;.finite=true;.lx=0.0;.ly=0.0;.lz=0.0;.hx=0.0;.hy=0.0;.hz=0.0;};
f64(f64,f64) lower=fn(x,y){if(x<y){x}else{y}};
f64(f64,f64) upper=fn(x,y){if(x>y){x}else{y}};
Bounds(Bounds,Bounds) join=fn(a,b){
    if(a.empty){b}else{if(b.empty){a}else{
        {.empty=false;.finite=a.finite&&b.finite;
         .lx=lower(a.lx,b.lx);.ly=lower(a.ly,b.ly);.lz=lower(a.lz,b.lz);
         .hx=upper(a.hx,b.hx);.hy=upper(a.hy,b.hy);.hz=upper(a.hz,b.hz);}
    }}
};
i32(i32) part_vertices=fn(part){io.position_words(part)/3};
Bounds(i32,i32,i32) bounds=fn(p,i,n){
    if(n==0){zero}else{if(n==1){
        f64 x=io.read(p,i,0);f64 y=io.read(p,i,1);f64 z=io.read(p,i,2);
        {.empty=false;.finite=x-x==0.0&&y-y==0.0&&z-z==0.0;.lx=x;.ly=y;.lz=z;.hx=x;.hy=y;.hz=z;}
    }else{
        i32 k=n/2;join(bounds(p,i,k),bounds(p,i+k,n-k))
    }}
};
Bounds(i32,i32) all_bounds=fn(i,n){
    if(n==0){zero}else{if(n==1){bounds(i,0,part_vertices(i))}else{
        i32 k=n/2;join(all_bounds(i,k),all_bounds(i+k,n-k))
    }}
};
f64(i32,i32,i32,f64,f64,f64) spread=fn(p,i,n,x,y,z){
    if(n==0){0.0}else{if(n==1){
        math.norm(io.read(p,i,0)-x,io.read(p,i,1)-y,io.read(p,i,2)-z)
    }else{
        i32 k=n/2;upper(spread(p,i,k,x,y,z),spread(p,i+k,n-k,x,y,z))
    }}
};
f64(i32,i32,f64,f64,f64) all_spread=fn(i,n,x,y,z){
    if(n==0){0.0}else{if(n==1){spread(i,0,part_vertices(i),x,y,z)}else{
        i32 k=n/2;upper(all_spread(i,k,x,y,z),all_spread(i+k,n-k,x,y,z))
    }}
};
unit(i32,i32,i32,f64,f64,f64,f64,f64) apply=fn(p,i,n,x,y,z,r,size){
    if(n==1){
        io.write(p,i,(io.read(p,i,0)-x)*size/r,(io.read(p,i,1)-y)*size/r,(io.read(p,i,2)-z)*size/r);
    }else{if(n>1){
        i32 k=n/2;apply(p,i,k,x,y,z,r,size);apply(p,i+k,n-k,x,y,z,r,size);
    };};
};
unit(i32,i32,f64,f64,f64,f64,f64) all_apply=fn(i,n,x,y,z,r,size){
    if(n==1){apply(i,0,part_vertices(i),x,y,z,r,size);}
    else{if(n>1){
        i32 k=n/2;all_apply(i,k,x,y,z,r,size);all_apply(i+k,n-k,x,y,z,r,size);
    };};
};
i32(i32,f64) normalize=fn(n,size){
    if(!(size>0.0&&size-size==0.0)||n<=0){0}else{
        Bounds b=all_bounds(0,n);
        if(b.empty||!b.finite){0}else{
            f64 x=(b.lx+b.hx)/2.0;f64 y=(b.ly+b.hy)/2.0;f64 z=(b.lz+b.hz)/2.0;
            f64 r=all_spread(0,n,x,y,z);
            if(r<=0.0){0}else{all_apply(0,n,x,y,z,r,size);1}
        }
    }
};
%%end
