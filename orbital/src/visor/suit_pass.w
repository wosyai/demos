%%start
i32(i32,i32,i32,i32) mode=fn(third,transfer,stock,seat){
 if(third!=0){2}else{if(transfer==0&&stock!=0&&seat==0){1}else{0}}
};
i32(i32,i32,i32,i32) mesh=fn(pass_kind,first,flags,near_elements){
 if(pass_kind==1&&(flags/8%2)==1){1}else{
  if(pass_kind==0&&first==0){0}else{
   2+(flags/4%2)*4+(if(pass_kind==1){flags/16}else{0})*16+
     (if(pass_kind==0&&near_elements!=0){8}else{0})
  }
 }
};
i32(i32,i32) detail_range=fn(pass_kind,hand){(if(pass_kind==2){1}else{0})+(if(hand!=0){2}else{0})};
i32(i32,i32,i32,i32,i32,i32,i32) baked_span=fn(lane,third,len,near,close,start,count){
 if(start>=0){if(lane==0){count}else{start}}else{
  if(third!=0){if(lane==0){len-close}else{close}}else{if(lane==0){near}else{0}}
 }
};
i32(f64) show_plume=fn(strength){if(strength>0.03){1}else{0}};
%%end
