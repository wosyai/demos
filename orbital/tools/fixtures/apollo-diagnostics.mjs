// Real WOSY diagnostic entry points used by comparison tools only.
export function bindApolloDiagnostics(module,links){
 let wasm,wireAddress,wireLanes,armResult,digitRows,handInput,palette,shift,orientation,held,viewBasis;
 const imports={...links};
 const fail=(owner,name)=>()=>{throw new Error("Unexpected fixture import "+owner+"."+name);};
 for(const {module:owner,name} of WebAssembly.Module.imports(module)) {
  (imports[owner]??={})[name]??=fail(owner,name);
 }
 Object.assign(imports,{
  apollo_arm_view:{
   wire(p,n){if(n!==64)throw Error("Invalid Apollo arm packet");wireAddress=p;wireLanes=n;},
   vector(x,y,z){armResult=[x,y,z];},matrix(...values){armResult=values;},
  },
  apollo_camera_math:{result(...basis){viewBasis=basis;}},
  apollo_digit_input:{sample(row,index){return digitRows[row][index];}},
  apollo_hand_input:{field(g,i){return handInput[g][i];}},
  apollo_hand_view:{
   joint(offset,...values){palette.set(values,offset);},
   shift(x,y,z){shift=[x,y,z];},basis(ax,ay,az,bx,by,bz){orientation=[[ax,ay,az],[bx,by,bz]];},
   motion(x,y,z,a,b,c,closure,weight,phase){held={wrist:[x,y,z],palm:[a,b,c],closure,weight,phase};},
   debris(x,y,z,weight){held={target:[x,y,z],weight};},
   grip(hx,hy,hz,x,y,z,px,py,pz,weight,closure,phase){held={handle:[hx,hy,hz],wrist:[x,y,z],palm:[px,py,pz],weight,closure,phase};},
  },
 });
 wasm=new WebAssembly.Instance(module,imports).exports;wasm._start();wasm.arm_wire();
 const armWire=()=>new Float64Array(wasm.memory.buffer,wireAddress,wireLanes);
 function call(fn,id,a,b,c,d,p=0,q=0,r=0){
  const wire=armWire();
  if(a)wire.set(a,0);if(b)wire.set(b,16);if(c)wire.set(c,32);if(d)wire.set(d,48);
  fn(id,p,q,r);
  return armResult;
 }
 const vec=(...args)=>call(wasm.arm_vector,...args),mat=(...args)=>call(wasm.arm_matrix,...args);
 const v=(id,a,b,p)=>vec(id,a,b,null,null,p);
 const measure=(id,a,b,c)=>{const wire=armWire();wire.set(a,0);wire.set(b,16);if(c)wire.set(c,32);return wasm.arm_measure(id);};
 return {
  cameraBasis(heading,tilt){wasm.suit_camera_basis(heading,tilt);return viewBasis;},
  poseBinding:wasm.suit_pose_binding,
  helmetPaletteBound:wasm.suit_helmet_palette_bound,
  suitVertexBindings(){
   const size=wasm.suit_vertex_binding(-1,0);
   return Array.from({length:size},(_,row)=>Array.from({length:6},(_,lane)=>wasm.suit_vertex_binding(row,lane)));
  },
  proceduralDigits(){
   return Array.from({length:wasm.procedural_digit(-1,0)},(_,i)=>[wasm.procedural_digit(i,0),wasm.procedural_digit(i,1)]);
  },
  suitPass:{
   flags:wasm.suit_frame_flags,plumes:wasm.suit_plume_joints,grip:wasm.suit_active_grip,cull:wasm.suit_cull,
   mode:wasm.suit_pass_mode,mesh:wasm.suit_pass_mesh,range:wasm.suit_detail_range,baked:wasm.suit_baked_span,
   bakedBytes:wasm.suit_baked_bytes,unlitEarth:()=>Float32Array.from([0,1,2,3],wasm.suit_unlit_earth),plume:wasm.suit_show_plume,
  },
  arm:{
   carryTarget(rest,object,debris){
    const wire=armWire();
    wire.set(rest,0);
    if(object)wire.set(object.wrist,16);
    if(debris)wire.set(debris.target,32);
    wasm.avatar_carry_target(Boolean(object),Boolean(debris),object?.weight??0,debris?.weight??0);
    return armResult;
   },
   carryDirection(controller,object,rail,railActive,railWeight){
    const wire=armWire();
    wire.set(controller,0);
    if(object)wire.set(object.palm,16);
    if(railActive)wire.set(rail,32);
    wasm.avatar_carry_direction(Boolean(object),railActive,object?.weight??0,railWeight);
    return armResult;
   },
   gripStrength:wasm.avatar_grip_strength,
   legAim(joint,child,axes,first,second){
    const wire=armWire();
    wire.set(joint,0);wire.set(child,16);
    wire.set(axes.right,32);wire.set(axes.up,35);wire.set(axes.forward,38);
    wire.set(first,48);wire.set(second,51);
    wasm.avatar_leg_aim();
    return armResult;
   },
   worldBasis(grounded,eye,{right,up,forward}){
    const wire=armWire();
    wire.set(eye,0);wire.set(right,16);wire.set(up,32);wire.set(forward,48);
    wasm.avatar_world_basis(grounded?0:1);
    return armResult;
   },
   reach:wasm.arm_reach,route:wasm.arm_route,contact:wasm.pose_contact,grip:wasm.pose_grip,rail:wasm.pose_rail,
   finger:wasm.finger_bend,
   digit(tag,mounted,closure,fit,rows){
    digitRows=rows;
    try{return wasm.suit_digit_input(tag,Number(mounted),closure,fit);}finally{digitRows=null;}
   },
   object(){held=null;wasm.object_grip();return held;},
   debris(){held=null;wasm.debris_reach();return held;},
   transform:(m,p)=>vec(0,m,p),
   control:(m,handle,stem)=>vec(1,m,handle,stem),
   offset:(a,b,p)=>v(2,a,b,p), mix:(a,b,p)=>v(3,a,b,p), aimMix:(a,b,p)=>v(4,a,b,p),
   extend:(a,b,reach,contact,stage)=>vec(6,a,b,null,null,reach,Number(contact),stage),
   delta:(a,b)=>vec(8,a,b),
   rest:(a,b,stock)=>v(9,a,b,stock),
   shoulder:(gear,side)=>vec(10,gear,null,null,null,side),
   pole:(right,up,side,stock)=>vec(11,right,up,null,null,side,stock),
   across:(rest,rotated,spread)=>vec(7,rest,rotated,spread),
   distance:(a,b)=>measure(0,a,b),chain:(a,b,c)=>measure(1,a,b,c),
   spanError:(enabled,target,a,b,c)=>wasm.arm_span_error(enabled,...target,...a,...b,...c),
   align:(m,a,b)=>mat(0,m,a,b),twist:(m,a,angle)=>mat(1,m,a,null,null,angle),
   bend:(m,a,p,q=0,r=0)=>mat(2,m,a,null,null,p,q,r),
   aim:(a,b,up,right)=>mat(3,a,b,up,right),
   mount:(m,p,weight)=>mat(4,m,p,null,null,weight),multiply:(a,b)=>mat(5,a,b),
   collar:(m,a,target,p,q)=>mat(6,m,a,target,null,p,q),
   palm:(at,hand,up,right,alignment,rail)=>mat(7,at,hand,up,right,alignment,Number(rail)),
  },
  hand(out,m,c,view,rail,reach,refit=false){
   palette=out;handInput=[m,c?.center,c?.wrist,c?.up,c?.direction,view];shift=null;
   wasm.rail_hand(c!==null,rail,refit,reach,c?.theta??0,c?.radius??0,c?.progress??0);
   return shift;
  },
  roll(across,forward,swing){return wasm.rail_roll(...across,...forward,swing);},
  palm(x,forward,alignment){wasm.rail_palm(...x,...forward,alignment);return orientation;},
  ambient(side,palmDepth){held=null;wasm.ambient_grip(side,palmDepth);return held;},
 };
}
