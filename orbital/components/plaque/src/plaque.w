%%start
std = namespace std "bootstrap.w";
browser = extern wasm "plaque_view" {
 unsafe unit(i32,*?u8,u32) copy;
 unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) profile;
 unit(f64,f64,f64,f64) rect;
 unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) projection;
};
unit(i32,std.utf8) text=fn(slot,value){unsafe {browser.copy(slot,value.data,core.int_trunc<u32>(value.length));};};
unit(i32) plaque_copy=fn(coarse){
 text(0,"is a systems programming language for agents. Its new approach to a simple but powerful integrated proof system, memory safety, and the right abstractions may be the future of software.");
 text(1,"Anyway, while we find out if it is, let’s prepare ourselves for the only job that will remain in the future:");
 text(2,"Maintaining data centers in space with our bare hands.");
 text(3,"Controls");text(4,"Back to Intro");text(5,"Start Mission");
 text(6,"Short burns. Thrust opposite your drift to brake.");
 text(7,"Wosy ↗");text(8,"Wosy on GitHub");text(9,"https://github.com/wosyai/lang");text(10,"Wosy");
 if(coarse!=0){
  text(11,"Left stick");text(12,"Strafe / rise / fall");
  text(13,"Right stick");text(14,"Forward / back");
  text(15,"Drag view");text(16,"Look");
  text(17,"Tap equipment");text(18,"Use");
  text(19,"Secondary button");text(20,"Push off or drop");
 }else{
  text(11,"A / D + ↑ / ↓");text(12,"Move");
  text(13,"Mouse / ← / →");text(14,"Look");
  text(15,"W / S");text(16,"Rise / fall");
  text(17,"Space / Q");text(18,"Use / push off or drop");
  text(19,"Esc");text(20,"Pause");
 };
};
struct copy Form {f64 width;f64 height;f64 world_w;f64 world_h;f64 x;f64 y;f64 z;}
struct copy Rect {f64 x;f64 y;f64 w;f64 h;}
struct copy Point {f64 x;f64 y;f64 z;}
struct copy Lens {f64 x;f64 y;f64 z;f64 cy;f64 sy;f64 cp;f64 sp;f64 rc;f64 rs;f64 ox;f64 oy;f64 left;f64 top;f64 width;f64 height;}
f64 plane_x=0.61;
f64 plane_z=0.7924;
Form(i32) form=fn(id){
 bool portrait=id!=0;
 f64 distance=if(id==0){0.8}else{if(id==1){0.9}else{0.82}};
 f64 size=if(id==2){1.12}else{1.0};
 f64 ex=if(portrait){-0.0416299}else{-0.0435808};
 f64 ey=if(portrait){0.0171946}else{0.0171357};
 f64 ez=if(portrait){0.2319288}else{0.2341222};
 f64 cy=if(portrait){0.64}else{0.65};
 {.width=if(portrait){720.0}else{1040.0};.height=if(portrait){820.0}else{600.0};
  .world_w=(if(portrait){1.05}else{1.88})*distance*size;.world_h=(if(portrait){1.36}else{1.06})*distance*size;
  .x=ex+(-1.09-ex)*distance;.y=ey+(cy-ey)*distance;.z=ez+(-1.1-ez)*distance;}
};
i32(f64,f64) plaque_layout=fn(width,height){if(width/height<1.12){if(width<360.0){2}else{1}}else{0}};
unit(i32) plaque_profile=fn(id){
 Form face=form(id);
 browser.profile(face.width,face.height,face.world_w,face.world_h,face.x,face.y,face.z,plane_x,plane_z,0.0317,0.0244);
};
Rect(i32,i32) action_rect=fn(id,kind){
 if(id==0){
  if(kind==0){{.x=58.0;.y=38.0;.w=260.0;.h=101.0;}}else{
  if(kind==1){{.x=62.0;.y=491.0;.w=379.0;.h=95.0;}}else{{.x=460.0;.y=491.0;.w=465.0;.h=95.0;}}}
 }else{
  if(kind==0){{.x=57.0;.y=33.0;.w=243.0;.h=98.0;}}else{
  if(kind==1){{.x=55.0;.y=696.0;.w=309.0;.h=112.0;}}else{{.x=374.0;.y=696.0;.w=297.0;.h=112.0;}}}
 }
};
unit(i32,i32) plaque_rect=fn(id,kind){Rect a=action_rect(id,kind);browser.rect(a.x,a.y,a.w,a.h);};
Point(Form,Lens,f64,f64) project=fn(face,camera,u,v){
 f64 x=face.x+(u-0.5)*face.world_w*plane_x-camera.x;
 f64 y=face.y+(0.5-v)*face.world_h-camera.y;
 f64 z=face.z-(u-0.5)*face.world_w*plane_z-camera.z;
 f64 qx=camera.cy*x+camera.sy*z;
 f64 qz=-camera.sy*x+camera.cy*z;
 f64 ay=camera.cp*y+camera.sp*qz;
 f64 az=-camera.sp*y+camera.cp*qz;
 if(az>-0.04){{.x=0.0;.y=0.0;.z=0.0;}}else{
 {.x=camera.left+camera.width*0.5*(1.0+(camera.rc*qx+camera.rs*ay)*camera.ox/-az);
  .y=camera.top+camera.height*0.5*(1.0+(-camera.rs*qx+camera.rc*ay)*camera.oy/az);.z=az;}
 }
};
bool(Point,Lens) in_bounds=fn(p,c){p.z<0.0&&p.x>=c.left+7.0&&p.x<=c.left+c.width-7.0&&p.y>=c.top+7.0&&p.y<=c.top+c.height-7.0};
f64(f64,f64) min=fn(a,b){if(a<b){a}else{b}};
f64(f64,f64) max=fn(a,b){if(a>b){a}else{b}};
i32(i32,i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) plaque_project=fn(id,kind,x,y,z,cy,sy,cp,sp,rc,rs,ox,oy,left,top,width,height){
 Form face=form(id);
 if((x-face.x)*plane_z+(z-face.z)*plane_x<=0.015){0}else{
 Lens camera={.x=x;.y=y;.z=z;.cy=cy;.sy=sy;.cp=cp;.sp=sp;.rc=rc;.rs=rs;.ox=ox;.oy=oy;.left=left;.top=top;.width=width;.height=height;};
 Rect action=action_rect(id,kind);
 f64 l=action.x/face.width;f64 t=action.y/face.height;
 f64 r=(action.x+action.w)/face.width;f64 b=(action.y+action.h)/face.height;
 Point a=project(face,camera,l,t);Point b1=project(face,camera,r,t);Point c=project(face,camera,r,b);Point d=project(face,camera,l,b);
 if(!in_bounds(a,camera)||!in_bounds(b1,camera)||!in_bounds(c,camera)||!in_bounds(d,camera)){0}else{
 f64 lx=min(min(a.x,b1.x),min(c.x,d.x));f64 ly=min(min(a.y,b1.y),min(c.y,d.y));
 f64 w=max(max(a.x,b1.x),max(c.x,d.x))-lx;f64 h=max(max(a.y,b1.y),max(c.y,d.y))-ly;
 if(w<24.0||h<16.0){0}else{
 browser.projection(lx,ly,w,h,(a.x-lx)/w*100.0,(a.y-ly)/h*100.0,(b1.x-lx)/w*100.0,(b1.y-ly)/h*100.0,
 (c.x-lx)/w*100.0,(c.y-ly)/h*100.0,(d.x-lx)/w*100.0,(d.y-ly)/h*100.0);1
 }}}
};
i32 page=0;
i32(i32,i32,i32,i32,i32) plaque_state=fn(command,active,phase,admitted,suppressed){
 if(command==0){page}else{
  if(command==1){
   if(active==0){0}else{if(phase==0){7}else{if(phase==1){0}else{1}}}
  }else{
   if(active==0||admitted==0||suppressed!=0){0}else{
    if(command==2&&phase!=1){1}else{
    if(command==3&&phase==0){2}else{
    if(command==4&&phase==0){page=1-page;3}else{0}}}
   }
  }
 }
};
i32(i32,i32,i32) plaque_clear=fn(left,center,right){if(center!=0&&(left!=0||right!=0)){1}else{0}};
i32(i32,i32,f64) plaque_reprobe=fn(compatible,clear,age){if(compatible==0||age>(if(clear!=0){675.0}else{170.0})){1}else{0}};
f64(f64) abs=fn(v){if(v<0.0){-v}else{v}};
i32(i32,i32,f64,f64,f64,f64) plaque_compatible=fn(same_mesh,gesture,dx,dy,dw,dh){
 f64 tolerance=if(gesture!=0){7.0}else{5.0};
 if(same_mesh!=0&&abs(dx)<=tolerance&&abs(dy)<=tolerance&&abs(dw)<=tolerance&&abs(dh)<=tolerance){1}else{0}
};
%%end
