%%start
s=namespace orbital "spatial.w";
de=namespace orbital "debris.w";
ambient=namespace orbital "ambient_field.w";
m=namespace orbital "presentation.w";
struct copy Prop {s.B body;f64 r;i32 mesh;f64 mass;f64 group;}
s.V zero={.x=0.0;.y=0.0;.z=0.0;};
s.V ex={.x=1.0;.y=0.0;.z=0.0;};
s.V ey={.x=0.0;.y=1.0;.z=0.0;};
s.B blank_body={.p=zero;.u=zero;.w=zero;.x=ex;.y=ey;.im=0.0;.ii=0.0;};
Prop blank={.body=blank_body;.r=0.0;.mesh=0;.mass=0.0;.group=0.0;};
Prop[13] rows=[blank,blank,blank,blank,blank,blank,blank,blank,blank,blank,blank,blank,blank];
i32 grip=-1;
i32 grip_hands=0;
s.V second_anchor=zero;
f64 release_time=0.0;
f64 release_amplitude=1.0;
i32 pending_grip=-1;
f64 approach_time=0.0;
s.V release_left=zero;s.V release_right=zero;
s.V release_left_normal=zero;s.V release_right_normal=zero;
s.V anchor={.x=0.0;.y=0.0;.z=0.0;};
Prop(Prop,s.B) replace=fn(a,b){{.body=b;.r=a.r;.mesh=a.mesh;.mass=a.mass;.group=a.group;}};
i32[4] events=[0,0,0,0];f64 contact_strength=0.0;
unit(i32) emit=fn(id){u64 k=core.int_extend<u64>(id);events[0]=events[0]+1;events[k]=events[k]+1;};
i32(i32) event=fn(id){if(id>=0&&id<4){events[core.int_extend<u64>(id)]}else{0}};
unit(i32) wipe=fn(i){if(i<13){rows[core.int_extend<u64>(i)]=blank;wipe(i+1);};};
unit() reset=fn(){wipe(0);grip=-1;grip_hands=0;release_time=0.0;pending_grip=-1;approach_time=0.0;};
unit(i32,i32,s.V,s.V,s.V,s.V,s.V,f64,f64,f64) seed=fn(i,mesh,p,u,w,x,y,r,mass,group){
 if(i>=0&&i<13&&mass>0.0&&r>0.0){
 s.B b={.p=p;.u=u;.w=w;.x=x;.y=y;.im=1.0/mass;.ii=2.5/(mass*r*r);};
 Prop newrow={.body=b;.r=r;.mesh=mesh;.mass=mass;.group=group;};rows[core.int_extend<u64>(i)]=newrow;};
};
unit(i32,f64) seed_row=fn(i,t){if(i<12){
 s.V p=s.v(ambient.value(i,1,t),ambient.value(i,2,t),ambient.value(i,3,t));
 s.V x=s.v(ambient.value(i,4,t),ambient.value(i,5,t),ambient.value(i,6,t));
 s.V y=s.v(ambient.value(i,7,t),ambient.value(i,8,t),ambient.value(i,9,t));
 s.V u=s.v(ambient.value(i,11,t),ambient.value(i,12,t),ambient.value(i,13,t));
 s.V w=s.add(s.scale(ey,0.27+0.075*core.sint_to_float<f64>(i%3)),s.scale(x,0.04+0.013*core.sint_to_float<f64>(i/3)));
 seed(i,core.float_to_sint_trunc<i32>(ambient.value(i,0,t)),p,u,w,x,y,ambient.value(i,10,t),ambient.value(i,14,t),ambient.value(i,15,t));
 seed_row(i+1,t);};};
unit(f64) seed_ambient=fn(t){seed_row(0,t);};
unit(s.V,s.V,f64,f64) seed_apple=fn(p,u,r,angle){seed(12,8,p,u,s.scale(ey,1.7),s.v(m.cos(ambient.cycle(angle)),0.0,-m.sin(ambient.cycle(angle))),ey,r,0.18,0.0);};
f64() strength=fn(){contact_strength};
f64(s.V,i32) axis=fn(p,i){if(i==0){p.x}else{if(i==1){p.y}else{p.z}}};
f64(i32,i32) value=fn(i,k){if(i<0||i>=13||k<0||k>16){0.0}else{
 Prop a=rows[core.int_extend<u64>(i)];
 if(a.r<=0.0){0.0}else{if(k==0){core.sint_to_float<f64>(a.mesh)}else{if(k<4){axis(a.body.p,k-1)}else{
 if(k<7){axis(a.body.x,k-4)}else{if(k<10){axis(a.body.y,k-7)}else{if(k==10){a.r}else{if(k<14){axis(a.body.u,k-11)}else{
 if(k==14){a.mass}else{if(k==15){a.group}else{8001.0+core.sint_to_float<f64>(i)}}}}}}}}}
}};
s.V(Prop,s.V) surface=fn(a,hand){if(a.mesh==8){
 s.V v=s.sub(hand,a.body.p);f64 d=s.root(s.dot(v,v));if(d<=a.r){hand}else{s.add(a.body.p,s.scale(v,a.r/d))}
 }else{de.contact_surface(a.body,a.mesh,a.r,hand)}};
