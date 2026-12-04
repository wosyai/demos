%%start
std=namespace std "bootstrap.w";
data=extern wasm "apollo_asset_buffer" {
 i32(i32) latin;
 i32(i32) word;
 i32(i32) hash_byte;
 i32(i32) joint;
 f32(i32) weight;
 unit(i32,i32) vertex;
 i32(i32) triangle_index;
 i32(i32) covered;
 unit(i32,i32,i32) keep;
};
std.utf8 left="Left";
std.utf8 right="Right";
std.utf8 lower="ArmLower";
std.utf8 upper="ArmUpper";
std.utf8 hand="Hand";
bool(std.utf8,i32,i32,i32) prefix_at=fn(prefix,offset,length,lane){
 if(core.int_extend<u64>(lane)>=prefix.length){true}else{
  offset+lane<length&&data.latin(offset+lane)==core.int_extend<i32>(
    unsafe{core.load<u8>(core.offset<u8>(prefix.data,core.int_extend<i64>(lane)))}
  )&&prefix_at(prefix,offset,length,lane+1)
 }
};
i32(i32) arm_joint=fn(length){
 i32 offset=if(prefix_at(left,0,length,0)){4}else{if(prefix_at(right,0,length,0)){5}else{0}};
 if(offset!=0&&(prefix_at(lower,offset,length,0)||prefix_at(upper,offset,length,0)||prefix_at(hand,offset,length,0))){1}else{0}
};
bool(std.utf8,i32,i32) exact=fn(needle,off,n){core.int_extend<u64>(n-off)==needle.length&&prefix_at(needle,off,n,0)};
bool(std.utf8,i32) ends=fn(needle,n){
 i32 off=n-core.int_trunc<i32>(needle.length);
 off>=0&&prefix_at(needle,off,n,0)
};
bool(i32,i32) contains_thumb=fn(i,n){
 if(i>=n){false}else{prefix_at("Thumb",i,n,0)||contains_thumb(i+1,n)}
};
i32(i32,i32) bend_slot=fn(off,n){
 if(exact("ThumbProximal",off,n)){1}else{if(exact("ThumbDistal",off,n)){2}else{if(exact("IndexProximal",off,n)){3}else{if(exact("IndexIntermediate",off,n)){4}else{if(exact("IndexDistal",off,n)){5}else{if(exact("MiddleProximal",off,n)){6}else{if(exact("MiddleIntermediate",off,n)){7}else{if(exact("MiddleDistal",off,n)){8}else{if(exact("RingProximal",off,n)){9}else{if(exact("RingIntermediate",off,n)){10}else{if(exact("RingDistal",off,n)){11}else{if(exact("LittleProximal",off,n)){12}else{if(exact("LittleIntermediate",off,n)){13}else{if(exact("LittleDistal",off,n)){14}else{0}}}}}}}}}}}}}}
};
i32(i32) glove_joint=fn(n){
 i32 side=if(prefix_at("LeftHand",0,n,0)){1}else{if(prefix_at("RightHand",0,n,0)){2}else{0}};
 if(side==0){0}else{
  bool thumb=contains_thumb(0,n);
  i32 t=if(thumb){if(ends("Proximal",n)){1}else{if(ends("Distal",n)){2}else{0}}}
   else{if(ends("Proximal",n)){3}else{if(ends("Intermediate",n)){4}else{if(ends("Distal",n)){5}else{0}}}};
  i32 off=if(side==1){8}else{9};
  i32 bend=bend_slot(off,n);
  i32 held=if(bend>=3&&bend<=11){bend-2}else{0};
  side+t*4+bend*32+held*512
 }
};
i32(i32) mmu_joint=fn(n){
 if(exact("LeftHandThumbMetacarpal",0,n)){1+8192}
 else{if(exact("RightHandThumbMetacarpal",0,n)){2+8192}else{glove_joint(n)}}
};
f32(i32,f32) add_weight=fn(index,total){if(data.joint(index)!=0){total+data.weight(index)}else{total}};
unit(i32,i32) vertices=fn(start,end){
 if(end-start>1){
  i32 mid=start+(end-start)/2;
  vertices(start,mid);vertices(mid,end);
 }else{if(start<end){
  i32 i=start*4;
  f32 weight=add_weight(i+3,add_weight(i+2,add_weight(i+1,add_weight(i,0.0))));
  data.vertex(start,if(core.float_extend<f64>(weight)>0.6){1}else{0});
 };};
};
unit(i32,i32) faces=fn(start,end){
 if(end-start>1){
  i32 mid=start+(end-start)/2;
  faces(start,mid);faces(mid,end);
 }else{if(start<end){
  i32 i=start*3;
  i32 a=data.triangle_index(i);i32 b=data.triangle_index(i+1);i32 c=data.triangle_index(i+2);
  if(data.covered(a)!=0&&data.covered(b)!=0&&data.covered(c)!=0){data.keep(a,b,c);};
 };};
};
i32(i32,i32,i32) sleeve=fn(joints,weights,indices){
 if(joints<0||weights!=joints||joints%4!=0||indices<0||indices%3!=0){0}else{
  vertices(0,joints/4);faces(0,indices/3);1
 }
};
bool(f64) integer=fn(x){
 x>=0.0&&x<=4294967295.0&&core.sint_to_float<f64>(core.float_to_sint_trunc<i64>(x))==x
};
f64(f64) word=fn(at){
 i32 offset=core.float_to_sint_trunc<i32>(if(at>2147483647.0){at-4294967296.0}else{at});
 i32 value=data.word(offset);
 if(value<0){4294967296.0+core.sint_to_float<f64>(value)}else{core.sint_to_float<f64>(value)}
};
f64(f64) glb_json_length=fn(size){
 if(!integer(size)||size<28.0){-1.0}else{
  if(word(0.0)!=1179937895.0||word(4.0)!=2.0||word(8.0)!=size||word(16.0)!=1313821514.0){-1.0}else{
   f64 json_length=word(12.0);
   if(json_length<4.0||json_length>size-28.0){-1.0}else{
    f64 header=json_length+20.0;
    if(word(header+4.0)!=5130562.0||word(header)>size-header-8.0){-1.0}else{json_length}
   }
  }
 }
};
f64(f64,i32) glb_section=fn(length,lane){
 if(lane==0){20.0}else{if(lane==1){length+28.0}else{word(length+20.0)}}
};
f64(f64,f64,f64,f64,f64,f64,f64,f64) accessor_start=fn(base,bin_size,view_offset,view_size,offset,count,element_size,stride){
 if(access(bin_size,view_offset,view_size,offset,count,element_size,stride)==0){-1.0}
 else{base+view_offset+offset}
};
i32(i32,f64) mesh_node=fn(with_mesh,skin){if(with_mesh!=0&&skin==0.0){1}else{0}};
i32(f64,f64,f64) byte_range=fn(size,offset,length){
 if(integer(offset)&&integer(length)&&offset<=size&&length<=size-offset){1}else{0}
};
i32(f64,f64,f64,f64,f64,f64,f64) access=fn(bin_size,view_offset,view_size,offset,count,element_size,stride){
 if(byte_range(bin_size,view_offset,view_size)==0||!integer(offset)||!integer(count)
   ||!integer(element_size)||element_size==0.0||(stride!=0.0&&stride!=element_size)){0}else{
  byte_range(view_size,offset,count*element_size)
 }
};
std.utf8 helmet_visor="helmet_visor";
std.utf8 helmet_shell="helmet_shell";
std.utf8 helmet_neck_ring="helmet_neck_ring";
std.utf8 helmet_visor_assembly="helmet_visor_assembly";
std.utf8 forearm_body="forearm_gauge_body";
std.utf8 forearm_face="forearm_gauge_face";
std.utf8 forearm_glass="forearm_gauge_glass";
std.utf8 forearm_ticks="forearm_gauge_ticks";
std.utf8 glove_tips="glove_fingertips";
std.utf8 glove="gloves";
std.utf8 wrist_rings="wrist_rings";
std.utf8 watch="wristwatch";
std.utf8 watch_glass="wristwatch_glass";
std.utf8 torso_arms="suit_torso_arms";
std.utf8 legs="suit_legs";
std.utf8 thigh_pockets="thigh_pockets";
std.utf8 thigh_flap="thigh_pocket_flap";
bool(std.utf8,i32) named=fn(token,length){
 token.length==core.int_extend<u64>(length)&&prefix_at(token,0,length,0)
};
std.utf8 glb_scalar="SCALAR";
std.utf8 glb_v2="VEC2";
std.utf8 glb_v3="VEC3";
std.utf8 glb_v4="VEC4";
std.utf8 glb_m4="MAT4";
i32(i32) glb_arity=fn(length){
 if(named(glb_scalar,length)){1}else{if(named(glb_v2,length)){2}else{
 if(named(glb_v3,length)){3}else{if(named(glb_v4,length)){4}else{if(named(glb_m4,length)){16}else{0}}}
 }}
};
f64(f64) component_width=fn(component){
 if(component==5121.0){1.0}else{if(component==5123.0){2.0}else{if(component==5125.0||component==5126.0){4.0}else{0.0}}}
};
f64(i32,f64,f64,i32,f64,f64,i32,f64,i32,f64,f64,f64,f64) checked_accessor=
fn(lane,base,bin_size,view_set,view_offset,view_size,offset_set,offset,stride_set,stride,count,arity,component){
 f64 relative=if(offset_set!=0){offset}else{0.0};
 f64 step=if(stride_set!=0){stride}else{0.0};
 f64 width=component_width(component)*arity;
 f64 start=accessor_start(base,bin_size,if(view_set!=0){view_offset}else{0.0},view_size,relative,count,width,step);
 if(start<0.0){-1.0}else{if(lane==0){start}else{count*arity}}
};
f64(f64,f64,i32,f64,f64) image_start=fn(base,bin_size,offset_set,offset,length){
 f64 relative=if(offset_set!=0){offset}else{0.0};
 if(byte_range(bin_size,relative,length)==0){-1.0}else{base+relative}
};
i32(f64) matrix_count=fn(length){core.float_to_sint_trunc<i32>(length/16.0)};
i32(i32,i32) matrix_lane=fn(index,lane){16*(index+lane)};
i32(i32) mesh_flags=fn(length){
 bool torso=named(torso_arms,length);
 bool near_visible=torso||named(forearm_body,length)||named(forearm_face,length)||named(forearm_glass,length)||
   named(forearm_ticks,length)||named(glove_tips,length)||named(glove,length)||named(wrist_rings,length)||
   named(watch,length)||named(watch_glass,length);
 bool fabric=torso||named(legs,length)||named(thigh_pockets,length)||named(thigh_flap,length);
 i32 enclosure=if(named(helmet_shell,length)){1}else{
  if(named(helmet_neck_ring,length)){2}else{if(named(helmet_visor_assembly,length)){3}else{0}}
 };
 (if(near_visible){1}else{0})+(if(torso){2}else{0})+(if(fabric){4}else{0})+
 (if(named(helmet_visor,length)){8}else{0})+16*enclosure
};
u8[32] authored_hash=[235,17,188,201,167,196,129,112,53,221,220,92,182,248,94,151,158,78,162,204,233,242,131,118,30,3,246,166,1,44,121,193];
bool(u64) correct_hash=fn(lane){
 if(lane==32){true}else{
  data.hash_byte(core.int_trunc<i32>(lane))==core.int_extend<i32>(authored_hash[lane])&&correct_hash(lane+1)
 }
};
i32(i32) registered=fn(length){if(length==32&&correct_hash(0)){1}else{0}};
%%end
