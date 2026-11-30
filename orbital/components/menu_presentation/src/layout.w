%%start
out = extern wasm "menu_layout_view" { unit(i32,f64,f64,f64,f64) rect; };
f64(f64,f64) min=fn(a,b){if(a<b){a}else{b}};
f64(f64,f64) max=fn(a,b){if(a>b){a}else{b}};

i32(f64,f64,i32,f64,f64,f64,f64,i32,i32) visor=fn(w,h,coarse,sl,sr,st,sb,leave,slot){
 if(w<260.0||h<250.0){0}else{
  bool portrait=w<650.0; bool low=h<480.0;
  f64 left=max(sl+9.0,10.0); f64 right=max(sr+9.0,10.0);
  f64 top=max(st+54.0,if(low){53.0}else{72.0});
  f64 capacity=w-left-right; bool side=low&&w>=440.0; bool tiny=h<350.0&&w<440.0;
  f64 rw=min(if(side){capacity*0.54}else{if(portrait){capacity*0.88}else{387.0}},capacity);
  f64 rh=if(tiny){84.0}else{if(low){108.0}else{113.0}};
  f64 sw=min(if(side){capacity*0.40}else{if(portrait){capacity*0.69}else{241.0}},capacity);
  f64 sh=if(tiny){48.0}else{54.0};
  f64 route_y=if(leave!=0&&portrait){max(top,h*0.26)}else{top};
  f64 stat_x=if(slot==1){left}else{w-right-sw};
  f64 stat_y=if(slot==1){route_y+rh+8.0}else{
   if(side){top+8.0}else{if(coarse!=0||portrait){max(top+rh+7.0,h-max(148.0,sb+125.0)-sh)}else{top+8.0}}
  };
  out.rect(0,left,route_y,rw,rh);
  out.rect(1,stat_x,stat_y,sw,sh);
  out.rect(2,min(255.0,capacity*0.82),37.0,if(portrait){1.0}else{0.0},if(low){1.0}else{0.0});
  1
 }
};

unit(i32,i32,f64,f64,f64,f64,f64) rows=fn(i,count,x,y,w,h,gap){
 if(i<count){
  out.rect(i+2,x+17.0,y+94.0+core.sint_to_float<f64>(i)*(h+gap),max(1.0,w-34.0),h);
  rows(i+1,count,x,y,w,h,gap);
 };
};
unit(f64,f64,f64,f64,f64,f64,i32) interface=fn(w,h,l,r,t,b,count){
 bool narrow=w<480.0;
 f64 margin=if(narrow){14.0}else{22.0};
 f64 panel_w=max(1.0,min(445.0,w-l-r-margin*2.0));
 f64 menu_w=if(narrow){99.0}else{125.0};
 out.rect(0,w-r-margin-menu_w,t+12.0,menu_w,37.0);
 bool compact=h-t-b<440.0;
 f64 gap=if(compact){4.0}else{7.0};
 f64 n=core.sint_to_float<f64>(count);
 f64 row_h=if(count>0){max(1.0,min(if(compact){42.0}else{47.0},(h-t-b-94.0-(n-1.0)*gap-24.0)/n))}else{0.0};
 f64 panel_h=94.0+n*(row_h+gap)+14.0-gap;
 f64 x=l+(w-l-r-panel_w)/2.0;
 f64 y=t+max(4.0,(h-t-b-panel_h)/2.0);
 out.rect(1,x,y,panel_w,panel_h);
 rows(0,count,x,y,panel_w,row_h,gap);
};
%%end
