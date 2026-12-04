%%start
gpu = extern wasm "contact_view" { unsafe unit(i32,*?u8,i32,i32,f64,f64) vertices; };
ink = extern wasm "contact_ink" {
    unit(i32) path;
    unit(i32,f64,f64) point;
    unit(f64,f64,f64,f64) rect;
    unit(i32) style;
    unit(f64) blur;
    unit(f64) width;
    unit(i32,i32,f64,f64,f64) text;
};
# OWNERSHIP: Contact coordinates and the visual atlas live here; the browser only uploads vertices and paints commands.
i32 atlas_width=256;
i32 atlas_height=512;
i32 atlas_slots=7;
i32 floats_per_quad=6*4;
i32(i32) atlas=fn(lane){
    if(lane==0){atlas_width}else{if(lane==1){atlas_height}else{
        if(lane==2){atlas_slots}else{if(lane==3){atlas_slots*2*floats_per_quad}else{atlas_slots*2*floats_per_quad*4}}
    }}
};
f32[4] zero_vertex=[0.0,0.0,0.0,0.0];
f32[4][84] faces=[
    zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,
    zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,
    zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,
    zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,
    zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,
    zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,
    zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex,zero_vertex
];
i32 face_vertices=0;
unit() reset_geometry=fn{face_vertices=0;};
unit(f64,f64) finish_geometry=fn(width,height){
    i32 effect=if(face_vertices>0){1}else{0};
    unsafe{gpu.vertices(effect,core.pointer_cast<*?u8>(&?faces[0][0]),face_vertices*4,face_vertices,width,height);};
};
unit(f64,f64,f64,f64) corner=fn(x,y,u,v){
    u64 at=core.int_extend<u64>(face_vertices);
    faces[at]=[core.float_trunc<f32>(x),core.float_trunc<f32>(y),core.float_trunc<f32>(u/core.sint_to_float<f64>(atlas_width)),core.float_trunc<f32>(v/core.sint_to_float<f64>(atlas_height))];
    face_vertices=face_vertices+1;
};
unit(f64,f64,f64,f64,f64,f64,f64,f64) quad=fn(x,y,w,h,u,v,uw,vh){
    corner(x,y,u,v);
    corner(x+w,y,u+uw,v);
    corner(x+w,y+h,u+uw,v+vh);
    corner(x,y,u,v);
    corner(x+w,y+h,u+uw,v+vh);
    corner(x,y+h,u,v+vh);
};

unit(f64,bool) marker=fn(x,focused){
    ink.path(5);
    ink.point(2,x,12.0);
    ink.style(0);
    ink.blur(if(focused){6.0}else{4.0});
    ink.style(if(focused){1}else{2});
    ink.width(if(focused){1.4}else{1.1});
    ink.path(0);ink.point(0,0.0,-5.0);ink.point(1,5.0,0.0);ink.point(1,0.0,5.0);ink.point(1,-5.0,0.0);
    ink.path(1);ink.path(2);
    if(focused){ink.style(3);ink.rect(-1.0,-1.0,2.0,2.0);};
    ink.path(6);
};
unit(i32,i32) contact_ink=fn(slot,visible){
    if(slot<0){marker(12.0,false);marker(37.0,true);}else{
        if(visible!=0){
            f64 y=29.0+core.sint_to_float<f64>(slot)*55.0;
            ink.path(0);ink.point(0,3.0,y+9.0);ink.point(1,13.0,y+1.0);ink.point(1,255.0,y+1.0);
            ink.point(1,255.0,y+44.0);ink.point(1,243.0,y+53.0);ink.point(1,3.0,y+53.0);ink.path(1);ink.style(4);ink.path(3);
            ink.style(5);ink.width(1.0);ink.path(0);ink.point(0,3.0,y+25.0);ink.point(1,3.0,y+9.0);ink.point(1,13.0,y+1.0);ink.point(1,70.0,y+1.0);ink.path(2);
            ink.style(6);ink.text(slot,0,12.0,y+23.0,230.0);
            ink.style(7);ink.text(slot,1,12.0,y+43.0,229.0);
        };
    };
};
%%end
