%%start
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
struct copy Token { u8[24] data; u64 length; }
Token left={.data=[76,101,102,116,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];.length=4;};
Token right={.data=[82,105,103,104,116,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];.length=5;};
Token lower={.data=[65,114,109,76,111,119,101,114,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];.length=8;};
Token upper={.data=[65,114,109,85,112,112,101,114,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];.length=8;};
Token hand={.data=[72,97,110,100,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];.length=4;};
Token helmet_visor={.data=[104,101,108,109,101,116,95,118,105,115,111,114,0,0,0,0,0,0,0,0,0,0,0,0];.length=12;};
Token helmet_shell={.data=[104,101,108,109,101,116,95,115,104,101,108,108,0,0,0,0,0,0,0,0,0,0,0,0];.length=12;};
Token helmet_neck_ring={.data=[104,101,108,109,101,116,95,110,101,99,107,95,114,105,110,103,0,0,0,0,0,0,0,0];.length=16;};
Token helmet_visor_assembly={.data=[104,101,108,109,101,116,95,118,105,115,111,114,95,97,115,115,101,109,98,108,121,0,0,0];.length=21;};
Token forearm_body={.data=[102,111,114,101,97,114,109,95,103,97,117,103,101,95,98,111,100,121,0,0,0,0,0,0];.length=18;};
Token forearm_face={.data=[102,111,114,101,97,114,109,95,103,97,117,103,101,95,102,97,99,101,0,0,0,0,0,0];.length=18;};
Token forearm_glass={.data=[102,111,114,101,97,114,109,95,103,97,117,103,101,95,103,108,97,115,115,0,0,0,0,0];.length=19;};
Token forearm_ticks={.data=[102,111,114,101,97,114,109,95,103,97,117,103,101,95,116,105,99,107,115,0,0,0,0,0];.length=19;};
Token glove_tips={.data=[103,108,111,118,101,95,102,105,110,103,101,114,116,105,112,115,0,0,0,0,0,0,0,0];.length=16;};
Token glove={.data=[103,108,111,118,101,115,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];.length=6;};
Token wrist_rings={.data=[119,114,105,115,116,95,114,105,110,103,115,0,0,0,0,0,0,0,0,0,0,0,0,0];.length=11;};
Token watch={.data=[119,114,105,115,116,119,97,116,99,104,0,0,0,0,0,0,0,0,0,0,0,0,0,0];.length=10;};
Token watch_glass={.data=[119,114,105,115,116,119,97,116,99,104,95,103,108,97,115,115,0,0,0,0,0,0,0,0];.length=16;};
Token torso_arms={.data=[115,117,105,116,95,116,111,114,115,111,95,97,114,109,115,0,0,0,0,0,0,0,0,0];.length=15;};
Token legs={.data=[115,117,105,116,95,108,101,103,115,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];.length=9;};
Token thigh_pockets={.data=[116,104,105,103,104,95,112,111,99,107,101,116,115,0,0,0,0,0,0,0,0,0,0,0];.length=13;};
Token thigh_flap={.data=[116,104,105,103,104,95,112,111,99,107,101,116,95,102,108,97,112,0,0,0,0,0,0,0];.length=17;};
Token glb_scalar={.data=[83,67,65,76,65,82,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];.length=6;};
Token glb_v2={.data=[86,69,67,50,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];.length=4;};
Token glb_v3={.data=[86,69,67,51,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];.length=4;};
Token glb_v4={.data=[86,69,67,52,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];.length=4;};
Token glb_m4={.data=[77,65,84,52,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];.length=4;};
Token distal_token={.data=[68,105,115,116,97,108,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];.length=6;};
Token indexdistal_token={.data=[73,110,100,101,120,68,105,115,116,97,108,0,0,0,0,0,0,0,0,0,0,0,0,0];.length=11;};
Token indexintermediate_token={.data=[73,110,100,101,120,73,110,116,101,114,109,101,100,105,97,116,101,0,0,0,0,0,0,0];.length=17;};
Token indexproximal_token={.data=[73,110,100,101,120,80,114,111,120,105,109,97,108,0,0,0,0,0,0,0,0,0,0,0];.length=13;};
Token intermediate_token={.data=[73,110,116,101,114,109,101,100,105,97,116,101,0,0,0,0,0,0,0,0,0,0,0,0];.length=12;};
Token lefthand_token={.data=[76,101,102,116,72,97,110,100,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];.length=8;};
Token lefthandthumbmetacarpal_token={.data=[76,101,102,116,72,97,110,100,84,104,117,109,98,77,101,116,97,99,97,114,112,97,108,0];.length=23;};
Token littledistal_token={.data=[76,105,116,116,108,101,68,105,115,116,97,108,0,0,0,0,0,0,0,0,0,0,0,0];.length=12;};
Token littleintermediate_token={.data=[76,105,116,116,108,101,73,110,116,101,114,109,101,100,105,97,116,101,0,0,0,0,0,0];.length=18;};
Token littleproximal_token={.data=[76,105,116,116,108,101,80,114,111,120,105,109,97,108,0,0,0,0,0,0,0,0,0,0];.length=14;};
Token middledistal_token={.data=[77,105,100,100,108,101,68,105,115,116,97,108,0,0,0,0,0,0,0,0,0,0,0,0];.length=12;};
Token middleintermediate_token={.data=[77,105,100,100,108,101,73,110,116,101,114,109,101,100,105,97,116,101,0,0,0,0,0,0];.length=18;};
Token middleproximal_token={.data=[77,105,100,100,108,101,80,114,111,120,105,109,97,108,0,0,0,0,0,0,0,0,0,0];.length=14;};
Token proximal_token={.data=[80,114,111,120,105,109,97,108,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];.length=8;};
Token righthand_token={.data=[82,105,103,104,116,72,97,110,100,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];.length=9;};
Token righthandthumbmetacarpal_token={.data=[82,105,103,104,116,72,97,110,100,84,104,117,109,98,77,101,116,97,99,97,114,112,97,108];.length=24;};
Token ringdistal_token={.data=[82,105,110,103,68,105,115,116,97,108,0,0,0,0,0,0,0,0,0,0,0,0,0,0];.length=10;};
Token ringintermediate_token={.data=[82,105,110,103,73,110,116,101,114,109,101,100,105,97,116,101,0,0,0,0,0,0,0,0];.length=16;};
Token ringproximal_token={.data=[82,105,110,103,80,114,111,120,105,109,97,108,0,0,0,0,0,0,0,0,0,0,0,0];.length=12;};
Token thumb_token={.data=[84,104,117,109,98,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];.length=5;};
Token thumbdistal_token={.data=[84,104,117,109,98,68,105,115,116,97,108,0,0,0,0,0,0,0,0,0,0,0,0,0];.length=11;};
Token thumbproximal_token={.data=[84,104,117,109,98,80,114,111,120,105,109,97,108,0,0,0,0,0,0,0,0,0,0,0];.length=13;};
bool(Token,i32,i32,i32) prefix_at=fn(prefix,offset,length,lane){
 if(core.int_extend<u64>(lane)>=prefix.length){true}else{
  offset+lane<length&&data.latin(offset+lane)==core.int_extend<i32>(
    prefix.data[core.int_extend<u64>(lane)]
  )&&prefix_at(prefix,offset,length,lane+1)
 }
};
i32(i32) arm_joint=fn(length){
 i32 offset=if(prefix_at(left,0,length,0)){4}else{if(prefix_at(right,0,length,0)){5}else{0}};
 if(offset!=0&&(prefix_at(lower,offset,length,0)||prefix_at(upper,offset,length,0)||prefix_at(hand,offset,length,0))){1}else{0}
};
bool(Token,i32,i32) exact=fn(needle,off,n){core.int_extend<u64>(n-off)==needle.length&&prefix_at(needle,off,n,0)};
bool(Token,i32) ends=fn(needle,n){
 i32 off=n-core.int_trunc<i32>(needle.length);
 off>=0&&prefix_at(needle,off,n,0)
};
bool(i32,i32) contains_thumb=fn(i,n){
 if(i>=n){false}else{prefix_at(thumb_token,i,n,0)||contains_thumb(i+1,n)}
};
i32(i32,i32) bend_slot=fn(off,n){
 if(exact(thumbproximal_token,off,n)){1}else{if(exact(thumbdistal_token,off,n)){2}else{if(exact(indexproximal_token,off,n)){3}else{if(exact(indexintermediate_token,off,n)){4}else{if(exact(indexdistal_token,off,n)){5}else{if(exact(middleproximal_token,off,n)){6}else{if(exact(middleintermediate_token,off,n)){7}else{if(exact(middledistal_token,off,n)){8}else{if(exact(ringproximal_token,off,n)){9}else{if(exact(ringintermediate_token,off,n)){10}else{if(exact(ringdistal_token,off,n)){11}else{if(exact(littleproximal_token,off,n)){12}else{if(exact(littleintermediate_token,off,n)){13}else{if(exact(littledistal_token,off,n)){14}else{0}}}}}}}}}}}}}}
};
i32(i32) glove_joint=fn(n){
 i32 side=if(prefix_at(lefthand_token,0,n,0)){1}else{if(prefix_at(righthand_token,0,n,0)){2}else{0}};
 if(side==0){0}else{
  bool thumb=contains_thumb(0,n);
  i32 t=if(thumb){if(ends(proximal_token,n)){1}else{if(ends(distal_token,n)){2}else{0}}}
   else{if(ends(proximal_token,n)){3}else{if(ends(intermediate_token,n)){4}else{if(ends(distal_token,n)){5}else{0}}}};
  i32 off=if(side==1){8}else{9};
  i32 bend=bend_slot(off,n);
  i32 held=if(bend>=3&&bend<=11){bend-2}else{0};
  side+t*4+bend*32+held*512
 }
};
i32(i32) mmu_joint=fn(n){
 if(exact(lefthandthumbmetacarpal_token,0,n)){1+8192}
 else{if(exact(righthandthumbmetacarpal_token,0,n)){2+8192}else{glove_joint(n)}}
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
bool(Token,i32) named=fn(token,length){
 token.length==core.int_extend<u64>(length)&&prefix_at(token,0,length,0)
};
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
