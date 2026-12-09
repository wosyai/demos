%%start
opening=namespace session "opening_shell.w";
trace=namespace session "trace.w";
opening_trace=namespace session "opening_trace.w";
i32 phase=2;
bool world_ready=true;
bool skipped=false;
bool sampled=false;
bool submitted=false;
bool ink_pending=false;
f64 elapsed=0.0;
f64 last_time=0.0;
f64 ink_start=0.0;
f64 ink=1.0;
f64 world_age=0.0;
f64 world_last=0.0;
bool world_elapsed_ready=false;
bool world_home=false;
bool world_active=false;
i32 boot=0;
f64(i32,i32) boot_event=fn(cmd,a){
    if(cmd==15){boot=if(a==0){0}else{1};0.0}
    else{if(cmd==16){
        if(boot==1){boot=2;1.0}else{0.0}
    }else{if(cmd==17){
        if(boot==2){boot=3;world_ready=true;1.0}else{0.0}
    }else{if(cmd==18){
        if(boot==1||boot==2){boot=4;1.0}else{0.0}
    }else{
        if(boot==2){1.0}else{0.0}
    }}}}
};
f64(i32,f64,i32,i32) session=fn(cmd,t,a,b){
    if(cmd==20){if(boot==2){if(a!=0){2.0}else{0.0}}else{1.0}}
    else{if(cmd>=15&&cmd<=19){boot_event(cmd,a)}else{
    if(cmd==1||cmd==9){
        phase=if(a==1){0}else{2};
        if(cmd==1){world_ready=a!=1;world_home=a==1;};
        skipped=false;sampled=false;submitted=false;ink_pending=false;elapsed=0.0;ink=1.0;
    };
    if(cmd==2){world_ready=true;};
    if(cmd==3&&phase==0&&world_ready&&a==1){
        phase=1;skipped=b==1;
    };
    if(cmd==4&&phase==1){skipped=true;};
    if(cmd==5){
        if(a==0){sampled=false;};
        if(a==1&&phase==1){
            if(sampled){
                f64 dt=t-last_time;
                if(dt>0.0){f64 step=if(dt>80.0){80.0}else{dt};elapsed=elapsed+step;};
            };
            sampled=true;last_time=t;
            if(elapsed>1120.0){elapsed=1120.0;};
            if(b==1&&(skipped||submitted)){
                phase=2;
                ink_pending=!skipped;
                ink_start=t;
                ink=if(ink_pending){0.0}else{1.0};
            };
        };
        if(ink_pending){
            f64 age=t-ink_start;
            if(a==0||b==2||age>=170.0){ink_pending=false;ink=1.0;}
            else{if(age>0.0){ink=age/170.0;};};
        };
    };
    if(cmd==6&&phase==1&&!skipped&&elapsed>=1120.0){submitted=true;};
    if(cmd==7){sampled=false;world_elapsed_ready=false;};
    if(cmd==13){world_age=0.0;world_elapsed_ready=false;};
    if(cmd==12){
        world_active=a!=0;
        if(a==0||!world_home||t-t!=0.0){world_elapsed_ready=false;}
        else{
            if(world_elapsed_ready&&t>world_last){world_age=world_age+(t-world_last)/1000.0;};
            world_last=if(world_elapsed_ready&&t<world_last){world_last}else{t};
            world_elapsed_ready=true;
        };
    };
    if(cmd==14){if(world_active&&phase==2){1.0}else{0.0}}else{
    if(cmd==12||cmd==13){world_age}else{
    if(cmd==8&&phase==1&&!skipped){elapsed/1120.0}
    else{if(cmd==8){-1.0}
    else{if(cmd==10){ink}
    else{if(cmd==11){
        if(phase!=2){-1.0}else{if(b==1){2.0}else{if(a==1){1.0}else{0.0}}}
    }else{core.sint_to_float<f64>(phase)}}}}}}
    }}
};
f64 frame_last=0.0;
bool frame_clock_started=false;
f64(i32,f64) frame_clock=fn(operation,time){
 if(operation==1||!frame_clock_started||frame_last!=frame_last){
  frame_last=time;frame_clock_started=true;0.0
 }else{
  f64 delta=time-frame_last;
  if(time>frame_last){frame_last=time;};
  if(delta<=0.0){0.0}else{delta}
 }
};
i32(i32,i32,i32) frame_gate=fn(active,playing,visible){
 if(active!=0&&playing!=0){if(visible!=0){3}else{1}}else{0}
};
f64(f64,i32,i32) flight_elapsed_frame=fn(t,active,hidden){
 session(12,t,if(active!=0&&hidden==0){1}else{0},0)
};
i32(i32,i32,i32) flight_view_active=fn(active,paused,native_frame){
 if(active!=0&&paused==0&&native_frame!=0){1}else{0}
};
i32(i32,i32) flight_presented=fn(output,rendered){
 if(output==2&&rendered!=0){1}else{0}
};
i32(i32) flight_render_frame=fn(kind){if(kind==1||kind==2){1}else{0}};
# OWNERSHIP: Flight Session issues frame operations synchronously. The browser supplies native and simulation facts without scheduling game phases.
frame_io=extern wasm "flight_frame_browser" {
 i32(i32) fact;
 f64(i32,f64,f64) effect;
};
runtime=extern wasm "flight_runtime" {
 f64(f64,i32,f64) frame_input_alpha;
 i32(i32) interface_command;
 i32() interface_pause_back;
 i32(i32,i32,i32) camera_pause_toggle;
 i32(i32,f64,f64) camera_gesture_effects;
 unit(i32) select_deck;
 unit(f32,i32,f32,f32) tick;
 unit(i32,i32) frame_enter_exercise;
 unit(i32) opening_attitude;
 f64(f64,i32) input_advance;
 i32() hud_view;
 unit(i32) select_arm;
 unit() celestial_profile;
 unit() material_profile;
 f64(i32) hud_record_value;
 i32() kit_status;
 i32() input_status;
 unit(i32) input_action;
 unit(f64) input_coast_at;
};
flight_menu=extern wasm "flight_menu" {i32(i32,i32,i32,i32,i32,i32,i32) coast_command;};
i32(i32,i32,i32,i32) coast_receipt=fn(request,active,playing,repeated){
 flight_menu.coast_command(request,active,playing,core.float_to_sint_trunc<i32>(runtime.hud_record_value(22)),
  runtime.kit_status(),runtime.input_status(),repeated)
};
unit(i32,i32,i32,i32,f64) flight_coast_dispatch=fn(request,active,playing,repeated,at){
 runtime.hud_view();
 if(coast_receipt(request,active,playing,repeated)!=0){runtime.input_coast_at(at);};
};
unit(i32,i32) flight_coast_reconcile=fn(active,playing){
 i32 command=coast_receipt(0,active,playing,0);
 if(command!=0){runtime.input_action(command);};
};
unit(f64) flight_frame_dispatch=fn(time){
 f64 period=frame_clock(0,time);
 i32 active=frame_io.fact(0);
 i32 hidden=frame_io.fact(1);
 f64 age=flight_elapsed_frame(time,active,hidden);
 frame_io.effect(0,period,age);
 i32 live=frame_gate(frame_io.fact(0),frame_io.fact(2),if(frame_io.fact(1)==0){1}else{0});
 frame_io.effect(1,core.sint_to_float<f64>(live&2),0.0);
 if(session(14,0.0,0,0)==1.0){frame_io.effect(2,age,0.0);};
 f64 ticks=session(11,0.0,frame_io.fact(0),frame_io.fact(3));
 f64 alpha=runtime.frame_input_alpha(period,core.float_to_sint_trunc<i32>(ticks),time);
 if((frame_gate(frame_io.fact(0),frame_io.fact(2),0)&1)!=0){frame_io.effect(4,time,0.0);};
 lifecycle_update(time);
 i32 camera=frame_gate(frame_io.fact(0),frame_io.fact(2),if(frame_io.fact(1)==0){1}else{0});
 frame_io.effect(6,core.sint_to_float<f64>(camera),period);
 frame_io.effect(7,0.0,0.0);
 i32 output=core.float_to_sint_trunc<i32>(session(20,0.0,frame_io.fact(0),0));
 f64 rendered=if(flight_render_frame(output)!=0){frame_io.effect(8,alpha,0.0)}else{0.0};
 if(rendered>=0.0){
  f64 checked=if(flight_presented(output,if(rendered!=0.0){1}else{0})!=0){frame_io.effect(9,0.0,0.0)}else{0.0};
  if(checked>=0.0){
   f64 published=if(checked!=0.0&&session(17,0.0,0,0)!=0.0){frame_io.effect(10,0.0,0.0)}else{0.0};
   if(published>=0.0){frame_io.effect(11,time,0.0);};
  };
 };
};
f64(i32,i32,i32,i32,f64,f64) exercise_request=fn(reset,engine,branded,playing,entry,deck){
 if(reset!=0&&engine==0){-1.0}
 else{if(reset!=0&&branded!=0&&playing==0){-2.0}
 else{if(entry==1.0){2.0}else{deck}}}
};
i32(i32,i32,f64,f64,f64,f64) session_option_value=fn(option,n,a,b,c,d){opening.opening_value(option,n,a,b,c,d)};
i32(i32,i32,i32,i32,i32,i32,i32,i32,i32) opening_options=fn(shell,orbital,procedural,diagnostics,quality,sky,practical,finish,timing){
 i32 branded=if(shell!=0){opening.opening_shell(orbital,procedural)}else{0};
 branded+(if(branded!=0&&diagnostics!=0){2}else{0})+
 (if(quality!=0){4}else{0})+(if(procedural==0){8}else{0})+
 (if(sky==0){16}else{0})+(if(practical==0){32}else{0})+(if(finish==0){64}else{0})+(if(timing!=0){128}else{0})
};
# OWNERSHIP: The canonical session interprets its own option bits for the verified handoff.
i32(i32,i32,i32) opening_native_field=fn(options,route,field){
 if(options<0||options>255||route<0||route>1||(options&1)!=route){-1}
 else{if(field==0){1}else{if(field==1){(options>>2)&1}else{-1}}}
};
i32() opening_native_options=fn{
 opening_options(1,opening.opening_read_option(0),opening.opening_read_option(1),opening.opening_read_option(2),opening.opening_read_option(3),
  opening.opening_read_option(4),opening.opening_read_option(5),opening.opening_read_option(6),opening.opening_read_option(7))
};
i32(i32,i32,f64) opening_diagnostic=fn(enabled,frames,age){
 if(enabled==0){0}else{
  if(frames<6||(age>=1.0&&age<1.05)||
   (age>=3.0&&age<3.0+0.065)||(age>=4.95&&age<4.95+0.065)||
   (age>=5.05&&age<5.05+0.065)||(age>=6.0&&age<6.0+0.065)||
   (age>=10.0&&age<10.0+0.065)){1}else{0}
 }
};
i32(i32,f64) opening_observation=fn(enabled,age){
 if(opening_diagnostic(enabled,opening_trace.size(),age)==0){0}else{
  if(opening_trace.append()!=0){1}else{-1}
 }
};
i32(i32,i32,i32) opening_suit=fn(event,first,second){
 if(event==0){if(first!=0){1}else{if(second!=0){2}else{3}}}
 else{if(event==1){if(first!=0){1}else{0}}
 else{if(event==2){12000}else{
 if(event==3){if(first==1||first==2){1}else{if(first==3){2}else{0}}}
 else{if(event==4){if((first==1&&second==2)||((first==2||first==3)&&second!=0)){1}else{0}}else{0}}
 }}}
};
i32(i32) exercise_button=fn(slot){
 if(slot==0){1}else{if(slot==1){0}else{if(slot==2){2}else{-1}}}
};
i32(i32,i32,i32) opening_begin=fn(active,renderer,reduced){
 if(phase!=0){0}else{if(session(3,0.0,active,if(renderer==0||reduced!=0){1}else{0})==1.0){1}else{0}}
};
i32(f64,i32,i32,i32,i32,i32,f64,i32,f64,f64,f64) opening_tick=
fn(time,active,hidden,paused,stock,visual_count,pitch,hud_count,deck,sample,previous_ink){
 i32 before=phase;
 bool valid=stock!=0&&visual_count==64&&pitch-pitch==0.0&&hud_count==23&&deck==1.0&&sample-sample==0.0;
 session(5,time,if(active!=0&&hidden==0){1}else{0},if(paused!=0){2}else{if(valid){1}else{0}});
 (if(before==1&&phase==2){1}else{0})+
 (if(phase==1&&!skipped||ink!=previous_ink){2}else{0})
};
i32(i32,i32,i32,i32) opening_overlay=fn(has_frame,renderer,chase,hidden){
 if(has_frame!=0&&renderer!=0&&chase==0&&hidden==0){1}else{0}
};
i32(i32,i32,i32,i32,i32) opening_capture=fn(require_boot,trusted,touch,fine,passed){
 if(fine!=0&&touch==0&&(if(require_boot!=0){passed==1}else{trusted!=0})){1}else{0}
};
i32(i32,i32) exercise_entry=fn(which,preview){
 (if(which==2){1}else{0})+(if(which==1&&preview==0){2}else{0})
};
f64[60] timing_samples=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
i32 timing_cursor=0;
i32 timing_count=0;
bool timing_on=false;
f64 timing_epoch=0.0;
f64 timing_prev=0.0;
f64 timing_refresh=0.0;
f64 timing_elapsed=0.0;
f64 timing_delta=0.0;
i32(i32) timing_toggle=fn(samples){
 timing_on=!timing_on;
 if(timing_on){timing_epoch=0.0;1}else{if(samples>0){2}else{0}}
};
i32(f64,i32,i32) timing_frame=fn(time,active,samples){
 timing_delta=time-timing_prev;timing_prev=time;
 if(timing_delta>0.0&&timing_delta<1000.0){
  timing_samples[core.int_extend<u64>(timing_cursor)]=timing_delta;
  timing_cursor=(timing_cursor+1)%60;
  if(timing_count<60){timing_count=timing_count+1;};
 };
 i32 out=0;
 if(timing_on&&active!=0&&samples<18000){
  if(timing_epoch==0.0){timing_epoch=time;};
  timing_elapsed=time-timing_epoch;out=1;
  if(samples==17999){out=3;};
 };
 if(time-timing_refresh>400.0){timing_refresh=time;out=out+4;};
 out
};
i32(f64,i32,i32) timing_rank=fn(value,i,count){
 if(i>=timing_count){count}else{
  timing_rank(value,i+1,count+(if(timing_samples[core.int_extend<u64>(i)]<=value){1}else{0}))
 }
};
f64(i32,i32,f64) timing_select=fn(rank,i,best){
 if(i>=timing_count){best}else{
  f64 value=timing_samples[core.int_extend<u64>(i)];
  timing_select(rank,i+1,if(value<best&&timing_rank(value,0,0)>rank){value}else{best})
 }
};
f64(i32) timing_value=fn(lane){
 if(lane==0){timing_elapsed}else{if(lane==1){timing_delta}else{
  if(timing_count==0){-1.0}else{timing_select(((timing_count-1)*9)/10,0,1000.0)}
 }}
};
f64(i32) timing_record=fn(lane){
 f64 scaled=timing_value(lane)*10.0;
 if(scaled!=scaled||scaled>=4503599627370496.0||scaled<=-4503599627370496.0){scaled/10.0}else{
  f64 whole=core.sint_to_float<f64>(core.float_to_sint_trunc<i64>(scaled));
  f64 fraction=scaled-whole;
  (if(fraction>=0.5){whole+1.0}else{if(fraction< -0.5){whole-1.0}else{whole}})/10.0
 }
};
i32() timing_trace_toggle=fn{
 i32 result=timing_toggle(trace.size());
 if(result==1){trace.clear();};
 result
};
i32(f64,i32,f64,f64) timing_trace_frame=fn(t,active,w,h){
 i32 effect=timing_frame(t,active,trace.size());
 if((effect&1)!=0){trace.frame(timing_record(0),timing_record(1),w,h);};
 effect
};
unit(i32) timing_trace_report=fn(renderer){trace.report(renderer);};
unit(f64,f64) timing_trace_readout=fn(w,h){trace.readout(w,h,timing_value(2));};
unit(i32) timing_trace_filename=fn(field){trace.download_label(field);};
i32() timing_trace_revoke=fn{1000};
unit(i32) flight_required_asset_copy=fn(id){trace.required_asset(id);};
unit(i32) flight_startup_diagnostic=fn(kind){trace.startup_diagnostic(kind);};
unit() flight_engine_contract=fn{trace.engine_contract();};
i32(i32) flight_material_asset=fn(slot){trace.material_asset(slot)};
bool flight_active=false;
bool asset_failed=false;
i32(i32) flight_activity=fn(op){
 if(op==5){
  if(asset_failed){0}else{asset_failed=true;flight_active=false;4}
 }else{if(op==6){if(asset_failed){4}else{0}}
 else{if(op==7){if(!asset_failed&&phase==2){1}else{0}}
 else{if(asset_failed){0}
 else{if(op==1||op==2){flight_active=true;1}
 else{if(op==3){flight_active=false;0}
 else{if(op==4&&flight_active&&phase==2){flight_active=false;2}else{if(flight_active){1}else{0}}}}}}}}
};
i32(i32,i32) flight_fatal_step=fn(slot,branded){
 if(!asset_failed){0}else{
 if(slot<0){12}else{if(slot>=12||(slot==9&&opening.opening_failure(2,branded,0,1,0)==0)){0}else{slot+1}}}
};
unit(i32,i32,i32) fatal_effects=fn(slot,count,branded){
 if(slot<count){
  i32 command=flight_fatal_step(slot,branded);
  if(command!=0){
   i32 effect=42+command;
   if(effect==46){if(lifecycle_flag(1)!=0){runtime.interface_command(2);};}
   else{if(effect==48){lifecycle_io.effect(effect,19.0,0.0,0.0,0.0);}
   else{if(effect==51){lifecycle_io.effect(effect,25.0,26.0,27.0,0.0);}
   else{lifecycle_io.effect(effect,0.0,0.0,0.0,0.0);};};};
  };
  fatal_effects(slot+1,count,branded);
 };
};
unit(i32) flight_fatal_dispatch=fn(branded){
 fatal_effects(0,flight_fatal_step(-1,branded),branded);
};
i32(i32,i32,i32) session_opening_failure=fn(operation,branded,selector_error){
 i32 reported=0;
 if((operation==0&&selector_error==0)||operation==1){
  reported=if(session(18,0.0,0,0)!=0.0){1}else{0};
 };
 opening.opening_failure(operation,branded,selector_error,1,reported)
};
i32(f64,f64) opening_portrait=fn(w,h){if(w/h<1.12){1}else{0}};
i32(i32) audio_contact=fn(paused){
 if(flight_active&&phase==2&&paused==0){1}else{0}
};
i32(i32,i32) flight_ink_passes=fn(panel_open,visor_ink){
 if(panel_open!=0){0}else{2+(if(visor_ink!=0){1}else{0})}
};
i32(i32) flight_visibility=fn(now_hidden){
 session(7,0.0,0,0);
 if(now_hidden!=0){1}else{0}
};
i32() flight_input_live=fn(){
 if(flight_active&&!asset_failed&&phase==2){1}else{0}
};
bool intro_held=false;
i32(i32) opening_intro=fn(command){
 if(command==1){intro_held=true;};
 if(command==2){intro_held=false;};
 if(intro_held){1}else{0}
};
# OWNERSHIP: Portable launch/pause/reset order is a single WOSY program. Native callbacks only read browser facts or perform the requested effect.
lifecycle_io=extern wasm "flight_lifecycle_browser" {
 f64(i32) fact;
 unit(i32,f64,f64,f64,f64) effect;
};
unit(i32) lifecycle_effect=fn(operation){lifecycle_io.effect(operation,0.0,0.0,0.0,0.0);};
unit(i32,f64) lifecycle_value=fn(operation,value){lifecycle_io.effect(operation,value,0.0,0.0,0.0);};
i32(i32) lifecycle_flag=fn(lane){if(lifecycle_io.fact(lane)!=0.0){1}else{0}};
unit(i32) lifecycle_activity=fn(operation){
 i32 receipt=flight_activity(operation);
 lifecycle_value(12,core.sint_to_float<f64>(receipt&1));
};
unit() lifecycle_reset_clock=fn{frame_clock(1,lifecycle_io.fact(18));};
unit() lifecycle_cancel_opening=fn{
 session(9,0.0,lifecycle_flag(2),0);
 lifecycle_value(16,session(10,0.0,0,0));
 lifecycle_effect(17);
};
unit(i32) lifecycle_intro=fn(command){
 lifecycle_io.effect(7,core.sint_to_float<f64>(opening_intro(command)),0.0,5.0,0.0);
};
unit() lifecycle_point_at_wall=fn{
 runtime.opening_attitude(opening_portrait(lifecycle_io.fact(6),lifecycle_io.fact(7)));
 lifecycle_intro(1);
};
unit(i32) lifecycle_announce=fn(copy){
 lifecycle_io.effect(32,lifecycle_io.fact(2),core.sint_to_float<f64>(copy),0.0,0.0);
};
unit(i32,i32) lifecycle_enter=fn(which,preview){
 lifecycle_effect(3);
 lifecycle_io.effect(4,0.0,lifecycle_io.fact(18),0.0,0.0);
 lifecycle_effect(5);
 lifecycle_value(6,session(13,0.0,0,0));
 if(opening_intro(0)!=0){lifecycle_intro(2);};
 lifecycle_effect(8);
 lifecycle_io.effect(9,3.0,0.0,0.0,0.0);
 i32 entry=exercise_entry(which,preview);
 lifecycle_effect(10);
 runtime.frame_enter_exercise(entry,which);
 lifecycle_activity(1);
 lifecycle_reset_clock();
 lifecycle_value(13,1.0);
 lifecycle_effect(14);
 if((entry&2)!=0){lifecycle_effect(15);};
};
unit(i32,i32,i32) lifecycle_resume=fn(trusted,touch,fine){
 runtime.interface_command(2);
 lifecycle_effect(21);
 lifecycle_value(22,19.0);
 lifecycle_effect(23);
 lifecycle_activity(2);
 lifecycle_value(24,3.0);
 lifecycle_reset_clock();
 lifecycle_effect(25);
 lifecycle_effect(14);
 if(opening_capture(0,trusted,touch,fine,0)!=0){lifecycle_effect(26);};
};
unit() lifecycle_pause=fn{
 lifecycle_io.effect(4,0.0,lifecycle_io.fact(18),0.0,0.0);
 i32 receipt=flight_activity(4);
 lifecycle_value(12,core.sint_to_float<f64>(receipt&1));
 if((receipt&2)!=0){
  lifecycle_effect(8);
  lifecycle_effect(27);
  lifecycle_effect(28);
  runtime.input_advance(0.0,2);
  lifecycle_effect(14);
  lifecycle_value(22,20.0);
  runtime.interface_command(1);
  lifecycle_effect(30);
  lifecycle_value(31,21.0);
 };
};
unit(i32,i32) lifecycle_begin=fn(receipt,fine){
 if(opening_begin(lifecycle_flag(0),lifecycle_flag(8),lifecycle_flag(9))!=0){
  lifecycle_effect(10);
  lifecycle_effect(17);
  lifecycle_announce(4);
  runtime.hud_view();
  lifecycle_effect(25);
 };
 if(opening_capture(1,0,if((receipt&16)!=0){1}else{0},fine,phase)!=0){lifecycle_effect(26);};
};
unit(f64) lifecycle_update=fn(time){
 i32 effect=opening_tick(time,lifecycle_flag(0),lifecycle_flag(10),lifecycle_flag(11),lifecycle_flag(12),
  core.float_to_sint_trunc<i32>(lifecycle_io.fact(13)),lifecycle_io.fact(14),
  core.float_to_sint_trunc<i32>(lifecycle_io.fact(15)),lifecycle_io.fact(5),lifecycle_io.fact(16),lifecycle_io.fact(17));
 f64 progress=session(8,0.0,0,0);
 lifecycle_io.effect(34,if(progress>=0.0){1.0}else{0.0},progress,session(10,0.0,0,0),0.0);
 if((effect&2)!=0){lifecycle_effect(23);};
 if((effect&1)!=0){
  lifecycle_effect(10);
  runtime.input_advance(0.0,0);
  frame_clock(1,time);
  lifecycle_effect(17);
  lifecycle_intro(2);
  lifecycle_announce(5);
  lifecycle_effect(15);
  lifecycle_effect(14);
 };
};
unit(i32,i32,i32,i32,i32) flight_lifecycle=fn(event,slot,trusted,touch,fine){
 if(event==13){
  if(flight_visibility(slot)!=0){lifecycle_effect(27);lifecycle_effect(10);};
  lifecycle_effect(23);
 };
 if(event==14){lifecycle_effect(27);lifecycle_effect(10);};
 if(event==15){lifecycle_value(40,0.0);};
 if(event==21&&slot!=0&&opening_intro(0)!=0){lifecycle_intro(2);};
 if(event==7){lifecycle_pause();}else{if(flight_activity(6)==0){
  if(event==0){
   i32 branded=lifecycle_flag(2);
   session(1,0.0,branded,0);
   session(15,0.0,branded,0);
  };
  if(event==1){
   lifecycle_effect(0);
   runtime.select_deck(1);
   runtime.tick(0.0,0,0.0,0.0);
  };
  if(event==2){runtime.select_arm(1);lifecycle_effect(23);lifecycle_effect(14);};
  if(event==3){
   lifecycle_io.effect(36,25.0,26.0,27.0,0.0);
   i32 which=core.float_to_sint_trunc<i32>(session(16,0.0,0,0));
   if(which!=0){
    session(9,0.0,lifecycle_flag(2),0);
    lifecycle_effect(17);
    lifecycle_enter(which,1);
    lifecycle_point_at_wall();
    lifecycle_effect(19);
    lifecycle_effect(14);
   };
  };
  if(event==4){
   lifecycle_enter(exercise_button(slot),0);
   if(opening_capture(0,trusted,touch,fine,0)!=0){lifecycle_effect(26);};
  };
  if(event==5){
   f64 request=exercise_request(1,lifecycle_flag(1),lifecycle_flag(2),flight_activity(7),lifecycle_io.fact(4),lifecycle_io.fact(5));
   if(request==-2.0){lifecycle_cancel_opening();lifecycle_enter(1,1);lifecycle_point_at_wall();}
   else{if(request>=0.0){lifecycle_enter(core.float_to_sint_trunc<i32>(request),0);};};
  };
  if(event==6){
   lifecycle_resume(0,0,fine);
   lifecycle_enter(core.float_to_sint_trunc<i32>(exercise_request(0,1,0,0,lifecycle_io.fact(4),lifecycle_io.fact(5))),0);
  };
  if(event==8){lifecycle_resume(trusted,touch,fine);};
  if(event==9){lifecycle_begin(slot,fine);};
  if(event==11){session(4,0.0,0,0);lifecycle_update(lifecycle_io.fact(18));};
  if(event==12){lifecycle_effect(37);runtime.celestial_profile();runtime.material_profile();};
  if(event==16){runtime.interface_command(4);lifecycle_value(31,22.0);};
  if(event==17){if(runtime.interface_command(3)==2){lifecycle_value(31,24.0);};};
  if(event==18){if(runtime.interface_command(5)==3){lifecycle_value(31,24.0);};};
  if(event==19){
   i32 destination=runtime.interface_pause_back();
   if(destination>0&&destination<=3){lifecycle_value(31,core.sint_to_float<f64>(21+destination));};
  };
  if(event==20&&lifecycle_flag(1)!=0){
   if(runtime.camera_pause_toggle(lifecycle_flag(19),if(lifecycle_io.fact(5)==1.0){1}else{0},lifecycle_flag(11))!=0){
   lifecycle_effect(8);
   lifecycle_io.effect(9,0.0,0.0,0.0,0.0);
   lifecycle_effect(5);
   lifecycle_effect(42);
   lifecycle_value(41,3.0);
   lifecycle_effect(14);
   };
  };
 };};
};
i32(i32,f64,f64) flight_gesture=fn(command,value,now){
 i32 packet=if(lifecycle_flag(1)!=0){runtime.camera_gesture_effects(command,value,now)}else{0};
 if((packet&1)!=0){
  if((packet&2)!=0){lifecycle_effect(8);};
  lifecycle_io.effect(9,0.0,0.0,if((packet&4)!=0){1.0}else{0.0},0.0);
  if((packet&8)!=0){lifecycle_effect(14);};
  lifecycle_effect(5);
  lifecycle_effect(42);
  lifecycle_effect(23);
 };
 packet>>4
};
%%end
