%%start
mission_ui = namespace orbital "mission_presentation.w";
scene = extern wasm "mission_scene" {
 i32() mission_message;
 i32(i32) network_route;
 f64(i32,i32) mission_target;
 i32(i32) mission_bearing;
 f64(i32) power_part;
 f64(i32) power_reseat;
 f64(i32) interception_guidance;
 i32() cooling_fixture_ready;
 i32(i32) cooling_latch_action;
 f32(i32) spare_descriptor;
 f64(i32) cargo_guidance;
 f32(f32,f32,f32,f32,f32,f32) camera_clip;
};
unit() mission_hud_copy=fn{mission_ui.publish_copy();};
i32(i32,f64) mission_hud_notice=fn(result,now){
    if(result==0){mission_ui.clear();0}else{mission_ui.accept(result,scene.network_route(2),scene.mission_message(),now)}
};
i32(i32,i32,i32,i32,f64,f64,f64,f64) mission_hud_view=fn(compact,pointer_captured,camera_ready,cartridge_asset,eye_x,eye_y,eye_z,now){
    i32 packet=scene.mission_message();
    i32 code=packet&255;
    if(code==0){0}else{
        i32 target=(packet>>10)&3;
        i32 action_phase=core.float_to_sint_trunc<i32>(scene.power_part(0));
        i32 berth_site=scene.network_route(2);
        bool show_reseat=(berth_site==3||action_phase>=2)&&action_phase==3;
        i32 interception=core.float_to_sint_trunc<i32>(scene.interception_guidance(0));
        bool intercept_metrics=(code==3||code==10||code==14||interception==8)&&
           (interception==2||interception==3||interception==4);
        bool cartridge=false;
        if(code==18&&cartridge_asset!=0&&scene.spare_descriptor(0)==1.0&&scene.spare_descriptor(8)==1.0){
            cartridge=scene.camera_clip(core.float_trunc<f32>(eye_x),core.float_trunc<f32>(eye_y),core.float_trunc<f32>(eye_z),
               scene.spare_descriptor(2),scene.spare_descriptor(3),scene.spare_descriptor(4))>=0.97;
        };
        mission_ui.Query query={
            .code=code;.mounted=(packet>>8)&3;.job=(packet>>12)&3;.target=target;
            .power_phase=action_phase;.power_site=berth_site;
            .power_ready=if(show_reseat){core.float_to_sint_trunc<i32>(scene.power_reseat(0))}else{0};
            .intercept_phase=interception;.fixture=if(code==19||code==20){scene.cooling_fixture_ready()}else{0};
            .bearing=if(camera_ready!=0&&target!=0){scene.mission_bearing(target)}else{0};
            .reachable=(packet&16384)!=0;.coarse=compact!=0;.pointer=pointer_captured!=0;
            .latch=code==20&&scene.cooling_latch_action(0)==103;.cartridge=cartridge;.fill=code==25&&scene.cargo_guidance(4)==4202.0;
            .distance=if(code>=15&&code<=17){scene.mission_target(target,3)}else{0.0};
            .reseat_gap=if(show_reseat){scene.power_reseat(4)}else{0.0};
            .reseat_speed=if(show_reseat){scene.power_reseat(5)}else{0.0};
            .reach=if(intercept_metrics){scene.interception_guidance(1)}else{0.0};
            .relative=if(intercept_metrics){scene.interception_guidance(2)}else{0.0};
            .closing=if(interception==2&&intercept_metrics){scene.interception_guidance(3)}else{0.0};
        };
        mission_ui.present(query,packet,now)
    }
};
%%end
