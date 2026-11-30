%%start
art=extern wasm "apple_fallback_mesh" {
    unit(i32,f64,f64,f64,f64,f64,f64,f64,f64) vertex;
    unit(i32,i32,i32,i32) triangle;
    unit(i32,f64,f64,f64,f64) material;
};
math=namespace orbital "presentation.w";
f64[10] body_heights=[-0.79,-0.73,-0.56,-0.25,0.13,0.43,0.66,0.72,0.59,0.59];
f64[10] body_radii=[0.01,0.37,0.66,0.84,0.91,0.85,0.61,0.37,0.14,0.008];
f64[3] stem_heights=[0.56,0.93,0.945];
f64[3] stem_radii=[0.067,0.049,0.004];
f64(i32,i32) height=fn(p,i){
    u64 k=core.int_extend<u64>(i);
    if(p==0){body_heights[k]}else{stem_heights[k]}
};
f64(i32,i32) radius=fn(p,i){
    u64 k=core.int_extend<u64>(i);
    if(p==0){body_radii[k]}else{stem_radii[k]}
};
f64(i32) as_number=fn(n){core.sint_to_float<f64>(n)};
unit(i32,i32,i32,i32,i32,f64,f64,f64) ring=fn(part,lat,lat_count,i,sides,ny,nr,size){
    if(i<sides){
        f64 y=height(part,lat);f64 r=radius(part,lat);
        f64 fraction=as_number(i)/as_number(sides);
        f64 a=as_number(i)*math.TAU/as_number(sides);
        f64 x=math.cos(a);f64 z=math.sin(a);
        art.vertex(part,x*r*size,y*size,z*r*size,x*nr,ny,z*nr,fraction,as_number(lat)/as_number(lat_count-1));
        if(lat>0){
            i32 j=lat*sides+i;i32 k=lat*sides+(i+1)%sides;
            art.triangle(part,j-sides,j,k);art.triangle(part,j-sides,k,k-sides);
        };
        ring(part,lat,lat_count,i+1,sides,ny,nr,size);
    };
};
unit(i32,i32,i32,i32,f64) stack=fn(part,lat,count,sides,size){
    if(lat<count){
        i32 previous=if(lat==0){0}else{lat-1};
        i32 next=if(lat+1==count){lat}else{lat+1};
        f64 dy=radius(part,previous)-radius(part,next);
        f64 dr=height(part,next)-height(part,previous);
        f64 n=math.norm(dy,dr,0.0);
        f64 divisor=if(n>0.0){n}else{1.0};
        ring(part,lat,count,0,sides,dy/divisor,dr/divisor,size);
        stack(part,lat+1,count,sides,size);
    };
};
i32(f64) mesh=fn(size){
    if(!(size>0.0&&size-size==0.0)){0}else{
        stack(0,0,10,12,size);art.material(0,0.87,0.095,0.075,1.0);
        stack(1,0,3,6,size);art.material(1,0.35,0.21,0.10,1.0);
        1
    }
};
%%end
