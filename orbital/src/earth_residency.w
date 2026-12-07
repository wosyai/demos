%%start
scene=extern wasm "earth_residency_scene" {i32(i32,i32) globe_request;f64(f64) globe_retry;};
views=extern wasm "earth_residency_view" {unsafe unit(i32,i32,*?u8,i32) launch;unit(i32,i32) page;};
i32[9] desired=[-1,-1,-1,-1,-1,-1,-1,-1,-1];
i32[9] resident=[-1,-1,-1,-1,-1,-1,-1,-1,-1];
i32[32] empty_tasks=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
f64[32] empty_retry=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
i32[32][16] tasks=[empty_tasks,empty_tasks,empty_tasks,empty_tasks,empty_tasks,empty_tasks,empty_tasks,empty_tasks,empty_tasks,empty_tasks,empty_tasks,empty_tasks,empty_tasks,empty_tasks,empty_tasks,empty_tasks];
f64[32][16] retry=[empty_retry,empty_retry,empty_retry,empty_retry,empty_retry,empty_retry,empty_retry,empty_retry,empty_retry,empty_retry,empty_retry,empty_retry,empty_retry,empty_retry,empty_retry,empty_retry];
i32 pending=0;
i32 epoch=0;
i32 bound_epoch=-1;
i32(i32) uniform_receipt=fn(commit){
 if(commit!=0){bound_epoch=epoch;0}else{if(bound_epoch!=epoch){1}else{0}}
};
bool device_lost=false;
i32(i32,i32) raster=fn(fine,lane){if(fine==0){if(lane<3){1}else{0}}
    else{if(lane==0){1024}else{if(lane==1){9}else{if(lane==2){4}else{if(lane==3){1}else{2}}}}}};
i32(i32) mip_side=fn(level){if(level>=0&&level<raster(1,2)){raster(1,0)>>level}else{0}};
bool(i32) slot=fn(layer){layer>=0&&layer<9};
unit(i32) expose_pages=fn(layer){
 if(slot(layer)){
  views.page(layer,resident[core.int_extend<u64>(layer)]);
  expose_pages(layer+1);
 };
};
bool(i32) tile=fn(id){id>=0&&id<512};
unit(i32,i32) set=fn(layer,id){
    if(slot(layer)){desired[core.int_extend<u64>(layer)]=if(tile(id)){id}else{-1};};
};
bool(i32,i32) wants=fn(layer,id){
    if(slot(layer)&&tile(id)){desired[core.int_extend<u64>(layer)]==id}else{false}
};
# OWNERSHIP: probe keeps a desired tile alive; upload promotes only after the full mip load is ready.
i32(i32,i32,i32) transfer=fn(layer,id,phase){
    if(device_lost||phase<0||phase>2||!wants(layer,id)){0}else{if(phase==1){2}else{1}}
};
bool high_atlas=false;
i32(i32,i32) upload_plan=fn(layer,id){transfer(layer,id,if(high_atlas){2}else{1})};
i32(i32,i32,i32) upload_result=fn(stage,lost,wrote){
 if(lost!=0){-3}else{if(stage==0){-4}else{if(wrote!=0){-2}else{-1}}}
};
unit(i32) upload_committed=fn(transfer_plan){if(transfer_plan==2){high_atlas=true;};};
i32(i32,i32,f64) candidates=fn(layer,mask,now){
    if(layer==9){mask}else{
        u64 slot_id=core.int_extend<u64>(layer);i32 id=desired[slot_id];
        if(tile(id)&&id!=resident[slot_id]){
            u64 y=core.int_extend<u64>(id/32);u64 x=core.int_extend<u64>(id%32);
            if(tasks[y][x]==0&&retry[y][x]<=now){candidates(layer+1,mask|(1<<layer),now)}
            else{candidates(layer+1,mask,now)}
        }else{candidates(layer+1,mask,now)}
    }
};
# OWNERSHIP: The browser only resolves this WOSY-issued key against the packaged tile mount.
u8[12] tile_key=[46,47,48,48,45,48,48,46,97,118,105,102];
unit(i32,i32,i32,i32) launch_tile=fn(layer,id,col,row){
 tile_key[2]=core.int_trunc<u8>(48+row/10);
 tile_key[3]=core.int_trunc<u8>(48+row%10);
 tile_key[5]=core.int_trunc<u8>(48+col/10);
 tile_key[6]=core.int_trunc<u8>(48+col%10);
 unsafe{views.launch(layer,id,core.pointer_cast<*?u8>(&?tile_key[0]),12);};
};
i32(f64) next=fn(now){
    i32 mask=if(device_lost){0}else{candidates(0,0,now)};i32 layer=scene.globe_request(mask,pending);
    if(slot(layer)&&(mask&(1<<layer))!=0){
        i32 id=desired[core.int_extend<u64>(layer)];
        i32 row=id/32;i32 col=id%32;
        tasks[core.int_extend<u64>(row)][core.int_extend<u64>(col)]=layer+1;
        pending=pending+1;
        launch_tile(layer,id,col,row);
        1
    }else{0}
};
i32(i32) retire=fn(layer){
    u64 slot_id=core.int_extend<u64>(layer);
    if(resident[slot_id]<0){0}else{
        resident[slot_id]=-1;
        epoch=epoch+1;views.page(layer,-1);1
    }
};
i32(i32) lose_pages=fn(layer){
    if(layer>=9){0}else{retire(layer)|lose_pages(layer+1)}
};
# OWNERSHIP: Committed pages require receipt 1. A touched layer with errors is no longer resident.
i32(i32,i32,i32,f64) finish=fn(layer,id,status,now){
    i32 invalidated=0;
    if(status== -3&&!device_lost){
        device_lost=true;invalidated=lose_pages(0);
    };
    if(slot(layer)&&tile(id)){
        u64 y=core.int_extend<u64>(id/32);u64 x=core.int_extend<u64>(id%32);
        if(tasks[y][x]==layer+1){
            tasks[y][x]=0;pending=pending-1;
            if(!device_lost){
                if(status<0){retry[y][x]=scene.globe_retry(now);};
                if(status== -2){invalidated=retire(layer);};
                if(status==1&&wants(layer,id)){
                    resident[core.int_extend<u64>(layer)]=id;
                    epoch=epoch+1;views.page(layer,id);invalidated=1;
                };
            };
        };
    };
    invalidated
};
i32() version=fn{epoch};
%%end
