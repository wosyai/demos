%%start
std=namespace std "bootstrap.w";
touch_ui = namespace orbital "mission_touch.w";
mission_ui = namespace orbital "mission_presentation.w";
scene = extern wasm "mission_scene" {
 i32() mission_message;
 i32() interface_actions;
 i32() relay_part_focus;
 i32() kit_status;
 unit() kit_take;
 unit() network_release;
 i32(i32,i32,i32,i32,i32) secondary_input;
 unit(i32) debris_control;
 f64(i32) debris_pose;
 i32(i32) relay_part_take;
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
i32(i32) mission_display_value=fn(lane){mission_ui.display_value(lane)};
unit() mission_hud_copy=fn{mission_ui.publish_copy();};
i32(i32,f64) mission_hud_notice=fn(result,now){
    if(result==0){mission_ui.clear();0}else{mission_ui.accept(result,scene.network_route(2),scene.mission_message(),now)}
};
i32(bool,i32,i32,i32,i32,f64,f64,f64,f64) hud=fn(draw,compact,pointer_captured,camera_ready,cartridge_asset,eye_x,eye_y,eye_z,now){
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
            .power_waits_for_relay=(packet&32768)!=0;.latch=code==20&&scene.cooling_latch_action(0)==103;.cartridge=cartridge;.fill=code==25&&scene.cargo_guidance(4)==4202.0;
            .distance=if(code>=15&&code<=17){scene.mission_target(target,3)}else{0.0};
            .reseat_gap=if(show_reseat){scene.power_reseat(4)}else{0.0};
            .reseat_speed=if(show_reseat){scene.power_reseat(5)}else{0.0};
            .reach=if(intercept_metrics){scene.interception_guidance(1)}else{0.0};
            .relative=if(intercept_metrics){scene.interception_guidance(2)}else{0.0};
            .closing=if(interception==2&&intercept_metrics){scene.interception_guidance(3)}else{0.0};
        };
        mission_ui.present(query,packet,now,draw)
    }
};
i32(i32,i32,i32,i32,f64,f64,f64,f64) mission_hud_view=fn(compact,captured,camera,asset,x,y,z,now){
    hud(false,compact,captured,camera,asset,x,y,z,now)
};
i32(i32,i32,i32,i32,i32,f64,f64,f64,f64) mission_hud_present=fn(live,compact,captured,camera,asset,x,y,z,now){
    i32 outcome=if(live==0){0}else{hud(true,compact,captured,camera,asset,x,y,z,now)};
    if(outcome==0){mission_ui.hide_display();};
    outcome
};
unit(i32,i32,i32,f64,f64) mission_hud_line=fn(field,first,second,n0,n1){mission_ui.render_hud_line(field,first,second,n0,n1);};
unit(i32) mission_hud_touch_label=fn(packet){touch_ui.touch_copy_line((packet>>8)&255);};
unit() mission_hud_touch_labels=fn{touch_ui.emit_copy();};
i32(i32,i32,i32,i32) mission_hud_touch=fn(active,deck,index,captured){
    i32 bits=scene.interface_actions();
    i32 part=if((bits&128)!=0){scene.relay_part_focus()}else{0};
    i32 phase=if(captured!=0){core.float_to_sint_trunc<i32>(scene.interception_guidance(0))}else{-1};
    touch_ui.receipt(active,deck,index,bits,part,phase)
};
i32(i32,i32,i32,i32,i32,i32) mission_hud_apply_touch=fn(event,active,deck,index,displayed,asset_ready){
    if(event==1){scene.debris_control(2);1}
    else{
        i32 current=mission_hud_touch(active,deck,index,0);
        i32 action=current&255;
        if(current!=displayed||action==0){0}
        else{if(event==0){
            if(action==5){scene.debris_control(1);1}else{0}
        }else{if(event==2){
            if(action==1){scene.kit_take();1}
            else{if(action==2){scene.network_release();1}
            else{if(action==3){scene.debris_control(5);1}
            else{if(action==4){if(scene.debris_pose(22)!=1.0){0}else{if(asset_ready!=0){scene.debris_control(4);1}else{2}}}
            else{if(action==6){
                i32 part=(current>>16)&255;
                if(part>0){scene.relay_part_take(part);1}else{0}
            }
            else{if(action==7){scene.cooling_latch_action(1);1}else{0}}}}}}
        }else{0}}}
    }
};
bool[2] owned_touch=[false,false];
i32[2] native_pointer=[0,0];
i32(i32,i32,i32,i32,i32,i32,i32) mission_hud_capture=fn(op,button,native,active,deck,shown,asset){
 if(op==5){if(owned_touch[0]||owned_touch[1]){1}else{0}}else{
  if(button<0||button>1){0}else{
   u64 row=core.int_extend<u64>(button);
   if(op==4){if(owned_touch[row]){1}else{0}}else{
    if(op==0){
     if(owned_touch[row]||mission_hud_apply_touch(0,active,deck,button,shown,asset)!=1){0}else{
      owned_touch[row]=true;native_pointer[row]=native;29
     }
    }else{if(op==1||op==3){
     if(owned_touch[row]&&(op==3||native_pointer[row]==native)){
      owned_touch[row]=false;mission_hud_apply_touch(1,active,deck,button,shown,asset);
      if(op==1){5}else{1}
     }else{0}
    }else{
     if(op==2){
      i32 applied=mission_hud_apply_touch(2,active,deck,button,shown,asset);
      4|(if(applied==2){3}else{applied})
     }else{0}
    }}
   }
  }
 }
};
i32(i32,i32,i32) mission_hud_shortcut=fn(intent,active,asset_ready){
    if(intent==2){scene.debris_control(2);1}
    else{if(active==0){0}
    else{if(intent==1){scene.debris_control(1);1}
    else{if(intent==3){if(scene.kit_status()==1){scene.kit_take();1}else{0}}
    else{if(intent==4){if(scene.debris_pose(22)!=1.0){0}else{if(asset_ready!=0){scene.debris_control(4);1}else{2}}}
    else{if(intent==5){scene.debris_control(5);1}else{0}}}}}}
};
i32(i32,f64,f64) mission_metrics_render=fn(code,n0,n1){mission_ui.render_metric(code,n0,n1)};
i32(i32) mission_touch_host=fn(packet){if(packet==0){2}else{1}};
i32(i32,i32) mission_touch_group=fn(first_visible,second_visible){if(first_visible!=0||second_visible!=0){1}else{0}};
touch_dom=extern wasm "native_document" {
 unsafe unit(*?u8,u32,i32) hidden;
 unsafe unit(i32,i32,*?u8,u32,*?u8,u32) listen;
 unsafe unit(i32,i32,i32,*?u8,u32) listen_global;
 unit(i32) event_effect;
};
mission_browser=extern wasm "mission_browser" {unit(i32) effect;};
i32(i32,f64) mission_fixture_receipt=fn(result,now){
 if(result==0){0}else{
  i32 accepted=mission_hud_notice(result,now);
  if(accepted!=0){
   mission_browser.effect(4);
   mission_browser.effect(1);
  };
  if(accepted==2){mission_browser.effect(3);};
  if(accepted==1){1}else{0}
 }
};
i32(i32,i32,i32,i32,i32,i32) mission_secondary_receipt=fn(kind,active,playing,paused,receipt,consume_event){
 i32 action=scene.secondary_input(kind,active,playing,paused,receipt);
 if(consume_event!=0&&(action&8)!=0){touch_dom.event_effect(1);};
 i32 mask=action&7;
 if(kind!=0&&mask!=0){
  mission_browser.effect(4);mission_browser.effect(5);mission_browser.effect(1);mission_browser.effect(3);
 };
 mask
};
unit() mission_refresh=fn{mission_browser.effect(1);mission_browser.effect(2);mission_browser.effect(3);};
unit(i32,i32,i32,i32,i32,i32,i32) mission_keyboard_dispatch=fn(intent,down,input_live,asset_ready,active,playing,paused){
 if(intent==6){
  mission_secondary_receipt(2,active,playing,paused,0,1);
 }else{
  if(intent!=0){
   i32 result=mission_hud_shortcut(intent,input_live,asset_ready);
   if(result==2){mission_browser.effect(0);};
   if(result!=0){
    mission_refresh();
    if(down!=0){touch_dom.event_effect(1);};
   };
  };
 };
};
i32(i32,i32,i32,i32,i32,i32,i32) mission_touch_dispatch=fn(op,button,native,active,deck,shown,asset){
 i32 flags=mission_hud_capture(op,button,native,active,deck,shown,asset);
 if((flags&4)!=0){touch_dom.event_effect(0);};
 if((flags&8)!=0){touch_dom.event_effect(1);};
 if((flags&16)!=0){touch_dom.event_effect(2);};
 flags&3
};
unit() mission_keyboard_blur=fn{mission_keyboard_dispatch(2,0,0,0,0,0,0);};
unit(i32,i32,i32,i32,i32,i32,i32) mission_touch_run=fn(op,button,native,active,deck,shown,asset){
 i32 flags=mission_touch_dispatch(op,button,native,active,deck,shown,asset);
 if((flags&2)!=0){mission_browser.effect(0);};
 if((flags&1)!=0){mission_refresh();};
};
unit(i32,i32,i32,i32,i32) mission_input_blur=fn(live,deck,first,second,asset){
 mission_keyboard_blur();
 mission_touch_run(3,0,0,live,deck,first,asset);
 mission_touch_run(3,1,0,live,deck,second,asset);
};
unit() mission_blur_binding=fn{
 std.utf8 event="blur";
 unsafe{touch_dom.listen_global(0,0,0,event.data,core.int_trunc<u32>(event.length));};
};
i32() mission_touch_count=fn{2};
unit(i32,std.utf8) mission_touch_element_events=fn(slot,id){
 std.utf8 down="pointerdown";
 std.utf8 up="pointerup";
 std.utf8 cancel="pointercancel";
 std.utf8 lost="lostpointercapture";
 std.utf8 activate="click";
 unsafe{
  touch_dom.listen(slot,0,id.data,core.int_trunc<u32>(id.length),down.data,core.int_trunc<u32>(down.length));
  touch_dom.listen(slot,1,id.data,core.int_trunc<u32>(id.length),up.data,core.int_trunc<u32>(up.length));
  touch_dom.listen(slot,1,id.data,core.int_trunc<u32>(id.length),cancel.data,core.int_trunc<u32>(cancel.length));
  touch_dom.listen(slot,1,id.data,core.int_trunc<u32>(id.length),lost.data,core.int_trunc<u32>(lost.length));
  touch_dom.listen(slot,2,id.data,core.int_trunc<u32>(id.length),activate.data,core.int_trunc<u32>(activate.length));
 };
};
unit() mission_touch_register=fn{
 mission_touch_element_events(0,"network-touch-primary");
 mission_touch_element_events(1,"network-touch-secondary");
};
unit(std.utf8,i32) mission_touch_hidden=fn(id,hidden){
 unsafe{touch_dom.hidden(id.data,core.int_trunc<u32>(id.length),hidden);};
};
i32(i32,i32,i32,i32) mission_hud_touch_document=fn(active,deck,index,captured){
 i32 packet=mission_hud_touch(active,deck,index,captured);
 i32 hide=if(packet==0){1}else{0};
 i32 label=(packet>>8)&255;
 if(index==0){
  mission_touch_hidden("network-touch-primary",hide);
  if(hide==0){touch_ui.touch_copy_node(label,"network-touch-primary");};
 }else{if(index==1){
  mission_touch_hidden("network-touch-secondary",hide);
  if(hide==0){touch_ui.touch_copy_node(label,"network-touch-secondary");};
 };};
 packet
};
i32(i32,i32) mission_touch_group_document=fn(first,second){
 i32 any=mission_touch_group(first,second);
 mission_touch_hidden("network-touch",1-any);
 any
};
# OWNERSHIP: WOSY retains the single authored receipt for each touch control.
i32[2] mission_presented_touch=[0,0];
unit(i32,i32,i32,i32,i32,i32) mission_touch_from_event=fn(op,index,pointer,live,deck,asset){
 if(index>=0&&index<2){
  mission_touch_run(op,index,pointer,live,deck,mission_presented_touch[core.int_extend<u64>(index)],asset);
 };
};
unit(i32,i32,i32) mission_touch_from_blur=fn(live,deck,asset){
 mission_input_blur(live,deck,mission_presented_touch[0],mission_presented_touch[1],asset);
};
i32(i32,i32,i32,i32,i32) mission_touch_publish=fn(active,live,deck,asset,index){
 i32 packet=mission_hud_touch_document(active,deck,index,mission_hud_capture(4,index,0,active,deck,0,asset));
 mission_presented_touch[core.int_extend<u64>(index)]=packet;
 if(packet==0){mission_touch_run(3,index,0,live,deck,packet,asset);};
 packet
};
i32(i32,i32,i32,i32) mission_touch_update_document=fn(active,live,deck,asset){
 i32 first=mission_touch_publish(active,live,deck,asset,0);
 i32 second=mission_touch_publish(active,live,deck,asset,1);
 mission_touch_group_document(first,second)
};
i32(i32,i32,i32) mission_prompt_recipe=fn(lane,first_length,second_length){mission_ui.prompt_recipe(lane,first_length,second_length)};
mission_record=extern wasm "native_numeric_record" {f64(i32) number_at;i32(i32) present;};
f64(i32) mission_value=fn(i){if(mission_record.present(i)!=0){mission_record.number_at(i)}else{0.0}};
i32() mission_deck=fn{core.float_to_sint_trunc<i32>(mission_value(15))};
i32(i32,i32,i32,i32,i32,f64) mission_hud_record=fn(live,compact,captured,camera,asset,now){
 mission_hud_present(live,compact,captured,camera,asset,mission_value(38),mission_value(39),mission_value(40),now)
};
unit(i32,i32,i32,i32,i32) mission_touch_event_record=fn(op,index,pointer,live,asset){
 mission_touch_from_event(op,index,pointer,live,mission_deck(),asset);
};
unit(i32,i32) mission_touch_blur_record=fn(live,asset){
 mission_touch_from_blur(live,mission_deck(),asset);
};
i32(i32,i32,i32) mission_touch_update_record=fn(active,live,asset){
 mission_touch_update_document(active,live,mission_deck(),asset)
};
%%end
