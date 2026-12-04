%%start
bridge=extern wasm "apollo_palette_view" {
 unsafe unit(*?u8,*?u8,*?u8,i32,i32) banks;
 unsafe unit(i32,*?u8,*?u8,i32) source_joint;
 unsafe unit(*?u8,i32) skin_packet;
};
f64[16] zero64=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
f32[16] zero32=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
f64[16][84] skeleton=[zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64];
f64[16][84] inverse=[zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64,zero64];
f32[16][84] skin=[zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32,zero32];
unit() banks=fn{
 unsafe{bridge.banks(core.pointer_cast<*?u8>(&?skeleton[0][0]),core.pointer_cast<*?u8>(&?inverse[0][0]),core.pointer_cast<*?u8>(&?skin[0][0]),84*16,16);};
};
unit(u64,u64) fill=fn(j,lane){
 if(lane<16){
  u64 row=lane%4;u64 col=lane-row;
  f64 value=skeleton[j][row]*inverse[j][col]+skeleton[j][row+4]*inverse[j][col+1]
    +skeleton[j][row+8]*inverse[j][col+2]+skeleton[j][row+12]*inverse[j][col+3];
  skin[j][lane]=core.float_trunc<f32>(value);
  fill(j,lane+1);
 };
};
unit(u64) multiply=fn(j){
 if(j<84){fill(j,0);multiply(j+1);};
};
unit(u64) ingest=fn(j){
 if(j<84){
  unsafe{bridge.source_joint(core.int_trunc<i32>(j),core.pointer_cast<*?u8>(&?skeleton[j][0]),core.pointer_cast<*?u8>(&?inverse[j][0]),16);};
  ingest(j+1);
 };
};
unit() assembled=fn{
 ingest(0);multiply(0);
 unsafe{bridge.skin_packet(core.pointer_cast<*?u8>(&?skin[0][0]),84*16);};
};
%%end
