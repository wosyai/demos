%%start
scene = extern wasm "drift_scene" {
    f32() drift_horizon;
    f64(i32,i32) scan_value;
};
arithmetic = extern wasm "drift_numeric" {
    f64(f64) drift_sqrt;
};
view = extern wasm "drift_view" {
    unit(f64,f64,f64,f64,f64,f64,f64,i32,i32,f64,f64,f64,i32) draw;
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
unit(Motion,f64,bool) publish=fn(m,h,tracked){
    if(h!=0.0&&h-h==0.0){
        f64 horizon=abs(h);
        i32 dots=if(magnitude(m.vx,m.vy,m.vz)*horizon<0.31){0}else{dot_count(horizon)};
        i32 contact=if(h<0.0){1}else{0};
        if(dots>0||contact!=0){
            view.draw(m.x,m.y,m.z,m.vx,m.vy,m.vz,horizon,dots,contact,
                if(tracked){1.0}else{0.48},if(tracked){0.74}else{0.90},if(tracked){0.38}else{1.0},dots+contact);
        };
    };
};
f64(i32,i32) tracked_lane=fn(slot,lane){core.float_extend<f64>(core.float_trunc<f32>(scene.scan_value(slot,lane)))};
unit(i32,i32,i32,i32,f64,i32,f64,f64,f64,f64,f64,f64,f64) drift_packet=fn(active,playing,station,hidden,mode,tracked,now,x,y,z,vx,vy,vz){
    if(active!=0&&playing!=0&&station!=0&&hidden==0){
        if(mode==0.0&&magnitude(vx,vy,vz)>=0.08){
            if(!sampled||now>=expires||magnitude(vx-saved.vx,vy-saved.vy,vz-saved.vz)>0.20){
                cached_horizon=core.float_extend<f64>(scene.drift_horizon());
                saved={.x=x;.y=y;.z=z;.vx=vx;.vy=vy;.vz=vz;};
                expires=now+72.0;sampled=true;
            };
            publish(saved,cached_horizon,false);
        }else{drift_clear();};
        if(tracked>0){
            Motion target={.x=tracked_lane(tracked,5);.y=tracked_lane(tracked,6);.z=tracked_lane(tracked,7);
                .vx=tracked_lane(tracked,8);.vy=tracked_lane(tracked,9);.vz=tracked_lane(tracked,10);};
            publish(target,scene.scan_value(tracked,11),true);
        };
    }else{drift_clear();};
};
%%end
