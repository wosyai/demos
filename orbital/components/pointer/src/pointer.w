%%start
browser = extern wasm "pointer_view" {
 i32(i32,f64) camera;
 unit(f64,f64,i32) look;
 unit(i32,f64,f64,f64,f64,f64) stick;
};
i32 free_mode=0;
bool free_moved=false;
bool free_suppressed=false;
bool mouse_moved=false;
bool mouse_suppressed=false;
bool thumb_left=false;
bool thumb_right=false;
f64(f64,f64) min=fn(a,b){if(a<b){a}else{b}};
f64(f64,f64) max=fn(a,b){if(a>b){a}else{b}};
unit(i32,i32,f64,f64) pointer_look=fn(phase,source,dx,dy){
 f64 x=if(source==1){max(-50.0,min(dx,50.0))}else{dx};
 f64 y=if(source==1){max(-50.0,min(dy,50.0))}else{dy};
 if(phase==2){browser.look(x,y,0);}
 else{if(phase==0){browser.look(x*0.0033,-y*0.0033,2);};};
};
i32(i32,i32,i32,f64,f64,f64,f64) pointer_event=fn(event,kind,count,x,y,sx,sy){
 if(event==0){
  free_mode=0;free_moved=false;free_suppressed=false;
  mouse_moved=false;mouse_suppressed=false;thumb_left=false;thumb_right=false;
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
    if(free_moved){browser.look(x,y,1);1}else{0}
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
   mouse_moved=mouse_moved||sy>7.0;
   pointer_look(count,0,x,y);1
  }else{
   if(event==4&&!mouse_moved&&!mouse_suppressed&&sy<=7.0){1}else{0}
  }}
 }}}
};
i32(i32,i32,i32,i32,i32) pointer_allowed=fn(kind,active,playing,occupied,others){
 if(active==0||occupied!=0){0}else{
  if(kind==2){if(playing!=0){1}else{0}}
  else{if(others==0){1}else{0}}
 }
};
i32(i32,i32,f64,f64,f64,f64) pointer_thumb=fn(event,zone,width,raw_x,y,distance){
 if(event!=3){
  if(zone==0){thumb_left=false;}else{thumb_right=false;};
  0
 }else{
  f64 x=if(zone==0){raw_x}else{0.0};
  bool moved=if(zone==0){thumb_left}else{thumb_right};
  f64 span=if(zone==0){distance}else{max(y,-y)};
  if(moved||span>9.0){
   if(zone==0){thumb_left=true;}else{thumb_right=true;};
   f64 radius=max(32.0,min(width*0.105,48.0));
   f64 scale=min(1.0,radius/(if(span==0.0){1.0}else{span}));
   browser.stick(zone,width,x,y,x*scale*0.55,y*scale*0.55);
   1
  }else{0}
 }
};
i32(i32,i32) pointer_opener=fn(arrow,phase){
 if(phase!=0){0}else{
  if(arrow==1){browser.look(-0.052,0.0,2);1}else{
  if(arrow==2){browser.look(0.052,0.0,2);1}else{
  if(arrow==3){browser.look(0.0,0.052,2);1}else{
  if(arrow==4){browser.look(0.0,-0.052,2);1}else{0}
 }}}}
};
%%end
