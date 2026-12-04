%%start
rig=namespace orbital "avatar_kinematics.w";
math=namespace orbital "presentation.w";
out=extern wasm "apollo_arm_view" {
 unsafe unit(*?u8,i32) wire;
 unit(f64,f64,f64) vector;
 unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) matrix;
};
struct copy M {rig.Vec x;rig.Vec y;rig.Vec z;rig.Vec at;}
M(rig.Vec,rig.Vec,rig.Vec,rig.Vec) packet=fn(x,y,z,at){M m={.x=x;.y=y;.z=z;.at=at;};m};
f64[16] blank=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
f64[16][4] input=[blank,blank,blank,blank];
unit() arm_wire=fn{unsafe{out.wire(core.pointer_cast<*?u8>(&?input[0][0]),64);};};
rig.Vec(i32,i32) v=fn(group,idx){
 u64 g=core.int_extend<u64>(group);u64 i=core.int_extend<u64>(idx);
 rig.v(input[g][i],input[g][i+1],input[g][i+2])
};
M(i32) load=fn(group){packet(v(group,0),v(group,4),v(group,8),v(group,12))};
rig.Vec zero=rig.v(0.0,0.0,0.0);
rig.Vec ex=rig.v(1.0,0.0,0.0);
rig.Vec ey=rig.v(0.0,1.0,0.0);
rig.Vec(M,rig.Vec) linear=fn(m,p){rig.add(rig.add(rig.mul(m.x,p.x),rig.mul(m.y,p.y)),rig.mul(m.z,p.z))};
rig.Vec(M,rig.Vec) transform=fn(m,p){rig.add(linear(m,p),m.at)};
M(M,M) prod=fn(a,b){packet(linear(a,b.x),linear(a,b.y),linear(a,b.z),transform(a,b.at))};
M(rig.Vec,f64) rotation=fn(q,w){
 f64 x=q.x;f64 y=q.y;f64 z=q.z;
 packet(rig.v(1.0-2.0*(y*y+z*z),2.0*(x*y+z*w),2.0*(x*z-y*w)),
  rig.v(2.0*(x*y-z*w),1.0-2.0*(x*x+z*z),2.0*(y*z+x*w)),
  rig.v(2.0*(x*z+y*w),2.0*(y*z-x*w),1.0-2.0*(x*x+y*y)),zero)
};
M(rig.Vec,f64) turn=fn(axis,theta){rotation(rig.mul(rig.normalized(axis),math.sin(theta*0.5)),math.cos(theta*0.5))};
M(M,M) pre_rotate=fn(m,r){
 M result=prod(r,m);
 packet(result.x,result.y,result.z,m.at)
};
M(M,rig.Vec,rig.Vec) align=fn(m,from,to){
 rig.Vec a=rig.normalized(from);rig.Vec b=rig.normalized(to);
 f64 d=math.clamp(rig.dot(a,b),-1.0,1.0);
 if(d>0.9999999){m}else{
  rig.Vec axis=rig.cross(a,b);
  if(rig.length(axis)<0.0000001){axis=rig.cross(a,if(math.abs(a.y)>0.85){ex}else{ey});};
  f64 sin=math.root_scaled((1.0-d)*0.5,1.0);f64 cos=math.root_scaled((1.0+d)*0.5,1.0);
  pre_rotate(m,rotation(rig.mul(rig.normalized(axis),sin),cos))
 }
};
unit(M) emit=fn(m){out.matrix(m.x.x,m.x.y,m.x.z,m.y.x,m.y.y,m.y.z,m.z.x,m.z.y,m.z.z,m.at.x,m.at.y,m.at.z);};
unit(rig.Vec) emit_vec=fn(p){out.vector(p.x,p.y,p.z);};
rig.Vec(rig.Vec,rig.Vec) tangent=fn(a,n){rig.normalized(rig.sub(a,rig.mul(n,rig.dot(a,n))))};
M(rig.Vec,rig.Vec,rig.Vec,rig.Vec) aim_basis=fn(origin,target,up,right){
 rig.Vec z=rig.normalized(rig.sub(target,origin));
 rig.Vec guide=if(math.abs(rig.dot(up,z))>0.92){right}else{up};
 rig.Vec x=rig.normalized(rig.cross(guide,z));
 packet(x,rig.cross(z,x),z,origin)
};
M(M,M,f64) mount_basis=fn(m,target,weight){
 rig.Vec x=rig.normalized(rig.mix(m.x,target.x,weight));
 rig.Vec y=tangent(rig.mix(m.y,target.y,weight),x);
 packet(x,y,rig.cross(x,y),m.at)
};
M(M,rig.Vec,rig.Vec,f64,f64) collar_basis=fn(m,a,target,lift,weight){
 rig.Vec d=rig.sub(a,m.at);
 rig.Vec offset=rig.mix(d,rig.sub(rig.add(a,rig.mul(rig.normalized(rig.sub(target,a)),lift)),m.at),weight);
 align(m,d,offset)
};
M(rig.Vec,rig.Vec,rig.Vec,rig.Vec,f64,bool) palm_basis=fn(at,hand,up,right,weight,rail){
 M open=aim_basis(at,rig.add(at,hand),up,right);
 if(rail){
  rig.Vec x=tangent(rig.mix(open.x,rig.v(-1.0,0.0,0.0),weight),hand);
  packet(x,rig.cross(hand,x),hand,at)
 }else{open}
};
rig.Vec(rig.Vec,rig.Vec,f64,bool,f64) extend_shoulder=fn(a,target,weight,rail,stage){
 rig.Vec delta=rig.sub(target,a);f64 deficit=rig.length(delta)-0.496;
 if(weight>0.0&&deficit>0.0){
  f64 limit=if(rail&&stage>=5.0){0.242}else{if(rail&&stage>=1.0){0.182}else{0.17}};
  f64 amount=math.clamp(deficit,0.0,limit)*math.clamp(weight*2.1,0.0,1.0);
  rig.add(a,rig.mul(rig.normalized(delta),amount))
 }else{a}
};
rig.Vec(M,M,rig.Vec) spread_direction=fn(rest,rotated,spread){
 rig.Vec coords=rig.v(rig.dot(rig.normalized(rest.x),spread),rig.dot(rig.normalized(rest.y),spread),rig.dot(rig.normalized(rest.z),spread));
 rig.sub(transform(rotated,coords),rotated.at)
};
M(i32,rig.Vec,rig.Axes) placed_body=fn(kind,eye,axes){
 if(kind==0){
  rig.Vec origin=rig.sub(eye,rig.add(rig.mul(axes.up,1.623),rig.mul(axes.forward,-0.095)));
  packet(axes.forward,axes.up,axes.right,origin)
 }else{packet(axes.right,axes.up,rig.mul(axes.forward,-1.0),eye)}
};
rig.Vec(rig.Vec,rig.Vec,bool) control_rest=fn(at,direction,stock){
 rig.sub(at,rig.mul(direction,if(stock){0.061}else{0.064}))
};
rig.Vec(rig.Axes,f64,bool) elbow_pole=fn(axes,side,stock){
 rig.add(rig.mul(axes.right,side*(if(stock){0.51}else{0.46})),rig.mul(axes.up,-1.0))
};
unit(i32,f64,f64,f64) arm_matrix=fn(kind,p,q,r){
 M m=if(kind==3||kind==7){packet(zero,zero,zero,zero)}else{load(0)};
 if(kind==0){emit(align(m,v(1,0),v(2,0)));}
 else{if(kind==1){emit(pre_rotate(m,turn(v(1,0),p)));}
 else{if(kind==2){emit(prod(m,turn(v(1,0),p+q+r)));}
 else{if(kind==3){
  rig.Vec origin=v(0,0);rig.Vec z=rig.normalized(rig.sub(v(1,0),origin));
  rig.Vec up=v(2,0);rig.Vec guide=if(math.abs(rig.dot(up,z))>0.92){v(3,0)}else{up};
  rig.Vec x=rig.normalized(rig.cross(guide,z));
  emit(packet(x,rig.cross(z,x),z,origin));
 }else{if(kind==4){
  M target=load(1);
  rig.Vec x=rig.normalized(rig.mix(m.x,target.x,p));
  rig.Vec y=tangent(rig.mix(m.y,target.y,p),x);
  emit(packet(x,y,rig.cross(x,y),m.at));
 }else{if(kind==5){emit(prod(m,load(1)));}
 else{if(kind==6){
  rig.Vec a=v(1,0);rig.Vec target=v(2,0);rig.Vec d=rig.sub(a,m.at);
  rig.Vec offset=rig.mix(d,rig.sub(rig.add(a,rig.mul(rig.normalized(rig.sub(target,a)),p)),m.at),q);
  emit(align(m,d,offset));
 }else{
  rig.Vec hand=v(1,0);rig.Vec z=rig.normalized(rig.sub(rig.add(v(0,0),hand),v(0,0)));
  rig.Vec up=v(2,0);rig.Vec guide=if(math.abs(rig.dot(up,z))>0.92){v(3,0)}else{up};
  rig.Vec open=rig.normalized(rig.cross(guide,z));
  if(q!=0.0){
   rig.Vec x=tangent(rig.mix(open,rig.v(-1.0,0.0,0.0),p),hand);
   emit(packet(x,rig.cross(hand,x),hand,v(0,0)));
  }else{emit(packet(open,rig.cross(z,open),z,v(0,0)));};
 }}}}}}};
};
unit(i32,f64,f64,f64) arm_vector=fn(kind,p,q,r){
 if(kind==13){
  rig.Vec axis=v(0,0);
  f64 square=rig.dot(axis,axis);
  if(square>0.0&&square-square==0.0){emit_vec(rig.normalized(axis));}
  else{emit_vec(rig.v(0.0,0.0,0.0));};
 }else{if(kind==0){emit_vec(transform(load(0),v(1,0)));}
 else{if(kind==1){emit_vec(rig.normalized(rig.sub(transform(load(0),v(1,0)),transform(load(0),v(2,0)))));}
 else{if(kind==2){emit_vec(rig.add(v(0,0),rig.mul(v(1,0),p)));}
 else{if(kind==3){emit_vec(rig.mix(v(0,0),v(1,0),p));}
 else{if(kind==4){emit_vec(rig.normalized(rig.mix(v(0,0),v(1,0),p)));}
 else{if(kind==5){emit_vec(rig.add(v(0,0),rig.add(rig.mul(v(1,0),p),rig.mul(v(2,0),q))));}
 else{if(kind==6){
  rig.Vec a=v(0,0);rig.Vec delta=rig.sub(v(1,0),a);f64 deficit=rig.length(delta)-0.496;
  if(p>0.0&&deficit>0.0){
   f64 max=if(q!=0.0&&r>=5.0){0.242}else{if(q!=0.0&&r>=1.0){0.182}else{0.17}};
   f64 amount=math.clamp(deficit,0.0,max)*math.clamp(p*2.1,0.0,1.0);
   emit_vec(rig.add(a,rig.mul(rig.normalized(delta),amount)));
  }else{emit_vec(a);};
 }else{if(kind==7){
  M rest=load(0);M rotated=load(1);rig.Vec spread=v(2,0);
  rig.Vec coords=rig.v(rig.dot(rig.normalized(rest.x),spread),rig.dot(rig.normalized(rest.y),spread),rig.dot(rig.normalized(rest.z),spread));
  emit_vec(rig.sub(transform(rotated,coords),rotated.at));
 }else{if(kind==8){emit_vec(rig.sub(v(0,0),v(1,0)));}
 else{if(kind==9){emit_vec(control_rest(v(0,0),v(1,0),p!=0.0));}
 else{if(kind==10){emit_vec(transform(load(0),rig.v(p*0.228,-0.177,-0.076)));}
 else{if(kind==11){
  f64 span=if(q==0.0){0.46}else{0.51};
  emit_vec(rig.add(rig.mul(v(0,0),p*span),rig.mul(v(1,0),-1.0)));
 }else{emit_vec(rig.add(v(0,0),rig.v(0.068,0.154,0.077)));};
 }}}}}}}}}}}};
};
f64(i32) arm_measure=fn(kind){
 if(kind==0){rig.length(rig.sub(v(0,0),v(1,0)))}else{rig.length(rig.sub(v(0,0),v(1,0)))+rig.length(rig.sub(v(1,0),v(2,0)))}
};
f64(i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) span_error=fn(enabled,tx,ty,tz,ax,ay,az,bx,by,bz,cx,cy,cz){
 if(enabled==0){0.0}else{
  rig.Vec a=rig.v(ax,ay,az);rig.Vec b=rig.v(bx,by,bz);rig.Vec c=rig.v(cx,cy,cz);
  f64 reach_distance=rig.length(rig.sub(rig.v(tx,ty,tz),a));
  f64 chain_length=rig.length(rig.sub(a,b))+rig.length(rig.sub(b,c));
  reach_distance-chain_length
 }
};
unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) local_trs=fn(tx,ty,tz,x,y,z,w,a,b,c){
 out.matrix(a*(1.0-2.0*(y*y+z*z)),a*2.0*(x*y+z*w),a*2.0*(x*z-y*w),
 b*2.0*(x*y-z*w),b*(1.0-2.0*(x*x+z*z)),b*2.0*(y*z+x*w),
 c*2.0*(x*z+y*w),c*2.0*(y*z-x*w),c*(1.0-2.0*(x*x+y*y)),tx,ty,tz);
};
unit(i32) world_basis=fn(kind){
 rig.Vec eye=v(0,0);rig.Vec right=v(1,0);rig.Vec up=v(2,0);rig.Vec forward=v(3,0);
 if(kind==0){
  rig.Vec origin=rig.sub(eye,rig.add(rig.mul(up,1.623),rig.mul(forward,-0.095)));
  emit(packet(forward,up,right,origin));
 }else{
  emit(packet(right,up,rig.mul(forward,-1.0),eye));
 };
};
rig.Vec(rig.Vec) leg_axes=fn(sample){
 rig.add(rig.add(rig.mul(v(2,0),sample.x),rig.mul(v(2,3),sample.y)),rig.mul(v(2,6),sample.z))
};
unit() leg_aim=fn{
 M joint=load(0);
 rig.Vec from=rig.sub(v(1,0),joint.at);
 rig.Vec to=rig.sub(leg_axes(v(3,3)),leg_axes(v(3,0)));
 emit(align(joint,from,to));
};
f64(f64) strength=fn(value){math.clamp(value,0.0,1.0)};
unit(i32,i32,f64,f64) carry_target=fn(object_active,debris_active,object_weight,debris_weight){
 rig.Vec rest=v(0,0);
 emit_vec(if(object_active!=0){rig.mix(rest,v(1,0),object_weight)}else{
  if(debris_active!=0){rig.mix(rest,v(2,0),debris_weight)}else{rest}
 });
};
unit(i32,i32,f64,f64) carry_direction=fn(object_active,rail_active,object_weight,rail_weight){
 rig.Vec controller=v(0,0);
 emit_vec(if(object_active!=0){rig.normalized(rig.mix(controller,v(1,0),object_weight))}else{
  if(rail_active!=0){rig.normalized(rig.mix(controller,v(2,0),rail_weight))}else{controller}
 });
};
%%end