struct copy Hands {s.V left_shoulder;s.V right_shoulder;s.V left_aim;s.V right_aim;}
struct copy Grip {i32 count;s.V left;s.V right;}
Grip no_grip={.count=0;.left=zero;.right=zero;};
f64(s.V) magnitude=fn(v){s.root(s.dot(v,v))};
s.V(s.B,s.V) local=fn(body,v){
 s.V w=s.sub(v,body.p);s.v(s.dot(w,body.x),s.dot(w,body.y),s.dot(w,s.cross(body.x,body.y)))
};
s.V(Prop,i32) hand_point=fn(p,side){if(side==0){s.add(p.body.p,s.offset(p.body,anchor))}else{s.add(p.body.p,s.offset(p.body,second_anchor))}};
s.V(Prop,Hands,f64) apple_cradle_anchor=fn(apple,arms,side){
 s.V lateral=s.unit_v(s.sub(arms.right_shoulder,arms.left_shoulder));
 s.V forward=s.sub(s.add(arms.right_aim,arms.left_aim),s.add(arms.right_shoulder,arms.left_shoulder));
 s.V upward=s.unit_v(s.cross(lateral,forward));
 s.V cradle_normal=s.unit_v(s.add(s.scale(lateral,side*0.68),s.scale(upward,-0.73)));
 s.add(apple.body.p,s.scale(cradle_normal,apple.r))
};
Grip(i32,s.B,Hands) candidate=fn(i,suit,h){
 if(i<0||i>=13||grip>=0){no_grip}else{
  Prop p=rows[core.int_extend<u64>(i)];bool heavy=p.mass>=12.0;
  if(p.r<=0.0){no_grip}else{
   s.V l=if(p.mesh==8){apple_cradle_anchor(p,h,-1.0)}else{surface(p,s.add(suit.p,h.left_aim))};
   s.V r=if(p.mesh==8){apple_cradle_anchor(p,h,1.0)}else{surface(p,s.add(suit.p,h.right_aim))};
   f64 ld=magnitude(s.sub(l,s.add(suit.p,h.left_shoulder)));f64 rd=magnitude(s.sub(r,s.add(suit.p,h.right_shoulder)));
   f64 rv=magnitude(s.sub(s.point_speed(p.body,s.sub(r,p.body.p)),suit.u));
   f64 lv=magnitude(s.sub(s.point_speed(p.body,s.sub(l,p.body.p)),suit.u));
   if(heavy){
    if(ld<=0.49&&rd<=0.49&&lv<=0.72&&rv<=0.72&&magnitude(s.sub(l,r))>=0.10){
     {.count=2;.left=l;.right=r;}
    }else{no_grip}
   }else{if(rd<=0.49&&rv<=1.20){ {.count=1;.left=zero;.right=r;} }
     else{if(ld<=0.49&&lv<=1.20){ {.count=3;.left=l;.right=zero;} }else{no_grip}}}
  }
 }
};
f64(f64) grip_ease=fn(t){t*t*(3.0-2.0*t)};
i32() acquire_target=fn{pending_grip};
unit(Prop,s.V,s.V) capture_hands=fn(pose,left,right){
 release_left=left;release_right=right;
 release_left_normal=s.unit_v(s.sub(left,pose.body.p));
 release_right_normal=s.unit_v(s.sub(right,pose.body.p));
};
unit(i32,Grip) begin_grip=fn(i,q){
 Prop a=rows[core.int_extend<u64>(i)];anchor=local(a.body,q.left);second_anchor=local(a.body,q.right);
 grip=i;grip_hands=q.count;release_time=0.0;pending_grip=-1;approach_time=0.0;emit(2);
};
bool(i32,Grip) take=fn(i,q){if(i>=0&&i<13&&grip<0&&pending_grip<0&&q.count>0){
 if(q.count==2){
  pending_grip=i;approach_time=0.0;release_time=0.0;capture_hands(rows[core.int_extend<u64>(i)],q.left,q.right);
 }else{begin_grip(i,q);};
 true
}else{false}};
bool() cancel_acquire=fn{
 if(pending_grip<0){false}else{
  release_amplitude=grip_ease(m.clamp(approach_time/0.25,0.0,1.0));
  release_time=0.28;pending_grip=-1;approach_time=0.0;true
 }
};
unit(Grip,f64) advance_acquire=fn(q,dt){
 if(pending_grip>=0&&dt>0.0){
  if(q.count!=2){cancel_acquire();}
  else{
   i32 target=pending_grip;
   approach_time=approach_time+dt;
   if(approach_time>=0.25){begin_grip(target,q);}
   else{capture_hands(rows[core.int_extend<u64>(target)],q.left,q.right);};
  };
 };
};
bool() drop=fn(){
 if(pending_grip>=0){cancel_acquire()}else{
  bool ok=grip>=0;
  if(ok&&grip_hands==2){
   Prop departing=rows[core.int_extend<u64>(grip)];
   capture_hands(departing,hand_point(departing,0),hand_point(departing,1));
   release_amplitude=1.0;release_time=0.28;
  };
  grip=-1;grip_hands=0;if(ok){emit(3);};ok
 }
};
i32() held=fn(){grip};
f64(i32,i32) grip_sample=fn(side,lane){
 bool active=grip>=0&&((side==0&&grip_hands!=1)||(side==1&&grip_hands!=3));
 if(side<0||side>1){0.0}else{if(!active){
  if((release_time<=0.0&&pending_grip<0)||lane<8||lane>15){0.0}else{
   if(lane==15){if(pending_grip>=0){1.0}else{0.0}}
   else{if(lane==8){if(pending_grip>=0){grip_ease(m.clamp(approach_time/0.25,0.0,1.0))}
                      else{release_amplitude*grip_ease(release_time/0.28)}}
   else{if(lane<=11){axis(if(side==0){release_left}else{release_right},lane-9)}
        else{axis(if(side==0){release_left_normal}else{release_right_normal},lane-12)}}}
  }
 }else{
  Prop p=rows[core.int_extend<u64>(grip)];s.V q=hand_point(p,side);
  if(lane==0){1.0}else{if(lane<=3&&lane>0){axis(q,lane-1)}else{if(lane>=4&&lane<=6){axis(s.unit_v(s.sub(q,p.body.p)),lane-4)}else{if(lane==7){if(p.mesh==8){0.08}else{0.96}}else{0.0}}}}
 }}
};
s.B(s.B,s.V,i32,f64) pull=fn(a,hand,side,dt){
 u64 k=core.int_extend<u64>(grip);Prop b=rows[k];
 s.V r=s.offset(b.body,if(side==0){anchor}else{second_anchor});
 s.V gap=s.sub(s.add(a.p,hand),s.add(b.body.p,r));s.V rel=s.sub(s.point_speed(a,hand),s.point_speed(b.body,r));
 s.V w=s.add(s.scale(gap,85.0),s.scale(rel,15.0));f64 mag=magnitude(w);
 s.V n=s.unit_v(w);s.V ax=s.cross(hand,n);s.V bx=s.cross(r,n);
 f64 den=a.im+b.body.im+a.ii*s.dot(ax,ax)+b.body.ii*s.dot(bx,bx);
 f64 limited=if(mag>46.0){46.0}else{mag};
 s.V j=s.scale(n,if(den>0.0){dt*limited/den}else{0.0});
 rows[k]=replace(b,s.apply(b.body,j,r));s.apply(a,s.scale(j,-1.0),hand)
};
unit(s.B) lock_grip_twist=fn(suit){
 if(grip_hands==1||grip_hands==3){
   u64 k=core.int_extend<u64>(grip);Prop p=rows[k];s.B b=p.body;
   rows[k]=replace(p,{.p=b.p;.u=b.u;.w=suit.w;.x=b.x;.y=b.y;.im=b.im;.ii=b.ii;});
 };
};
s.B(s.B,Hands,f64) tow=fn(a,h,dt){if(grip<0){a}else{
 Prop b=rows[core.int_extend<u64>(grip)];
 bool left=grip_hands!=1;bool right=grip_hands!=3;
 if((left&&magnitude(s.sub(hand_point(b,0),s.add(a.p,h.left_shoulder)))>0.62)
  ||(right&&magnitude(s.sub(hand_point(b,1),s.add(a.p,h.right_shoulder)))>0.62)){
  drop();a
 }else{
  s.B p=if(left){pull(a,h.left_aim,0,dt)}else{a};
  s.B result=if(right){pull(p,h.right_aim,1,dt)}else{p};
  lock_grip_twist(result);
  result
 }
}};
struct copy Box {s.V lo;s.V hi;bool live;}
Box empty_box={.lo=zero;.hi=zero;.live=false;};
Box[54] fixtures=[empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box,empty_box];
Box[3] bounds=[empty_box,empty_box,empty_box];
f64(f64,f64) low=fn(a,b){if(a<b){a}else{b}};
f64(f64,f64) high=fn(a,b){if(a>b){a}else{b}};
s.V(s.V,s.V) minvec=fn(a,b){s.v(low(a.x,b.x),low(a.y,b.y),low(a.z,b.z))};
s.V(s.V,s.V) maxvec=fn(a,b){s.v(high(a.x,b.x),high(a.y,b.y),high(a.z,b.z))};
unit(i32,i32,s.V,s.V) set_hull=fn(node,index,center,half){
 if(node>=1&&node<=3&&index>=0&&index<18){
 u64 n=core.int_extend<u64>(node-1);u64 j=core.int_extend<u64>(index);
 Box box={.lo=s.sub(center,half);.hi=s.add(center,half);.live=half.x>0.0&&half.y>0.0&&half.z>0.0;};
 fixtures[n*18+j]=box;
 if(box.live){Box old=bounds[n];Box merged={.lo=minvec(box.lo,old.lo);.hi=maxvec(box.hi,old.hi);.live=true;};bounds[n]=if(old.live){merged}else{box};};};};
