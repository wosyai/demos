%%start
face_art = namespace orbital "presentation/face_layout.w";
i32(i32,i32) plaque_measure=fn(profile_id,key){face_art.measure(profile_id,key)};
std = namespace std "bootstrap.w";
browser = extern wasm "plaque_view" {
 unsafe unit(i32,*?u8,u32) copy;
 unsafe unit(i32,*?u8,u32) color;
 unsafe unit(i32,*?u8,u32,i32) node;
 unsafe unit(*?u8,u32) style;
 unit(f64) number;
 unit(i32) paint_color;
 unit(f64,f64,f64,f64,f64,f64,f64,f64,f64) surface;
 unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) profile;
 unit(f64,f64,f64,f64) rect;
 unsafe unit(*?u8,i32,i32,i32,i32,i32) draw_buffer;
 unit(f64,f64,f64,f64) projection;
 unsafe unit(i32,*?u8,i32) projection_text;
 unit(i32,f64,i32) projection_number;
 i32(i32) css_length;
 i32(i32,i32) css_unit;
 i32(i32) query_fact;
 f64() probe_now;
};
native_gl=extern wasm "native_webgl" {
 unit(i32,i32,f64,f64,f64,f64) execute;
 unit(i32,i32,i32,i32,i32,i32) attribute;
 unsafe unit(*?u8,i32,i32) define_uniform;
};
unit(i32,std.utf8) surface_location=fn(slot,name){
 unsafe{native_gl.define_uniform(name.data,core.int_trunc<i32>(name.length),slot);};
};
unit() plaque_surface_locations=fn{
 surface_location(0,"depthClip");surface_location(1,"art");surface_location(2,"sunDirection");
 surface_location(3,"linkFocus");surface_location(4,"linkBounds");
};
unit() plaque_surface_mesh=fn{
 native_gl.execute(9,0,0.0,0.0,0.0,0.0);
 native_gl.execute(24,1,34962.0,0.0,0.0,0.0);
 native_gl.execute(41,2,34962.0,35044.0,0.0,0.0);
 native_gl.attribute(0,3,5126,0,24,0);
 native_gl.attribute(1,3,5126,0,24,12);
 native_gl.execute(9,3,0.0,0.0,0.0,0.0);
};
unit(i32,std.utf8) text=fn(slot,value){unsafe {browser.copy(slot,value.data,core.int_trunc<u32>(value.length));};};
unit(i32,std.utf8) tint=fn(slot,value){unsafe {browser.color(slot,value.data,core.int_trunc<u32>(value.length));};};
unit() plaque_palette=fn{
 browser.surface(0.11,0.90,0.10,0.009,0.98,0.96,0.86,0.19,0.5);
 tint(0,"#101010");tint(1,"#f2f2eb");tint(2,"#f5d34a");tint(3,"#515151");tint(4,"#c9c8c0");
};
std.utf8[27] words=[
    "is a systems programming language for agents. Its new approach to a simple but powerful integrated proof system, memory safety, and the right abstractions may be the future of software.","Anyway, while we find out if it is, let’s prepare ourselves for the only job that will remain in the future:","Maintaining data centers in space with our bare hands.",
    "Controls","Back to Intro","Start Mission","Short burns. Thrust opposite your drift to brake.",
    "Wosy ↗","Wosy on GitHub","https://github.com/wosyai/lang","Wosy",
    "← / → + ↑ / ↓","Strafe / rise / fall","Mouse / A / D","Look","W / S",
    "Forward / back","Space / Q","Use / push off or drop","Esc","Pause",
    "Plaque Wosy Sans","Plaque Wosy Annotation","The Wosy chalkboard art did not finish loading.","link","start","controls"
];
std.utf8[10] touch_words=[
    "Left stick","Forward / back","Right stick","Strafe / rise / fall","Drag view",
    "Look","Tap equipment","Use","Secondary button","Push off or drop"
];
bool coarse_copy=false;
std.utf8(i32) plaque_word=fn(slot){
 if(coarse_copy&&slot>=11&&slot<=20){touch_words[core.int_extend<u64>(slot-11)]}
 else{words[core.int_extend<u64>(slot)]}
};
unit(i32) copy_words=fn(slot){
 if(slot<27){text(slot,plaque_word(slot));copy_words(slot+1);};
};
unit(i32) plaque_copy=fn(coarse){coarse_copy=coarse!=0;copy_words(0);};
struct copy Form {f64 width;f64 height;f64 world_w;f64 world_h;f64 x;f64 y;f64 z;}
struct copy Rect {f64 x;f64 y;f64 w;f64 h;}
struct copy UV {f64 l;f64 t;f64 r;f64 b;}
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
UV(Form,i32,i32) normalized_rect=fn(face,id,kind){
 Rect a=action_rect(id,kind);
 {.l=a.x/face.width;.t=a.y/face.height;.r=(a.x+a.w)/face.width;.b=(a.y+a.h)/face.height;}
};
Point(Form,f64,f64) point=fn(face,u,v){
 {.x=face.x+(u-0.5)*face.world_w*plane_x;.y=face.y+(0.5-v)*face.world_h;.z=face.z-(u-0.5)*face.world_w*plane_z;}
};
Point(Point) rear=fn(p){{.x=p.x-0.0317;.y=p.y;.z=p.z-0.0244;}};
Point(Point) lower_mount=fn(p){{.x=p.x;.y=p.y-0.053*2.0;.z=p.z;}};
struct PlaqueMesh { f32[] rows; u64 used; }
unit(*!PlaqueMesh,f64) mesh_lane=fn(mesh,value){
 (*mesh).rows[(*mesh).used]=core.float_trunc<f32>(value);
 (*mesh).used=(*mesh).used+1;
};
unit(*!PlaqueMesh,Point,f64,f64,f64) vertex=fn(mesh,p,u,v,role){
 mesh_lane(&!(*mesh),p.x);mesh_lane(&!(*mesh),p.y);mesh_lane(&!(*mesh),p.z);mesh_lane(&!(*mesh),u);mesh_lane(&!(*mesh),v);mesh_lane(&!(*mesh),role);
};
unit(*!PlaqueMesh,Point,Point,Point,Point,f64) quad=fn(mesh,a,b,c,d,role){
 vertex(&!(*mesh),a,0.0,0.0,role);vertex(&!(*mesh),b,1.0,0.0,role);vertex(&!(*mesh),c,1.0,1.0,role);
 vertex(&!(*mesh),a,0.0,0.0,role);vertex(&!(*mesh),c,1.0,1.0,role);vertex(&!(*mesh),d,0.0,1.0,role);
};
unit(*!PlaqueMesh,Form,f64) mount=fn(mesh,face,u){
 Point p=rear(point(face,u,0.51));
 Point a={.x=-1.618;.y=p.y+0.053;.z=p.z-0.047;};
 Point b={.x=p.x;.y=a.y;.z=a.z;};
 Point c={.x=p.x;.y=a.y;.z=p.z+0.047;};
 Point d={.x=a.x;.y=a.y;.z=c.z;};
 Point al=lower_mount(a);Point bl=lower_mount(b);Point cl=lower_mount(c);Point dl=lower_mount(d);
 quad(&!(*mesh),a,b,c,d,0.0);quad(&!(*mesh),dl,cl,bl,al,0.0);quad(&!(*mesh),a,al,bl,b,0.0);quad(&!(*mesh),c,cl,dl,d,0.0);
};
unit(*!PlaqueMesh,Form,UV,f64) probe=fn(mesh,face,uv,fraction){
 Point q=point(face,uv.l+(uv.r-uv.l)*fraction,uv.t+(uv.b-uv.t)*0.50);
 Point projected={.x=q.x+0.010*plane_z;.y=q.y;.z=q.z+0.010*plane_x;};
 vertex(&!(*mesh),projected,0.0,0.0,0.0);
};
unit(*!PlaqueMesh,Form,UV) probe_row=fn(mesh,face,uv){probe(&!(*mesh),face,uv,0.30);probe(&!(*mesh),face,uv,0.50);probe(&!(*mesh),face,uv,0.70);};
unit(i32) plaque_mesh=fn(id){
 Form face=form(id);
 i32 count=6*(6+2*4);
 i32 lanes=(count+9)*6;
 u64 extent=core.int_extend<u64>(lanes);
 f32[extent] rows;
 PlaqueMesh mesh={.rows=rows;.used=0;};
 Point a=point(face,0.0,0.0);Point b=point(face,1.0,0.0);Point c=point(face,1.0,1.0);Point d=point(face,0.0,1.0);
 Point ar=rear(a);Point br=rear(b);Point cr=rear(c);Point dr=rear(d);
 quad(&!mesh,a,b,c,d,1.0);quad(&!mesh,ar,br,b,a,0.0);quad(&!mesh,dr,d,c,cr,0.0);quad(&!mesh,b,br,cr,c,0.0);quad(&!mesh,ar,a,d,dr,0.0);quad(&!mesh,br,ar,dr,cr,0.0);
 mount(&!mesh,face,0.22);mount(&!mesh,face,0.78);
 probe_row(&!mesh,face,normalized_rect(face,id,0));probe_row(&!mesh,face,normalized_rect(face,id,1));probe_row(&!mesh,face,normalized_rect(face,id,2));
 if(mesh.used==extent){unsafe{browser.draw_buffer(core.pointer_cast<*?u8>(&?mesh.rows[0]),lanes,count,count,count+3,count+6);};};
};
unit(i32,i32,i32,f64,f64,f64,f64,f64,i32) plaque_surface_draw=fn(stage,id,focus,clip_scale,clip_offset,sx,sy,sz,count){
 native_gl.execute(2,0,clip_scale,clip_offset,0.0,0.0);
 if(stage==0){
  UV region=normalized_rect(form(id),id,plaque_focus_slot(focus));
  native_gl.execute(8,2,sx,sy,sz,0.0);
  native_gl.execute(6,3,if(focus!=0){1.0}else{0.0},0.0,0.0,0.0);
  native_gl.execute(7,4,region.l,region.t,region.r,region.b);
 };
 native_gl.execute(5,0,5.0,0.0,0.0,0.0);
 if(stage==0){
  native_gl.execute(1,1,5.0,0.0,0.0,0.0);
  native_gl.execute(9,1,0.0,0.0,0.0,0.0);
  native_gl.execute(13,0,4.0,0.0,core.sint_to_float<f64>(count),0.0);
 };
};
unit(i32,i32) plaque_uv=fn(id,kind){
 UV uv=normalized_rect(form(id),id,kind);
 browser.rect(uv.l,uv.t,uv.r,uv.b);
};
Point(Form,Lens,f64,f64) project=fn(face,camera,u,v){
 Point q=point(face,u,v);
 f64 x=q.x-camera.x;f64 y=q.y-camera.y;f64 z=q.z-camera.z;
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
unit(i32,std.utf8) projection_literal=fn(slot,literal){unsafe{browser.projection_text(slot,literal.data,core.int_trunc<i32>(literal.length));};};
unit(i32,f64) projection_length=fn(slot,value){
 browser.projection_number(slot,value,2);projection_literal(slot,"px");
};
unit(i32,f64,f64) projection_corner=fn(ordinal,x,y){
 if(ordinal>0){projection_literal(4,",");};
 browser.projection_number(4,x,3);projection_literal(4,"% ");
 browser.projection_number(4,y,3);projection_literal(4,"%");
};
i32(i32,i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) plaque_project=fn(id,kind,x,y,z,cy,sy,cp,sp,rc,rs,ox,oy,left,top,width,height){
 Form face=form(id);
 if((x-face.x)*plane_z+(z-face.z)*plane_x<=0.015){0}else{
 Lens camera={.x=x;.y=y;.z=z;.cy=cy;.sy=sy;.cp=cp;.sp=sp;.rc=rc;.rs=rs;.ox=ox;.oy=oy;.left=left;.top=top;.width=width;.height=height;};
 UV uv=normalized_rect(face,id,kind);
 f64 l=uv.l;f64 t=uv.t;f64 r=uv.r;f64 b=uv.b;
 Point a=project(face,camera,l,t);Point b1=project(face,camera,r,t);Point c=project(face,camera,r,b);Point d=project(face,camera,l,b);
 if(!in_bounds(a,camera)||!in_bounds(b1,camera)||!in_bounds(c,camera)||!in_bounds(d,camera)){0}else{
 f64 lx=min(min(a.x,b1.x),min(c.x,d.x));f64 ly=min(min(a.y,b1.y),min(c.y,d.y));
 f64 w=max(max(a.x,b1.x),max(c.x,d.x))-lx;f64 h=max(max(a.y,b1.y),max(c.y,d.y))-ly;
 if(w<24.0||h<16.0){0}else{
 browser.projection(lx,ly,w,h);
 projection_length(0,lx);projection_length(1,ly);projection_length(2,w);projection_length(3,h);
 projection_literal(4,"polygon(");
 projection_corner(0,(a.x-lx)/w*100.0,(a.y-ly)/h*100.0);
 projection_corner(1,(b1.x-lx)/w*100.0,(b1.y-ly)/h*100.0);
 projection_corner(2,(c.x-lx)/w*100.0,(c.y-ly)/h*100.0);
 projection_corner(3,(d.x-lx)/w*100.0,(d.y-ly)/h*100.0);
 projection_literal(4,")");
 1
 }}}
};
# OWNERSHIP: The DOM retains pointer and visibility handles; Wosy owns click admission after a drag or cancellation.
bool[3] denied=[false,false,false];
i32(i32,i32,i32,i32,i32,i32,f64,f64) plaque_pointer=fn(kind,event,primary,touches,hidden,guard,dx,dy){
    if(kind<0||kind>2){0}else{
        u64 k=core.int_extend<u64>(kind);
        if(event==0){
            denied[k]=primary==0||touches>0||(hidden==0&&guard==0);
            if(!denied[k]&&hidden==0){1}else{0}
        }else{if(event==1){
            if(dx*dx+dy*dy>64.0){denied[k]=true;2}else{0}
        }else{if(event==2){denied[k]=true;2}
        else{if(event==3){280}else{if(event==4){if(denied[k]){1}else{0}}else{denied[k]=false;0}}}}}
    }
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
# OWNERSHIP: Pointer alignment, face admission, and canceled pointer suppression govern plaque activation in one place.
i32(i32,i32,i32,i32,i32,i32,i32,i32) plaque_click=fn(kind,active,phase,hidden,has_press,aligned,face,detail){
 if(kind<0||kind>2){0}else{
  bool admitted=hidden==0&&(if(has_press!=0){aligned!=0}else{face!=0});
  i32 suppressed=if(detail>0){plaque_pointer(kind,4,0,0,0,0,0.0,0.0)}else{0};
  plaque_state(2+kind,active,phase,(if(admitted){1}else{0}),suppressed)
 }
};
i32(i32,i32,i32) plaque_clear=fn(left,center,right){if(center!=0&&(left!=0||right!=0)){1}else{0}};
i32(i32,i32,i32) plaque_page_recipe=fn(page_index,op,lane){
 if(op==0){if(lane==0){4000}else{8000}}else{if(op==1){if(page_index==0){lane}else{if(lane==0){3}else{6}}}
 else{if(op==2){if(page_index==0){3}else{4}}
 else{if(op==3){if(page_index==0){0}else{1}}
 else{if(op==4){150}else{if(op==5){11+2*lane}else{if(op==6){2}else{if(op==8){if(lane==0){2}else{1}}else{5}}}}}}}}
};
plaque_doc=extern wasm "native_document" {
 unsafe unit(i32,i32,*?u8,i32) stage_text;
 unsafe unit(i32,i32,*?u8,i32) present_text;
};
unit(i32,i32,std.utf8) plaque_stage=fn(field,op,value){
 unsafe{plaque_doc.stage_text(field,op,value.data,core.int_trunc<i32>(value.length));};
};
unit(i32,std.utf8) plaque_present=fn(field,node_id){
 unsafe{plaque_doc.present_text(field,0,node_id.data,core.int_trunc<i32>(node_id.length));};
};
unit(std.utf8) summary_join=fn(s){plaque_stage(0,1,s);};
unit(i32) summary_control_row=fn(word){
 if(word<=19){
  summary_join(" ");summary_join(plaque_word(word));summary_join(": ");summary_join(plaque_word(word+1));
  summary_control_row(word+2);
 };
};
unit(i32) plaque_document_copy=fn(initialize){
 if(page==0){
  plaque_stage(0,0,plaque_word(10));summary_join(" ");summary_join(plaque_word(0));
  summary_join(" ");summary_join(plaque_word(1));summary_join(" ");summary_join(plaque_word(2));
 }else{
  plaque_stage(0,0,plaque_word(3));summary_control_row(11);summary_join(" ");summary_join(plaque_word(6));
 };
 plaque_stage(1,0,plaque_word(plaque_page_recipe(page,2,0)));
 plaque_present(0,"wosy-plaque-summary");plaque_present(1,"wosy-controls-action");
 if(initialize!=0){
  plaque_stage(2,0,plaque_word(8));plaque_stage(3,0,plaque_word(5));
  plaque_present(2,"wosy-plaque-link");plaque_present(3,"wosy-start-action");
 };
};
i32(i32,i32) plaque_art_index=fn(layout,page_index){(if(layout==0){0}else{2})+page_index};
i32(i32,f64) plaque_pixels=fn(extent_kind,dimension){
 if(extent_kind==0){
  core.float_to_sint_trunc<i32>(if(dimension<1.0){1.0}else{dimension})
 }else{
  i32 whole_pixels=core.float_to_sint_trunc<i32>(dimension);
  if(core.sint_to_float<f64>(whole_pixels)<dimension){whole_pixels+1}else{whole_pixels}
 }
};
i32() plaque_art_count=fn{
 i32 pages=plaque_page_recipe(0,6,0);
 pages*pages
};
i32(i32,i32) plaque_art_variant=fn(index,lane){
 i32 pages=plaque_page_recipe(0,6,0);
 if(lane==0){index/pages}else{index%pages}
};
i32[4] texture_w=[0,0,0,0];
i32[4] texture_h=[0,0,0,0];
bool[4] texture_uploaded=[false,false,false,false];
i32 textures_ready=0;
bool texture_failed=false;
i32(i32,i32) plaque_upload_size=fn(slot,axis){
 if(slot<0||slot>=plaque_art_count()){0}else{
  u64 at=core.int_extend<u64>(slot);
  if(axis==0){texture_w[at]}else{texture_h[at]}
 }
};
i32(i32,i32,f64,f64) plaque_upload=fn(op,slot,w,h){
 if(op==4){texture_failed=true;0}else{
 if(texture_failed){0}else{
 if(op==3){if(textures_ready==plaque_art_count()){1}else{0}}else{
 if(slot<0||slot>=plaque_art_count()){0}else{
  u64 at=core.int_extend<u64>(slot);
  if(texture_uploaded[at]){0}else{
   if(op==0){1}else{
    if(op==1){
     if(plaque_art_admitted(w,h)==0){0}else{
      texture_w[at]=plaque_pixels(1,w);texture_h[at]=plaque_pixels(1,h);1
     }
    }else{if(op==2&&texture_w[at]>0&&texture_h[at]>0){
     texture_uploaded[at]=true;textures_ready=textures_ready+1;1
    }else{0}}
   }
  }
 }}}}
};
i32(f64,f64) plaque_art_admitted=fn(width,height){if(width<300.0||height<180.0){0}else{1}};
i32(i32,i32) plaque_binding=fn(op,fact){
 if(op==0){2}else{if(op==1){3}else{if(op==2){if(fact==0){600}else{400}}
 else{if(op==3){i32 plaque_page_count=plaque_page_recipe(0,6,0);i32 expected_art_count=plaque_page_count*plaque_page_count;if(fact==expected_art_count){1}else{0}}else{if(fact==0){1}else{0}}}}}
};
i32(i32,i32) plaque_native_resource=fn(mode,index){
 if(mode==0){2}else{if(mode==1){82+index}else{if(mode==2){81}else{if(mode==3){45+index}else{if(mode==4){21+index}else{23}}}}}
};
i32(i32,i32) plaque_native_layout=fn(mode,index){
 if(mode==0){3}else{if(mode==1){24+index}else{3}}
};
i32(i32,i32,i32) plaque_focus=fn(link_hot,start_hot,controls_hot){if(link_hot!=0){1}else{if(start_hot!=0){2}else{if(controls_hot!=0){3}else{0}}}};
i32(i32,i32) plaque_face_admitted=fn(clear,compatible){if(clear!=0&&compatible!=0){1}else{0}};
i32(i32,i32,f64) plaque_reprobe=fn(compatible,clear,age){if(compatible==0||age>(if(clear!=0){675.0}else{170.0})){1}else{0}};
f64(f64) abs=fn(v){if(v<0.0){-v}else{v}};
i32(i32,i32,f64,f64,f64,f64) plaque_compatible=fn(same_mesh,gesture,dx,dy,dw,dh){
 f64 tolerance=if(gesture!=0){7.0}else{5.0};
 if(same_mesh!=0&&abs(dx)<=tolerance&&abs(dy)<=tolerance&&abs(dw)<=tolerance&&abs(dh)<=tolerance){1}else{0}
};

unit(i32,std.utf8,i32) node=fn(parent,tag,word){unsafe{browser.node(parent,tag.data,core.int_trunc<u32>(tag.length),word);};};
unit(std.utf8) css=fn(value){unsafe{browser.style(value.data,core.int_trunc<u32>(value.length));};};
unit(f64) n=fn(value){browser.number(value);};
unit(f64,f64,f64) pin=fn(x,y,w){
 css("position:absolute;left:");n(x);css("px;top:");n(y);css("px;width:");n(w);css("px;margin:0;");
};
unit(i32,i32) metric=fn(id,key){n(core.sint_to_float<f64>(plaque_measure(id,key)));};
unit(i32,i32) font=fn(id,key){css("font-size:");metric(id,key);css("px;");};
unit(i32) ink=fn(slot){css("color:");browser.paint_color(slot);css(";");};
unit(i32) last_ink=fn(slot){css("color:");browser.paint_color(slot);};
unit(i32,i32,i32,i32,i32) action_node=fn(id,kind,word,slot,key){
 Rect box=action_rect(id,kind);
 if(kind==0){node(0,"h1",word);}else{node(0,"span",word);};
 pin(box.x,box.y,box.w);css("height:");n(box.h);css("px;");
 if(kind==0){css("display:flex;align-items:center;");font(id,key);css("letter-spacing:-.07em;line-height:1;");}
 else{css("display:grid;place-items:center;");font(id,key);css("letter-spacing:-.046em;");};
 ink(slot);css("text-decoration:underline;text-decoration-thickness:2px;text-underline-offset:9px");
};
unit(i32,i32,i32) control_rows=fn(id,lane,row){
 if(lane<5){
  node(3,"div",-1);css("display:grid;grid-template-columns:");metric(id,12);css("% minmax(0,1fr);gap:12px;min-height:");metric(id,13);css("px;align-items:baseline;font-size:");metric(id,14);css("px");
  node(row,"span",11+2*lane);last_ink(2);node(row,"span",12+2*lane);last_ink(1);
  control_rows(id,lane+1,row+3);
 };
};
unit(i32,i32) plaque_art=fn(id,pg){
 Form face=form(id);f64 side=core.sint_to_float<f64>(plaque_measure(id,5));
 node(-1,"div",-1);css("width:");n(face.width);css("px;height:");n(face.height);
 css("px;box-sizing:border-box;position:relative;background:");browser.paint_color(0);css(";");ink(1);
 css("border:0;font:600 36px/1.12 \"Plaque Wosy Sans\",sans-serif;pointer-events:none;background-image:radial-gradient(ellipse at 27% 45%,#24242455,transparent 67%),radial-gradient(ellipse at 76% 14%,#24242482,transparent 74%);box-shadow:inset 0 0 0 12px #454545,inset 0 0 0 15px #7775,inset 0 0 64px #0008;");
 node(0,"img",-1);pin(core.sint_to_float<f64>(plaque_measure(id,0)),core.sint_to_float<f64>(plaque_measure(id,1)),core.sint_to_float<f64>(plaque_measure(id,2)));css("height:");metric(id,3);css("px;object-fit:contain");
 action_node(id,0,7,2,4);
 node(0,"div",-1);pin(side,core.sint_to_float<f64>(plaque_page_recipe(pg,4,0)),face.width-side*2.0);
 css("display:flex;flex-direction:column;gap:");metric(id,6);css("px;letter-spacing:-.017em");
 if(pg==0){
  node(3,"p",0);css("margin:0;");font(id,7);css("line-height:1.11;text-wrap:balance;");last_ink(1);
  node(3,"p",1);css("margin:0;");font(id,8);css("line-height:1.12;text-wrap:balance;");last_ink(4);
  node(3,"p",2);css("margin:0;max-width:");metric(id,9);css("px;");font(id,10);css("line-height:1.05;text-wrap:balance;");ink(2);css("letter-spacing:-.028em");
 }else{
  node(3,"h2",3);font(id,11);css("margin:0 0 7px;");ink(1);css("letter-spacing:-.04em");
  control_rows(id,0,5);
  node(3,"p",6);css("margin:6px 0 0;");font(id,15);last_ink(4);
 };
 Rect start=action_rect(id,1);
 node(0,"div",-1);pin(side,start.y,face.width-side*2.0);css("height:2px;background:repeating-linear-gradient(90deg,");browser.paint_color(3);css(" 0 24px,#343434 24px 29px)");
 action_node(id,1,plaque_page_recipe(pg,7,0),plaque_page_recipe(pg,8,0),16);
 action_node(id,2,plaque_page_recipe(pg,2,0),plaque_page_recipe(pg,8,1),16);
};
struct PlaqueStyle { i32[] storage; i64 count; }
PlaqueStyle link_style={.storage=[];.count=0;};
PlaqueStyle mission_style={.storage=[];.count=0;};
PlaqueStyle controls_style={.storage=[];.count=0;};
*PlaqueStyle(i32) plaque_style_state=fn(kind){
 if(kind==0){&link_style}else{if(kind==1){&mission_style}else{&controls_style}}
};
unit(i32,PlaqueStyle) plaque_style_install=fn(kind,row){
 if(kind==0){link_style=row;}else{if(kind==1){mission_style=row;}else{controls_style=row;};};
};
i64(i32) plaque_style_size=fn(slot){
 if(slot>=5){0}else{1+core.int_extend<i64>(browser.css_length(slot))+plaque_style_size(slot+1)}
};
i32(*PlaqueStyle,i64) plaque_style_read=fn(bytes,at){(*bytes).storage[core.bitcast<u64>(at)]};
unit(*!PlaqueStyle,i64,i32) plaque_style_write=fn(bytes,at,unit_value){(*bytes).storage[core.bitcast<u64>(at)]=unit_value;};
bool(*PlaqueStyle,i64,i32,i32,i32) plaque_style_same_units=fn(bytes,base,slot,i,unit_count){
 if(i>=unit_count){true}else{
  plaque_style_read(bytes,base+core.int_extend<i64>(i))==browser.css_unit(slot,i)
   &&plaque_style_same_units(bytes,base,slot,i+1,unit_count)
 }
};
bool(*PlaqueStyle,i64,i32) plaque_style_same=fn(bytes,base,slot){
 if(slot>=5){true}else{
  i32 unit_count=browser.css_length(slot);
  plaque_style_read(bytes,base)==unit_count&&plaque_style_same_units(bytes,base+1,slot,0,unit_count)
   &&plaque_style_same(bytes,base+1+core.int_extend<i64>(unit_count),slot+1)
 }
};
unit(*!PlaqueStyle,i64,i32,i32,i32) plaque_style_copy_units=fn(bytes,base,slot,i,unit_count){
 if(i<unit_count){
  plaque_style_write(&!(*bytes),base+core.int_extend<i64>(i),browser.css_unit(slot,i));
  plaque_style_copy_units(&!(*bytes),base,slot,i+1,unit_count);
 };
};
unit(*!PlaqueStyle,i64,i32) plaque_style_copy=fn(bytes,base,slot){
 if(slot<5){
  i32 unit_count=browser.css_length(slot);plaque_style_write(&!(*bytes),base,unit_count);
  plaque_style_copy_units(&!(*bytes),base+1,slot,0,unit_count);
  plaque_style_copy(&!(*bytes),base+1+core.int_extend<i64>(unit_count),slot+1);
 };
};
i32(i32,i32,i32) plaque_style_observe=fn(op,kind,native_same){
 if(kind<0||kind>2){-1}else{
  i64 extent=plaque_style_size(0);
  if(op==0){
   *PlaqueStyle previous=plaque_style_state(kind);
   if(native_same!=0&&(*previous).count==extent&&extent>0&&plaque_style_same(previous,0,0)){0}else{1}
  }else{if(extent<5||extent>1073741823){-1}else{
   u64 capacity=core.int_extend<u64>(core.int_trunc<u32>(extent));
   i32[capacity] storage;
   PlaqueStyle row={.storage=storage;.count=extent;};
   plaque_style_copy(&!row,0,0);
   plaque_style_install(kind,row);
   1
  }}
 }
};
i32(i32,i32) plaque_projection_effect=fn(held,projected){
 if(held!=0){0}else{if(projected!=0){2}else{1}}
};
i32(i32) plaque_focus_slot=fn(focus){if(focus>0){focus-1}else{0}};
struct copy PlaqueProbe {
 i32 mesh; bool placed; f64 x; f64 y; f64 w; f64 h; f64 near_clip; f64 far_clip;
}
PlaqueProbe probe_blank={.mesh=0;.placed=false;.x=0.0;.y=0.0;.w=0.0;.h=0.0;.near_clip=0.0;.far_clip=0.0;};
PlaqueProbe[3] probe_current=[probe_blank,probe_blank,probe_blank];
PlaqueProbe[3] probe_requested=[probe_blank,probe_blank,probe_blank];
PlaqueProbe[3] probe_sampled=[probe_blank,probe_blank,probe_blank];
f64[3] probe_time=[0.0,0.0,0.0];
bool[3] probe_pending=[false,false,false];
bool[3] probe_open=[false,false,false];
bool[3] probe_held=[false,false,false];
bool[3] probe_visible=[false,false,false];
i32(i32,i32,i32) plaque_focused=fn(link,mission,controls){
 plaque_focus(if(probe_visible[0]){link}else{0},if(probe_visible[1]){mission}else{0},if(probe_visible[2]){controls}else{0})
};
bool(PlaqueProbe,PlaqueProbe,i32) probe_matches=fn(a,b,gesture){
 a.placed&&b.placed&&plaque_compatible((if(a.mesh==b.mesh&&a.near_clip==b.near_clip&&a.far_clip==b.far_clip){1}else{0}),
  gesture,a.x-b.x,a.y-b.y,a.w-b.w,a.h-b.h)!=0
};
i32(i32,i32,i32,i32,f64,f64,f64,f64,f64,f64,f64) plaque_probe=fn(op,kind,mesh,fact,x,y,w,h,near_clip,far_clip,now){
 if(kind<0||kind>2){0}else{
  u64 lane=core.int_extend<u64>(kind);
  PlaqueProbe sent={.mesh=mesh;.placed=fact!=0;.x=x;.y=y;.w=w;.h=h;.near_clip=near_clip;.far_clip=far_clip;};
  if(op==0){probe_current[lane]=sent;0}
  else{if(op==1){probe_requested[lane]=probe_current[lane];probe_pending[lane]=true;0}
  else{if(op==2){
   probe_sampled[lane]=probe_requested[lane];probe_open[lane]=fact!=0;probe_time[lane]=now;probe_pending[lane]=false;0
  }else{if(op==3){if(probe_pending[lane]){1}else{0}}
  else{if(op==4){
   if(probe_current[lane].placed&&!probe_pending[lane]){
    plaque_reprobe((if(probe_matches(probe_sampled[lane],probe_current[lane],0)){1}else{0}),
     (if(probe_open[lane]){1}else{0}),now-probe_time[lane])
   }else{0}
  }else{if(op==5){if(probe_open[lane]&&probe_matches(probe_sampled[lane],probe_current[lane],0)){1}else{0}}
  else{if(op==6){if(probe_matches(sent,probe_current[lane],1)){1}else{0}}
  else{if(op==7){probe_current[lane]=probe_blank;probe_sampled[lane]=probe_blank;0}
  else{if(op==8){probe_held[lane]=fact!=0;0}
  else{if(op==9){
   i32 effect=plaque_projection_effect((if(probe_held[lane]){1}else{0}),fact);
   if(effect!=0){probe_visible[lane]=effect==2;};effect
  }else{if(op==10){if(probe_visible[lane]){1}else{0}}
  else{if(op==11){if(fact==0){1}else{0}}
  else{0}}}}}}}}}}}}
 }
};
i32() plaque_probe_needed=fn{
 if(plaque_probe(4,0,0,0,0.0,0.0,0.0,0.0,0.0,0.0,browser.probe_now())!=0||
    plaque_probe(4,1,0,0,0.0,0.0,0.0,0.0,0.0,0.0,browser.probe_now())!=0||
    plaque_probe(4,2,0,0,0.0,0.0,0.0,0.0,0.0,0.0,browser.probe_now())!=0){1}else{0}
};
i32() plaque_query_ready=fn{if(browser.query_fact(0)!=0&&browser.query_fact(1)!=0&&browser.query_fact(2)!=0){1}else{0}};
bool[3] plaque_press=[false,false,false];
bool[3] plaque_press_touch=[false,false,false];
i32[3] plaque_press_native=[0,0,0];
f64[3] plaque_press_x=[0.0,0.0,0.0];
f64[3] plaque_press_y=[0.0,0.0,0.0];
PlaqueProbe[3] plaque_press_view=[probe_blank,probe_blank,probe_blank];
i32(i32,i32,i32,i32,i32,i32,i32,i32,i32,f64,f64) plaque_dispatch=fn(op,kind,native,primary,touches,touch,active,phase,detail,x,y){
 if(kind<0||kind>2){0}else{
  u64 lane=core.int_extend<u64>(kind);
  i32 hidden=if(probe_visible[lane]){0}else{1};
  bool owns=plaque_press[lane]&&plaque_press_native[lane]==native;
  if(op==0){
   bool face=probe_open[lane]&&probe_matches(probe_sampled[lane],probe_current[lane],0);
   i32 result=plaque_pointer(kind,0,primary,touches,hidden,(if(face){1}else{0}),0.0,0.0);
   if(result!=0){
    plaque_press[lane]=true;plaque_press_native[lane]=native;plaque_press_touch[lane]=touch!=0;
    plaque_press_x[lane]=x;plaque_press_y[lane]=y;plaque_press_view[lane]=probe_current[lane];probe_held[lane]=true;
   };result
  }else{if(op==1){
   if(owns){plaque_pointer(kind,1,0,0,0,0,x-plaque_press_x[lane],y-plaque_press_y[lane])}else{0}
  }else{if(op==2||op==3){
   if(owns){plaque_pointer(kind,op,0,0,0,0,0.0,0.0)}else{0}
  }else{if(op==4){
   bool has_press=plaque_press[lane];
   bool face=probe_open[lane]&&probe_matches(probe_sampled[lane],probe_current[lane],0);
   bool aligned=has_press&&probe_matches(plaque_press_view[lane],probe_current[lane],1);
   bool use_touch=if(has_press){plaque_press_touch[lane]}else{touch!=0};
   plaque_click(kind,active,phase,hidden,(if(has_press){1}else{0}),(if(aligned){1}else{0}),(if(face){1}else{0}),detail)
    |(if(use_touch){16}else{0})
  }else{if(op==5){plaque_press[lane]=false;probe_held[lane]=false;0}
  else{plaque_pointer(kind,5,0,0,0,0,0.0,0.0)}}}}}
 }
};
plaque_events=extern wasm "native_document" {
 unit(i32) timer_cancel;
 unit(i32,i32) timer_start;
 unit(i32) event_effect;
};
plaque_native=extern wasm "native_receipt" {unit(i32,i32) receive;};
unit(i32) plaque_end_hold=fn(slot){
 plaque_events.timer_cancel(slot);
 plaque_dispatch(5,slot,0,0,0,0,0,0,0,0.0,0.0);
};
unit(i32) plaque_native_timer=fn(slot){plaque_end_hold(slot);};
unit(i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,f64,f64) plaque_native_route=fn(op,slot,failed,native,primary,touches,touch,active,phase,detail,x,y){
 if(op==7){plaque_native.receive(0,0);}else{if(slot>=0&&slot<=2){
  if(op==0){
   if(failed==0){
    plaque_end_hold(slot);
    plaque_dispatch(0,slot,native,primary,touches,touch,active,phase,detail,x,y);
   };
  };
  if(op==1||op==2){
   if(plaque_dispatch(op,slot,native,primary,touches,touch,active,phase,detail,x,y)==2){plaque_end_hold(slot);};
  };
  if(op==3){
   i32 delay=plaque_dispatch(3,slot,native,primary,touches,touch,active,phase,detail,x,y);
   if(delay>0){plaque_events.timer_start(slot,delay);};
  };
  if(op==4){
   if(failed!=0){
    plaque_events.event_effect(1);
    plaque_end_hold(slot);
   }else{
    i32 receipt=plaque_dispatch(4,slot,native,primary,touches,touch,active,phase,detail,x,y);
    i32 action=receipt&15;
    if(action==0){plaque_events.event_effect(1);};
    if(action==2){plaque_native.receive(1,receipt);};
    if(action==3){plaque_native.receive(2,receipt);};
    plaque_end_hold(slot);
    plaque_dispatch(6,slot,0,0,touches,0,active,phase,0,0.0,0.0);
   };
  };
 };};
};
%%end
