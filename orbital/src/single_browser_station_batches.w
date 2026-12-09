%%start
gpu=namespace orbital "single_webgl.w";
transfers=namespace orbital "single_browser_mesh.w";
i32[4] vertex_arrays=[0,0,0,0];
i32[4] vertex_buffers=[0,0,0,0];
i32[4] index_buffers=[0,0,0,0];
i32[4] ranges=[0,0,0,0];
u64 published_revision=0;
u64() revision=fn{published_revision};
i32 room_words=0;
i32 room_indices=0;
unit(i32,u64) setup_slot=fn(device,slot){
 vertex_arrays[slot]=gpu.new_array(device);
 vertex_buffers[slot]=gpu.new_buffer(device);
 index_buffers[slot]=gpu.new_buffer(device);
 gpu.vertex_array(device,vertex_arrays[slot]);
 gpu.bind_buffer(device,34962.0,vertex_buffers[slot]);
 gpu.vertex_attribute(device,0.0,3.0,5126.0,false,32.0,0.0);
 gpu.vertex_attribute(device,1.0,3.0,5126.0,false,32.0,12.0);
 gpu.vertex_attribute(device,2.0,2.0,5126.0,false,32.0,24.0);
};
unit(i32) setup=fn(device){setup_slot(device,0);setup_slot(device,1);setup_slot(device,2);setup_slot(device,3);};
u64(i32) batch=fn(kind){
 if(kind==7){3}else{if(kind==8){2}else{if(kind==0){1}else{0}}}
};
bool(transfers.MeshReceipt) room_update=fn(row){
 i64 end=core.int_extend<i64>(row.base)+core.int_extend<i64>(row.words/8);
 i64 tail=core.int_extend<i64>(row.start)+core.int_extend<i64>(row.indices);
 row.base>=0&&row.start>=0&&room_words>0&&room_indices>0&&end<=core.int_extend<i64>(room_words/8)&&tail<=core.int_extend<i64>(room_indices)
};
i32(i32,i32,i32,transfers.MeshReceipt) receive=fn(device,memory,kind,row){
 if(kind<0||kind>8){0}else{
  u64 slot=batch(kind);
  bool partial=kind>=2&&kind<=6;
  if((partial&&!room_update(row))||row.indices<=0){0}else{
   i32 mode=if(partial){2}else{1};
   i32 accepted=transfers.upload_from_engine(device,vertex_arrays[slot],vertex_buffers[slot],index_buffers[slot],memory,row,mode);
   if(accepted==1){published_revision=published_revision+1;};
   if(accepted==1&&!partial){
    ranges[slot]=row.indices;
    if(slot==0){room_words=row.words;room_indices=row.indices;};
   };
   accepted
  }
 }
};
unit(i32,u64) draw_slot=fn(device,slot){
 if(ranges[slot]>0){
  gpu.vertex_array(device,vertex_arrays[slot]);
  gpu.draw_elements(device,4.0,core.sint_to_float<f64>(ranges[slot]),5123.0,0.0);
 };
};
unit(i32) draw_all=fn(device){draw_slot(device,0);draw_slot(device,1);draw_slot(device,2);draw_slot(device,3);};
%%end
