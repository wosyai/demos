%%start
spatial=namespace orbital "spatial.w";
bridge=extern wasm "apollo_equipment_view" {
 unsafe unit(*?u8) gear_source;
 unsafe unit(i32,*?u8) pivot_source;
 unsafe unit(i32,*?u8) mount_effect;
 unsafe unit(i32,*?u8) effect;
};
f64[16] gear=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
f64[16] pivot=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
f64[16] row=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
spatial.V(u64) gear_axis=fn(i){spatial.v(gear[i],gear[i+1],gear[i+2])};
spatial.V(spatial.V) point=fn(p){
 spatial.v(gear[0]*p.x+gear[4]*p.y+gear[8]*p.z+gear[12],
  gear[1]*p.x+gear[5]*p.y+gear[9]*p.z+gear[13],
  gear[2]*p.x+gear[6]*p.y+gear[10]*p.z+gear[14])
};
unit(i32) publish=fn(slot){
 unsafe{bridge.effect(slot,core.pointer_cast<*?u8>(&?row[0]));};
};
unit(i32,spatial.V,spatial.V,spatial.V,spatial.V) pose=fn(slot,x,y,z,p){
 row=[x.x,x.y,x.z,0.0,y.x,y.y,y.z,0.0,z.x,z.y,z.z,0.0,p.x,p.y,p.z,1.0];
 publish(slot);
};
unit(u64) product=fn(lane){
 if(lane<16){
  u64 r=lane%4;u64 c=lane-r;
  row[lane]=gear[r]*pivot[c]+gear[r+4]*pivot[c+1]+gear[r+8]*pivot[c+2]+gear[r+12]*pivot[c+3];
  product(lane+1);
 };
};
unit(i32) mount=fn(slot){
 unsafe{bridge.pivot_source(slot,core.pointer_cast<*?u8>(&?pivot[0]));};
 product(0);
 publish(slot+85);
 unsafe{bridge.mount_effect(slot,core.pointer_cast<*?u8>(&?row[0]));};
};
f64(f64,f64,f64) project=fn(ax,ay,az){
 unsafe{
  bridge.gear_source(core.pointer_cast<*?u8>(&?gear[0]));
  bridge.effect(84,core.pointer_cast<*?u8>(&?gear[0]));
 };
 spatial.V acceleration=spatial.v(ax,ay,az);
 f64 amt=spatial.root(spatial.dot(acceleration,acceleration));
 if(amt>0.004){
  spatial.V exhaust=spatial.scale(acceleration,-1.0/amt);
  spatial.V guide=if(exhaust.y>0.94||exhaust.y< -0.94){spatial.scale(gear_axis(8),-1.0)}else{gear_axis(4)};
  spatial.V side=spatial.unit_v(spatial.cross(exhaust,guide));
  spatial.V up=spatial.cross(side,exhaust);
  f64 root=spatial.root(amt);f64 scale=if(root<1.0){root}else{1.0};
  spatial.V axis=spatial.scale(exhaust,0.19+0.27*scale);
  pose(87,side,up,axis,point(spatial.v(-0.382,-0.585,0.300)));
  pose(88,side,up,axis,point(spatial.v(0.382,-0.585,0.300)));
 };
 mount(0);mount(1);
 f64 intensity=spatial.root(amt)*0.46;
 if(intensity!=intensity||intensity<0.66){intensity}else{0.66}
};
%%end
