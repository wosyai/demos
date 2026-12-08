%%start
scene = extern wasm "relay_parts_scene" {
    f64(f64,i32) opening_prop;
    f64(i32,i32) field_prop;
    i32(i32) field_ready;
};
native=extern wasm "native_webgl" {unsafe unit(i32,*?u8,i32,i32) uniform_float_span;};
f64[3] center=[0.0,0.0,0.0];
f32[9] basis=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
f64[2] spin=[0.0,0.0];
i32 rigid=0;
i32 reachable=0;
f64(i32) center_value=fn(i){if(i>=0&&i<3){center[core.int_extend<u64>(i)]}else{0.0}};
f64(i32) spin_value=fn(i){if(i>=0&&i<2){spin[core.int_extend<u64>(i)]}else{0.0}};
i32() is_rigid=fn{rigid};
i32() is_reachable=fn{reachable};
unit() submit_basis=fn{
    unsafe{native.uniform_float_span(4,core.pointer_cast<*?u8>(&?basis[0]),9,9);};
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
        center[0]=x;center[1]=y;center[2]=z;
        if(field){
            f64 ax=scene.field_prop(12,4);f64 ay=scene.field_prop(12,5);f64 az=scene.field_prop(12,6);
            f64 bx=scene.field_prop(12,7);f64 by=scene.field_prop(12,8);f64 bz=scene.field_prop(12,9);
            basis[0]=core.float_trunc<f32>(ax);basis[1]=core.float_trunc<f32>(ay);basis[2]=core.float_trunc<f32>(az);
            basis[3]=core.float_trunc<f32>(bx);basis[4]=core.float_trunc<f32>(by);basis[5]=core.float_trunc<f32>(bz);
            basis[6]=core.float_trunc<f32>(ay*bz-az*by);basis[7]=core.float_trunc<f32>(az*bx-ax*bz);basis[8]=core.float_trunc<f32>(ax*by-ay*bx);
            rigid=1;reachable=scene.field_ready(8013);
        }else{
            f64 angle=scene.opening_prop(age,3);
            f64 turns=core.sint_to_float<f64>(core.float_to_sint_trunc<i64>(angle/math.TAU));
            f64 reduced=angle-turns*math.TAU;
            rigid=0;reachable=0;
            spin[0]=core.float_extend<f64>(core.float_trunc<f32>(math.cos(reduced)));
            spin[1]=core.float_extend<f64>(core.float_trunc<f32>(math.sin(reduced)));
        };
        if(in_view(x,y,z,ex,ey,ez,c,s,cp,sp,rc,rs,ox,oy,radius)){1}else{0}
    }
};
%%end