struct copy Event {i32 a;i32 b;f64 t;s.V n;}
struct copy Span {f64 enter;f64 leave;f64 normal;}
Span(f64,f64,f64,f64,f64) slab=fn(o,u,left,right,dt){
 if(u==0.0){if(o<left||o>right){{.enter=dt+1.0;.leave= -1.0;.normal=0.0;}}else{{.enter= -1.0;.leave=dt;.normal=0.0;}}}
 else{f64 l=(left-o)/u;f64 h=(right-o)/u;{.enter=low(l,h);.leave=high(l,h);.normal=if(u>0.0){-1.0}else{1.0};}}};
# OWNERSHIP: Picking a slab-sided prop uses the same oriented body dimensions as
# OWNERSHIP: its hands, not the broad collision sphere around its visual silhouette.
f64(i32,s.V,s.V,f64) ray_distance=fn(i,eye,ray,limit){
 if(i<0||i>=13){limit}else{
  Prop p=rows[core.int_extend<u64>(i)];
  if(p.r<=0.0){limit}else{if(p.mesh==8){
   s.V delta=s.sub(p.body.p,eye);
   f64 along=s.dot(delta,ray);
   f64 disc=along*along-s.dot(delta,delta)+p.r*p.r;
   if(along>0.0&&disc>=0.0){f64 t=along-s.root(disc);if(t>=0.0&&t<limit){t}else{limit}}else{limit}
  }else{
   s.V q=local(p.body,eye);
   s.V toward=s.v(s.dot(ray,p.body.x),s.dot(ray,p.body.y),s.dot(ray,s.cross(p.body.x,p.body.y)));
   s.V half=s.scale(de.debris_half(p.mesh),p.r);
   Span x=slab(q.x,toward.x,-half.x,half.x,limit);
   Span y=slab(q.y,toward.y,-half.y,half.y,limit);
   Span z=slab(q.z,toward.z,-half.z,half.z,limit);
   f64 enter=high(x.enter,high(y.enter,z.enter));
   f64 leave=low(x.leave,low(y.leave,z.leave));
   f64 t=if(enter>=0.0){enter}else{leave};
   if(enter<=leave&&t>=0.0&&t<limit){t}else{limit}
  }}
 }
};
bool(Prop,Box,f64) nearby=fn(p,b,dt){s.V end=s.add(p.body.p,s.scale(p.body.u,dt));s.V l=minvec(p.body.p,end);s.V h=maxvec(p.body.p,end);
 b.live&&l.x-p.r<=b.hi.x&&h.x+p.r>=b.lo.x&&l.y-p.r<=b.hi.y&&h.y+p.r>=b.lo.y&&l.z-p.r<=b.hi.z&&h.z+p.r>=b.lo.z};
