%%start
std = namespace std "bootstrap.w";
bridge=extern wasm "mission_view" { unsafe unit(*?u8,u32) mission_touch_copy; unsafe unit(*?u8,u32,u32) mission_metric_text; };
document=extern wasm "native_document" {unsafe unit(*?u8,u32,*?u8,u32,u32) text_slice;};
unit(std.utf8) emit_button=fn(text){unsafe {bridge.mission_touch_copy(text.data,core.int_trunc<u32>(text.length));};};
std.utf8 touch_catalog="\nTake EVA kit\nRelease berth\nInstall dish\nStart interception\nHold to grab\nPick up part\nLock cartridge\nPick up dish\nPick up keyboard\nRelease to let go\nKeep holding\nLift to release grip";
i32[14] touch_offsets=[0,1,14,28,41,60,73,86,101,114,131,149,162,183];
unit(i32,std.utf8,bool) touch_line=fn(line,id,document_packet){
 if(line>=0&&line<13){
  u64 slot=core.int_extend<u64>(line);
  i32 start=touch_offsets[slot];i32 size=touch_offsets[slot+1]-start-1;
  if(size>0){
   i64 positive_size=core.int_extend<i64>(size);
   unsafe{bridge.mission_metric_text(touch_catalog.data,core.int_trunc<u32>(positive_size),core.bitcast<u32>(start));};
   if(document_packet){
    unsafe{document.text_slice(id.data,core.int_trunc<u32>(id.length),touch_catalog.data,core.int_trunc<u32>(positive_size),core.bitcast<u32>(start));};
   };
  };
 };
};
unit(i32) touch_copy_line=fn(line){touch_line(line,"",false);};
unit(i32,std.utf8) touch_copy_node=fn(line,id){touch_line(line,id,true);};
unit() emit_copy=fn{emit_button(touch_catalog);};
i32(i32) first_action=fn(mask){if((mask&1)!=0){1}else{if((mask&2)!=0){2}else{if((mask&4)!=0){3}else{if((mask&8)!=0){4}else{if((mask&16)!=0){5}else{if((mask&128)!=0){6}else{if((mask&256)!=0){7}else{0}}}}}}}};
i32(i32) first_bit=fn(mask){if((mask&1)!=0){1}else{if((mask&2)!=0){2}else{if((mask&4)!=0){4}else{if((mask&8)!=0){8}else{if((mask&16)!=0){16}else{if((mask&128)!=0){128}else{if((mask&256)!=0){256}else{0}}}}}}}};
i32(i32,i32) ranked=fn(mask,rank){
 if(rank==0){first_action(mask)}else{if(rank==1){first_action(mask-first_bit(mask))}else{0}}
};
i32(i32,i32,i32,i32,i32,i32) receipt=fn(active,deck,rank,mask,picked,phase){
    if(active==0||deck!=1){0}
    else{if(phase>=0){
        i32 label=if(phase==7){10}else{if(phase==5||phase==6){11}else{12}};
        5|(label<<8)
    }else{
        i32 action=ranked(mask,rank);
        i32 label=if(action==6){if(picked==1){8}else{if(picked==2){9}else{6}}}else{action};
        i32 part=if(action==6){picked}else{0};
        action|(label<<8)|(part<<16)
    }}
};
%%end
