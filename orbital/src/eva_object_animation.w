%%start
a=namespace orbital "avatar_kinematics.w";
l=namespace orbital "eva_legs.w";
m=namespace orbital "presentation.w";
struct copy Pose {a.Vec elbow;a.Vec wrist;a.Vec palm;f64 closure;f64 legs;i32 phase;}
struct copy Motion {a.Vec wrist_local;a.Vec palm;f64 close_amount;f64 brace_amount;f64 push;i32 seq;i32 phase;}
a.Vec zero={.x=0.0;.y=0.0;.z=0.0;};
Motion initial={.wrist_local=zero;.palm=zero;.close_amount=0.0;.brace_amount=0.0;.push=0.0;.seq=0;.phase=0;};
f64(f64,f64,f64) follow=fn(current,goal,amount){current+m.clamp(goal-current,-amount,amount)};
a.Vec(a.Vec,a.Vec,f64) track=fn(current,goal,max_step){
 a.Vec delta=a.sub(goal,current);f64 n=a.length(delta);
 if(n<=max_step){goal}else{a.add(current,a.mul(delta,max_step/n))}
};
a.Vec(a.Vec,a.Vec,f64,f64) settle_joint=fn(current,goal,seconds,speed){
 a.Vec error=a.sub(goal,current);f64 length=a.length(error);
 if(length<0.00015){goal}else{
  f64 fraction=seconds*13.0/(1.0+seconds*13.0);
  track(current,goal,m.clamp(length*fraction,0.0,speed*seconds))
 }
};
a.Axes(a.Vec,a.Vec) frame=fn(front,pole){
 a.Vec f=if(a.length(front)>0.00001){a.normalized(front)}else{a.v(0.0,0.0,-1.0)};a.Vec sideways=a.cross(f,pole);a.Vec r=if(a.length(sideways)>0.00001){a.normalized(sideways)}else{a.normalized(a.cross(f,if(m.abs(f.y)<0.9){a.v(0.0,1.0,0.0)}else{a.v(1.0,0.0,0.0)}))};a.Vec u=a.cross(r,f);
 {.forward=f;.right=r;.up=u;}
};
a.Vec(a.Axes,a.Vec) local=fn(axes,d){a.v(a.dot(d,axes.right),a.dot(d,axes.up),a.dot(d,axes.forward))};
a.Vec(a.Axes,a.Vec) world=fn(axes,d){a.add(a.mul(axes.right,d.x),a.add(a.mul(axes.up,d.y),a.mul(axes.forward,d.z)))};
Motion(Motion,f64,bool,a.Vec,a.Vec,a.Vec,a.Vec,a.Vec,a.Vec,bool,bool,f64,f64,i32) tick=fn(prev,dt,paused,shoulder,rest,pole,forward,target,normal,visible,held,kg,impact_dv,push_seq){
 if(paused||dt<=0.0){prev}else{
 a.Axes basis=frame(forward,pole);
 a.Vec local_rest=local(basis,a.sub(rest,shoulder));
 a.Vec before=if(prev.phase==0){local_rest}else{prev.wrist_local};
 f64 kick=if(push_seq!=prev.seq){0.34}else{prev.push};
 f64 push=m.clamp(kick-dt,0.0,0.34);
 f64 load=if(held){m.clamp(kg/95.0,0.0,1.0)}else{0.0};
 f64 brace=follow(prev.brace_amount,m.clamp(impact_dv/3.0+load*0.62,0.0,1.0),dt*(if(impact_dv>0.0){9.0}else{2.0}));
 a.Vec delta=a.sub(a.add(target,a.mul(a.normalized(normal),0.06)),shoulder);
 bool aims=held||(visible&&a.length(delta)<=0.53);
 f64 thrust=a.smooth(push/0.18)*a.smooth((0.34-push)/0.09);
 a.Vec desired=if(aims){local(basis,delta)}else{a.add(local_rest,a.v(0.0,0.04*brace,0.17*thrust-0.08*brace))};
 f64 span=a.length(desired);a.Vec goal=if(span>0.477){a.mul(desired,0.477/span)}else{desired};
 a.Vec wrist=settle_joint(before,goal,dt,if(held){1.65-load*0.50}else{1.9});
 a.Vec palm_target=if(aims){local(basis,a.mul(a.normalized(normal),-1.0))}else{a.v(0.0,0.0,1.0)};
 f64 grip=follow(prev.close_amount,if(held){1.0}else{0.0},dt*(if(held){7.0}else{9.0}));
 bool mounted=wrist.x==local_rest.x&&wrist.y==local_rest.y&&wrist.z==local_rest.z;
 i32 phase=if(held){2}else{if(prev.phase==2||grip>0.0){3}else{if(aims){1}else{if(thrust>0.0){4}
  else{if(brace>0.04){5}else{if(mounted){0}else{6}}}}}};
 {.wrist_local=wrist;.palm=settle_joint(prev.palm,palm_target,dt,6.0);.close_amount=grip;.brace_amount=brace;.push=push;.seq=push_seq;.phase=phase;}
 }};
