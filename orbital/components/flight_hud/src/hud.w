%%start
std=namespace std "bootstrap.w";
sink=extern wasm "flight_view" {unsafe unit(i32,*?u8,u32) text;};
bool visor_fields=false;
i32(i32) visor_field_slot=fn(slot){
 if(!visor_fields){slot}else{if(slot==4){0}else{if(slot==0){1}else{if(slot==1){2}else{if(slot==3){3}else{if(slot==6){4}else{-1}}}}}}
};
unit(i32,std.utf8) emit=fn(slot,text){
 i32 output=visor_field_slot(slot);
 if(output>=0){unsafe{sink.text(output,text.data,core.int_trunc<u32>(text.length));};};
};
native_document=extern wasm "native_document" {
 unsafe unit(*?u8,u32,*?u8,u32) text;
 unsafe unit(*?u8,u32,*?u8,u32,i32) class_toggle;
 unsafe unit(*?u8,u32,*?u8,u32,f64,i32) style_number;
 unsafe unit(*?u8,u32,f64,i32) style_rotation;
};
unit(std.utf8,std.utf8) systems_copy=fn(id,value){
 if(!visor_fields){unsafe{sink.text(7,value.data,core.int_trunc<u32>(value.length));};};
 unsafe{native_document.text(id.data,core.int_trunc<u32>(id.length),value.data,core.int_trunc<u32>(value.length));};
};
unit(std.utf8,std.utf8,i32) display_class=fn(id,key,enabled){
 unsafe{native_document.class_toggle(id.data,core.int_trunc<u32>(id.length),key.data,core.int_trunc<u32>(key.length),enabled);};
};
unit(i32,i32,f64,f64) flight_document_display=fn(display,flags,drift,angle){
 display_class("wosy-application","signal-lost",display&4);
 display_class("wosy-application","console-hud",flags&8);
 std.utf8 vector="drift-vector";
 std.utf8 opacity="opacity";
 unsafe{
  native_document.style_number(vector.data,core.int_trunc<u32>(vector.length),opacity.data,core.int_trunc<u32>(opacity.length),drift,0);
  native_document.style_rotation(vector.data,core.int_trunc<u32>(vector.length),angle,0);
 };
};
unit(i32) action_text=fn(v){if(v==1){emit(2,"Too far");};if(v==2){emit(2,"Letting go");};if(v==3){emit(2,"Let go");};if(v==4){emit(2,"Grip rail");};if(v==5){emit(2,"Face rail");};if(v==6){emit(2,"Slow down");};if(v==7){emit(2,"Seat cargo lock");};if(v==8){emit(2,"Seating pin");};if(v==9){emit(2,"Drift to align");};if(v==10){emit(2,"Clearing lock");};if(v==11){emit(2,"Out of reach");};if(v==12){emit(2,"Gripping handle");};if(v==13){emit(2,"Grip handle");};if(v==14){emit(2,"Counterthrust");};if(v==15){emit(2,"Aim at light");};if(v==16){emit(2,"Set alignment");};if(v==17){emit(2,"Lowering cargo");};if(v==18){emit(2,"Transfer cargo");};if(v==19){emit(2,"Closing keepers");};if(v==20){emit(2,"Opening grip");};if(v==21){emit(2,"Release & return");};if(v==22){emit(2,"Look right");};if(v==23){emit(2,"Look left");};if(v==24){emit(2,"Grip hatch");};if(v==25){emit(2,"Aim at handle");};if(v==26){emit(2,"Lock airlock");};if(v==27){emit(2,"Locking hatch");};if(v==28){emit(2,"Hatch locked");};if(v==29){emit(2,"Station not in this exercise");};if(v==30){emit(2,"Station out of reach");};if(v==31){emit(2,"Coasting through entry");};if(v==32){emit(2,"Arm clearing");};if(v==33){emit(2,"Entry in progress");};if(v==34){emit(2,"Reset to replay");};if(v==35){emit(2,"Rail ahead");};if(v==36){emit(2,"Scaffold ahead");};if(v==37){emit(2,"Level out");};if(v==38){emit(2,"Line up");};if(v==39){emit(2,"Vaulting forward");};if(v==40){emit(2,"Vault over rail");};};
unit(i32) section_text=fn(v){if(v==0){emit(4,"TRAINING 01 / HANDRAIL");};if(v==1){emit(4,"EVA / 1 OF 3");};if(v==2){emit(4,"EVA / 2 OF 3");};if(v==3){emit(4,"EVA / 3 OF 3");};if(v==4){emit(4,"KESTREL / COOLANT CARTRIDGE");};if(v==5){emit(4,"EVA / AIRLOCK RETURN");};if(v==6){emit(4,"ORBIT / REENTRY");};};
unit(i32) marker_text=fn(v){if(v==0){emit(5,"+");};if(v==1){emit(5,"+");};if(v==2){emit(5,"+");};if(v==3){emit(5,"+");};if(v==4){emit(5,"→");};if(v==5){emit(5,"←");};if(v==6){emit(5,"↑");};if(v==7){emit(5,"↓");};if(v==8){emit(5,"❯");};if(v==9){emit(5,"❮");};};
unit(i32,i32) first_rail_hint=fn(slot,coarse){
 if(coarse!=0){emit(slot,"Drag to aim at the lit rail. Right stick forward.");}
 else{emit(slot,"Mouse to aim at the lit rail. ↑ to thrust.");};
};
i32(i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32) flight_packet=fn(m,leg,section,marker,aim,vertical,along,side,flags,intent,first,coarse,equipment,kit,lost){
bool direction=vertical!=0||along!=0||side!=0;
bool override_short=intent==1||intent==3||(intent==2&&direction);
bool override_tip=(intent==1&&direction)||intent==2||intent==3;
i32 action=0;
if(m==0){if(leg==0){emit(0,"Approach the airlock rail");};if(leg==1){emit(0,"Approach the scaffold rail");};if(leg==2){emit(0,"Approach the cargo brace");};action=1;if(!override_tip){if(section==1&&leg==0){first_rail_hint(1,coarse);}else{emit(1,"Follow the lit rails to the coolant cartridge cradle. Counterthrust to slow.");};};if(!override_short){if(section==1&&leg==0){first_rail_hint(3,coarse);}else{if(first!=0&&coarse!=0){emit(3,"Left: strafe / rise / fall. Right: forward / back. Drag to look.");}else{emit(3,"Drift to lit rail");};};};};
if(m==1){emit(0,"Letting go");action=2;if(!override_tip){emit(1,"Clear the rail before flying onward.");};};
if(m==2){if(leg==0){emit(0,"Airlock rail secured");};if(leg==1){emit(0,"Scaffold rail secured");};if(leg==2){emit(0,"Cargo brace secured");};action=3;if(!override_tip){emit(1,"Let go to stay put, or use Push off to travel under the rail.");};};
if(m==3){emit(0,"Gripping the rail");action=4;if(!override_tip){emit(1,"Your drift is arrested.");};};
if(m==4){if(leg==0){emit(0,"Airlock rail in reach");};if(leg==1){emit(0,"Scaffold rail in reach");};if(leg==2){emit(0,"Cargo brace in reach");};action=4;if(!override_tip){emit(1,"Grip to stop drifting.");};};
if(m==5){if(leg==0){emit(0,"Approach the airlock rail");};if(leg==1){emit(0,"Approach the scaffold rail");};if(leg==2){emit(0,"Approach the cargo brace");};action=5;if(!override_tip){emit(1,"Look toward the lit rail.");};if(!override_short){emit(3,"Look toward rail");};};
if(m==6){if(leg==0){emit(0,"Approach the airlock rail");};if(leg==1){emit(0,"Approach the scaffold rail");};if(leg==2){emit(0,"Approach the cargo brace");};action=6;if(!override_tip){emit(1,"Tap thrust opposite your drift to slow down.");};};
if(m==7){emit(0,"Transport lock in reach");action=7;if(!override_tip){emit(1,"Seat the pin. The amber indicator turns green.");};};
if(m==8){emit(0,"Seating cargo pin");action=8;if(!override_tip){emit(1,"Holding the pin until it seats.");};};
if(m==9){emit(0,"Transport lock secured");action=9;if(!override_tip){emit(1,"Pin seated. Release toward the blue alignment console.");};};
if(m==10){emit(0,"Clearing the lock");action=10;if(!override_tip){emit(1,"Drift right to the blue alignment console.");};if(!override_short){emit(3,"Drift right");};};
if(m==11){emit(0,"Approach the alignment console");action=11;if(!override_tip){emit(1,"Move right toward the blue light, then counterthrust.");};if(!override_short){emit(3,"Drift right toward blue");};};
if(m==12){emit(0,"Taking the alignment handle");action=12;if(!override_tip){emit(1,"Holding station.");};};
if(m==13){emit(0,"Alignment handle in reach");action=13;if(!override_tip){emit(1,"Slow enough to grip the blue handle.");};};
if(m==14){emit(0,"Match speed at the console");action=14;if(!override_tip){emit(1,"Tap thrust opposite your drift. Releasing thrust does not stop you.");};};
if(m==15){emit(0,"Face the alignment console");action=15;if(!override_tip){emit(1,"Look toward its blue light to line up.");};if(!override_short){emit(3,"Look toward blue");};};
if(m==16){emit(0,"Alignment handle secured");action=16;if(!override_tip){emit(1,"Set the handle to lower the load into its shoes.");};};
if(m==17){emit(0,"Lowering cargo");action=17;if(!override_tip){emit(1,"The robot is guiding the load into the cradle.");};};
if(m==18){emit(0,"Cartridge at the cradle");action=18;if(!override_tip){emit(1,"Close the keepers so the robot releases the repair cartridge.");};if(!override_short){emit(3,"Close keepers");};};
if(m==19){emit(0,"Closing cradle keepers");action=19;if(!override_tip){emit(1,"The cradle is securing the seated load.");};if(!override_short){emit(3,"Closing keepers");};};
if(m==20){emit(0,"Opening robot grip");action=20;if(!override_tip){emit(1,"The cradle is locked. The robot can release the load.");};if(!override_short){emit(3,"Opening grip");};};
if(m==21){emit(0,"Coolant cartridge released");action=21;if(!override_tip){emit(1,"Collect the cartridge from the cradle for Cooling.");};};
if(m==22){emit(0,"Return to the airlock");action=11;if(!override_tip){emit(1,"Thrust toward the round hatch, then counterthrust to slow.");};if(!override_short){emit(3,"Drift to round hatch");};};
if(m==23){emit(0,"Return to the airlock");action=22;if(!override_tip){emit(1,"Look right to find the round hatch. Slow down before gripping.");};if(!override_short){emit(3,"Look right to find hatch");};};
if(m==24){emit(0,"Return to the airlock");action=23;if(!override_tip){emit(1,"Look left to find the round hatch. Slow down before gripping.");};if(!override_short){emit(3,"Look left to find hatch");};};
if(m==25){emit(0,"Taking the airlock handle");action=12;if(!override_tip){emit(1,"Holding station.");};};
if(m==26){emit(0,"Airlock handle in reach");action=24;if(!override_tip){emit(1,"Grip the amber locking bar.");};};
if(m==27){emit(0,"Match speed at the hatch");action=14;if(!override_tip){emit(1,"Tap thrust opposite your drift. Releasing thrust does not stop you.");};};
if(m==28){emit(0,"Face the hatch handle");action=25;if(!override_tip){emit(1,"Look toward the amber handle.");};if(!override_short){emit(3,"Look toward handle");};};
if(m==29){emit(0,"Airlock handle secured");action=26;if(!override_tip){emit(1,"Lift the locking bar into its upper detent.");};};
if(m==30){emit(0,"Moving hatch bar");action=27;if(!override_tip){emit(1,"Holding the bar until it seats.");};};
if(m==31){emit(0,"EVA complete");action=28;if(!override_tip){emit(1,"Outer hatch locked. Cargo is secured and the station has your confirmation.");};};
if(m==32){emit(0,"Approach the amber rail");action=4;if(!override_tip){emit(1,"Tap forward thrust. Tap opposite thrust to slow down.");};};
if(m==33){emit(0,"Handrail in reach");action=4;if(!override_tip){emit(1,"Grip to stop drifting.");};};
if(m==34){emit(0,"Gripping the handrail");action=4;if(!override_tip){emit(1,"Your drift is arrested.");};};
if(m==35){emit(0,"Rail secured");action=3;if(!override_tip){emit(1,"Let go to stay put, or use Push off to drift away.");};};
if(m==36){emit(0,"Exercise complete");action=4;if(!override_tip){emit(1,"Rail released. Reset to practice again.");};};
if(m==37){emit(0,"Low-perigee orbit");action=29;if(!override_tip){emit(1,"Reentry scenario. This orbit descends into the upper atmosphere. Use Coast ×120 to approach the interface.");};if(!override_short){emit(3,"Observe the orbit with Coast ×120");};};
if(m==38){emit(0,"Separated from station");action=30;if(!override_tip){emit(1,"Velocity persists. Aim back toward the station and counterthrust, or coast at 120×.");};if(!override_short){emit(3,"Counterthrust to return");};};
if(m==39){emit(0,"Separated from station");action=30;if(!override_tip){emit(1,"Coasting at 120×. Thrust resumes normal time.");};if(!override_short){emit(3,"Thrust returns to 1×");};};
if(m==40){emit(0,"Atmosphere reached");action=31;if(!override_tip){emit(1,"120 km interface crossed. Watch the descent at ×24. Thrusters cannot arrest this entry.");};if(!override_short){emit(3,"120 km interface · ×24");};};
if(m==41){emit(0,"Robot arm clearing");action=32;if(!override_tip){emit(1,"The cradle is carrying the load. Wait for the robot arm to clear.");};if(!override_short){emit(3,"Arm clearing");};};
if(m==42){emit(0,"Entry heating");action=33;if(!override_tip){emit(1,"Hot gas is forming along the flight path. Switch camera to see the wake.");};if(!override_short){emit(3,"Plasma heating · ×24");};};
if(m==43){emit(0,"Suit lost");action=34;if(!override_tip){emit(1,"The unshielded suit exceeded its heating limit in this exercise. Reset to replay.");};if(!override_short){emit(3,"Heating limit exceeded");};};
if(m==44){emit(0,"Ease toward the hatch");action=11;if(!override_tip){emit(1,"Use a short thrust pulse to close the last gap, then match speed.");};if(!override_short){emit(3,"Pulse toward the hatch");};};
if(m==45){emit(0,"Ease toward the console");action=11;if(!override_tip){emit(1,"Use a short thrust pulse to close the last gap, then match speed.");};if(!override_short){emit(3,"Pulse toward the console");};};
if(m==46){emit(0,"Descend below the rail");action=35;if(!override_tip){emit(1,"Thrust down to clear the rail before moving toward the next one.");};if(!override_short){emit(3,"Thrust down");};};
if(m==47){emit(0,"Pass beneath the rail");action=35;if(!override_tip){emit(1,"Thrust forward beneath the rail, then rise toward the next one.");};if(!override_short){emit(3,"Thrust forward");};};
if(m==48){emit(0,"Clear the end of the scaffold");action=36;if(!override_tip){emit(1,"Move away from the station to clear the end of the rail.");};if(!override_short){emit(3,"Move outboard");};};
if(m==49){emit(0,"Pass the end of the scaffold");action=36;if(!override_tip){emit(1,"Move along the station past the end of the rail, then head for the hatch.");};if(!override_short){emit(3,"Pass the rail end");};};
if(m==50){emit(0,"Level out to grip");action=37;if(!override_tip){emit(1,"Keep the handle in view while bringing your look closer to level. Let the suit settle.");};if(!override_short){emit(3,"Bring your look level");};};
if(m==51){emit(0,"Square up to the hatch");action=38;if(!override_tip){emit(1,"Keep facing the handle until the suit lines up with it.");};if(!override_short){emit(3,"Face the handle");};};
if(m==52){emit(0,"Vaulting over the rail");action=3;if(!override_tip){emit(1,"The suit is lining up to clear the rail. Select it again only to cancel and let go without a push.");};if(!override_short){emit(3,"Preparing forward vault");};};
if(m==53){emit(0,"Over the rail");action=39;if(!override_tip){emit(1,"Let the suit drift to the next lit rail. Grip that rail when it is in reach.");};if(!override_short){emit(3,"Drift to next rail");};};
if(m==54){emit(0,"Vault canceled");action=2;if(!override_tip){emit(1,"You let go without a push. Use the thrusters to move safely.");};if(!override_short){emit(3,"Use thrusters");};};
if(m==55){if(leg==0){emit(0,"Airlock rail secured");};if(leg==1){emit(0,"Scaffold rail secured");};if(leg==2){emit(0,"Cargo brace secured");};action=40;if(!override_tip){emit(1,"Select this same rail again to vault toward the next handhold. Push off takes you underneath instead.");};};
if(aim==0){action_text(action);}else{if(aim==1){emit(2,"Look right");};if(aim==2){emit(2,"Look left");};if(aim==3){emit(2,"Look up");};if(aim==4){emit(2,"Look down");};};
section_text(section);marker_text(marker);
if(intent==2&&!direction){if(m==0){if(section==1&&leg==0){first_rail_hint(1,coarse);}else{if(first!=0&&coarse!=0){emit(1,"Left: strafe / rise / fall. Right: forward / back. Drag to look.");}else{emit(1,"Drift to lit rail");};};};if(m==5){emit(1,"Look toward rail");};if(m==10){emit(1,"Drift right");};if(m==11){emit(1,"Drift right toward blue");};if(m==15){emit(1,"Look toward blue");};if(m==18){emit(1,"Close keepers");};if(m==19){emit(1,"Closing keepers");};if(m==20){emit(1,"Opening grip");};if(m==22){emit(1,"Drift to round hatch");};if(m==23){emit(1,"Look right to find hatch");};if(m==24){emit(1,"Look left to find hatch");};if(m==28){emit(1,"Look toward handle");};if(m==37){emit(1,"Observe the orbit with Coast ×120");};if(m==38){emit(1,"Counterthrust to return");};if(m==39){emit(1,"Thrust returns to 1×");};if(m==40){emit(1,"120 km interface · ×24");};if(m==41){emit(1,"Arm clearing");};if(m==42){emit(1,"Plasma heating · ×24");};if(m==43){emit(1,"Heating limit exceeded");};if(m==44){emit(1,"Pulse toward the hatch");};if(m==45){emit(1,"Pulse toward the console");};if(m==46){emit(1,"Thrust down");};if(m==47){emit(1,"Thrust forward");};if(m==48){emit(1,"Move outboard");};if(m==49){emit(1,"Pass the rail end");};if(m==50){emit(1,"Bring your look level");};if(m==51){emit(1,"Face the handle");};if(m==52){emit(1,"Preparing forward vault");};if(m==53){emit(1,"Drift to next rail");};if(m==54){emit(1,"Use thrusters");};};
if(intent==1||intent==2){
 if(direction||intent==1){
  if(vertical!=0){if(intent==1){if(vertical<0){emit(3,"Aim below drift");}else{emit(3,"Aim above drift");};}else{if(vertical<0){emit(3,"Aim down, then pulse");}else{emit(3,"Aim up, then pulse");};};}
  else{if(intent==1){emit(3,"Thrust ");}else{emit(3,"Pulse ");};
   if(along<0){emit(3,"back");};if(along>0){emit(3,"forward");};if(along!=0&&side!=0){emit(3," + ");};
   if(side<0){emit(3,"left");};if(side>0){emit(3,"right");};
  };
 };
 if(intent==1&&direction){if(vertical!=0){if(vertical<0){emit(1,"Aim below drift");}else{emit(1,"Aim above drift");};emit(1,", then thrust.");}else{emit(1,"Thrust ");if(along<0){emit(1,"back");};if(along>0){emit(1,"forward");};if(along!=0&&side!=0){emit(1," + ");};if(side<0){emit(1,"left");};if(side>0){emit(1,"right");};emit(1," to slow down.");};emit(1," Releasing thrust does not stop you.");};
 if(intent==2&&direction){if(vertical!=0){if(vertical<0){emit(1,"Aim down, then pulse");}else{emit(1,"Aim up, then pulse");};}else{emit(1,"Pulse ");if(along<0){emit(1,"back");};if(along>0){emit(1,"forward");};if(along!=0&&side!=0){emit(1," + ");};if(side<0){emit(1,"left");};if(side>0){emit(1,"right");};};};
 if(intent==2){emit(1,". Use a short pulse, then match speed.");};
};
if(intent==3){emit(1,"Propellant depleted. Existing drift continues.");emit(3,"Propellant depleted");};
if(kit==1){if(coarse!=0){emit(6,"Cargo in cradle · Tap “Take EVA kit” to refill.");}else{emit(6,"Cargo in cradle · K takes the EVA kit and refills.");};}
else{if((flags&4)!=0&&aim==0){



if(action==3&&equipment==1){if(coarse!=0){emit(6,"Tap the highlighted rail to let go.");}else{emit(6,"Press Space to let go.");};};if(action==3&&equipment==2){if(coarse!=0){emit(6,"Tap the highlighted metal of the rail to let go.");}else{emit(6,"Press Space to let go.");};};if(action==3&&equipment==3){if(coarse!=0){emit(6,"Tap the highlighted metal of the rail to let go.");}else{emit(6,"Press Space to let go.");};};if(action==3&&equipment==4){if(coarse!=0){emit(6,"Tap the highlighted cargo pin to let go.");}else{emit(6,"Press Space to let go.");};};if(action==3&&equipment==5){if(coarse!=0){emit(6,"Tap the highlighted console handle to let go.");}else{emit(6,"Press Space to let go.");};};if(action==3&&equipment==6){if(coarse!=0){emit(6,"Tap the highlighted hatch handle to let go.");}else{emit(6,"Press Space to let go.");};};
if(action==4&&equipment==1){if(coarse!=0){emit(6,"Tap the highlighted rail to grip it.");}else{emit(6,"Press Space to grip it.");};};if(action==4&&equipment==2){if(coarse!=0){emit(6,"Tap the highlighted metal of the rail to grip it.");}else{emit(6,"Press Space to grip it.");};};if(action==4&&equipment==3){if(coarse!=0){emit(6,"Tap the highlighted metal of the rail to grip it.");}else{emit(6,"Press Space to grip it.");};};if(action==4&&equipment==4){if(coarse!=0){emit(6,"Tap the highlighted cargo pin to grip it.");}else{emit(6,"Press Space to grip it.");};};if(action==4&&equipment==5){if(coarse!=0){emit(6,"Tap the highlighted console handle to grip it.");}else{emit(6,"Press Space to grip it.");};};if(action==4&&equipment==6){if(coarse!=0){emit(6,"Tap the highlighted hatch handle to grip it.");}else{emit(6,"Press Space to grip it.");};};


if(action==7&&equipment==1){if(coarse!=0){emit(6,"Tap the highlighted rail to seat it.");}else{emit(6,"Press Space to seat it.");};};if(action==7&&equipment==2){if(coarse!=0){emit(6,"Tap the highlighted metal of the rail to seat it.");}else{emit(6,"Press Space to seat it.");};};if(action==7&&equipment==3){if(coarse!=0){emit(6,"Tap the highlighted metal of the rail to seat it.");}else{emit(6,"Press Space to seat it.");};};if(action==7&&equipment==4){if(coarse!=0){emit(6,"Tap the highlighted cargo pin to seat it.");}else{emit(6,"Press Space to seat it.");};};if(action==7&&equipment==5){if(coarse!=0){emit(6,"Tap the highlighted console handle to seat it.");}else{emit(6,"Press Space to seat it.");};};if(action==7&&equipment==6){if(coarse!=0){emit(6,"Tap the highlighted hatch handle to seat it.");}else{emit(6,"Press Space to seat it.");};};

if(action==9&&equipment==1){if(coarse!=0){emit(6,"Tap the highlighted rail to release and drift to the console.");}else{emit(6,"Press Space to release and drift to the console.");};};if(action==9&&equipment==2){if(coarse!=0){emit(6,"Tap the highlighted metal of the rail to release and drift to the console.");}else{emit(6,"Press Space to release and drift to the console.");};};if(action==9&&equipment==3){if(coarse!=0){emit(6,"Tap the highlighted metal of the rail to release and drift to the console.");}else{emit(6,"Press Space to release and drift to the console.");};};if(action==9&&equipment==4){if(coarse!=0){emit(6,"Tap the highlighted cargo pin to release and drift to the console.");}else{emit(6,"Press Space to release and drift to the console.");};};if(action==9&&equipment==5){if(coarse!=0){emit(6,"Tap the highlighted console handle to release and drift to the console.");}else{emit(6,"Press Space to release and drift to the console.");};};if(action==9&&equipment==6){if(coarse!=0){emit(6,"Tap the highlighted hatch handle to release and drift to the console.");}else{emit(6,"Press Space to release and drift to the console.");};};



if(action==13&&equipment==1){if(coarse!=0){emit(6,"Tap the highlighted rail to grip it.");}else{emit(6,"Press Space to grip it.");};};if(action==13&&equipment==2){if(coarse!=0){emit(6,"Tap the highlighted metal of the rail to grip it.");}else{emit(6,"Press Space to grip it.");};};if(action==13&&equipment==3){if(coarse!=0){emit(6,"Tap the highlighted metal of the rail to grip it.");}else{emit(6,"Press Space to grip it.");};};if(action==13&&equipment==4){if(coarse!=0){emit(6,"Tap the highlighted cargo pin to grip it.");}else{emit(6,"Press Space to grip it.");};};if(action==13&&equipment==5){if(coarse!=0){emit(6,"Tap the highlighted console handle to grip it.");}else{emit(6,"Press Space to grip it.");};};if(action==13&&equipment==6){if(coarse!=0){emit(6,"Tap the highlighted hatch handle to grip it.");}else{emit(6,"Press Space to grip it.");};};


if(action==16&&equipment==1){if(coarse!=0){emit(6,"Tap the highlighted rail to lower the cargo.");}else{emit(6,"Press Space to lower the cargo.");};};if(action==16&&equipment==2){if(coarse!=0){emit(6,"Tap the highlighted metal of the rail to lower the cargo.");}else{emit(6,"Press Space to lower the cargo.");};};if(action==16&&equipment==3){if(coarse!=0){emit(6,"Tap the highlighted metal of the rail to lower the cargo.");}else{emit(6,"Press Space to lower the cargo.");};};if(action==16&&equipment==4){if(coarse!=0){emit(6,"Tap the highlighted cargo pin to lower the cargo.");}else{emit(6,"Press Space to lower the cargo.");};};if(action==16&&equipment==5){if(coarse!=0){emit(6,"Tap the highlighted console handle to lower the cargo.");}else{emit(6,"Press Space to lower the cargo.");};};if(action==16&&equipment==6){if(coarse!=0){emit(6,"Tap the highlighted hatch handle to lower the cargo.");}else{emit(6,"Press Space to lower the cargo.");};};

if(action==18&&equipment==1){if(coarse!=0){emit(6,"Tap the highlighted rail to transfer the load.");}else{emit(6,"Press Space to transfer the load.");};};if(action==18&&equipment==2){if(coarse!=0){emit(6,"Tap the highlighted metal of the rail to transfer the load.");}else{emit(6,"Press Space to transfer the load.");};};if(action==18&&equipment==3){if(coarse!=0){emit(6,"Tap the highlighted metal of the rail to transfer the load.");}else{emit(6,"Press Space to transfer the load.");};};if(action==18&&equipment==4){if(coarse!=0){emit(6,"Tap the highlighted cargo pin to transfer the load.");}else{emit(6,"Press Space to transfer the load.");};};if(action==18&&equipment==5){if(coarse!=0){emit(6,"Tap the highlighted console handle to transfer the load.");}else{emit(6,"Press Space to transfer the load.");};};if(action==18&&equipment==6){if(coarse!=0){emit(6,"Tap the highlighted hatch handle to transfer the load.");}else{emit(6,"Press Space to transfer the load.");};};


if(action==21&&equipment==1){if(coarse!=0){emit(6,"Tap the highlighted rail to release and return to the hatch.");}else{emit(6,"Press Space to release and return to the hatch.");};};if(action==21&&equipment==2){if(coarse!=0){emit(6,"Tap the highlighted metal of the rail to release and return to the hatch.");}else{emit(6,"Press Space to release and return to the hatch.");};};if(action==21&&equipment==3){if(coarse!=0){emit(6,"Tap the highlighted metal of the rail to release and return to the hatch.");}else{emit(6,"Press Space to release and return to the hatch.");};};if(action==21&&equipment==4){if(coarse!=0){emit(6,"Tap the highlighted cargo pin to release and return to the hatch.");}else{emit(6,"Press Space to release and return to the hatch.");};};if(action==21&&equipment==5){if(coarse!=0){emit(6,"Tap the highlighted console handle to release and return to the hatch.");}else{emit(6,"Press Space to release and return to the hatch.");};};if(action==21&&equipment==6){if(coarse!=0){emit(6,"Tap the highlighted hatch handle to release and return to the hatch.");}else{emit(6,"Press Space to release and return to the hatch.");};};


if(action==24&&equipment==1){if(coarse!=0){emit(6,"Tap the highlighted rail to grip it.");}else{emit(6,"Press Space to grip it.");};};if(action==24&&equipment==2){if(coarse!=0){emit(6,"Tap the highlighted metal of the rail to grip it.");}else{emit(6,"Press Space to grip it.");};};if(action==24&&equipment==3){if(coarse!=0){emit(6,"Tap the highlighted metal of the rail to grip it.");}else{emit(6,"Press Space to grip it.");};};if(action==24&&equipment==4){if(coarse!=0){emit(6,"Tap the highlighted cargo pin to grip it.");}else{emit(6,"Press Space to grip it.");};};if(action==24&&equipment==5){if(coarse!=0){emit(6,"Tap the highlighted console handle to grip it.");}else{emit(6,"Press Space to grip it.");};};if(action==24&&equipment==6){if(coarse!=0){emit(6,"Tap the highlighted hatch handle to grip it.");}else{emit(6,"Press Space to grip it.");};};

if(action==26&&equipment==1){if(coarse!=0){emit(6,"Tap the highlighted rail to lock the hatch.");}else{emit(6,"Press Space to lock the hatch.");};};if(action==26&&equipment==2){if(coarse!=0){emit(6,"Tap the highlighted metal of the rail to lock the hatch.");}else{emit(6,"Press Space to lock the hatch.");};};if(action==26&&equipment==3){if(coarse!=0){emit(6,"Tap the highlighted metal of the rail to lock the hatch.");}else{emit(6,"Press Space to lock the hatch.");};};if(action==26&&equipment==4){if(coarse!=0){emit(6,"Tap the highlighted cargo pin to lock the hatch.");}else{emit(6,"Press Space to lock the hatch.");};};if(action==26&&equipment==5){if(coarse!=0){emit(6,"Tap the highlighted console handle to lock the hatch.");}else{emit(6,"Press Space to lock the hatch.");};};if(action==26&&equipment==6){if(coarse!=0){emit(6,"Tap the highlighted hatch handle to lock the hatch.");}else{emit(6,"Press Space to lock the hatch.");};};













if(action==40&&equipment==1){if(coarse!=0){emit(6,"Tap the highlighted rail to vault forward.");}else{emit(6,"Press Space to vault forward.");};};if(action==40&&equipment==2){if(coarse!=0){emit(6,"Tap the highlighted metal of the rail to vault forward.");}else{emit(6,"Press Space to vault forward.");};};if(action==40&&equipment==3){if(coarse!=0){emit(6,"Tap the highlighted metal of the rail to vault forward.");}else{emit(6,"Press Space to vault forward.");};};if(action==40&&equipment==4){if(coarse!=0){emit(6,"Tap the highlighted cargo pin to vault forward.");}else{emit(6,"Press Space to vault forward.");};};if(action==40&&equipment==5){if(coarse!=0){emit(6,"Tap the highlighted console handle to vault forward.");}else{emit(6,"Press Space to vault forward.");};};if(action==40&&equipment==6){if(coarse!=0){emit(6,"Tap the highlighted hatch handle to vault forward.");}else{emit(6,"Press Space to vault forward.");};};
};};
if(lost==1){systems_copy("systems","SIGNAL LOST");}else{systems_copy("systems","SYSTEMS ONLINE");};
flags&255
};
i32(i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32) flight_visor_packet=fn(m,leg,section,marker,aim,vertical,along,side,flags,intent,first,coarse,equipment,kit,lost){
 visor_fields=true;
 i32 result=flight_packet(m,leg,section,marker,aim,vertical,along,side,flags,intent,first,coarse,equipment,kit,lost);
 visor_fields=false;
 result
};
f64 last_equipment=0.0;
bool last_active=false;
i32(f64,i32,f64,f64) flight_display=fn(equipment,active,status,lost){
 bool running=active!=0;
 bool changed=!(equipment==last_equipment)||running!=last_active;
 if(changed){last_equipment=equipment;last_active=running;};
 (if(changed){1}else{0})+(if(status==6.0){2}else{0})+(if(lost==1.0){4}else{0})
};
flight_engine=extern wasm "flight_hud_engine" {
 f64(i32) hud_record_value;
 f64(i32) flight_record_value;
 i32() kit_status;
 i32() hud_view;
};
flight_status=extern wasm "native_status_receipt" {unit(i32,i32,i32,i32,i32,f64,f64) publish;};
i32(i32) measure_int=fn(i){core.float_to_sint_trunc<i32>(flight_engine.hud_record_value(i))};
i32(i32) native_flags=fn(coarse){
 flight_visor_packet(measure_int(15),core.float_to_sint_trunc<i32>(flight_engine.flight_record_value(16)),
  measure_int(16),measure_int(17),measure_int(18),measure_int(19),measure_int(20),measure_int(21),measure_int(22),
  measure_int(6),measure_int(5),coarse,measure_int(8),flight_engine.kit_status(),measure_int(4))
};
i32(i32) native_display=fn(active){flight_display(flight_engine.hud_record_value(8),active,flight_engine.hud_record_value(7),flight_engine.hud_record_value(4))};
unit(i32,i32) flight_native_observe=fn(active,coarse){
 i32 flags=native_flags(coarse);
 i32 display=native_display(active);
 flight_status.publish(flags,display,display&1,(flags>>6)&1,(flags>>5)&1,flight_engine.hud_record_value(2),flight_engine.hud_record_value(1));
};
flight_hud_menu=extern wasm "flight_hud_menu" {
 i32(i32,i32,i32,i32,i32) flight_document_observed;
 i32(i32,i32,i32) secondary_document_packet;
 unit(i32,i32) telemetry_observed;
};
flight_hud_session=extern wasm "flight_hud_session" {unit(i32,i32) flight_coast_reconcile;};
flight_hud_mission=extern wasm "flight_hud_mission" {
 i32(i32,i32,i32,i32,i32,i32) mission_secondary_receipt;
 i32(i32,i32,i32,i32,i32,i32,i32) mission_hud_capture;
};
native_hud_effects=extern wasm "native_hud_effects" {unit(i32) receipt;};
unit() flight_telemetry_schema=fn{emit(0,"state,?speed,?altitude,?fuel,?capacity,?oxygen,other,#fuelRatio");};
i32(i32,i32,i32,i32,i32) flight_native_refresh=fn(active,playable,paused,suit,coarse){
 if(playable==0){-1}else{
  flight_engine.hud_view();
  i32 playing=if(paused==0){1}else{0};
  i32 flags=native_flags(coarse);
  i32 display=native_display(active);
  if((display&1)!=0){native_hud_effects.receipt(0);};
  flight_hud_menu.flight_document_observed(active,playing,suit,display,flags);
  flight_hud_menu.secondary_document_packet(flight_hud_mission.mission_secondary_receipt(0,active,playable,paused,0,0),
   flight_hud_mission.mission_hud_capture(5,0,0,0,0,0,0),active);
  flight_hud_session.flight_coast_reconcile(active,playing);
  flight_document_display(display,flags,flight_engine.hud_record_value(2),flight_engine.hud_record_value(1));
  native_hud_effects.receipt(1);
  flight_hud_menu.telemetry_observed(active,(flags>>5)&1);
  (flags>>6)&1
 }
};
%%end
