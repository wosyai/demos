%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
rows=namespace orbital "single_browser_relay_hierarchy.w";

# SOURCE: Relay’s Apollo palette computes the actual matrices; this scoped port
# SOURCE: transfers joint and inverse records from the rendered original model.
i32 memory=0;
i32 joint_rows=0;
i32 joint_order=0;
i32 inverse_rows=0;
i32 output=0;
bool failed=false;
bool wrote=false;
i32(i32,i32,i32,i32,i32) begin=fn(relay,joints,order,inverse,target){
 if(memory>1||relay<=1||joints<=1||order<=1||inverse<=1||target<=1){0}else{
  i32 view=io.get(relay,"memory");
  if(view<=1||!rows.contains(order,83)||rows.contains(order,84)||
   !rows.contains(inverse,83)||rows.contains(inverse,84)||!rows.contains(target,1343)||rows.contains(target,1344)){
   io.release(view);0
  }else{
   memory=view;joint_rows=io.retain(joints);joint_order=io.retain(order);
   inverse_rows=io.retain(inverse);output=io.retain(target);failed=false;wrote=false;1
  }
 }
};
i32() end=fn{
 if(memory<=1){0}else{
  io.release(output);io.release(inverse_rows);io.release(joint_order);io.release(joint_rows);io.release(memory);
  memory=0;joint_rows=0;joint_order=0;inverse_rows=0;output=0;
  i32 result=if(!failed&&wrote){1}else{0};failed=false;wrote=false;result
 }
};
unit(i32,i32,i32,i32,i32) inspect_banks=fn(world,inv,skin,count,lanes){
 if(memory>1){
  i32 first=rows.borrowed_view(memory,world,count,5,8);
  i32 second=rows.borrowed_view(memory,inv,count,5,8);
  i32 third=rows.borrowed_view(memory,skin,count,4,4);
  if(first<=1||second<=1||third<=1||count!=1344||lanes!=16){failed=true;};
  io.release(third);io.release(second);io.release(first);
 };
};
i32(i32,i32) row16=fn(group,index){
 i32 item=rows.item(group,index);
 if(item>1&&rows.contains(item,15)&&!rows.contains(item,16)){item}else{io.release(item);0}
};
unit(i32,i32,i32,i32) source_joint=fn(index,world,inv,lanes){
 if(memory>1&&!failed){
  i32 actual=rows.item(joint_order,index);
  f64 number=if(actual>1){io.numeric(actual)}else{-1.0};
  i32 small=if(number>=0.0&&number<=2147483647.0){core.float_to_sint_trunc<i32>(number)}else{-1};
  i32 local_index=if(small>=0&&core.sint_to_float<f64>(small)==number){small}else{-1};
  i32 left=row16(joint_rows,local_index);i32 right=row16(inverse_rows,index);
  i32 left_view=rows.borrowed_view(memory,world,lanes,5,8);i32 right_view=rows.borrowed_view(memory,inv,lanes,5,8);
  if(lanes==16&&left>1&&right>1&&left_view>1&&right_view>1){
   io.release(io.call1(left_view,"set",io.handle(left)));
   io.release(io.call1(right_view,"set",io.handle(right)));
  }else{failed=true;};
  io.release(right_view);io.release(left_view);io.release(right);io.release(left);io.release(actual);
 };
};
unit(i32,i32) skin_packet=fn(address,count){
 if(memory>1&&!failed){
  i32 result=rows.borrowed_view(memory,address,count,4,4);
  if(result>1&&count==1344){
   io.release(io.call1(output,"set",io.handle(result)));wrote=true;
  }else{failed=true;};
  io.release(result);
 };
};
bool(i32,i32) bind=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 packet=wasm.import_object();
  bool complete=wasm.export_install(packet,"banks",owner,"opening_palette_banks")&&
   wasm.export_install(packet,"source_joint",owner,"opening_palette_source_joint")&&
   wasm.export_install(packet,"skin_packet",owner,"opening_palette_skin_packet")&&
   wasm.namespace_install(imports,"apollo_palette_view",packet);
  io.release(packet);complete
 }
};
%%end