f64(Motion) leg_weight=fn(state){
 f64 kick=a.smooth(state.push/0.17)*a.smooth((0.34-state.push)/0.09);
 m.clamp(state.brace_amount+kick*0.55,0.0,1.0)
};
Pose(Motion,a.Vec,a.Vec,a.Vec) pose=fn(state,shoulder,pole,forward){
 a.Axes b=frame(forward,pole);a.Vec w=a.add(shoulder,world(b,state.wrist_local));a.Arm arm=a.elbow(shoulder,w,0.25,0.23,pole);
 {.elbow=arm.elbow;.wrist=arm.wrist;.palm=a.normalized(world(b,state.palm));.closure=state.close_amount;.legs=leg_weight(state);.phase=state.phase;}
};
struct copy Ankle {a.Vec position;a.Vec velocity;}
Ankle(i32) rest_ankle=fn(side){
 f64 sign=if(side==0){-1.0}else{1.0};
 {.position=a.v(sign*0.17,-1.46,-0.02);.velocity=a.v(0.0,0.0,0.0);}
};
Ankle(Ankle,i32,f64,f64,f64,f64,f64,f64) advance_ankle=fn(prior,side,dt,drive_x,drive_y,drive_z,turn,brace){
 f64 sign=if(side==0){-1.0}else{1.0};
 f64 crouch=m.clamp(brace,0.0,1.0);
 a.Vec target=a.v(sign*(0.17+0.08*crouch)-0.12*drive_x+0.055*turn,-1.46+0.17*crouch-0.065*drive_y,-0.02+0.19*crouch-0.21*drive_z+0.11*turn*sign);
 a.Vec acc=a.sub(a.mul(a.sub(target,prior.position),64.0),a.mul(prior.velocity,13.5));
 a.Vec speed=a.add(prior.velocity,a.mul(acc,dt));
 {.position=a.add(prior.position,a.mul(speed,dt));.velocity=speed;}
};
l.Leg(i32,Ankle) solved_leg=fn(side,ankle){
 f64 sign=if(side==0){-1.0}else{1.0};
 a.Vec hip=a.v(sign*0.14,-0.67,-0.03);
 a.Arm chain=a.elbow(hip,ankle.position,0.42,0.41,a.v(sign*0.13,0.0,1.0));
 l.V boot=l.v(chain.wrist.x,chain.wrist.y,chain.wrist.z);
 {.hip=l.v(hip.x,hip.y,hip.z);.knee=l.v(chain.elbow.x,chain.elbow.y,chain.elbow.z);.toe=l.plus(boot,l.v(0.0,0.0,0.17));.heel=l.plus(boot,l.v(0.0,-0.03,-0.07));}
};
%%end
