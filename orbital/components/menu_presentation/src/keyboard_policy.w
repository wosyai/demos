%%start
i32(i32) movement=fn(code){
 if(code>=1&&code<=8){code}
 else{if(code==9||code==10){code+2}else{0}}
};
i32(i32,i32,i32,i32,i32,i32,i32,i32) flight=fn(code,down,active,playing,modified,blocked,repeat,kit){
 i32 move=movement(code);
 if(down==0){if(move==0){0}else{move+32}}
 else{if(active==0||modified==1||blocked%2==1){0}
 else{if(playing==0){
  if(code==2){40}else{if(code==4){41}else{if(code==6){42}else{if(code==8){43}else{0}}}}
 }else{if(code==11){44}
 else{if(code==12||code==13){
  if(code==12&&kit==2&&blocked>=8){if(repeat==1){256}else{302}}
  else{if(blocked/2%2==1||(code==13&&blocked/4%2==1)){0}
  else{if(repeat==1){256}else{301}}}
 }else{if(move>0){256+move}else{0}}}}}}
};
i32(i32,i32,i32,i32,i32,i32) mission=fn(code,down,modified,blocked,repeat,active){
 if(down==0){if(code==14){2}else{0}}
 else{if(modified==1||blocked%2==1||repeat==1){0}
 else{if(code==14){1}
 else{if(code==15){3}
 else{if(code==16){4}
 else{if(code==17){5}
 else{if(code==18&&active==1&&blocked/2%2==0){6}else{0}}}}}}}
};
bool escape_down=false;
f64 lock_pause_until=0.0;
i32(i32,i32,i32,i32,i32,i32,i32,i32,f64) escape=fn(event,modified,repeat,playing,phase,active,dialog,panel,now){
 if(event==1||event==2){escape_down=false;0}
 else{if(event==3){
  if(active!=0&&playing!=0){lock_pause_until=now+250.0;2}else{0}
 }else{if(event==4){
  if(!escape_down&&now>=lock_pause_until){escape_down=true;259}else{256}
 }else{if(event!=0||modified!=0){0}else{
  if(playing==0){if(phase==1){257}else{0}}
  else{if(active==0&&dialog!=0&&panel>1&&repeat==0&&!escape_down){escape_down=true;260}
  else{if(active!=0){
   if(repeat==0&&!escape_down){escape_down=true;258}else{256}
  }else{if(dialog!=0&&(repeat!=0||escape_down||now<lock_pause_until)){256}else{0}}}}
 }}}}
};
%%end
