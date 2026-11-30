%%start
bridge=extern wasm "mission_view" { unsafe unit(*?u8,i32) mission_touch_copy; };
u64[23] touch_copy=[
 0x564520656b61540a,0x65520a74696b2041,0x656220657361656c,0x74736e490a687472,0x68736964206c6c61,0x692074726174530a,
 0x747065637265746e,0x646c6f480a6e6f69,0x62617267206f7420,0x7075206b6369500a,0x6f4c0a7472617020,0x7274726163206b63,
 0x6369500a65676469,0x736964207075206b,0x75206b6369500a68,0x616f6279656b2070,0x61656c65520a6472,0x656c206f74206573,
 0x65654b0a6f672074,0x6e69646c6f682070,0x74207466694c0a67,0x7361656c6572206f,0x706972672065
];
unit() emit_copy=fn{unsafe {bridge.mission_touch_copy(core.pointer_cast<*?u8>(&?touch_copy[0]),182);};};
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
