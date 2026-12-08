%%start
roster = namespace orbital "contact_roster.w";
math = extern wasm "pointer_math" { f64(f64) pointer_sqrt; };
browser = extern wasm "pointer_view" {
 i32(i32,f64) camera;
 unit(i32,f64,f64,f64,f64,f64,f64) stick;
 unit(f64,f64,f64,f64) view;
 unit(f64,f64) pick_point;
 unit(i32,i32,f64,f64) event_output;
 i32() request_pointer_lock;
};
runtime=extern wasm "pointer_runtime" {
 f64(i32) visual_record_value;
 i32(i32) camera_mode;
 f64(i32,f64) interface_lens;
 unit(i32,i32,f64) input_key_at;
 unit(i32,f64) input_release_at;
 unit(f64,f64,i32,f64) input_pointer_at;
 unit(f32,i32,f32,f32) tick;
 unit() network_release;
 i32(f32,f32,f32,f32,f32,f32) world_use_ray;
};
i32 free_mode=0;
bool free_moved=false;
bool free_suppressed=false;
bool mouse_moved=false;
bool mouse_suppressed=false;
bool thumb_left=false;
bool thumb_right=false;
f64[2] thumb_display_x=[0.0,0.0];
f64[2] thumb_display_y=[0.0,0.0];
bool mouse_owned=false;
i32 mouse_native=0;
f64 mouse_x=0.0;
f64 mouse_y=0.0;
f64 mouse_start_x=0.0;
f64 mouse_start_y=0.0;
bool[2] stick_owned=[false,false];
i32[2] stick_native=[0,0];
f64[2] stick_start_x=[0.0,0.0];
f64[2] stick_start_y=[0.0,0.0];
f64(f64,f64) min=fn(a,b){if(a<b){a}else{b}};
f64(f64,f64) max=fn(a,b){if(a>b){a}else{b}};
f64(f64,f64) pointer_span=fn(x,y){
 f64 a=max(x,-x);f64 b=max(y,-y);f64 m=max(a,b);
 if(m==0.0){0.0}else{f64 r=min(a,b)/m;math.pointer_sqrt(1.0+r*r)*m}
};
unit(f64,f64,i32,f64) accept_look=fn(x,y,kind,at){
 if(kind==2){
  runtime.tick(0.0,0,core.float_trunc<f32>(x),core.float_trunc<f32>(y));
  browser.event_output(19,0,0.0,at);
 }else{runtime.input_pointer_at(x,y,kind,at);};
};
unit(i32,i32,f64,f64,f64) timed_pointer_look=fn(phase,source,dx,dy,at){
 f64 x=if(source==1){max(-50.0,min(dx,50.0))}else{dx};
 f64 y=if(source==1){max(-50.0,min(dy,50.0))}else{dy};
 if(phase==2){accept_look(x,y,0,at);}
 else{if(phase==0){accept_look(x*0.0033,-y*0.0033,2,at);};};
};
unit(i32,i32,f64,f64) pointer_look=fn(phase,source,dx,dy){timed_pointer_look(phase,source,dx,dy,0.0)};
i32(i32,i32,i32,f64,f64,f64,f64,f64) timed_pointer_event=fn(event,kind,count,x,y,sx,sy,at){
 if(event==0){
  roster.clear();
  free_mode=0;free_moved=false;free_suppressed=false;
  mouse_moved=false;mouse_suppressed=false;thumb_left=false;thumb_right=false;
  mouse_owned=false;stick_owned[0]=false;stick_owned[1]=false;
  thumb_display_x[0]=0.0;thumb_display_x[1]=0.0;thumb_display_y[0]=0.0;thumb_display_y[1]=0.0;
  browser.camera(0,0.0);0
 }else{if(event==1){
  if(count>1){free_suppressed=true;mouse_suppressed=true;};
  0
 }else{if(kind==0){
  if(event==2){
   if(count==1){free_mode=1;free_moved=false;free_suppressed=x>1.0;}
   else{
    free_suppressed=true;
    if(count==2&&free_mode==1){free_mode=2;browser.camera(3,y);}
    else{free_mode=3;browser.camera(5,0.0);};
   };
   1
  }else{if(event==3){
   if(free_mode==1){
    if(!free_moved){free_moved=browser.camera(1,sx*sx+sy*sy)==-1;};
    if(free_moved){accept_look(x,y,1,at);1}else{0}
   }else{
    if(free_mode==2){browser.camera(3,x);};
    2
   }
  }else{
   bool tap=event==4&&free_mode==1&&!free_moved&&!free_suppressed&&browser.camera(2,sx*sx+sy*sy)==-1;
   if(free_mode==2){browser.camera(if(event==4){4}else{5},0.0);};
   free_mode=if(count>0){3}else{0};
   if(tap){1}else{0}
  }}
 }else{
  if(event==2){mouse_moved=false;mouse_suppressed=count>1||x!=0.0;1}
  else{if(event==3){
   mouse_moved=mouse_moved||sx*sx+sy*sy>49.0;
   timed_pointer_look(count,0,x,y,at);1
  }else{
   if(event==4&&!mouse_moved&&!mouse_suppressed&&sx*sx+sy*sy<=49.0){1}else{0}
  }}
 }}}
};
i32(i32,i32,i32,f64,f64,f64,f64) pointer_event=fn(event,kind,count,x,y,sx,sy){timed_pointer_event(event,kind,count,x,y,sx,sy,0.0)};
i32(i32,i32,i32,i32,i32) pointer_allowed=fn(kind,active,playing,occupied,others){
 if(active==0||occupied!=0){0}else{
  if(kind==2){if(playing!=0){1}else{0}}
  else{if(others==0){1}else{0}}
 }
};
i32(i32,i32,f64,f64,f64,f64) timed_pointer_thumb=fn(event,zone,width,raw_x,y,at){
 if(event!=3){
  if(zone==0){thumb_left=false;thumb_display_x[0]=0.0;thumb_display_y[0]=0.0;}else{thumb_right=false;thumb_display_x[1]=0.0;thumb_display_y[1]=0.0;};
  0
 }else{
  f64 x=if(zone==0){raw_x}else{0.0};
  bool moved=if(zone==0){thumb_left}else{thumb_right};
  f64 span=if(zone==0){pointer_span(raw_x,y)}else{max(y,-y)};
  if(moved||span>9.0){
   if(zone==0){thumb_left=true;}else{thumb_right=true;};
   f64 radius=max(32.0,min(width*0.105,48.0));
   f64 scale=min(1.0,radius/(if(span==0.0){1.0}else{span}));
   f64 painted_x=x*scale*0.55;
   f64 painted_y=y*scale*0.55;
   u64 display_lane=if(zone==0){0}else{1};
   thumb_display_x[display_lane]=painted_x;thumb_display_y[display_lane]=painted_y;
   browser.stick(zone,width,x,y,painted_x,painted_y,at);
   1
  }else{0}
 }
};
i32(i32,i32,f64,f64,f64) pointer_thumb=fn(event,zone,width,raw_x,y){timed_pointer_thumb(event,zone,width,raw_x,y,0.0)};
# OWNERSHIP: Exactly two fixed flight controls. The browser supplies only pointer facts and capture effects.
f64(i32,i32) thumb_display=fn(zone,axis){
 u64 display_lane=if(zone==0){0}else{1};
 if(axis==0){thumb_display_x[display_lane]}else{thumb_display_y[display_lane]}
};
i32(i32,i32,i32,i32,i32,i32,f64,f64,f64,f64) timed_thumb_input=fn(op,zone,native,touch,active,playing,width,x,y,at){
 if(zone<0||zone>1){0}else{
  u64 lane=core.int_extend<u64>(zone);
  if(op==2){
   if(touch==0||pointer_allowed(2,active,playing,if(stick_owned[lane]){1}else{0},0)==0){0}else{
    stick_owned[lane]=true;stick_native[lane]=native;stick_start_x[lane]=x;stick_start_y[lane]=y;
    pointer_thumb(2,zone,0.0,0.0,0.0);1
   }
  }else{
   if(!stick_owned[lane]||stick_native[lane]!=native){0}else{
    if(op==3){timed_pointer_thumb(3,zone,width,x-stick_start_x[lane],y-stick_start_y[lane],at)}else{
     if(op==4){stick_owned[lane]=false;pointer_thumb(4,zone,0.0,0.0,0.0);1}else{0}
    }
   }
  }
 }
};
i32(i32,i32,i32,i32,i32,i32,f64,f64,f64) thumb_input=fn(op,zone,native,touch,active,playing,width,x,y){timed_thumb_input(op,zone,native,touch,active,playing,width,x,y,0.0)};
unit(i32,i32,i32,i32,i32,i32,f64,f64,f64,f64) thumb_route=fn(op,zone,native,touch,active,playing,width,x,y,at){
 i32 outcome=timed_thumb_input(op,zone,native,touch,active,playing,width,x,y,at);
 if(outcome!=0&&op==2){browser.event_output(13,zone,core.sint_to_float<f64>(native),at);};
 if(outcome!=0&&op==4){browser.event_output(14,zone,0.0,at);runtime.input_release_at(zone,at);};
};
i32(i32,i32,i32,i32,i32,f64,f64,f64) timed_mouse_input=fn(op,native,count,active,phase,x,y,at){
 if(op==0){if(mouse_owned){1}else{0}}else{
  if(op==1){pointer_allowed(1,active,0,if(mouse_owned){1}else{0},count)}else{
   if(op==2){
    if(mouse_owned){0}else{
     mouse_owned=true;mouse_native=native;mouse_x=x;mouse_y=y;mouse_start_x=x;mouse_start_y=y;
     pointer_event(2,1,count,if(stick_owned[0]||stick_owned[1]){1.0}else{0.0},0.0,0.0,0.0)
    }
   }else{
    if(!mouse_owned||mouse_native!=native){0}else{
     if(op==3){
      i32 receipt=timed_pointer_event(3,1,phase,x-mouse_x,y-mouse_y,x-mouse_start_x,y-mouse_start_y,at);
      mouse_x=x;mouse_y=y;receipt
     }else{
      if(op==4||op==5){
       mouse_owned=false;pointer_event(op,1,0,0.0,0.0,x-mouse_start_x,y-mouse_start_y)
      }else{0}
     }
    }
   }
  }
 }
};
i32(i32,i32,i32,i32,i32,f64,f64) mouse_input=fn(op,native,count,active,phase,x,y){timed_mouse_input(op,native,count,active,phase,x,y,0.0)};
i32(i32,i32) pointer_opener=fn(arrow,phase){
 if(phase!=0){0}else{
  if(arrow==1){accept_look(-0.052,0.0,2,0.0);1}else{
  if(arrow==2){accept_look(0.052,0.0,2,0.0);1}else{
  if(arrow==3){accept_look(0.0,0.052,2,0.0);1}else{
  if(arrow==4){accept_look(0.0,-0.052,2,0.0);1}else{0}
 }}}}
};
i32(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) presented_ray=fn(x,y,ex,ey,ez,a,b,c,d,ox,oy,r,s){
 f64 px=x/ox; f64 py=y/oy;
 f64 xx=r*px-s*py; f64 yy=s*px+r*py;
 f64 qy=c*yy+d; f64 qz=d*yy-c;
 runtime.world_use_ray(core.float_trunc<f32>(ex),core.float_trunc<f32>(ey),core.float_trunc<f32>(ez),
  core.float_trunc<f32>(a*xx-b*qz),core.float_trunc<f32>(qy),core.float_trunc<f32>(b*xx+a*qz))
};
bool(f64) finite=fn(value){value-value==0.0};
f64(f64,f64,f64,f64,f64,f64,f64) viewport_density=fn(w,h,dpr,maxw,maxh,texture,fbo){
 f64 native=if(dpr>0.0&&finite(dpr)){dpr}else{1.0};
 f64 limit=min(texture,fbo);
 min(native,min(min(maxw,limit)/max(1.0,w),min(maxh,limit)/max(1.0,h)))
};
f64(f64,f64) projected_raster=fn(w,css){w/max(1.0,css)};
f64(f64,i32,f64) scroll_pixels=fn(delta,kind,height){
 if(finite(delta)){
  delta*(if(kind==1){16.0}else{if(kind==2){max(1.0,height)}else{1.0}})
 }else{0.0}
};
f64[4] retained_view=[0.0,0.0,0.0,0.0];
f64(i32) view_field=fn(lane){
 if(lane>=0&&lane<4){retained_view[core.int_extend<u64>(lane)]}else{0.0}
};
i32(f64,f64,f64,f64,f64,f64,i32,i32) render_view=fn(eva,entry,draw_body,ox,oy,zoom,avatar,stock_eye){
 bool at_eva=eva==1.0; bool at_entry=entry==1.0; bool detached=draw_body==1.0;
 bool station=at_eva&&!at_entry;
 f64 depth_a=if(station){1.0}else{1.002};
 f64 depth_b=if(station){if(stock_eye!=0&&!detached){0.02}else{2.0*0.10/2.002}}else{0.10};
 retained_view=[ox*zoom,oy*zoom,depth_a,depth_b];
 browser.view(retained_view[0],retained_view[1],retained_view[2],retained_view[3]);
 (if(at_eva){1}else{0})+(if(at_entry){2}else{0})+(if(detached){4}else{0})+
 (if(station){8}else{0})+(if(at_eva&&avatar!=0){16}else{0})+(if(station&&stock_eye!=0&&!detached){32}else{0})
};
# OWNERSHIP: DOM reports lock events; the pointer policy owns pending, acquired and suspended state.
bool lock_pending=false;
bool lock_acquired=false;
bool lock_suspended=false;
i32(i32,i32,i32,i32) desktop_capture=fn(event,l,v,a){
 bool locked=l!=0;bool available=v!=0;bool active=a!=0;
 if(event==0){
  if(locked||lock_pending){1}else{lock_suspended=false;if(available){lock_pending=true;2}else{0}}
 }else{if(event==1){
  lock_pending=false;0
 }else{if(event==2){
  bool old=lock_acquired;
  if(!locked&&!lock_pending&&!old){0}else{
   lock_pending=false;lock_acquired=locked;
   # WHY: Escape can unlock without a key event; only the acquired-to-unlocked edge requests pause.
   if(locked&&!active){3}else{if(old&&!locked){lock_suspended=true;4}else{5}}
  }
 }else{if(event==3){lock_suspended=false;0}else{0}}}}
};
i32(i32,i32,i32,i32,i32) desktop_look_source=fn(en,l,t,b,h){
 bool enabled=en!=0;bool locked=l!=0;bool target=t!=0;bool buttons=b!=0;bool touch=h!=0;
 if(!enabled){0}else{if(locked){1}else{if(!lock_suspended&&target&&!buttons&&!touch){2}else{0}}}
};
# OWNERSHIP: Host performs pointer capture and picking; WOSY classifies the DOM facts.
i32(i32,i32,i32,i32,i32,i32,i32) pointer_press=fn(active,button,touch,mouse,room,playing,locked){
 if(active==0||button!=0){0}else{
  if(touch!=0){1}else{if(room==0){0}else{
   if(mouse!=0&&playing!=0){if(locked!=0){3}else{4}}else{2}
  }}
 }
};
i32(i32,i32,i32,i32,i32,i32,f64,f64) desktop_motion=fn(active,playing,locked,target,buttons,touch,x,y){
 desktop_look_source(if(active!=0&&playing!=0&&finite(x)&&finite(y)){1}else{0},locked,target,buttons,touch)
};
i32(i32,i32,i32) desktop_hint=fn(fine,locked,available){
 if(fine!=0&&locked==0&&available!=0){1}else{0}
};
unit(i32,i32,i32,i32,f64) desktop_capture_route=fn(event,locked,available,active,at){
 i32 effect=desktop_capture(event,locked,available,active);
 if(effect==3){browser.event_output(15,0,0.0,at);}
 else{
  if(effect==4){browser.event_output(16,0,0.0,at);browser.event_output(17,0,0.0,at);};
  if(effect!=0||event==1){browser.event_output(18,0,0.0,at);};
 };
};
i32(i32,i32,i32,f64) desktop_lock_request=fn(locked,available,active,at){
 i32 receipt=desktop_capture(0,locked,available,active);
 if(receipt!=2){receipt}else{
  if(browser.request_pointer_lock()!=0){1}else{
   desktop_capture_route(1,locked,available,active,at);0
  }
 }
};
unit(i32,i32,i32,i32,i32,i32,i32,f64,f64,f64) desktop_motion_route=fn(active,playing,locked,target,buttons,touch,phase,x,y,at){
 i32 source=desktop_motion(active,playing,locked,target,buttons,touch,x,y);
 if(source!=0){timed_pointer_look(phase,source-1,x,y,at);};
};
# OWNERSHIP: GPU supplies one sample; the pointer policy quantizes and accepts it.
i32(f64,i32) equipment_pixel=fn(ndc,size){
  f64 coord=(ndc+1.0)*core.sint_to_float<f64>(size)*0.5;
  i32 last=size-1;
  if(size<=1||!(coord>0.0)){0}else{
    if(coord>=core.sint_to_float<f64>(last)){last}else{core.float_to_sint_trunc<i32>(coord)}
  }
};
i32(i32,i32) equipment_hit=fn(red,id){if(red==255){id}else{0}};
# WHY: Touches address the last presented image. A resized canvas invalidates that image instead of aiming through it.
f64(f64,f64) pointer_center=fn(edge,extent){edge+extent/2.0};
i32(i32,i32,i32,i32,i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) pick_from_presented=fn(lost,pw,ph,w,h,left,top,width,height,now_left,now_top,now_w,now_h,x,y){
    if(lost!=0||pw!=w||ph!=h||left!=now_left||top!=now_top||width!=now_w||height!=now_h){-1}else{
        if(width<=0.0||height<=0.0||!finite(x)||!finite(y)||x<left||x>=left+width||y<top||y>=top+height){0}else{
            browser.pick_point(2.0*(x-left)/width-1.0,1.0-2.0*(y-top)/height);
            1
        }
    }
};
# OWNERSHIP: A cancelable plain wheel tick acquires a canvas gesture. Only
# OWNERSHIP: its subsequent plain ticks may continue without cancellation.
f64 wheel_admitted_until=0.0;
unit() wheel_cancel=fn{wheel_admitted_until=0.0;};
i32(i32,i32,i32,i32,i32,i32,f64,i32,f64,f64,f64) wheel_intent=fn(active,playing,meta,alt,cancelable,control,delta,camera_mode,lens,event_at,now){
 if(active==0||playing==0||meta!=0||alt!=0){
   wheel_cancel();0
 }else{if(!finite(event_at)||!finite(now)||event_at<0.0||now<event_at||now-event_at>=120.0||!finite(delta)||delta==0.0){0}
 else{if(control!=0){
   wheel_cancel();
   if(cancelable!=0){2}else{0}
 }else{if(cancelable==0&&(now>=wheel_admitted_until||event_at<wheel_admitted_until-120.0)){0}else{
   wheel_admitted_until=event_at+120.0;
   if(camera_mode!=0||(delta>0.0&&lens<=1.0)){2}else{3}
 }}}}
};
unit(i32,i32,i32,i32,i32,i32,f64,i32,f64,f64,f64,i32,f64) wheel_route=fn(active,playing,meta,alt,cancelable,control,delta,camera_mode,lens,event_at,now,delta_mode,viewport_height){
 i32 action=wheel_intent(active,playing,meta,alt,cancelable,control,delta,camera_mode,lens,event_at,now);
 if(action!=0){
  if(cancelable!=0){browser.event_output(0,1,0.0,event_at);};
  f64 pixels=scroll_pixels(delta,delta_mode,viewport_height);
  if(action==2){browser.event_output(1,6,pixels,event_at);};
  if(action==3){browser.event_output(2,2,pixels,event_at);};
 };
};
i32(i32) keyboard_effect=fn(packet){
 if((packet&256)!=0){1}else{0}
};
i32(i32,i32) keyboard_dispatch=fn(packet,down){
 i32 cmd=packet&255;
 if(cmd>=1&&cmd<=12){16+cmd-1}
 else{if(cmd>=33&&cmd<=44&&down==0){32+cmd-33}
 else{if(cmd>=40&&cmd<=43){48+cmd-39}
 else{if(cmd==44){64}else{if(cmd==45){80}else{if(cmd==46){96}else{0}}}}}}
};
unit(i32,i32,i32,i32,f64) keyboard_route=fn(packet,down,phase,repeated,event_at){
 if(keyboard_effect(packet)!=0){browser.event_output(0,1,0.0,event_at);};
 i32 result=keyboard_dispatch(packet,down);
 i32 key=result&15;
 i32 action=result>>4;
 if(action==1){runtime.input_key_at(key,1,event_at);};
 if(action==2){runtime.input_key_at(key,0,event_at);};
 if(action==3&&pointer_opener(key,phase)!=0){browser.event_output(0,1,0.0,event_at);};
 if(action==4){browser.event_output(4,1,core.sint_to_float<f64>(repeated),event_at);};
 if(action==5){browser.event_output(5,0,0.0,event_at);};
 if(action==6){runtime.network_release();browser.event_output(7,0,0.0,event_at);browser.event_output(8,0,0.0,event_at);};
};
i32(i32,i32) fixture_effect=fn(active,playing){if(active!=0&&playing!=0){1}else{0}};
i32(i32,i32,i32) free_admit=fn(active,duplicate,mouse){
 pointer_allowed(0,active,0,if(duplicate!=0||mouse!=0){1}else{0},0)
};
# OWNERSHIP: The gesture has at most two participants. A third cancels it until all contacts end.
i32[2] free_native=[0,0];
f64[2] free_x=[0.0,0.0];
f64[2] free_y=[0.0,0.0];
f64 free_start_x=0.0;
f64 free_start_y=0.0;
i32(i32,i32,i32,f64,f64) free_begin=fn(native,count,touches,x,y){
 f64 span=0.0;
 if(count==1){
  free_native[0]=native;free_x[0]=x;free_y[0]=y;free_start_x=x;free_start_y=y;
 }else{if(count==2&&free_mode==1){
  span=pointer_span(x-free_x[0],y-free_y[0]);
  free_native[1]=native;free_x[1]=x;free_y[1]=y;
 };};
 pointer_event(2,0,count,core.sint_to_float<f64>(touches),span,0.0,0.0)
};
i32(i32,i32,f64,f64,f64) timed_free_move=fn(native,count,x,y,at){
 if(free_mode==1&&free_native[0]==native){
  i32 result=timed_pointer_event(3,0,count,x-free_x[0],y-free_y[0],x-free_start_x,y-free_start_y,at);
  if(result!=0){free_x[0]=x;free_y[0]=y;};result
 }else{if(free_mode==2){
  u64 lane=if(free_native[0]==native){0}else{1};
  u64 peer=1-lane;
  i32 result=pointer_event(3,0,count,pointer_span(x-free_x[peer],y-free_y[peer]),0.0,0.0,0.0);
  if(result!=0){free_x[lane]=x;free_y[lane]=y;};result
 }else{pointer_event(3,0,count,0.0,0.0,0.0,0.0)}}
};
i32(i32,i32,f64,f64) free_move=fn(native,count,x,y){timed_free_move(native,count,x,y,0.0)};
i32(i32,i32,i32,f64,f64) free_end=fn(native,up,count,x,y){
 bool first=free_mode==1&&free_native[0]==native;
 pointer_event(if(up!=0){4}else{5},0,count,0.0,0.0,
  if(first){x-free_start_x}else{0.0},if(first){y-free_start_y}else{0.0})
};
i32(i32,i32,i32,i32) touch_roster_admit=fn(active,touch,canvas,thumb){
 if(active!=0&&touch!=0&&(canvas!=0||thumb!=0)){1}else{0}
};
i32(i32,i32) pointer_release_route=fn(native_touch,registered_touch){
 if(native_touch!=0||registered_touch!=0){1}else{2}
};
i32() active_touches=fn{roster.touch_count()};
i32(i32,i32,i32,i32,f64,f64,f64) timed_contact_event=fn(op,native,active,up,x,y,at){
 if(op==1){
  if(roster.add(native,1)==0){-1}else{
   pointer_event(1,0,roster.touch_count(),0.0,0.0,0.0,0.0);0
  }
 }else{if(op==2){roster.remove(native,1)}
 else{if(op==3){
  if(free_admit(active,roster.contains(native,2),mouse_input(0,0,0,0,0,0.0,0.0))==0){0}else{
   if(roster.add(native,2)==0){-1}else{free_begin(native,roster.free_count(),roster.touch_count(),x,y)}
  }
 }else{if(op==4){
  if(roster.contains(native,2)==0){0}else{timed_free_move(native,roster.free_count(),x,y,at)}
 }else{if(op==5){
  if(roster.remove(native,2)==0){0}else{free_end(native,up,roster.free_count(),x,y)}
 }else{if(op==6){pointer_release_route(active,roster.contains(native,2))}
 else{if(op==7){mouse_input(1,0,roster.free_count(),active,0,0.0,0.0)}
 else{if(op==8){mouse_input(2,native,roster.touch_count(),0,0,x,y)}else{0}}}}}}}}
};
i32(i32,i32,i32,i32,f64,f64) contact_event=fn(op,native,active,up,x,y){timed_contact_event(op,native,active,up,x,y,0.0)};
unit(i32,i32,i32,i32,i32,i32,f64) pointer_roster_route=fn(down,active,touch,surface,thumb,native,at){
 if(down==0){contact_event(2,native,0,0,0.0,0.0);}
 else{if(touch_roster_admit(active,touch,surface,thumb)!=0){
  if(contact_event(1,native,0,0,0.0,0.0)<0){browser.event_output(11,0,0.0,at);};
 };};
};
unit() pointer_reset=fn{
 wheel_cancel();pointer_event(0,0,0,0.0,0.0,0.0,0.0);
};
unit(i32,i32,i32,i32,i32,i32,i32,f64,f64,f64,i32) pointer_press_route=fn(active,button,touch,mouse,playing,locked,native,x,y,at,available){
 i32 room=contact_event(7,0,active,0,0.0,0.0);
 i32 action=pointer_press(active,button,touch,mouse,room,playing,locked);
 if(action==1){
  i32 started=contact_event(3,native,active,0,x,y);
  if(started<0){browser.event_output(11,0,0.0,at);};
  if(started==1){browser.event_output(9,native,0.0,at);};
 };
 if(action==3){browser.event_output(10,0,0.0,at);};
 if(action==2||(action==4&&desktop_lock_request(locked,available,active,at)==0)){
  contact_event(8,native,0,0,x,y);
  browser.event_output(9,native,0.0,at);
 };
};
unit(i32,i32,i32,i32,f64,f64,f64) pointer_move_route=fn(touch,cancelable,phase,native,x,y,at){
 if(touch!=0){
  if(timed_contact_event(4,native,0,0,x,y,at)==2&&cancelable!=0){browser.event_output(0,1,0.0,at);};
 }else{timed_mouse_input(3,native,0,0,phase,x,y,at);};
};
unit(i32,i32,i32,f64,f64) pointer_release_receipt=fn(touch,up,native,x,y){
 i32 route=contact_event(6,native,touch,0,0.0,0.0);
 i32 released=if(route==1){contact_event(5,native,0,up,x,y)}else{
  if(route==2){mouse_input(if(up!=0){4}else{5},native,0,0,0,x,y)}else{0}
 };
 if(released==1){browser.event_output(12,0,x,y);};
};
native_event=extern wasm "native_browser_event" {f64(i32) number;i32(i32) pointer_type;};
i32(i32) event_integer=fn(lane){core.float_to_sint_trunc<i32>(native_event.number(lane))};
unit(i32,i32,i32,i32) pointer_observe_press=fn(active,playing,locked,available){
 pointer_press_route(active,event_integer(1),native_event.pointer_type(0),native_event.pointer_type(1),playing,locked,event_integer(0),
  native_event.number(2),native_event.number(3),native_event.number(4),available);
};
unit(i32) pointer_observe_move=fn(phase){
 pointer_move_route(native_event.pointer_type(0),event_integer(5),phase,event_integer(0),
  native_event.number(2),native_event.number(3),native_event.number(4));
};
unit(i32) pointer_observe_release=fn(up){
 pointer_release_receipt(native_event.pointer_type(0),up,event_integer(0),native_event.number(2),native_event.number(3));
};
unit(i32,i32,i32) pointer_observe_roster=fn(down,active,group){
 pointer_roster_route(down,active,native_event.pointer_type(0),group&1,group>>1,event_integer(0),native_event.number(4));
};
unit(i32,i32,i32,i32,f64) pointer_observe_thumb=fn(op,zone,active,playing,width){
 thumb_route(op,zone,event_integer(0),native_event.pointer_type(0),active,playing,width,
  native_event.number(2),native_event.number(3),native_event.number(4));
};
unit(i32,i32,i32,f64,f64,f64) pointer_observe_wheel=fn(active,playing,camera,lens,now,height){
 wheel_route(active,playing,event_integer(6),event_integer(7),event_integer(5),event_integer(8),native_event.number(9),
  camera,lens,native_event.number(4),now,event_integer(10),height);
};
unit(i32,i32,i32,i32,i32) pointer_observe_desktop=fn(active,playing,locked,target,phase){
 desktop_motion_route(active,playing,locked,target,event_integer(11),event_integer(12),phase,native_event.number(13),
  native_event.number(14),native_event.number(4));
};
i32(f64,i32,i32) render_view_observed=fn(zoom,avatar,stock_eye){
 render_view(runtime.visual_record_value(15),runtime.visual_record_value(32),runtime.visual_record_value(43),
  runtime.visual_record_value(44),runtime.visual_record_value(45),zoom,avatar,stock_eye)
};
unit(i32,i32,f64,f64) pointer_observe_native_wheel=fn(active,playing,now,height){
 pointer_observe_wheel(active,playing,runtime.camera_mode(0),runtime.interface_lens(0,0.0),now,height);
};
%%end
