%%start
rig=namespace orbital "avatar_kinematics.w";
arm=namespace orbital "arm_pose.w";
spatial=namespace orbital "spatial.w";
struct copy Exhaust { bool visible; arm.M left; arm.M right; f64 intensity; }
f64(f64) clean=fn(value){if(value==value&&value!=0.0){value}else{0.0}};
rig.Control(i32,f64,f64) station_control=fn(side,x,y){rig.control(if(side==0){-1.0}else{1.0},clean(x),clean(y))};
arm.M(arm.M,rig.Control) mount=fn(gear,control){arm.prod(gear,arm.packet(control.right,control.up,control.depth,control.offset))};
spatial.V(rig.Vec) spatial_vector=fn(v){spatial.v(v.x,v.y,v.z)};
rig.Vec(spatial.V) rig_vector=fn(v){rig.v(v.x,v.y,v.z)};
Exhaust(arm.M,f64,f64,f64) exhaust_pose=fn(gear,ax,ay,az){
 spatial.V acceleration=spatial.v(ax,ay,az);
 f64 amount=spatial.root(spatial.dot(acceleration,acceleration));
 f64 root=spatial.root(amount);f64 intensity=root*0.46;
 bool visible=amount>0.004;
 spatial.V exhaust=if(visible){spatial.scale(acceleration,-1.0/amount)}else{spatial.v(0.0,0.0,0.0)};
 spatial.V guide=if(exhaust.y>0.94||exhaust.y< -0.94){spatial.scale(spatial_vector(gear.z),-1.0)}else{spatial_vector(gear.y)};
 spatial.V side=if(visible){spatial.unit_v(spatial.cross(exhaust,guide))}else{spatial.v(0.0,0.0,0.0)};
 rig.Vec up=rig_vector(spatial.cross(side,exhaust));
 f64 scale=if(root<1.0){root}else{1.0};
 rig.Vec axis=rig_vector(spatial.scale(exhaust,0.19+0.27*scale));
 rig.Vec right=rig_vector(side);
 Exhaust result={.visible=visible;
  .left=arm.packet(right,up,axis,arm.transform(gear,rig.v(-0.382,-0.585,0.300)));
  .right=arm.packet(right,up,axis,arm.transform(gear,rig.v(0.382,-0.585,0.300)));
  .intensity=if(intensity!=intensity||intensity<0.66){intensity}else{0.66};};result
};
%%end