Event(Prop,Box,i32,Event) hit_box=fn(p,b,i,best){
 if(!nearby(p,b,best.t)){best}else{
 Span x=slab(p.body.p.x,p.body.u.x,b.lo.x-p.r,b.hi.x+p.r,best.t);
 Span y=slab(p.body.p.y,p.body.u.y,b.lo.y-p.r,b.hi.y+p.r,best.t);
 Span z=slab(p.body.p.z,p.body.u.z,b.lo.z-p.r,b.hi.z+p.r,best.t);
 f64 t=high(x.enter,high(y.enter,z.enter));
 s.V n=if(t==x.enter){s.v(x.normal,0.0,0.0)}else{if(t==y.enter){s.v(0.0,y.normal,0.0)}else{s.v(0.0,0.0,z.normal)}};
 Event e={.a= -2;.b=i;.t=t;.n=n;};if(t>=0.0&&t<best.t&&t<=low(x.leave,low(y.leave,z.leave))){e}else{best}
 }};
Event(Prop,i32,u64,i32,Event) scan_boxes=fn(p,i,n,j,best){if(j>=18){best}else{
 Box b=fixtures[n*18+core.int_extend<u64>(j)];scan_boxes(p,i,n,j+1,if(b.live){hit_box(p,b,i,best)}else{best})}};
