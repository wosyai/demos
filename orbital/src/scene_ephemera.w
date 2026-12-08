%%start
scene = extern wasm "relay_parts_scene" {f64(i32) debris_pose;f64(i32) relay_effects;f64(i32,i32) scan_value;
    i32() field_debris_count;f64(i32,i32) field_debris;i32(i32) field_ready;};
out = extern wasm "ephemera_view" {
    unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) rock;
    unit(i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,i32) field;
};
gpu=extern wasm "native_webgl" {unsafe unit(i32,*?u8,i32,i32) uniform_float_span;};
bool had_pose=false;
f64 spark_strength=0.0;
bool had_sparks=false;
f32[60] spark_points=[0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0];
unit(i32) knots=fn(i){
    if(i<60){
        spark_points[core.int_extend<u64>(i)]=core.float_trunc<f32>(scene.relay_effects(14+i));
        knots(i+1);
    };
};
i32(i32,i32,f64,f64) produce=fn(active,playing,deck,kit){
    bool live=active!=0&&playing!=0&&deck==1.0&&kit>0.0;
    f64 id=if(live){scene.debris_pose(0)}else{0.0};
    bool pose=id!=0.0;
    bool sparks=live&&scene.relay_effects(11)==1.0;
    if(pose){
        f64 ax=scene.debris_pose(4);f64 ay=scene.debris_pose(5);f64 az=scene.debris_pose(6);
        f64 bx=scene.debris_pose(7);f64 by=scene.debris_pose(8);f64 bz=scene.debris_pose(9);
        out.rock(id,scene.debris_pose(1),scene.debris_pose(2),scene.debris_pose(3),ax,ay,az,bx,by,bz,
            ay*bz-az*by,az*bx-ax*bz,ax*by-ay*bx,scene.debris_pose(10));
    };
    if(sparks){
        knots(0);
        spark_strength=scene.relay_effects(13);
    };
    bool changed=pose||sparks||had_pose||had_sparks;
    had_pose=pose;had_sparks=sparks;
    (if(pose){1}else{0})+(if(sparks){2}else{0})+(if(changed){4}else{0})
};
f64(i32) spark_state=fn(lane){
    if(lane<0){if(lane==-2&&had_sparks){1.0}else{if(lane==-1&&had_sparks){spark_strength}else{0.0}}}else{
        if(had_sparks&&lane<60){core.float_extend<f64>(spark_points[core.int_extend<u64>(lane)])}else{0.0}
    }
};
unit(i32) spark_render=fn(slot){
    if(had_sparks){unsafe{gpu.uniform_float_span(slot,core.pointer_cast<*?u8>(&?spark_points[0]),60,3);};};
};
unit(i32,i32,bool) field_rows=fn(idx,count,playing){
    if(idx<count){
        if(!playing||scene.scan_value(idx+8,4)>0.0){
            f64 id=scene.field_debris(idx,0);
            if(id!=0.0){
                f64 ax=scene.field_debris(idx,4);f64 ay=scene.field_debris(idx,5);f64 az=scene.field_debris(idx,6);
                f64 bx=scene.field_debris(idx,7);f64 by=scene.field_debris(idx,8);f64 bz=scene.field_debris(idx,9);
                out.field(idx,id,scene.field_debris(idx,1),scene.field_debris(idx,2),scene.field_debris(idx,3),
                    ax,ay,az,bx,by,bz,ay*bz-az*by,az*bx-ax*bz,ax*by-ay*bx,
                    scene.field_debris(idx,10),scene.field_ready(8001+idx));
            };
        };
        field_rows(idx+1,count,playing);
    };
};
unit(i32,i32) fields=fn(visible,playing){
    if(visible!=0){field_rows(0,scene.field_debris_count(),playing!=0);};
};
%%end
