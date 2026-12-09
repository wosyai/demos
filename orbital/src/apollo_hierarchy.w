%%start
input=extern wasm "apollo_hierarchy_input" {
 i32(i32,i32) read;
 unit(i32,i32,i32) write;
 unsafe unit(i32,i32,*?u8) matrix;
 unsafe unit(i32,i32,*?u8) publish;
};
# SOURCE: Columns 0–4 are row, traversal order, parent, cursor and subtree end.
# SOURCE: Columns 5–8 are roots, required nodes, edge offsets and flattened child IDs.
i32(i32) child_count=fn(node){
 i32 low=input.read(7,node);i32 high=input.read(7,node+1);
 if(low>=0&&high>=low){high-low}else{-1}
};
i32(i32,i32) child_at=fn(node,index){input.read(8,input.read(7,node)+index)};
unit(i32,i32,i32) entered=fn(node,parent,row){
 input.write(0,node,row);input.write(1,row,node);input.write(2,node,parent);input.write(3,node,0);
};
bool(i32,i32) unused_node=fn(n,limit){n>=0&&n<limit&&input.read(0,n)== -1};
i32(i32,i32,i32,i32) order_children=fn(node,lane,next,limit){
 i32 kids=child_count(node);
 if(kids<0){-1}else{if(lane<kids){
  i32 child=child_at(node,lane);
  if(!unused_node(child,limit)){-1}else{
   input.write(3,node,lane+1);entered(child,node,next);
   order_children(child,0,next+1,limit)
  }
 }else{
  input.write(4,node,next);
  i32 parent=input.read(2,node);
  if(parent<0){next}else{order_children(parent,input.read(3,parent),next,limit)}
 }}
};
i32(i32,i32,i32,i32) order_roots=fn(lane,count,next,limit){
 if(lane>=count){next}else{
  i32 node=input.read(5,lane);
  if(!unused_node(node,limit)){-1}else{
   entered(node,-1,next);
   i32 end=order_children(node,0,next+1,limit);
   if(end<0){-1}else{order_roots(lane+1,count,end,limit)}
  }
 }
};
bool(i32,i32,i32) all_required=fn(i,length,limit){
 if(i>=length){true}else{
  i32 node=input.read(6,i);
  node>=0&&node<limit&&input.read(0,node)>=0&&all_required(i+1,length,limit)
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
  i32 node=input.read(1,start);
  i32 parent=input.read(2,node);
  if(parent<0){unsafe{input.matrix(0,0,core.pointer_cast<*?u8>(&?outer[0]));};}
  else{unsafe{input.matrix(1,parent,core.pointer_cast<*?u8>(&?outer[0]));};};
  unsafe{input.matrix(2,node,core.pointer_cast<*?u8>(&?inner[0]));};
  multiply(0);
  unsafe{input.publish(1,node,core.pointer_cast<*?u8>(&?world[0]));};
  propagate(start+1,end);
 };
};
unit(i32) apply=fn(rows){propagate(0,rows);};
unit(i32) descendants=fn(node){
 i32 from=input.read(0,node);
 if(from>=0){propagate(from+1,input.read(4,node));};
};
%%end
