%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";

# OWNERSHIP: The working Flight Session requests the opening commit only
# OWNERSHIP: after a drawn frame and valid GPU receipt. The selector owns both
# OWNERSHIP: the document transition and the existing running announcement.
i32(i32) publish=fn(selector){
 if(selector<=1){0}else{
  io.release(io.call1(selector,"opening_host_status",io.scalar(4.0)));
  i32 document=io.root(0);i32 root=io.get(document,"documentElement");
  i32 key=io.string("data-wosy-opening");
  i32 state=if(root>1){io.call1(root,"getAttribute",io.handle(key))}else{0};
  bool transitioned=root>1&&state==1;
  io.release(state);io.release(key);io.release(root);io.release(document);
  if(transitioned){
   io.release(io.call2(selector,"opening_signal",io.scalar(0.0),io.scalar(0.0)));
   1
  }else{0}
 }
};
%%end
