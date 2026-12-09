%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
rows=namespace orbital "single_browser_relay_hierarchy.w";
cross=namespace orbital "browser_cross_memory_text.w";
types=extern wasm "browser" {i32(i32) kind;};
# SOURCE: Ordinary Menu Canvas commands mirror the canonical item painter.
# OWNERSHIP: No input roles, motion receipts, or visor/WebGL policy is installed here.
i32 canvas=0;
i32 words=0;
i32 memory=0;
i32 decoder=0;
i32 shade=0;
bool failed=false;
bool thumb_open=false;
i32 thumb_mask=0;
f32[6] thumb_points=[0.0,0.0,0.0,0.0,0.0,0.0];
i32() thumb_begin=fn{
 if(thumb_open){0}else{thumb_mask=0;thumb_open=true;1}
};
unit(i32,f64,f64,f64) thumb=fn(index,x,y,r){
 if(thumb_open&&index>=0&&index<2&&finite(x)&&finite(y)&&finite(r)&&r>=0.0){
  u64 at=3*core.int_extend<u64>(index);
  thumb_points[at]=core.float_trunc<f32>(x);
  thumb_points[at+1]=core.float_trunc<f32>(y);
  thumb_points[at+2]=core.float_trunc<f32>(r);
  thumb_mask=thumb_mask|(1<<index);
 };
};
i32() thumb_finish=fn{
 if(!thumb_open){0}else{thumb_open=false;thumb_mask}
};
f64(i32) thumb_point=fn(index){
 if(!thumb_open&&index>=0&&index<6&&(thumb_mask&(1<<(index/3)))!=0){
  core.float_extend<f64>(thumb_points[core.int_extend<u64>(index)])
 }else{0.0}
};
i32(i32,i32,i32) begin=fn(module,context,copy){
 if(canvas>1||module<=1||context<=1||copy<=1){0}else{
  i32 mem=io.get(module,"memory");i32 codec=cross.decoder();
  if(mem<=1||codec<=1){io.release(mem);io.release(codec);0}else{
   canvas=io.retain(context);words=io.retain(copy);memory=mem;decoder=codec;shade=0;failed=false;1
  }
 }
};
i32() finish=fn{
 if(canvas<=1){0}else{
  io.release(shade);io.release(decoder);io.release(memory);io.release(words);io.release(canvas);
  shade=0;decoder=0;memory=0;words=0;canvas=0;
  i32 ready=if(failed){0}else{1};failed=false;ready
 }
};
bool(f64) finite=fn(value){value-value==0.0};
bool() active=fn{canvas>1&&!failed};
unit(i32) op=fn(code){
 if(active()){
  if(code==0){io.release(io.call0(canvas,"beginPath"));}
  else{if(code==1){io.release(io.call0(canvas,"closePath"));}
  else{if(code==2){io.release(io.call0(canvas,"fill"));}
  else{if(code==3){io.release(io.call0(canvas,"save"));}
  else{if(code==4){io.release(io.call0(canvas,"restore"));}
  else{if(code==5&&shade>1){io.set(canvas,"fillStyle",shade);}else{failed=true;};};};};};};
 };
};
i32(i32,i32,i32,f64) color_text=fn(r,g,b,a){
 if(r<0||r>255||g<0||g>255||b<0||b>255||!finite(a)){0}else{
  i32 factory=io.root(25);
  i32 red=io.invoke1(factory,io.scalar(core.sint_to_float<f64>(r)));i32 green=io.invoke1(factory,io.scalar(core.sint_to_float<f64>(g)));
  i32 blue=io.invoke1(factory,io.scalar(core.sint_to_float<f64>(b)));i32 alpha=io.invoke1(factory,io.scalar(a));
  i32 open=io.string("rgba(");i32 comma=io.string(",");i32 close=io.string(")");i32 empty=io.string("");
  i32 value=io.list1(io.handle(open));
  io.release(io.call7(value,"push",io.handle(red),io.handle(comma),io.handle(green),io.handle(comma),
   io.handle(blue),io.handle(comma),io.handle(alpha)));
  io.release(io.call1(value,"push",io.handle(close)));
  i32 result=io.call1(value,"join",io.handle(empty));
  io.release(value);io.release(empty);io.release(close);io.release(comma);io.release(open);
  io.release(alpha);io.release(blue);io.release(green);io.release(red);io.release(factory);result
 }
};
unit(i32,i32,i32,i32,f64) color=fn(kind,r,g,b,a){
 if(active()){
  i32 ink=color_text(r,g,b,a);
  if(ink>1&&(kind==0||kind==1)){
   if(kind==0){io.set(canvas,"fillStyle",ink);}else{io.set(canvas,"strokeStyle",ink);};
  }else{failed=true;};
  io.release(ink);
 };
};
unit(i32) line_cap=fn(kind){
 if(active()){
  if(kind<0||kind>2){failed=true;}else{
   i32 value=io.string(if(kind==0){"butt"}else{if(kind==1){"round"}else{"square"}});
   io.set(canvas,"lineCap",value);io.release(value);
  };
 };
};
unit(i32,f64,f64) point=fn(code,x,y){
 if(active()){
  if(!finite(x)||!finite(y)||code<0||code>1){failed=true;}else{
   if(code==0){io.release(io.call2(canvas,"moveTo",io.scalar(x),io.scalar(y)));}
   else{io.release(io.call2(canvas,"lineTo",io.scalar(x),io.scalar(y)));};
  };
 };
};
unit(f64,f64,f64,f64,f64) arc=fn(x,y,r,start,end){
 if(active()){
  if(!finite(x)||!finite(y)||!finite(r)||!finite(start)||!finite(end)||r<0.0){failed=true;}
  else{io.release(io.call5(canvas,"arc",io.scalar(x),io.scalar(y),io.scalar(r),io.scalar(start),io.scalar(end)));};
 };
};
unit(f64) stroke=fn(width){
 if(active()){
  if(!finite(width)||width<=0.0){failed=true;}else{
   i32 reading=io.number(width);io.set(canvas,"lineWidth",reading);io.release(reading);
   io.release(io.call0(canvas,"stroke"));
  };
 };
};
unit(f64,f64,f64,f64) gradient=fn(x,y,w,h){
 if(active()){
  if(!finite(x)||!finite(y)||!finite(w)||!finite(h)){failed=true;}else{
   io.release(shade);shade=io.call4(canvas,"createLinearGradient",io.scalar(x),io.scalar(y),io.scalar(w),io.scalar(h));
   if(shade<=1){failed=true;};
  };
 };
};
unit(f64,i32,i32,i32,f64) stop=fn(fraction,r,g,b,a){
 if(active()){
  i32 ink=color_text(r,g,b,a);
  if(shade<=1||ink<=1||!finite(fraction)||fraction<0.0||fraction>1.0){failed=true;}
  else{io.release(io.call2(shade,"addColorStop",io.scalar(fraction),io.handle(ink)));};
  io.release(ink);
 };
};
i32(i32,f64,i32) font=fn(weight,size,face){
 i32 factory=io.root(25);
 i32 number=io.invoke1(factory,io.scalar(size));i32 heavy=io.invoke1(factory,io.scalar(core.sint_to_float<f64>(weight)));
 i32 blank=io.string(" ");i32 px=io.string("px ");i32 empty=io.string("");
 i32 tokens=io.list1(io.handle(heavy));
 io.release(io.call4(tokens,"push",io.handle(blank),io.handle(number),io.handle(px),io.handle(face)));
 i32 css_text=io.call1(tokens,"join",io.handle(empty));
 io.release(tokens);io.release(empty);io.release(px);io.release(blank);io.release(heavy);io.release(number);io.release(factory);
 css_text
};
unit(i32,f64,f64,f64,f64,i32,i32,i32,i32) text=fn(slot,x,y,size,max,weight,align,address,count){
 if(active()){
  i32 label=rows.item(words,slot);
  i32 face=if(count>0&&count<=128){cross.read(decoder,memory,address,count)}else{0};
  if(!finite(x)||!finite(y)||!finite(size)||!finite(max)||size<=0.0||max<=0.0||align<0||align>2||
     weight<100||weight>900||face<=1||(label>1&&types.kind(label)!=3)){failed=true;}
  else{if(label>1){
   i32 style=font(weight,size,face);
   i32 width=io.string(if(align==0){"left"}else{if(align==1){"center"}else{"right"}});
   io.set(canvas,"font",style);io.set(canvas,"textAlign",width);
   io.release(io.call4(canvas,"fillText",io.handle(label),io.scalar(x),io.scalar(y),io.scalar(max)));
   io.release(width);io.release(style);
  };};
  io.release(face);io.release(label);
 };
};
bool(i32,i32) bind=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 ink=wasm.import_object();
  bool linked=wasm.export_install(ink,"color",owner,"opening_menu_ink_color")&&wasm.export_install(ink,"op",owner,"opening_menu_ink_op")&&
   wasm.export_install(ink,"point",owner,"opening_menu_ink_point")&&wasm.export_install(ink,"stroke",owner,"opening_menu_ink_stroke")&&
   wasm.export_install(ink,"text",owner,"opening_menu_ink_text")&&wasm.export_install(ink,"arc",owner,"opening_menu_ink_arc")&&
   wasm.export_install(ink,"line_cap",owner,"opening_menu_ink_line_cap")&&wasm.export_install(ink,"gradient",owner,"opening_menu_ink_gradient")&&
   wasm.export_install(ink,"stop",owner,"opening_menu_ink_stop")&&wasm.export_install(ink,"thumb",owner,"opening_menu_ink_thumb")&&wasm.namespace_install(imports,"menu_ink_view",ink);
  io.release(ink);linked
 }
};
%%end
