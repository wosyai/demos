%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
text=namespace orbital "browser_cross_memory_text.w";

# SOURCE: Named shader packet lanes and includes for the real opening selector.
# OWNERSHIP: All browser values belong to one transaction, with explicit bounds.
i32 memory=0;
i32 decoder=0;
i32[32] include_keys=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
i32[32] include_values=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
i32[32] packet_keys=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
i32[32] packet_values=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
u64 includes=0;
u64 packets=0;
i32(i32) attach=fn(selector){
 if(selector<=1||memory>1){0}else{
  i32 view=io.get(selector,"memory");i32 codec=text.decoder();
  if(view<=1||codec<=1){io.release(codec);io.release(view);0}
  else{memory=view;decoder=codec;1}
 }
};
i32(i32) boxed=fn(value){
 i32 constructor_handle=io.root(25);
 i32 result=if(constructor_handle>1&&value>1){io.construct1(constructor_handle,io.handle(value))}else{0};
 io.release(constructor_handle);result
};
i32(i32) length=fn(value){
 if(value<=1){-1}else{
  i32 count=io.get(value,"length");f64 number=io.numeric(count);io.release(count);
  if(number>=0.0&&number<=65536.0){core.float_to_sint_trunc<i32>(number)}else{-1}
 }
};
i32(i32,i32) unit_at=fn(value,lane){
 i32 raw=io.call1(value,"charCodeAt",io.scalar(core.sint_to_float<f64>(lane)));
 f64 out=io.numeric(raw);io.release(raw);
 if(out>=0.0&&out<=65535.0){core.float_to_sint_trunc<i32>(out)}else{-1}
};
bool(i32,i32,i32) alpha=fn(value,lane,extent){
 if(lane==extent){true}else{
  i32 code=unit_at(value,lane);
  ((code>=65&&code<=90)||(code>=97&&code<=122))&&alpha(value,lane+1,extent)
 }
};
bool(i32,i32) equals=fn(box,key){
 i32 right=boxed(key);
 i32 hit=if(right>1){io.call1(box,"indexOf",io.handle(key))}else{0};
 bool match=right>1&&hit>1&&io.numeric(hit)==0.0&&length(box)==length(right);
 io.release(hit);io.release(right);match
};
i32(i32,bool,u64) lookup=fn(box,pkt,index){
 u64 total=if(pkt){packets}else{includes};
 if(index==total){0}else{
  i32 key=if(pkt){packet_keys[index]}else{include_keys[index]};
  if(equals(box,key)){if(pkt){packet_values[index]}else{include_values[index]}}
  else{lookup(box,pkt,index+1)}
 }
};
bool(i32,i32,i32,bool) declare=fn(address,count,value,pkt){
 if(count<1||count>128||value<=1){false}else{
  i32 key=text.read(decoder,memory,address,count);
  i32 box=boxed(key);
  bool valid=box>1&&length(box)==count&&alpha(box,0,count)&&lookup(box,pkt,0)<=1;
  io.release(box);
  if(valid&&((pkt&&packets<32)||(!pkt&&includes<32))){
   if(pkt){packet_keys[packets]=key;packet_values[packets]=io.retain(value);packets=packets+1;}
   else{include_keys[includes]=key;include_values[includes]=io.retain(value);includes=includes+1;};
   true
  }else{io.release(key);false}
 }
};
i32(i32,i32) find=fn(box,key){
 i32 hit=io.call1(box,"indexOf",io.handle(key));
 f64 out=io.numeric(hit);io.release(hit);
 if(out>=0.0&&out<=65536.0){core.float_to_sint_trunc<i32>(out)}else{-1}
};
i32(i32,i32,i32) slice_value=fn(box,first,last){
 io.call2(box,"slice",io.scalar(core.sint_to_float<f64>(first)),io.scalar(core.sint_to_float<f64>(last)))
};
i32(i32,i32,i32,i32) integer_at=fn(box,index,extent,current){
 if(index==extent){current}else{
  i32 code=unit_at(box,index);
  if(index>=5||code<48||code>57){-1}else{integer_at(box,index+1,extent,current*10+code-48)}
 }
};
i32(i32,i32) parse_number=fn(row,lane){
 i32 part=io.call1(row,"at",io.scalar(core.sint_to_float<f64>(lane)));
 i32 box=boxed(part);i32 extent=length(box);
 i32 out=if(extent>0){integer_at(box,0,extent,0)}else{-1};
 io.release(box);io.release(part);out
};
bool(i32,i32,i32,i32,i32) packet_lanes=fn(output,packet,first,extent,places){
 if(extent==0){true}else{
  i32 raw=io.call1(packet,"at",io.scalar(core.sint_to_float<f64>(first)));
  i32 number_type=io.root(26);
  i32 finite=if(raw>3&&number_type>1){io.call1(number_type,"isFinite",io.handle(raw))}else{0};
  bool success=if(finite==3){
   i32 number=io.construct1(number_type,io.handle(raw));
   i32 rendered=io.call1(number,"toFixed",io.scalar(core.sint_to_float<f64>(places)));
   io.release(io.call1(output,"push",io.handle(rendered)));
   io.release(rendered);io.release(number);true
  }else{false};
  io.release(finite);io.release(number_type);io.release(raw);
  success&&packet_lanes(output,packet,first+1,extent-1,places)
 }
};
i32(i32,i32,i32,i32) render_packet=fn(packet,first,extent,places){
 if(packet<=1||first<0||extent<=0||extent>256||places<0||places>100){0}else{
  i32 end=io.get(packet,"length");f64 count=io.numeric(end);io.release(end);
  if(!(count>=core.sint_to_float<f64>(first+extent))){0}else{
   i32 empty=io.string("");i32 parts=io.list1(io.handle(empty));
   io.release(io.call0(parts,"pop"));
   bool ok=packet_lanes(parts,packet,first,extent,places);
   i32 comma=io.string(",");
   i32 out=if(ok){io.call1(parts,"join",io.handle(comma))}else{0};
   io.release(comma);io.release(parts);io.release(empty);out
  }
 }
};
i32(i32) render_marker=fn(marker){
 i32 box=boxed(marker);i32 colon=io.string(":");
 i32 fields=io.call1(box,"split",io.handle(colon));
 i32 size=io.get(fields,"length");i32 extent=core.float_to_sint_trunc<i32>(io.numeric(size));
 i32 tag=io.call1(fields,"at",io.scalar(0.0));i32 tag_box=boxed(tag);i32 include=io.string("include");
 i32 out=if(extent==2&&equals(tag_box,include)){
  i32 name=io.call1(fields,"at",io.scalar(1.0));i32 key=boxed(name);
  i32 found=lookup(key,false,0);i32 result=if(found>1){io.retain(found)}else{0};
  io.release(key);io.release(name);result
 }else{if(extent==4){
  i32 packet=lookup(tag_box,true,0);
  render_packet(packet,parse_number(fields,1),parse_number(fields,2),parse_number(fields,3))
 }else{0}};
 io.release(include);io.release(tag_box);io.release(tag);io.release(size);io.release(fields);io.release(colon);io.release(box);out
};
bool(i32,i32,i32,i32,i32) render_rows=fn(output,box,cursor,extent,count){
 i32 remaining=slice_value(box,cursor,extent);i32 segment=boxed(remaining);
 i32 begin=io.string("{{");i32 end=io.string("}}");
 i32 left=find(segment,begin);
 bool result=if(left<0){
  io.release(io.call1(output,"push",io.handle(remaining)));true
 }else{if(count>=64){false}else{
  i32 tail=slice_value(segment,left+2,length(segment));i32 tail_box=boxed(tail);
  i32 right=find(tail_box,end);
  bool ok=if(right<=0){false}else{
   i32 marker=slice_value(tail_box,0,right);i32 replacement=render_marker(marker);
   bool kept=if(replacement<=1){false}else{
    i32 literal=slice_value(segment,0,left);
    io.release(io.call1(output,"push",io.handle(literal)));
    io.release(io.call1(output,"push",io.handle(replacement)));io.release(literal);
    render_rows(output,box,cursor+left+right+4,extent,count+1)
   };
   io.release(replacement);io.release(marker);kept
  };
  io.release(tail_box);io.release(tail);ok
 }};
 io.release(end);io.release(begin);io.release(segment);io.release(remaining);result
};
i32(i32) render=fn(input){
 i32 box=boxed(input);i32 extent=length(box);
 if(extent<0){io.release(box);0}else{
  i32 empty=io.string("");i32 output=io.list1(io.handle(empty));
  bool complete=render_rows(output,box,0,extent,0);
  i32 result=if(complete){io.call1(output,"join",io.handle(empty))}else{0};
  io.release(output);io.release(empty);io.release(box);result
 }
};
unit(u64) clear_row=fn(lane){
 if(lane<32){
  io.release(include_keys[lane]);io.release(include_values[lane]);
  io.release(packet_keys[lane]);io.release(packet_values[lane]);
  include_keys[lane]=0;include_values[lane]=0;packet_keys[lane]=0;packet_values[lane]=0;
  clear_row(lane+1);
 };
};
unit() clear=fn{clear_row(0);includes=0;packets=0;};
%%end
