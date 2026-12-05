%%start
math = namespace orbital "presentation.w";
detail_lod = namespace orbital "globe_tiles.w";
bridge = extern wasm "orbital" {
 unsafe unit(*?u8,i32) sky_art;
 unsafe unit(*?u8,i32) star_anchor_input;
 unsafe unit(*?u8,i32,i32,i32) star_anchor_upload;
};
i32 anchor_width=1280;
i32 anchor_height=640;
struct Anchors { u8[] lanes; }
# OWNERSHIP: The wire has one occupancy bit per pixel, then four byte planes
# OWNERSHIP: For the occupied pixels in row-major order. Missing pixels have word zero.
i64 mask_size=102400;
i64 pixel_count=819200;
i64(*Anchors,*!Anchors,i64,i64,i64,i64) expand_sparse=fn(wire,bytes,begin,end,taken,count){
 if(end-begin==1){
  u64 pixel=core.bitcast<u64>(begin);
  u8 bit=core.int_trunc<u8>(begin%8);
  u8 occupancy=(*wire).lanes[core.bitcast<u64>(begin/8)];
  bool filled=((occupancy>>bit)&1)!=0;
  u64 dest=pixel*4;
  if(filled&&taken>=count){-1}else{
   if(filled){
    u64 base=core.bitcast<u64>(mask_size+taken);
    u64 step=core.bitcast<u64>(count);
    (*bytes).lanes[dest]=(*wire).lanes[base];
    (*bytes).lanes[dest+1]=(*wire).lanes[base+step];
    (*bytes).lanes[dest+2]=(*wire).lanes[base+step*2];
    (*bytes).lanes[dest+3]=(*wire).lanes[base+step*3];
    taken+1
   }else{
    (*bytes).lanes[dest]=0;(*bytes).lanes[dest+1]=0;
    (*bytes).lanes[dest+2]=0;(*bytes).lanes[dest+3]=0;taken
   }
  }
 }else{
  i64 mid=begin+(end-begin)/2;
  i64 next=expand_sparse(wire,&!(*bytes),begin,mid,taken,count);
  if(next<0){-1}else{expand_sparse(wire,&!(*bytes),mid,end,next,count)}
 }
};
i32(i32) decode_anchors=fn(extent){
 i64 size=core.int_extend<i64>(extent);
 i64 payload=size-mask_size;
 if(payload<0||payload%4!=0||payload/4>pixel_count){0}else{
  u64 capacity=core.bitcast<u64>(size);
  u64 output_size=core.bitcast<u64>(pixel_count*4);
  u8[capacity] source;
  u8[output_size] storage;
  Anchors wire={.lanes=source;};
  Anchors bytes={.lanes=storage;};
  unsafe{bridge.star_anchor_input(&?wire.lanes[0],extent);};
  i64 count=payload/4;
  if(expand_sparse(&wire,&!bytes,0,pixel_count,0,count)!=count){0}else{
   unsafe{bridge.star_anchor_upload(&?bytes.lanes[0],core.int_trunc<i32>(pixel_count*4),anchor_width,anchor_height);};
   1
  }
 }
};
f64() reference_disc=fn{0.7962254705797849};
f64[57] packet=[
    0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,
    0.0,0.3,-5.0,6.4,14.0,
    0.76,0.57,-0.31,0.00372906,0.06104854,0.0009869,
    0.8124226,-0.5092981,0.2838750,0.5136543,0.8555399,0.0648896,-0.2759145,0.0930958,0.9566631,0.0,
    1.0,0.97,0.90,0.46,0.34,0.23,0.0,
    0.10,0.40,2.43,1.79,0.045,1.27,
    0.0,0.0,0.125,4.0,2.007843137,1.07,0.15,2.7,
    0.63,0.87,0.55,1.45,0.45,0.89
];
unit() publish=fn{
    f64 n=math.norm(0.48,0.35,0.80);
    f64 sx=0.48/n;f64 sy=0.35/n;f64 sz=0.80/n;
    f64 side=math.norm(sz,0.0,-sx);
    f64 xx=sz/side;f64 xz=-sx/side;
    packet[0]=sx;packet[1]=sy;packet[2]=sz;
    packet[3]=xx;packet[4]=0.0;packet[5]=xz;
    packet[6]=sy*xz;packet[7]=sz*xx-sx*xz;packet[8]=-sy*xx;
    packet[29]=reference_disc();
    packet[36]=detail_lod.detail_fade_end();
    packet[43]=core.sint_to_float<f64>(anchor_width);
    packet[44]=core.sint_to_float<f64>(anchor_height);
    unsafe {bridge.sky_art(core.pointer_cast<*?u8>(&?packet[0]),57);};
};
%%end
