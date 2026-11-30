%%start
mesh=extern wasm "mesh" {unit(f32,f32,f32,f32,f32,f32,f32,f32,f32) vertex;};
struct copy V {f64 x;f64 y;f64 z;}
V(f64,f64,f64) v=fn(x,y,z){{.x=x;.y=y;.z=z;}};
V[8] palette=[v(0.13,0.20,0.23),v(0.26,0.35,0.37),v(0.66,0.39,0.08),v(0.43,0.51,0.53),v(0.25,0.12,0.059),v(0.081,0.105,0.115),v(0.42,0.23,0.105),v(0.75,0.63,0.36)];
f32(f64) narrow=fn(a){core.float_trunc<f32>(a)};
unit(V,V,i32) put=fn(p,n,k){
 V c=palette[core.int_extend<u64>(k)];
 mesh.vertex(narrow(p.x),narrow(p.y),narrow(p.z),narrow(n.x),narrow(n.y),narrow(n.z),narrow(c.x),narrow(c.y),narrow(c.z));
};
unit(V,V,V,V,V,i32) face=fn(a,b,c,d,n,k){
 put(a,n,k);put(b,n,k);put(c,n,k);put(a,n,k);put(c,n,k);put(d,n,k);
};
unit(f64,f64,f64,f64,f64,f64,i32) block=fn(x,y,z,dx,dy,dz,k){
 V a=v(x-dx,y-dy,z-dz);V b=v(x+dx,y-dy,z-dz);V d=v(x-dx,y+dy,z-dz);
 V e=v(x-dx,y-dy,z+dz);V f=v(x+dx,y-dy,z+dz);V g=v(x+dx,y+dy,z+dz);
 V h=v(x-dx,y+dy,z+dz);V j=v(x+dx,y+dy,z-dz);
 face(e,f,g,h,v(0.0,0.0,1.0),k);face(b,a,d,j,v(0.0,0.0,-1.0),k);
 face(a,e,h,d,v(-1.0,0.0,0.0),k);face(f,b,j,g,v(1.0,0.0,0.0),k);
 face(d,h,g,j,v(0.0,1.0,0.0),k);face(e,a,b,f,v(0.0,-1.0,0.0),k);
};
unit(f64) rail=fn(x){
 block(x,-0.02,0.0,0.067,0.81,0.095,0);
 block(x,-0.535,0.0,0.083,0.15,0.105,2);
 block(x,-0.535,0.111,0.049,0.092,0.009,5);
 block(x,-0.535,-0.111,0.049,0.092,0.009,5);
 block(x,-0.720,0.0,0.093,0.03,0.108,3);
 block(x,0.735,0.0,0.079,0.07,0.108,3);
 block(x,0.48,-0.106,0.078,0.038,0.018,6);
};
unit(i32) fins=fn(i){
 if(i<7){
  f64 y=-0.23+core.sint_to_float<f64>(i)*0.101;
  f64 tip=if(i==2){0.104}else{if(i==4){0.064}else{0.197}};
  block(-0.321+tip*0.5,y,0.0,tip*0.5,0.012,0.155,1);
  if(i!=4&&i!=5){f64 span=if(i==3){0.07}else{0.143};block(0.321-span*0.5,y,0.0,span*0.5,0.012,0.136,4);};
  fins(i+1);
 };
};
unit(f64) mount_bolts=fn(y){
 block(-0.225,y,0.093,0.028,0.024,0.013,7);block(0.228,y,0.093,0.028,0.024,0.013,7);
 block(-0.225,y,-0.093,0.028,0.024,0.013,7);block(0.228,y,-0.093,0.028,0.024,0.013,7);
};
i32(i32) mesh_model=fn(id){
 if(id==1){
  rail(-0.31);rail(0.31);
  block(0.0,-0.736,0.0,0.32,0.055,0.077,0);
  block(0.0,0.70,0.0,0.32,0.049,0.073,0);
  block(-0.12,0.587,0.036,0.145,0.073,0.053,5);
  block(-0.12,0.607,0.095,0.11,0.025,0.008,2);
  block(0.235,0.588,-0.03,0.076,0.063,0.087,5);
  fins(0);mount_bolts(-0.736);mount_bolts(0.70);
  1404
 }else{0}
};
%%end
