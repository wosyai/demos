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
u8(*?u8,i64) anchor_read=fn(bytes,at){unsafe{core.load<u8>(core.offset<u8>(bytes,at))}};
unit(*?u8,i64,i64,i64) expand_anchors=fn(bytes,begin,end,stride){
 if(begin<end){
  i64 span=end-begin;
  if(span==1){
   u16 a=core.int_extend<u16>(anchor_read(bytes,begin));
   u16 b=core.int_extend<u16>(anchor_read(bytes,begin-stride));
   *!u8 dst=unsafe{core.pointer_cast<*!u8>(core.offset<u8>(bytes,begin))};
   u16 combined=a+b;
   *dst=core.int_trunc<u8>(combined);
  }else{
   i64 mid=begin+(end-begin)/2;
   expand_anchors(bytes,begin,mid,stride);expand_anchors(bytes,mid,end,stride);
  };
 };
};
i32(i32) decode_anchors=fn(extent){
 i32 stride=anchor_width*4;
 if(extent!=stride*anchor_height){0}else{
  u64 storage=core.int_extend<u64>(extent);
  *?u8 bytes=unsafe{core.alloc(storage,1)};
  if(bytes==null){0}else{
   unsafe{bridge.star_anchor_input(bytes,extent);};
   expand_anchors(bytes,core.int_extend<i64>(stride),core.int_extend<i64>(extent),core.int_extend<i64>(stride));
   unsafe{bridge.star_anchor_upload(bytes,extent,anchor_width,anchor_height);core.free(bytes);};
   1
  }
 }
};
f64() reference_disc=fn{0.7962254705797849};
f64[51] packet=[
    0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,
    0.0,0.3,-5.0,6.4,14.0,
    0.76,0.57,-0.31,0.00372906,0.06104854,0.0009869,
    0.8124226,-0.5092981,0.2838750,0.5136543,0.8555399,0.0648896,-0.2759145,0.0930958,0.9566631,0.0,
    1.0,0.97,0.90,0.46,0.34,0.23,0.0,
    0.10,0.40,2.43,1.79,0.045,1.27,
    0.0,0.0,0.125,4.0,2.007843137,1.07,0.15,2.7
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
    unsafe {bridge.sky_art(core.pointer_cast<*?u8>(&?packet[0]),51);};
};
%%end
