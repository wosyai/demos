%%start
layout=namespace menu_presentation "layout.w";
i32(f64,f64,i32,f64,f64,f64,f64,i32,i32) visor_zones=fn(w,h,coarse,l,r,t,b,leave,placement){layout.visor(w,h,coarse,l,r,t,b,leave,placement)};
unit(f64,f64,f64,f64,f64,f64,i32) menu_zones=fn(w,h,l,r,t,b,count){layout.interface(w,h,l,r,t,b,count)};
std = namespace std "bootstrap.w";
view = extern wasm "menu_view" { unsafe unit(i32,i32,*?u8,u32) text; unit(i32) integer; };
i32 slot=0;
i32 part=0;
unit(std.utf8) emit=fn(s){
 unsafe {view.text(slot,part,s.data,core.int_trunc<u32>(s.length));};
};
i32(i32,i32,i32,i32,i32,i32,i32,i32) interface_packet=fn(phase,foreground,playing,coarse,camera,quality,audio,active){
 if(foreground==0||playing==0||(phase==0&&active==0)){0}else{
 if(phase==0){
  slot=14;part=0;if(coarse==1){emit("SYSTEM");}else{emit("SYSTEM / ESC");};
  if(coarse==1){
   slot=15;part=0;emit("SIDE / UP-DOWN");slot=16;part=0;emit("FORWARD / BACK");
  };
  1
 }else{
  slot=0;part=0;emit("EVA  /  SUIT LINK");slot=0;part=2;emit("POSITION AND MOMENTUM HELD");
  if(phase==1){
   slot=0;part=1;emit("Mission paused");
   slot=1;part=0;emit("Resume mission");part=2;emit("›");slot=2;part=0;emit("Suit options");part=2;emit("›");slot=3;part=0;emit("Flight controls");part=2;emit("›");
   slot=4;part=0;emit("Restart mission");slot=5;part=0;emit("Read Wosy source");part=2;emit("↗");
   2
  }else{if(phase==2){
   slot=0;part=1;emit("Suit options");slot=6;part=0;emit("Back to pause");part=2;emit("‹");
   slot=7;part=0;emit("Camera");part=1;if(camera==1){emit("THIRD PERSON");}else{emit("FIRST PERSON");};
   slot=8;part=0;emit("Render detail");part=1;if(quality==1){emit("FULL");}else{emit("AUTO");};
   slot=9;part=0;emit("Suit audio");part=1;if(audio==1){emit("ON");}else{emit("MUTED");};
   2
  }else{if(phase==3){
   slot=0;part=1;emit("Flight controls");slot=6;part=0;emit("Back to pause");part=2;emit("‹");
   if(coarse==1){
    slot=10;part=0;emit("Left stick");part=1;emit("STRAFE / VERTICAL");slot=11;part=0;emit("Right stick");part=1;emit("FORWARD / BACK");
    slot=12;part=0;emit("Drag view");part=1;emit("LOOK");slot=13;part=0;emit("Tap equipment");part=1;emit("USE");
    slot=17;part=0;emit("Pinch past 1× / spread");part=1;emit("3RD / 1ST PERSON");
    slot=17;part=3;emit("Spread two fingers to zoom in. Pinch inward past 1× for third person. Spread in third person to return.");
   }else{
    slot=10;part=0;emit("A / D, ↑ / ↓");part=1;emit("STRAFE / FORE-AFT");slot=11;part=0;emit("W / S");part=1;emit("VERTICAL");
    slot=12;part=0;emit("Mouse, ← / →");part=1;emit("LOOK");slot=13;part=0;emit("Space");part=1;emit("USE NEARBY");slot=17;part=0;emit("Esc");part=1;emit("PAUSE");
   };
   2
  }else{0}}}
 }}
};
unit(i32,f64) fixed=fn(decimals,value){
 i32 scale=if(decimals==2){100}else{if(decimals==1){10}else{1}};
 f64 clipped=if(value>21474830.0){21474830.0}else{if(value>0.0){value}else{0.0}};
 i32 n=core.float_to_sint_trunc<i32>(clipped*core.sint_to_float<f64>(scale)+0.5);
 slot=0;part=0;view.integer(n/scale);
 if(decimals!=0){
  slot=0;part=0;emit(".");
  i32 frac=n%scale;
  if(decimals==2&&frac<10){slot=0;part=0;emit("0");};
  slot=0;part=0;view.integer(frac);
 };
};
i32(i32,f64,i32,i32) zoom_packet=fn(event,zoom,active,first){
 if(event!=1||active==0||first==0){0}else{
  slot=0;part=0;emit("VISOR ");fixed(1,zoom);slot=0;part=0;emit("×");1200
 }
};
unit(i32,i32,i32,i32,i32,f64,f64,f64,f64,f64,f64,f64) telemetry_packet=fn(active,entry,eva,far,status,speed,propellant,capacity,oxygen,altitude,rate,warp){
 if(active==1){
  if(warp>1.0){slot=0;part=0;emit("×");slot=0;part=0;fixed(0,warp);slot=0;part=0;emit(" · ");};
  if(entry==1){fixed(1,altitude);slot=0;part=0;emit(" km · ");fixed(2,rate);slot=0;part=0;emit(" km/s");}
  else{
   if(status==1){slot=0;part=0;emit("DRIFT");}
   else{if(status==2){slot=0;part=0;emit("ANCHORED");}
   else{if(status==3){slot=0;part=0;emit("TAKING HOLD");}
   else{if(status==4){slot=0;part=0;emit("RELEASING");}
   else{if(status==5){slot=0;part=0;emit("THRUST");}
   else{if(status==6){slot=0;part=0;emit("HULL CONTACT");}else{slot=0;part=0;emit("FREE FLOAT");}}}}}};
   slot=0;part=0;emit(" · ");fixed(1,speed);slot=0;part=0;emit(" m/s");
   if(eva==1){
    slot=0;part=0;emit(" · Propellant ");fixed(1,propellant);slot=0;part=0;emit(" / ");fixed(0,capacity);
    slot=0;part=0;emit(" m/s · O₂ ");i32 n=core.float_to_sint_trunc<i32>(oxygen);
    slot=0;part=0;view.integer(if(oxygen>core.sint_to_float<f64>(n)){n+1}else{n});slot=0;part=0;emit(" s");
   };
   if(far==1){slot=0;part=0;emit(" · ");fixed(0,altitude);slot=0;part=0;emit(" km");};
  };
 };
};
i32(i32,i32,i32) secondary_packet=fn(code,held,active){
 if(active==0||(code==4&&held==1)||code<1||code>6){0}else{
  if(code==1){slot=0;part=0;emit("Push off");}
  else{if(code==2){slot=0;part=0;emit("Drop object");}
  else{if(code==3){slot=0;part=0;emit("Drop part");}
  else{if(code==4){slot=0;part=0;emit("Let go");}
  else{if(code==5){slot=0;part=0;emit("Drop cartridge");}
  else{slot=0;part=0;emit("Drop module");}}}}};
  code
 }
};
i32(i32,i32,i32,i32,i32,i32,i32,i32) held_hud_packet=fn(coarse,first,active,held,left,right,width,height){
 if(coarse!=1||first!=1||active!=1||held<8001||held>8013||width>=650||height<550||width>=height){0}
 else{if(left==1&&right==0){3}else{if(right==1&&left==0){5}else{0}}}
};
bool(i32,i32,i32,i32) coast_permitted=fn(active,playing,cues,kit){active==1&&playing==1&&(cues&16)!=0&&kit!=2};
i32(i32,i32,i32,i32,i32,i32,i32) coast_command=fn(request,active,playing,cues,kit,input,repeated){
 bool allowed=coast_permitted(active,playing,cues,kit);
 if(request==1){if(allowed&&repeated==0){1}else{0}}
 else{if(request==0&&active==1&&playing==1&&!allowed&&(input&2)!=0){2}else{0}}
};
i32(i32,i32,i32,i32,i32,i32,i32,i32,i32,i32) flight_controls_packet=fn(active,playing,entry,entry_lock,eva,has_suit,camera,cues,kit,input){
 bool shown=active==1&&playing==1;
 bool allowed=coast_permitted(active,playing,cues,kit);
 slot=0;part=0;
 if(camera==1){emit("Switch to first-person camera");}else{emit("Switch to third-person camera");};
 (if(shown){1}else{0})|(if(shown&&entry_lock!=1){2}else{0})|(if(shown&&entry==1){4}else{0})|
 (if(shown&&entry!=1){8}else{0})|(if(eva!=1||has_suit!=1){16}else{0})|(if(camera==1){32}else{0})|
 (if(allowed){64}else{0})|(if(allowed&&(input&2)!=0){128}else{0})
};
%%end
