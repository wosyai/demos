%%start
input=extern wasm "apollo_hierarchy_input" {
 i32(i32) root;
 i32(i32) child_count;
 i32(i32,i32) child;
 i32(i32) required_at;
 i32(i32) row_of;
 i32(i32) node_at;
 i32(i32) parent;
 i32(i32) retry_child;
 i32(i32) end_row;
 unit(i32,i32,i32) entered;
 unit(i32,i32) advanced;
 unit(i32,i32) completed;
 unsafe unit(*?u8) root_matrix;
 unsafe unit(i32,*?u8) world_matrix;
 unsafe unit(i32,*?u8) local_matrix;
 unsafe unit(i32,*?u8) publish;
};
bool(i32,i32) unused_node=fn(n,limit){n>=0&&n<limit&&input.row_of(n)== -1};
i32(i32,i32,i32,i32) order_children=fn(node,lane,next,limit){
 i32 kids=input.child_count(node);
 if(kids<0){-1}else{if(lane<kids){
  i32 child=input.child(node,lane);
  if(!unused_node(child,limit)){-1}else{
   input.advanced(node,lane+1);input.entered(child,node,next);
   order_children(child,0,next+1,limit)
  }
 }else{
  input.completed(node,next);
  i32 parent=input.parent(node);
  if(parent<0){next}else{order_children(parent,input.retry_child(parent),next,limit)}
 }}
};
i32(i32,i32,i32,i32) order_roots=fn(lane,count,next,limit){
 if(lane>=count){next}else{
  i32 node=input.root(lane);
  if(!unused_node(node,limit)){-1}else{
   input.entered(node,-1,next);
   i32 end=order_children(node,0,next+1,limit);
   if(end<0){-1}else{order_roots(lane+1,count,end,limit)}
  }
 }
};
bool(i32,i32,i32) all_required=fn(i,length,limit){
 if(i>=length){true}else{
  i32 node=input.required_at(i);
  node>=0&&node<limit&&input.row_of(node)>=0&&all_required(i+1,length,limit)
 }
};
i32(i32,i32,i32) prepare=fn(nodes,roots,required){
 if(nodes<=0||roots<=0||roots>nodes||required<0){-1}else{
  i32 rows=order_roots(0,roots,0,nodes);
  if(rows<0||!all_required(0,required,nodes)){-1}else{rows}
 }
};
f64[16] outer=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
f64[16] inner=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
f64[16] world=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
unit(u64) multiply=fn(lane){
 if(lane<16){
  u64 row=lane%4;u64 col=lane-row;
  world[lane]=outer[row]*inner[col]+outer[row+4]*inner[col+1]+
   outer[row+8]*inner[col+2]+outer[row+12]*inner[col+3];
  multiply(lane+1);
 };
};
unit(i32,i32) propagate=fn(start,end){
 if(start<end){
  i32 node=input.node_at(start);
  i32 parent=input.parent(node);
  if(parent<0){unsafe{input.root_matrix(core.pointer_cast<*?u8>(&?outer[0]));};}
  else{unsafe{input.world_matrix(parent,core.pointer_cast<*?u8>(&?outer[0]));};};
  unsafe{input.local_matrix(node,core.pointer_cast<*?u8>(&?inner[0]));};
  multiply(0);
  unsafe{input.publish(node,core.pointer_cast<*?u8>(&?world[0]));};
  propagate(start+1,end);
 };
};
unit(i32) apply=fn(rows){propagate(0,rows);};
unit(i32) descendants=fn(node){
 i32 from=input.row_of(node);
 if(from>=0){propagate(from+1,input.end_row(node));};
};
%%end
