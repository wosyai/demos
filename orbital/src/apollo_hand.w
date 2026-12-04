%%start
# OWNERSHIP: Keep the former suit view's browser math results exactly; WOSY defines the lane order.
view_math=extern wasm "apollo_camera_math" {f64(f64) cos; f64(f64) sin; unit(f64,f64,f64,f64) result;};
unit(f64,f64) suit_camera_basis=fn(heading,tilt){
 view_math.result(view_math.cos(heading),view_math.sin(heading),view_math.cos(tilt),view_math.sin(tilt));
};
i32(i32,i32) suit_leg_step=fn(stage,lane){
 if(stage<0){3}else{if(lane==0){stage}else{if(lane==1){stage+1}
 else{if(lane==2){stage*3+1}else{stage*3+4}}}}
};
f64(i32) suit_helmet_anchor=fn(lane){
 if(lane==0){5.0}else{if(lane==1){0.215}else{if(lane==2){1.675}else{0.0}}}
};
batch=namespace orbital "visor/suit_batch.w";
i32(i32) suit_batch=fn(n){batch.pack(n)};
shell=namespace orbital "visor/suit_shell.w";
unit(i32,i32,i32) suit_tube=fn(c,s,p){shell.tube_surface(c,s,p);};
unit(f64,f64,f64,f64,f64,f64,f64) suit_box=fn(x,y,z,a,b,c,r){shell.box_surface(x,y,z,a,b,c,r);};
unit(i32,f64,f64,f64,f64,f64,f64) suit_shell=fn(j,x,y,z,a,b,c){shell.surface(j,x,y,z,a,b,c);};
unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) avatar_local_trs=fn(tx,ty,tz,x,y,z,w,a,b,c){arm.local_trs(tx,ty,tz,x,y,z,w,a,b,c);};
suit=namespace orbital "visor/suit_pass.w";
stock_pose=extern wasm "apollo_stock_view" {i32(i32) op;};
# OWNERSHIP: This module selects targets and applies corrections for the stock rig shared with the engine.
unit() suit_stock_reach=fn(){
 stock_pose.op(1);
 if(stock_pose.op(2)!=0){stock_pose.op(11);}else{stock_pose.op(12);};
 i32 route=stock_pose.op(3);
 i32 wrist=stock_pose.op(4);
 stock_pose.op(13+wrist);
 if(route/4%2!=0){stock_pose.op(17);};
 stock_pose.op(5);
 if(route/8%2!=0){stock_pose.op(18);};
 stock_pose.op(6);
 i32 object=stock_pose.op(7);
 if(object==1){stock_pose.op(19);}else{if(object==2){stock_pose.op(20);};};
 if(stock_pose.op(21)!=0){stock_pose.op(22);};
 if(stock_pose.op(8)!=0){stock_pose.op(23);};
 if(stock_pose.op(24)!=0){stock_pose.op(9);};
 stock_pose.op(10);
};
# OWNERSHIP: Draw setup follows the WOSY pose; non-stock poses have no pressure grips.
f64(i32) suit_draw_defaults=fn(lane){if(lane==0){0.5674}else{if(lane==1){0.611}else{if(lane==2){0.5521}else{if(lane==3){1.0}else{if(lane==4){0.0}else{if(lane==5){1.002}else{0.10}}}}}}};
i32(i32) suit_frame_flags=fn(mode){if(mode==2){0}else{if(mode==1){3}else{1}}};
i32(i32) suit_skeleton_size=fn(stock){if(stock!=0){84}else{89}};
i32(i32,i32,i32,f64) suit_seat_mode=fn(third,transfer,stock,seat){
 suit.mode(third,transfer,stock,if(seat==1.0){1}else{0})
};
i32(i32) suit_add_equipment=fn(already_equipped){if(already_equipped==0){1}else{0}};
i32(i32) suit_plume_joints=fn(lane){if(lane<0){2}else{87+lane}};
f64(i32,f64) suit_active_grip=fn(mode,weight){if(mode==2){weight}else{0.0}};
i32(i32) suit_cull=fn(mode){if(mode==2){1}else{0}};
i32(i32,i32,i32,i32) suit_pass_mode=fn(a,b,c,d){suit.mode(a,b,c,d)};
i32(i32,i32,i32,i32) suit_pass_mesh=fn(a,b,c,d){suit.mesh(a,b,c,d)};
i32(i32,i32) suit_detail_range=fn(a,b){suit.detail_range(a,b)};
i32(i32,i32,i32,i32,i32,i32,i32) suit_baked_span=fn(l,t,n,a,b,s,c){suit.baked_span(l,t,n,a,b,s,c)};
i32(i32,i32,i32,f64) suit_wrist_route=fn(stock,route,object,reach){
 if(stock==0&&object!=0){0}else{if(route==1){1}else{if(stock==0){3}else{if(route==2){2}else{if(reach!=0.0){3}else{0}}}}}
};
i32(i32,i32,i32) suit_pose_binding=fn(lane,side,operation){
 if(lane==0){if(operation!=0){1}else{0}}
 else{if(lane==1){if(side==0){-1}else{1}}
 else{if(lane==2){if(operation==0){0}else{16}}
 else{if(lane==3){(4+3*side+operation-1)*16}else{if(side!=0){0}else{if(operation!=0){1}else{2}}}}}}
};
f64(i32) suit_arm_extent=fn(lane){if(lane==0){0.276}else{if(lane==1){0.232}else{0.052}}};
# OWNERSHIP: Apollo joints and procedural palette records are solved parent first.
i32(i32,i32,i32,i32) suit_pose_step=fn(stage,slot,rail,mmu){
 if(slot<0){if(stage==0){2}else{6}}else{if(stage==0){if(slot==0){1}else{if(slot==1){2}else{0}}}
 else{if(slot==0){1}else{if(slot==1&&rail!=0){2}else{
 if(slot==2&&mmu!=0){3}else{if(slot==3){4}else{if(slot==4&&mmu!=0){5}else{if(slot==5){6}else{0}}}}
 }}}}
};
i32(i32,i32,i32) suit_direction=fn(rail,custom,contact){
 if(rail!=0&&contact!=0){1}else{if(custom!=0){2}else{3}}
};
i32(i32) suit_reach_step=fn(slot){if(slot<8){slot+1}else{0}};
i32(i32,i32,i32) suit_refit_step=fn(slot,side,shift){
 if(slot<=3){slot+1}else{if(side!=0){0}else{
 if(slot==4){5}else{if(shift==0){0}else{if(slot<=8){slot+1}else{0}}}
 }}
};
i32(i32,i32) suit_arm_step=fn(path,step){
 if(step<0){if(path==0){3}else{2}}else{if(step==0){1}else{if(step==1){2}else{if(path==0&&step==2){3}else{0}}}}
};
i32(i32,i32,i32) suit_pose_choice=fn(op,a,b){
 if(op==0){if(a!=0){1}else{if(b!=0){2}else{0}}}
 else{if(op==1){if(a!=0&&b==0){1}else{0}}
 else{if(op==2){if(a==0){1}else{0}}
 else{if(a!=0||b!=0){1}else{0}}}}
};
f64(i32,f64,f64,f64) suit_pose_blend=fn(op,first,second,third){
 if(op==0){if(second>0.0){1.0}else{third}}
 else{if(op==1){first+second}else{first*second}}
};
i32(i32,f64) suit_rig_control=fn(op,value){
 if(op==0){if(value>0.0){1}else{0}}
 else{if(op==1){if(value==0.0){1}else{0}}
 else{if(op==2){if(value==0.0){1}else{0}}else{if(op==4||value!=0.0){1}else{0}}}}
};
f64(i32,f64,f64) suit_rig_default=fn(present,value,other){if(present!=0){value}else{other}};
i32(f64) suit_show_plume=fn(a){suit.show_plume(a)};
plume=namespace orbital "visor/plume_mesh.w";
unit() plume_mesh=fn{plume.publish();};
arm=namespace orbital "arm_pose.w";
unit(i32) avatar_world_basis=fn(k){arm.world_basis(k);};
unit() avatar_leg_aim=fn{arm.leg_aim();};
f64(f64) avatar_grip_strength=fn(value){arm.strength(value)};
unit(i32,i32,f64,f64) avatar_carry_target=fn(a,b,c,d){arm.carry_target(a,b,c,d);};
unit(i32,i32,f64,f64) avatar_carry_direction=fn(a,b,c,d){arm.carry_direction(a,b,c,d);};
unit() arm_wire=fn{arm.arm_wire();};
unit(i32,f64,f64,f64) arm_matrix=fn(k,p,q,r){arm.arm_matrix(k,p,q,r);};
unit(i32,f64,f64,f64) arm_vector=fn(k,p,q,r){arm.arm_vector(k,p,q,r);};
f64(i32) arm_measure=fn(kind){arm.arm_measure(kind)};
f64(i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) arm_span_error=fn(enabled,a,b,c,d,e,f,g,h,i,j,k,l){
 arm.span_error(enabled,a,b,c,d,e,f,g,h,i,j,k,l)
};
rig = namespace orbital "avatar_kinematics.w";
math = namespace orbital "presentation.w";
source = extern wasm "apollo_hand_input" {f64(i32,i32) field;};
scene = extern wasm "apollo_hand_scene" {f64(i32,i32) field_grip;f64(i32) avatar_object_motion;f64(i32) debris_status;};
out = extern wasm "apollo_hand_view" {
    unit(i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) joint;
    unit(f64,f64,f64,f64,f64,f64,f64,f64,f64) motion;
    unit(f64,f64,f64,f64) debris;
    unit(f64,f64,f64) shift;
    unit(f64,f64,f64,f64,f64,f64) basis;
    unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,i32) grip;
};
rig.Vec rail_x=rig.v(-1.0,0.0,0.0);
rig.Vec world_y=rig.v(0.0,1.0,0.0);
rig.Vec world_x=rig.v(1.0,0.0,0.0);
rig.Vec zero=rig.v(0.0,0.0,0.0);
rig.Vec(i32,i32) vector=fn(group,index){rig.v(source.field(group,index),source.field(group,index+1),source.field(group,index+2))};
rig.Vec(rig.Vec,rig.Vec,f64) blend=fn(a,b,t){rig.mix(a,b,t)};
rig.Vec(rig.Vec,rig.Vec) tangent=fn(a,n){rig.normalized(rig.sub(a,rig.mul(n,rig.dot(a,n))))};
rig.Vec(rig.Vec,rig.Vec,f64) radial=fn(center,local,radius){rig.add(center,rig.v(local.x,radius*math.cos(local.z),radius*math.sin(local.z)))};
f64(f64) asin=fn(x){math.atan2(x,math.root_scaled(math.clamp(1.0-x*x,0.0,1.0),1.0))};
struct copy Contact {rig.Vec center;rig.Vec wrist;rig.Vec upward;rig.Vec forward;f64 radius;f64 theta;f64 progress;}
struct copy Matrix {rig.Vec x;rig.Vec y;rig.Vec z;rig.Vec at;}
struct copy Segment {f64 y;f64 z;f64 dy;f64 dz;f64 start;f64 end;f64 radius;}
Segment empty={.y=0.0;.z=0.0;.dy=0.0;.dz=0.0;.start=0.0;.end=0.0;.radius=0.0;};
Segment[14] segments=[empty,empty,empty,empty,empty,empty,empty,empty,empty,empty,empty,empty,empty,empty];
f64(f64) f32_value=fn(x){core.float_extend<f64>(core.float_trunc<f32>(x))};
rig.Vec(Matrix,rig.Vec) transform=fn(m,p){rig.add(rig.add(rig.add(rig.mul(m.x,p.x),rig.mul(m.y,p.y)),rig.mul(m.z,p.z)),m.at)};
rig.Vec(Contact,rig.Vec,rig.Vec) local_fit=fn(c,from,to){
    rig.Vec delta=rig.sub(to,c.wrist);
    blend(from,rig.v(rig.dot(delta,rail_x),rig.dot(delta,c.upward),rig.dot(delta,c.forward)),c.progress)
};
unit(i32,Matrix,rig.Vec,rig.Vec,f64,f64,f64) assign=fn(j,m,a0,b0,start,end,radius){
    rig.Vec a=transform(m,a0);rig.Vec b=transform(m,b0);
    rig.Vec z=rig.normalized(rig.sub(b,a));
    rig.Vec x=rig.normalized(rig.cross(if(math.abs(z.y)>0.94){world_x}else{world_y},z));
    rig.Vec y=rig.cross(z,x);
    out.joint(12+j,x.x,x.y,x.z,y.x,y.y,y.z,z.x,z.y,z.z,a.x,a.y,a.z);
    segments[core.int_extend<u64>(j)]={.y=f32_value(a.y);.z=f32_value(a.z);.dy=f32_value(z.y);.dz=f32_value(z.z);.start=start;.end=end;.radius=radius;};
};
f64[5][4] authored=[[-0.033,0.0,0.047,0.041,0.032],[-0.011,0.035,0.050,0.044,0.034],[0.012,0.025,0.047,0.042,0.033],[0.035,-0.02,0.041,0.038,0.029]];
f64(i32,i32) procedural_digit=fn(segment,field){
    if(segment==-1){12.0}else{
        if(segment<0||segment>=12){0.0}else{
            i32 digit=segment/3;i32 section=segment%3;
            if(field==0){authored[core.int_extend<u64>(digit)][core.int_extend<u64>(section+2)]}
            else{0.0124-core.sint_to_float<f64>(section)*0.0016-core.sint_to_float<f64>(digit)*0.0004}
        }
    }
};
catalog=namespace orbital "visor/suit_catalog.w";
unit(i32) catalog_digits=fn(i){
 if(i<12){catalog.digit_surface(i,procedural_digit(i,0),procedural_digit(i,1));catalog_digits(i+1);};
};
unit() suit_equipment_catalog=fn{catalog.catalog_start();catalog.equipment();};
unit() suit_body_catalog=fn{
 catalog.catalog_start();catalog.body_front();catalog.digit_material();catalog_digits(0);catalog.body_tail();
};
unit(i32,i32,Matrix,Contact,rig.Vec,f64,f64) finger=fn(d,j,m,c,local,angle,t){
    if(j<3){
        u64 i=core.int_extend<u64>(d);u64 k=core.int_extend<u64>(j);
        f64 l=authored[i][k+2];f64 splay=authored[i][0];f64 r=c.radius+0.019;
        rig.Vec next=rig.add(local,rig.v(0.0,-math.sin(angle)*l,math.cos(angle)*l));
        f64 dt=if(c.progress>0.0){2.0*asin(l/(2.0*r))}else{0.0};
        rig.Vec a=if(c.progress>0.0){local_fit(c,local,radial(c.center,rig.v(0.023-splay,0.0,t),r))}else{local};
        rig.Vec b=if(c.progress>0.0){local_fit(c,next,radial(c.center,rig.v(0.023-splay,0.0,t-dt),r))}else{next};
        assign(d*3+j,m,a,b,-0.05*l,1.05*l,procedural_digit(d*3+j,1));
        finger(d,j+1,m,c,next,angle+0.38,t-dt);
    };
};
unit(i32,Matrix,Contact) fingers=fn(d,m,c){
    if(d<4){
        u64 i=core.int_extend<u64>(d);
        f64 s=authored[i][0];f64 bias=authored[i][1];
        finger(d,0,m,c,rig.v(s,0.003,0.067),0.19-bias,c.theta+bias);
        fingers(d+1,m,c);
    };
};
unit(Matrix,Contact) fit_digits=fn(m,c){
    fingers(0,m,c);
    rig.Vec a=rig.v(-0.039,-0.018,0.032);rig.Vec b=rig.v(-0.051,-0.031,0.056);rig.Vec d=rig.v(-0.049,-0.069,0.072);
    if(c.progress>0.0){
        f64 r=c.radius+0.022;
        a=local_fit(c,a,radial(c.center,rig.v(0.076,0.0,0.58),r));
        b=local_fit(c,b,radial(c.center,rig.v(0.076,0.0,0.91),r));
        d=local_fit(c,d,radial(c.center,rig.v(0.076-0.007,0.0,1.59),r));
    };
    assign(12,m,a,b,-0.005,0.041,0.015);
    assign(13,m,b,d,-0.005,0.037,0.013);
};
bool(i32,rig.Vec,rig.Vec,f64,f64) clear=fn(j,center,normal,radius,shift){
    if(j>=14){true}else{
        Segment s=segments[core.int_extend<u64>(j)];
        f64 y=s.y-center.y+normal.y*shift;f64 z=s.z-center.z+normal.z*shift;
        f64 d=s.dy*s.dy+s.dz*s.dz;
        f64 t=math.clamp(if(d!=0.0){-(y*s.dy+z*s.dz)/d}else{s.start},s.start,s.end);
        f64 rr=radius+s.radius+0.0022;
        f64 cy=y+s.dy*t;f64 cz=z+s.dz*t;
        if(cy*cy+cz*cz>=rr*rr){clear(j+1,center,normal,radius,shift)}else{false}
    }
};
f64(i32,rig.Vec,rig.Vec,f64,f64,f64) bisect=fn(pass,center,normal,radius,a,b){
    if(pass>=9){b}else{
        f64 m=(a+b)*0.5;
        if(clear(0,center,normal,radius,m)){bisect(pass+1,center,normal,radius,a,m)}else{bisect(pass+1,center,normal,radius,m,b)}
    }
};
unit(i32,i32,i32,f64,f64,f64,f64) rail_hand=fn(known,rail,refit,reach,theta,radius,weight){
    Matrix m={.x=vector(0,0);.y=vector(0,4);.z=vector(0,8);.at=vector(0,12);};
    rig.Vec center=if(known!=0){vector(1,0)}else{rig.v(-0.18,-0.57,if(rail==1){-1.59}else{-3.43})};
    Contact c={.center=center;.wrist=if(known!=0){vector(2,0)}else{zero};.upward=if(known!=0){vector(3,0)}else{zero};.forward=if(known!=0){vector(4,0)}else{zero};.radius=radius;.theta=theta;.progress=if(known!=0){weight}else{0.0};};
    if(known!=0||refit!=0){fit_digits(m,c);};
    if(refit==0&&(known!=0||rail==1||rail==2)&&reach<0.70&&math.abs(m.at.x-center.x)<0.55){
        rig.Vec delta=rig.sub(m.at,center);
        if(math.norm(0.0,delta.y,delta.z)<0.31){
            if(known==0){fit_digits(m,c);};
            rig.Vec near=rig.sub(if(known!=0){c.wrist}else{vector(5,0)},center);
            rig.Vec normal=rig.normalized(rig.v(0.0,near.y,near.z));
            f64 r=if(known!=0){radius}else{0.087};
            if(!clear(0,center,normal,r,0.0)){
                rig.Vec sh=rig.mul(normal,bisect(0,center,normal,r,0.0,0.245));
                out.shift(sh.x,sh.y,sh.z);
            };
        };
    };
};
i32(f64,f64,i32,f64,f64) rail_valid=fn(eva,entry,apollo,stage,leg){
    if(eva==1.0&&entry!=1.0){if(apollo==0){1}else{
        if(leg==0.0&&stage==0.0){2}else{if(leg!=0.0||stage>=5.0){3}else{1}}
    }}else{0}
};
f64(f64,f64,f64,f64,f64,f64,f64) rail_roll=fn(ax,ay,az,fx,fy,fz,swing){
    rig.Vec forward=rig.v(fx,fy,fz);
    rig.Vec along=tangent(rig.v(ax,ay,az),forward);rig.Vec normal=tangent(rail_x,forward);
    if(rig.length(along)>0.1&&rig.length(normal)>0.1){math.atan2(rig.dot(rig.cross(along,normal),forward),rig.dot(along,normal))*swing}else{0.0}
};
unit(f64,f64,f64,f64,f64,f64,f64) rail_palm=fn(ox,oy,oz,fx,fy,fz,alignment){
    rig.Vec hand=rig.v(fx,fy,fz);rig.Vec x=tangent(blend(rig.v(ox,oy,oz),rail_x,alignment),hand);rig.Vec y=rig.cross(hand,x);
    out.basis(x.x,x.y,x.z,y.x,y.y,y.z);
};
i32(i32,f64) ambient_grip=fn(side,palm_depth){
    if(scene.field_grip(side,0)!=1.0){0}else{
        f64 id=scene.field_grip(2,0);
        rig.Vec handle=rig.v(scene.field_grip(side,1),scene.field_grip(side,2),scene.field_grip(side,3));
        rig.Vec normal=rig.v(scene.field_grip(side,4),scene.field_grip(side,5),scene.field_grip(side,6));
        f64 depth=if(id==8013.0&&palm_depth>0.0){palm_depth}else{0.052};
        rig.Vec at=rig.add(handle,rig.mul(normal,depth));
        rig.Vec inward=rig.mul(normal,-1.0);
        out.grip(handle.x,handle.y,handle.z,at.x,at.y,at.z,inward.x,inward.y,inward.z,1.0,scene.field_grip(side,7),2);
        1
    }
};
f64(i32,f64,f64) apple_collar=fn(side,requested,chain){
    if(scene.field_grip(2,0)==8013.0&&scene.field_grip(side,0)==1.0&&requested>chain-0.0005){
        math.clamp((requested-chain+0.001)*1.6,0.0,0.028)
    }else{0.0}
};

