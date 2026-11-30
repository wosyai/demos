%%start
scene = extern wasm "relay_parts_scene" {
    f64(f64,i32) opening_prop;
    f64(i32,i32) field_prop;
    i32(i32) field_ready;
};
draw = extern wasm "apple_frame_view" {
    unit(f64,f64,f64,f64,f64) opening;
    unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,i32) rigid;
};
math = namespace orbital "presentation.w";
bool(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) in_view = fn(x,y,z,ex,ey,ez,c,s,cp,sp,rc,rs,ox,oy,radius){
    if(!(ox>0.0&&oy>0.0)){false}else{
        f64 px=x-ex;f64 py=y-ey;f64 pz=z-ez;
        f64 qx=c*px+s*pz;f64 qz=-s*px+c*pz;
        f64 ay=cp*py+sp*qz;f64 d=sp*py-cp*qz;
        f64 u=rc*qx+rs*ay;f64 v=-rs*qx+rc*ay;
        d+radius>0.0&&math.abs(u)*ox<=d+radius*math.norm(1.0,ox,0.0)
            &&math.abs(v)*oy<=d+radius*math.norm(1.0,oy,0.0)
    }
};
i32(i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) frame=fn(asset,age,radius,ex,ey,ez,c,s,cp,sp,rc,rs,ox,oy){
    if(asset==0){0}else{
        bool field=scene.field_prop(12,16)==8013.0;
        f64 x=if(field){scene.field_prop(12,1)}else{scene.opening_prop(age,0)};
        f64 y=if(field){scene.field_prop(12,2)}else{scene.opening_prop(age,1)};
        f64 z=if(field){scene.field_prop(12,3)}else{scene.opening_prop(age,2)};
        if(field){
            f64 ax=scene.field_prop(12,4);f64 ay=scene.field_prop(12,5);f64 az=scene.field_prop(12,6);
            f64 bx=scene.field_prop(12,7);f64 by=scene.field_prop(12,8);f64 bz=scene.field_prop(12,9);
            draw.rigid(x,y,z,ax,ay,az,bx,by,bz,ay*bz-az*by,az*bx-ax*bz,ax*by-ay*bx,scene.field_ready(8013));
        }else{
            f64 angle=scene.opening_prop(age,3);
            f64 turns=core.sint_to_float<f64>(core.float_to_sint_trunc<i64>(angle/math.TAU));
            f64 reduced=angle-turns*math.TAU;
            draw.opening(x,y,z,math.cos(reduced),math.sin(reduced));
        };
        if(in_view(x,y,z,ex,ey,ez,c,s,cp,sp,rc,rs,ox,oy,radius)){1}else{0}
    }
};
%%end