Event(Prop,i32,i32,Event) scan_nodes=fn(p,i,n,best){if(n>=3){best}else{
 u64 k=core.int_extend<u64>(n);Box q=bounds[k];Event e=if(q.live&&nearby(p,q,best.t)){scan_boxes(p,i,k,0,best)}else{best};
 scan_nodes(p,i,n+1,e)}};
Event(i32,Event) walls=fn(i,best){if(i>=13){best}else{Prop p=rows[core.int_extend<u64>(i)];walls(i+1,if(p.r>0.0){scan_nodes(p,i,0,best)}else{best})}};
Event(s.B,f64,i32,i32,Event) search=fn(suit,r,i,j,best){
 if(i>=12){best}else{if(j>=13){search(suit,r,i+1,i+2,best)}else{
 Prop b=rows[core.int_extend<u64>(j)];Prop a=if(i<0){blank}else{rows[core.int_extend<u64>(i)]};
 s.B aa=if(i<0){suit}else{a.body};f64 ar=if(i<0){r}else{a.r};
 s.V delta=s.sub(aa.p,b.body.p);s.V rel=s.sub(aa.u,b.body.u);
 f64 hit=if(ar>0.0&&b.r>0.0&&(i>=0||j!=grip)){s.sphere_toi(delta,rel,ar+b.r)}else{1.0};
 Event impact_try={.a=i;.b=j;.t=hit;.n=zero;};Event found=if(hit<best.t){impact_try}else{best};search(suit,r,i,j+1,found)
 }}};
unit(i32,f64) drift=fn(i,t){if(i<13){u64 k=core.int_extend<u64>(i);Prop b=rows[k];if(b.r>0.0){rows[k]=replace(b,s.advance(b.body,t));};drift(i+1,t);};};
s.B(s.B,f64,f64) sweep=fn(suit,r,dt){
 Event initial={.a=-1;.b=-1;.t=dt;.n=zero;};Event e=walls(0,search(suit,r,-1,0,initial));
 drift(0,e.t);s.B a=s.advance(suit,e.t);
 if(e.b<0){a}else{if(e.a== -2){
 u64 j=core.int_extend<u64>(e.b);Prop p=rows[j];
 s.V n=s.scale(e.n,-1.0);s.Collision c=s.solve(p.body,blank_body,n,s.scale(n,p.r),zero,e.t);
 if(c.severity>0.0){emit(1);contact_strength=c.severity;};rows[j]=replace(p,c.a);sweep(a,r,dt-e.t)
 }else{
 u64 k=core.int_extend<u64>(e.b);Prop b=rows[k];Prop other=if(e.a<0){blank}else{rows[core.int_extend<u64>(e.a)]};
 s.B aa=if(e.a<0){a}else{other.body};s.V dp=s.sub(b.body.p,aa.p);s.V n=s.unit_v(dp);
 s.Collision c=s.solve(aa,b.body,n,s.scale(n,if(e.a<0){r}else{other.r}),s.scale(n,-b.r),e.t);
 if(c.severity>0.0){emit(1);contact_strength=c.severity;};rows[k]=replace(b,c.b);if(e.a<0){a=c.a;}else{rows[core.int_extend<u64>(e.a)]=replace(other,c.a);};
 sweep(a,r,dt-e.t)
 }}};
s.B(s.B,f64,Hands,f64) step=fn(suit,r,hand,dt){
 if(dt<=0.0){suit}else{f64 h=if(dt>0.01){0.01}else{dt};release_time=m.clamp(release_time-h,0.0,0.28);s.B a=sweep(tow(suit,hand,h),r,h);
 if(dt>h){step(a,r,hand,dt-h)}else{a}}};
%%end