f64(i32,f64) arm_reach=fn(side,value){if(side==0){math.clamp(value,0.0,1.0)}else{0.0}};
i32(i32,i32,i32,f64,f64) arm_route=fn(stock,side,contact,reach,deck){
 i32 rail=if(contact!=0&&((stock==1&&reach>0.0)||(stock==0&&side==0))){1}else{
  if(stock==1&&reach>0.0&&deck==0.0){2}else{0}
 };
 rail+(if(side==0&&reach==0.0&&stock==1){4}else{0})+(if(reach==0.0&&deck==1.0){8}else{0})
     +(if(side==0&&reach==0.0&&deck==1.0){16}else{0})
};
i32(i32,i32,f64,f64) pose_contact=fn(stock,option,grip,deck){
 if(stock!=0&&grip>0.0&&deck==1.0&&option!=1){2}else{if(option==0){1}else{0}}
};
i32(i32,i32,i32,i32,f64) pose_grip=fn(route,ambient,debris,mounted,fit){
 (if((route&16)!=0&&ambient==0&&debris==0){1}else{0})+
 (if(mounted!=0&&fit>0.0){2}else{0})+
 (if(ambient!=0){4}else{0})
};
i32(i32,i32,f64,f64) pose_rail=fn(contact,side,reach,stage){
 (if(contact!=0&&reach!=0.0){1}else{0})+
 (if(contact!=0&&side==0){2}else{0})+
 (if(stage==3.0){4}else{0})
};
i32(i32,i32,i32,i32,i32) mmu_thumb_find=fn(i,count,wanted,seen,thumb){
 if(i>=count){if(seen==16383){thumb}else{-1}}else{
  i32 flags=core.float_to_sint_trunc<i32>(source.field(0,i));
  if((flags&3)!=wanted){mmu_thumb_find(i+1,count,wanted,seen,thumb)}else{
   i32 bend=(flags>>5)&15;
   if((flags&8192)!=0){
    if(thumb>=0){-1}else{mmu_thumb_find(i+1,count,wanted,seen,i)}
   }else{if(bend==0){mmu_thumb_find(i+1,count,wanted,seen,thumb)}else{
    i32 mask=1<<(bend-1);
    if((seen&mask)!=0){-1}else{mmu_thumb_find(i+1,count,wanted,seen|mask,thumb)}
   }}
  }
 }
};
i32(i32,i32,i32) mmu_thumb=fn(count,side,profile){
 if(profile==14){mmu_thumb_find(0,count,side+1,0,-1)}else{-1}
};
unit() object_grip=fn{
 f64 w=scene.avatar_object_motion(7);
 if(w>0.002){out.motion(scene.avatar_object_motion(0),scene.avatar_object_motion(1),scene.avatar_object_motion(2),
   scene.avatar_object_motion(3),scene.avatar_object_motion(4),scene.avatar_object_motion(5),scene.avatar_object_motion(6),w,scene.avatar_object_motion(8));};
};
unit() debris_reach=fn{
 f64 w=scene.debris_status(11);
 if(w>0.0){out.debris(scene.debris_status(8),scene.debris_status(10),scene.debris_status(9),w);};
};
f64(f64,f64,f64,f64,f64) finger_bend=fn(open,rail,closure,controller,fit){open+rail+0.58*closure+controller*fit};
i32(i32,i32,i32) suit_joint_route=fn(op,tag,skin){
 if(op==0){(tag&3)-1}else{if(op==1){if((tag/4&7)!=0){1}else{0}}
 else{if(op==2){skin/32}else{1<<(skin%32)}}}
};
digit_input=extern wasm "apollo_digit_input" {f64(i32,i32) sample;};
f64(i32,i32,f64,f64) suit_digit_input=fn(tag,mounted,closure,fit){
 i32 joint=tag/4%8-1;
 i32 bend=tag/32%16;
 i32 held_index=tag/512%16;
 f64 opened=digit_input.sample(0,joint);
 f64 held=if(held_index==0){0.0}else{digit_input.sample(1,held_index-1)};
 f64 controller=if(mounted!=0&&bend!=0){digit_input.sample(2,bend-1)}else{0.0};
 finger_bend(opened,held,closure,controller,fit)
};

%%end
