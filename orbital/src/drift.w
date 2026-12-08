%%start
scene = extern wasm "drift_scene" {
    f32() drift_horizon;
    f64(i32,i32) scan_value;
    f64(i32) flight_record_value;
    f64(i32) visual_record_value;
};
arithmetic = extern wasm "drift_numeric" {
    f64(f64) drift_sqrt;
};
view = extern wasm "drift_view" {
    unit() bind_camera;
};
native_gl=extern wasm "native_webgl" {
 unit(i32,i32,f64,f64,f64,f64) execute;
 unsafe unit(*?u8,i32,i32) define_uniform;
};
u8[52] drift_uniform_names=[100,101,112,116,104,67,108,105,112,111,114,105,103,105,110,100,114,105,102,116,104,111,114,105,122,111,110,100,111,116,67,111,117,110,116,114,97,115,116,101,114,99,111,110,116,97,99,116,116,105,110,116];
unit() drift_locations=fn{
 unsafe{
  native_gl.define_uniform(&?drift_uniform_names[0],9,0);
  native_gl.define_uniform(&?drift_uniform_names[9],6,1);
  native_gl.define_uniform(&?drift_uniform_names[15],5,2);
  native_gl.define_uniform(&?drift_uniform_names[20],7,3);
  native_gl.define_uniform(&?drift_uniform_names[27],8,4);
  native_gl.define_uniform(&?drift_uniform_names[35],6,5);
  native_gl.define_uniform(&?drift_uniform_names[41],7,6);
  native_gl.define_uniform(&?drift_uniform_names[48],4,7);
 };
};
f64(f64) abs=fn(x){if(x<0.0){-x}else{x}};
f64(f64,f64) max=fn(a,b){if(a>b){a}else{b}};
f64(f64,f64,f64) magnitude=fn(x,y,z){
    f64 a=abs(x);f64 b=abs(y);f64 c=abs(z);
    f64 scale=max(max(a,b),c);
    if(scale==0.0){0.0}else{
        f64 nx=a/scale;f64 ny=b/scale;f64 nz=c/scale;
        f64 u=nx*nx;f64 v=ny*ny;f64 w=nz*nz;
        f64 uv=u+v;f64 compensation=(uv-u)-v;
        arithmetic.drift_sqrt(uv+(w-compensation))*scale
    }
};
struct copy Motion {f64 x;f64 y;f64 z;f64 vx;f64 vy;f64 vz;}
Motion saved={.x=0.0;.y=0.0;.z=0.0;.vx=0.0;.vy=0.0;.vz=0.0;};
bool sampled=false;
f64 cached_horizon=0.0;f64 expires=0.0;
unit() drift_clear=fn{sampled=false;};
i32(f64) dot_count=fn(horizon){
    f64 steps=(horizon-0.075)/0.25;
    if(steps>=12.0){12}else{if(steps<=0.0){0}else{core.float_to_sint_trunc<i32>(steps)}}
};
unit(Motion,f64,bool,f64,f64,f64) publish=fn(m,h,tracked,near,far,raster){
    if(h!=0.0&&h-h==0.0){
        f64 horizon=abs(h);
        i32 dots=if(magnitude(m.vx,m.vy,m.vz)*horizon<0.31){0}else{dot_count(horizon)};
        i32 contact=if(h<0.0){1}else{0};
        if(dots>0||contact!=0){
            view.bind_camera();
            native_gl.execute(2,0,near,far,0.0,0.0);
            native_gl.execute(3,1,m.x,m.y,m.z,0.0);
            native_gl.execute(3,2,m.vx,m.vy,m.vz,0.0);
            native_gl.execute(6,3,horizon,0.0,0.0,0.0);
            native_gl.execute(6,4,core.sint_to_float<f64>(dots),0.0,0.0,0.0);
            native_gl.execute(6,5,raster,0.0,0.0,0.0);
            native_gl.execute(1,6,core.sint_to_float<f64>(contact),0.0,0.0,0.0);
            native_gl.execute(3,7,if(tracked){1.0}else{0.48},if(tracked){0.74}else{0.90},if(tracked){0.38}else{1.0},0.0);
            native_gl.execute(9,0,0.0,0.0,0.0,0.0);
            native_gl.execute(10,0,0.0,0.0,0.0,0.0);
            native_gl.execute(11,0,3042.0,1.0,0.0,0.0);
            native_gl.execute(12,0,770.0,771.0,0.0,0.0);
            native_gl.execute(13,0,0.0,0.0,core.sint_to_float<f64>(dots+contact),0.0);
            native_gl.execute(11,0,3042.0,0.0,0.0,0.0);
            native_gl.execute(10,0,1.0,0.0,0.0,0.0);
            native_gl.execute(9,1,0.0,0.0,0.0,0.0);
        };
    };
};
f64(i32,i32) tracked_lane=fn(slot,lane){core.float_extend<f64>(core.float_trunc<f32>(scene.scan_value(slot,lane)))};
unit(i32,i32,i32,i32,f64,i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) drift_packet=fn(active,playing,station,hidden,mode,tracked,now,x,y,z,vx,vy,vz,near,far,raster){
    if(active!=0&&playing!=0&&station!=0&&hidden==0){
        if(mode==0.0&&magnitude(vx,vy,vz)>=0.08){
            if(!sampled||now>=expires||magnitude(vx-saved.vx,vy-saved.vy,vz-saved.vz)>0.20){
                cached_horizon=core.float_extend<f64>(scene.drift_horizon());
                saved={.x=x;.y=y;.z=z;.vx=vx;.vy=vy;.vz=vz;};
                expires=now+72.0;sampled=true;
            };
            publish(saved,cached_horizon,false,near,far,raster);
        }else{drift_clear();};
        if(tracked>0){
            Motion target={.x=tracked_lane(tracked,5);.y=tracked_lane(tracked,6);.z=tracked_lane(tracked,7);
                .vx=tracked_lane(tracked,8);.vy=tracked_lane(tracked,9);.vz=tracked_lane(tracked,10);};
            publish(target,scene.scan_value(tracked,11),true,near,far,raster);
        };
    }else{drift_clear();};
};
unit(i32,i32,i32,i32,i32,f64,f64,f64,f64) drift_observed=fn(active,playing,station,hidden,tracked,now,near,far,raster){
 drift_packet(active,playing,station,hidden,scene.visual_record_value(9),tracked,now,
  scene.flight_record_value(0),scene.flight_record_value(1),scene.flight_record_value(2),
  scene.flight_record_value(5),scene.flight_record_value(6),scene.flight_record_value(7),near,far,raster);
};
%%end
