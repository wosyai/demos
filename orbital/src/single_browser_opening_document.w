%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
text=namespace orbital "browser_cross_memory_text.w";

# SOURCE: Plain document effects from the canonical opening selector.
# OWNERSHIP: This port reads from the retained selector memory only; it
# OWNERSHIP: never receives browser memory addresses or evaluates HTML.
i32 memory=0;
i32 decoder=0;
i32[3] media=[0,0,0];
i32(i32) attach=fn(owner){
 if(owner<=1||memory>1){0}else{
  i32 view=io.get(owner,"memory");
  if(view<=1){io.release(view);0}else{
   i32 codec=text.decoder();
   if(codec<=1){io.release(codec);io.release(view);0}else{memory=view;decoder=codec;1}
  }
 }
};
i32(i32,i32,i32) read=fn(address,count,bound){
 if(count<0||count>bound){0}else{text.read(decoder,memory,address,count)}
};
i32(i32,i32) element=fn(address,count){
 i32 key=read(address,count,256);
 i32 node=if(key>1){
  i32 document=io.root(0);
  i32 found=io.call1(document,"getElementById",io.handle(key));
  io.release(document);found
 }else{0};
 io.release(key);node
};
unit(i32,i32) title=fn(address,count){
 i32 value=read(address,count,16384);
 if(value>1){i32 doc=io.root(0);io.set(doc,"title",value);io.release(doc);};
 io.release(value);
};
unit(i32,i32,i32,i32) set_text=fn(target,size,address,count){
 i32 node=element(target,size);i32 value=read(address,count,16384);
 if(node>1&&value>1){io.set(node,"textContent",value);};
 io.release(value);io.release(node);
};
i32(i32,i32) has_text=fn(address,count){
 i32 node=element(address,count);
 i32 value=if(node>1){io.get(node,"textContent")}else{0};
 i32 exists=if(value>1&&io.utf8_length(value)>0){1}else{0};
 io.release(value);io.release(node);exists
};
unit(i32,i32,i32) declare_media=fn(slot,address,count){
 if(slot==1||slot==2){
  i32 query=read(address,count,256);
  if(query>1){
   i32 win=io.root(1);i32 method=io.get(win,"matchMedia");
   if(method>1){
    i32 value=io.call1(win,"matchMedia",io.handle(query));
    u64 lane=core.int_extend<u64>(slot);
    io.release(media[lane]);media[lane]=value;
   };
   io.release(method);io.release(win);
  };
  io.release(query);
 };
};
i32(i32) media_matches=fn(slot){
 if(slot!=1&&slot!=2){0}else{
  i32 row=media[core.int_extend<u64>(slot)];
  i32 matches=if(row>1){io.get(row,"matches")}else{0};
  i32 active=if(matches==3){1}else{0};io.release(matches);active
 }
};
%%end
