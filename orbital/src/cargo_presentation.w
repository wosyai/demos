%%start
scene = extern wasm "relay_parts_scene" {
    f32(i32) cargo_cycle;
    f32(i32) cargo_scene;
    f32(i32) cargo_compartment;
    f32(i32) spare_descriptor;
    f64(i32) cargo_guidance;
    f32(f32,f32,f32,f32,f32,f32) camera_clip;
};
f64(i32) cargo_cycle=fn(lane){core.float_extend<f64>(scene.cargo_cycle(lane))};
f64(i32) cargo_scene=fn(lane){core.float_extend<f64>(scene.cargo_scene(lane))};
f64(i32) cargo_compartment=fn(lane){core.float_extend<f64>(scene.cargo_compartment(lane))};
f64(i32) spare_descriptor=fn(lane){core.float_extend<f64>(scene.spare_descriptor(lane))};
struct copy Cue {
    i32 near; f64 phase; f64 door; f64 fill; f64 spare; i32 located;
    f64 x; f64 y; f64 z; f64 nx; f64 ny; f64 nz; f64 spin;
    i32 glow; f64 ready; i32 scan;
}
Cue prev={.near=0;.phase=0.0;.door=0.0;.fill=0.0;.spare=0.0;.located=0;.x=0.0;.y=0.0;.z=0.0;.nx=0.0;.ny=0.0;.nz=0.0;.spin=0.0;.glow=0;.ready=0.0;.scan=1;};
bool seen=false;
bool(f64,f64,f64,f64,f64,f64) within=fn(ex,ey,ez,x,y,z){
    f64 dx=ex-x; f64 dy=ey-y; f64 dz=ez-z;
    dx*dx+dy*dy+dz*dz<256.0
};
bool(Cue,Cue) same=fn(p,q){
    p.near==q.near&&p.phase==q.phase&&p.door==q.door&&p.fill==q.fill&&p.spare==q.spare&&p.located==q.located&&
    p.x==q.x&&p.y==q.y&&p.z==q.z&&p.nx==q.nx&&p.ny==q.ny&&p.nz==q.nz&&p.spin==q.spin&&p.glow==q.glow&&p.ready==q.ready&&p.scan==q.scan
};
i32(i32,i32,i32,f64,f64,f64) prepare=fn(station,asset,playing,ex,ey,ez){
    f64 spare=if(station!=0&&asset!=0){spare_descriptor(0)}else{0.0};
    f64 phase=cargo_cycle(0);
    f64 ready=if(playing!=0){scene.cargo_guidance(4)}else{0.0};
    bool near=station!=0&&cargo_cycle(3)==1.0&&(
        within(ex,ey,ez,cargo_compartment(0),cargo_compartment(1),cargo_compartment(2))||
        within(ex,ey,ez,cargo_scene(0),cargo_scene(1),cargo_scene(2)));
    bool position=cargo_cycle(8)==1.0&&(spare!=0.0||near);
    f64 x=if(position){spare_descriptor(2)}else{0.0};
    f64 y=if(position){spare_descriptor(3)}else{0.0};
    f64 z=if(position){spare_descriptor(4)}else{0.0};
    bool glow=spare==1.0&&position&&spare_descriptor(8)==1.0&&
        core.float_extend<f64>(scene.camera_clip(core.float_trunc<f32>(ex),core.float_trunc<f32>(ey),core.float_trunc<f32>(ez),
            core.float_trunc<f32>(x),core.float_trunc<f32>(y),core.float_trunc<f32>(z)))>=0.97;
    Cue next={.near=if(near){1}else{0};.phase=phase;.door=cargo_cycle(2);.fill=cargo_cycle(1);.spare=spare;
        .located=if(position){1}else{0};.x=x;.y=y;.z=z;
        .nx=if(position){spare_descriptor(5)}else{0.0};.ny=if(position){spare_descriptor(6)}else{0.0};
        .nz=if(position){spare_descriptor(7)}else{0.0};.spin=if(position){spare_descriptor(9)}else{0.0};
        .glow=if(glow){1}else{0};.ready=ready;.scan=if(phase>0.0&&spare<3.0){0}else{1};};
    if(!seen||!same(prev,next)){
        seen=true;prev=next;
        1
    }else{0}
};
f64(i32) observed_value=fn(lane){
 if(lane==0){prev.x}else{if(lane==1){prev.y}else{if(lane==2){prev.z}else{
 if(lane==3){prev.nx}else{if(lane==4){prev.ny}else{if(lane==5){prev.nz}else{
 if(lane==6){prev.spin}else{if(lane==7){core.sint_to_float<f64>(prev.glow)}else{if(lane==8){prev.fill}else{
 if(lane==9){core.sint_to_float<f64>(prev.located)}else{if(lane==10){prev.ready}else{if(lane==11){core.sint_to_float<f64>(prev.scan)}else{
 if(lane==12){core.sint_to_float<f64>(prev.near)}else{if(lane==13){prev.phase}else{if(lane==14){prev.door}else{prev.spare}}}
 }}}}}}
 }}}}}}
};
%%end
