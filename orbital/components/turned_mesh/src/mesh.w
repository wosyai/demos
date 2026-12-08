%%start
engine=extern wasm "scene" {f64(i32) power_part;};
mesh=extern wasm "mesh" {unsafe unit(*?u8,i32,i32) buffer; };
f64[49] ca=[1.0,0.9914448613738104,0.9659258262890683,0.9238795325112867,0.8660254037844387,0.7933533402912352,0.7071067811865476,0.6087614290087207,0.5000000000000001,0.38268343236508984,0.25881904510252074,0.1305261922200517,6.123233995736766e-17,-0.1305261922200516,-0.25881904510252063,-0.3826834323650895,-0.4999999999999998,-0.6087614290087207,-0.7071067811865475,-0.793353340291235,-0.8660254037844387,-0.9238795325112867,-0.9659258262890682,-0.9914448613738104,-1.0,-0.9914448613738104,-0.9659258262890683,-0.9238795325112868,-0.8660254037844388,-0.7933533402912352,-0.7071067811865479,-0.6087614290087209,-0.5000000000000004,-0.3826834323650895,-0.25881904510252063,-0.13052619222005163,-1.8369701987210297e-16,0.13052619222005127,0.2588190451025203,0.38268343236508917,0.5000000000000001,0.6087614290087199,0.7071067811865474,0.7933533402912349,0.8660254037844384,0.9238795325112868,0.9659258262890681,0.9914448613738104,1.0];
f64[49] sa=[0.0,0.13052619222005157,0.25881904510252074,0.3826834323650898,0.49999999999999994,0.6087614290087207,0.7071067811865475,0.7933533402912352,0.8660254037844386,0.9238795325112867,0.9659258262890683,0.9914448613738104,1.0,0.9914448613738104,0.9659258262890683,0.9238795325112868,0.8660254037844387,0.7933533402912352,0.7071067811865476,0.6087614290087209,0.49999999999999994,0.3826834323650899,0.258819045102521,0.130526192220052,1.2246467991473532e-16,-0.13052619222005177,-0.2588190451025208,-0.38268343236508967,-0.4999999999999997,-0.6087614290087207,-0.7071067811865471,-0.7933533402912349,-0.8660254037844385,-0.9238795325112868,-0.9659258262890683,-0.9914448613738104,-1.0,-0.9914448613738105,-0.9659258262890684,-0.923879532511287,-0.8660254037844386,-0.7933533402912357,-0.7071067811865477,-0.6087614290087209,-0.5000000000000004,-0.38268343236508956,-0.25881904510252157,-0.13052619222005168,-2.4492935982947064e-16];
f64[17] zpos=[-0.98,-0.9,-0.74,-0.64,-0.48,-0.36,-0.27,-0.02,0.08,0.16,0.4,0.55,0.64,0.7,0.79,0.93,0.98];
f64[17] rpos=[0.38,0.68,0.72,0.78,0.79,0.98,0.84,0.85,1.0,0.86,0.84,1.0,0.86,0.82,0.67,0.76,0.73];
f64[16] nz=[-3.750000000000002,-0.24999999999999947,-0.6000000000000006,-0.06250000000000004,-1.583333333333333,1.5555555555555562,-0.040000000000000036,-1.5000000000000002,1.7500000000000002,0.0833333333333334,-1.0666666666666667,1.5555555555555562,0.6666666666666679,1.6666666666666643,-0.6428571428571426,0.6000000000000013];
f64[16] norm=[3.8810436740650083,1.030776406404415,1.1661903789690604,1.0019512213675874,1.8726837545203523,1.8492574418992493,1.0007996802557444,1.8027756377319946,2.0155644370746377,1.0034662148993578,1.462114146630754,1.8492574418992493,1.2018504251546638,1.9436506316150979,1.1888083555066598,1.1661903789690609];
struct copy V {f64 x;f64 y;f64 z;}
V(f64,f64,f64) v=fn(x,y,z){{.x=x;.y=y;.z=z;}};
V[7] palette=[v(0.57,0.68,0.72),v(0.17,0.29,0.34),v(0.86,0.53,0.12),v(0.73,0.76,0.78),v(0.12,0.39,0.45),v(0.12,0.27,0.30),v(0.0,0.0,0.0)];
i32[16] finishes=[3,0,0,4,0,1,0,0,1,0,0,0,0,4,0,1];
f32(f64) narrow=fn(a){core.float_trunc<f32>(a)};
struct TurnMesh { f32[] lanes; u64 cursor; i32 stride; }
unit(*!TurnMesh,f32) lane=fn(buffer,value){
 (*buffer).lanes[(*buffer).cursor]=value;
 (*buffer).cursor=(*buffer).cursor+1;
};
unit(*!TurnMesh,V,V,i32,f32) put=fn(buffer,p,n,k,glass){
 lane(&!(*buffer),narrow(p.x));lane(&!(*buffer),narrow(p.y));lane(&!(*buffer),narrow(p.z));
 lane(&!(*buffer),narrow(n.x));lane(&!(*buffer),narrow(n.y));lane(&!(*buffer),narrow(n.z));
 if((*buffer).stride==10){
  V c=palette[core.int_extend<u64>(k)];lane(&!(*buffer),narrow(c.x));lane(&!(*buffer),narrow(c.y));lane(&!(*buffer),narrow(c.z));lane(&!(*buffer),glass);
 };
};
unit(*!TurnMesh,V,V,V,V,V,i32) face=fn(buffer,a,b,c,d,n,k){
 put(&!(*buffer),a,n,k,0.0);put(&!(*buffer),b,n,k,0.0);put(&!(*buffer),c,n,k,0.0);put(&!(*buffer),a,n,k,0.0);put(&!(*buffer),c,n,k,0.0);put(&!(*buffer),d,n,k,0.0);
};
V(u64,f64,f64) ring=fn(a,z,r){v(0.0+ca[a]*r,0.0+sa[a]*r,z)};
V(u64,u64) normal=fn(i,j){v(ca[j]/norm[i],sa[j]/norm[i],nz[i]/norm[i])};
unit(*!TurnMesh,u64,u64) lathe=fn(buffer,i,a){if(a<48){
 u64 b=a+1;f64 z=zpos[i];f64 r=rpos[i];f64 zz=zpos[i+1];f64 rr=rpos[i+1];
 V na=normal(i,a);V nb=normal(i,b);i32 k=finishes[i];
 put(&!(*buffer),ring(a,z,r),na,k,0.0);put(&!(*buffer),ring(b,z,r),nb,k,0.0);put(&!(*buffer),ring(b,zz,rr),nb,k,0.0);
 put(&!(*buffer),ring(a,z,r),na,k,0.0);put(&!(*buffer),ring(b,zz,rr),nb,k,0.0);put(&!(*buffer),ring(a,zz,rr),na,k,0.0);
 lathe(&!(*buffer),i,a+1);
};};
unit(*!TurnMesh,u64) lathe_all=fn(buffer,i){if(i<16){lathe(&!(*buffer),i,0);lathe_all(&!(*buffer),i+1);};};
unit(*!TurnMesh,u64,bool) cap=fn(buffer,a,front){if(a<48){
 u64 b=a+1;
 if(front){
  V n=v(0.0,0.0,1.0);f64 z=zpos[16];f64 r=rpos[16];
  face(&!(*buffer),ring(a,z,r),ring(b,z,r),ring(b,z,0.624),ring(a,z,0.624),n,3);
  face(&!(*buffer),ring(a,z,0.624),ring(b,z,0.624),ring(b,0.928,0.552),ring(a,0.928,0.552),n,4);
  put(&!(*buffer),v(0.0,0.0,0.928),n,5,1.0);put(&!(*buffer),ring(a,0.928,0.552),n,5,1.0);put(&!(*buffer),ring(b,0.928,0.552),n,5,1.0);
 }else{
  V n=v(0.0,0.0,-1.0);f64 z=zpos[0];f64 r=rpos[0];
  put(&!(*buffer),v(0.0,0.0,z),n,3,0.0);put(&!(*buffer),ring(b,z,r),n,3,0.0);put(&!(*buffer),ring(a,z,r),n,3,0.0);
 };
 cap(&!(*buffer),a+1,front);
};};
unit(*!TurnMesh,f64,f64,f64,f64,f64,f64,i32) block=fn(buffer,x,y,z,dx,dy,dz,k){
 V a=v(x-dx,y-dy,z-dz);V b=v(x+dx,y-dy,z-dz);V d=v(x-dx,y+dy,z-dz);V e=v(x-dx,y-dy,z+dz);
 V f=v(x+dx,y-dy,z+dz);V g=v(x+dx,y+dy,z+dz);V h=v(x-dx,y+dy,z+dz);V j=v(x+dx,y+dy,z-dz);
 face(&!(*buffer),e,f,g,h,v(0.0,0.0,1.0),k);face(&!(*buffer),b,a,d,j,v(0.0,0.0,-1.0),k);
 face(&!(*buffer),a,e,h,d,v(-1.0,0.0,0.0),k);face(&!(*buffer),f,b,j,g,v(1.0,0.0,0.0),k);
 face(&!(*buffer),d,h,g,j,v(0.0,1.0,0.0),k);face(&!(*buffer),e,a,b,f,v(0.0,-1.0,0.0),k);
};
unit(*!TurnMesh,f64) cube_side=fn(buffer,s){
 face(&!(*buffer),v(s,-1.0,-1.0),v(s,1.0,-1.0),v(s,1.0,1.0),v(s,-1.0,1.0),v(s,0.0,0.0),6);
 face(&!(*buffer),v(-1.0,s,-1.0),v(-1.0,s,1.0),v(1.0,s,1.0),v(1.0,s,-1.0),v(0.0,s,0.0),6);
 face(&!(*buffer),v(-1.0,-1.0,s),v(1.0,-1.0,s),v(1.0,1.0,s),v(-1.0,1.0,s),v(0.0,0.0,s),6);
};
i32(i32,i32) mesh_layout=fn(model_id,layout_field){
 if(model_id==1){if(layout_field==0){5580}else{10}}
 else{if(model_id==2){if(layout_field==0){36}else{6}}else{0}}
};
i32(*!TurnMesh,i32) write_model=fn(buffer,id){
 if(id==1){lathe_all(&!(*buffer),0);cap(&!(*buffer),0,false);cap(&!(*buffer),0,true);
 block(&!(*buffer),-0.66,0.0,0.91,0.064,0.13,0.065,2);block(&!(*buffer),0.66,0.0,0.91,0.064,0.13,0.065,4);block(&!(*buffer),0.0,0.68,0.18,0.15,0.23,0.21,2);mesh_layout(id,0)}
 else{if(id==2){cube_side(&!(*buffer),-1.0);cube_side(&!(*buffer),1.0);mesh_layout(id,0)}else{0}}
};
i32(i32) mesh_model=fn(id){
 i32 count=mesh_layout(id,0);
 if(count==0){0}else{
  i32 stride=mesh_layout(id,1);
  u64 extent=core.int_extend<u64>(count*stride);
  f32[extent] lanes;
  TurnMesh buffer={.lanes=lanes;.cursor=0;.stride=stride;};
  i32 written=write_model(&!buffer,id);
  bool ready=buffer.cursor==extent&&written==count;
  if(ready){
   unsafe{mesh.buffer(core.pointer_cast<*?u8>(&?buffer.lanes[0]),core.int_trunc<i32>(extent),written);};
   written
  }else{0}
 }
};
f32[7] power_values=[0.0,0.0,0.0,0.0,0.0,0.0,0.0];
i32(i32) power_pose=fn(visible){
 if(visible==1){
  f64 phase=engine.power_part(0);
  if(phase==2.0||phase==3.0){
   f64 x=engine.power_part(4);f64 y=engine.power_part(5);f64 z=engine.power_part(6);
   if(x>0.0&&y>0.0&&z>0.0){
    power_values[0]=narrow(engine.power_part(1));power_values[1]=narrow(engine.power_part(2));power_values[2]=narrow(engine.power_part(3));
    power_values[3]=narrow(x);power_values[4]=narrow(y);power_values[5]=narrow(z);
    power_values[6]=if(engine.power_part(7)==304.0){1.0}else{0.0};1
   }else{0}
  }else{0}
 }else{0}
};
f64(i32) power_value=fn(index){
 if(index>=0&&index<7){core.float_extend<f64>(power_values[core.int_extend<u64>(index)])}else{0.0}
};
f64(f64) sine=fn(angle){
 f64 pi=3.141592653589793;
 i32 turns=core.float_to_sint_trunc<i32>(angle/(2.0*pi));
 f64 a=angle-core.sint_to_float<f64>(turns)*(2.0*pi);
 if(a>pi){a=a-2.0*pi;};if(a<0.0-pi){a=a+2.0*pi;};
 if(a>pi*0.5){a=pi-a;};if(a<0.0-pi*0.5){a=0.0-pi-a;};
 f64 x=a*a;
 a*(1.0+x*(-0.16666666666666666+x*(0.008333333333333333+x*(-0.0001984126984126984+x*(0.0000027557319223985893+x*(-0.00000002505210838544172+x*(0.00000000016059043836821615+x*(-0.0000000000007647163731819816+x*0.0000000000000028114572543455206))))))))
};
f64(f64,i32) cartridge_turn_value=fn(yaw,axis_slot){
 core.float_extend<f64>(narrow(sine(if(axis_slot==0){yaw+1.5707963267948966}else{yaw})))
};
%%end
