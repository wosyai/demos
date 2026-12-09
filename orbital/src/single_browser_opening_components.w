%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
load=namespace orbital "browser_component_load.w";
resources=namespace orbital "single_browser_opening_resources.w";
# SOURCE: Canonical Menu and Relay modules must be compiled before linking the runtime providers.
# OWNERSHIP: Only the selector chooses route resources; this port never instantiates them.
i32[2] state=[0,0];
i32[2] compiled=[0,0];
i32(u64) resource_slot=fn(lane){if(lane==0){3}else{11}};
i32(i32,i32,u64) start=fn(selector,route,lane){
 if(lane>=2||selector<=1||route<0||route>1){0}else{
  if(state[lane]!=0){0}else{
   i32 slot=resource_slot(lane);
   i32 result=io.call3(selector,"opening_download_slot",io.scalar(core.sint_to_float<f64>(route)),io.scalar(1.0),io.scalar(core.sint_to_float<f64>(slot)));
   bool selected=io.numeric(result)==core.sint_to_float<f64>(slot);
   io.release(result);
   if(!selected){state[lane]=-1;0}else{
    i32 url=resources.url(selector,slot);
    if(url<=1){io.release(url);0}else{
     i32 fetch=io.root(16);i32 request=io.invoke1(fetch,io.handle(url));
     i32 first_tag=520+4*core.int_trunc<i32>(lane);
     state[lane]=1;io.settle(request,first_tag,first_tag+3);
     io.release(request);io.release(fetch);io.release(url);1
    }
   }
  }
 }
};
unit(i32,i32) event=fn(tag,value){
 if(tag>=520&&tag<=527){
  u64 lane=core.int_extend<u64>((tag-520)/4);
  i32 step=(tag-520)%4;
  if(step==0&&state[lane]==1){
   if(load.bytes(value,tag+1,tag+3)!=1){state[lane]=-1;}else{state[lane]=2;};
  }else{if(step==1&&state[lane]==2){
   state[lane]=3;load.compile(value,tag+1,tag+2);
  }else{if(step==2&&state[lane]==3){
   compiled[lane]=io.retain(value);state[lane]=4;
  }else{if(step==3&&state[lane]>=1&&state[lane]<=3){state[lane]=-1;};};};};
 };
};
i32(i32) status=fn(slot){
 if(slot==3){state[0]}else{if(slot==11){state[1]}else{-1}}
};
i32(i32) module=fn(slot){
 if(slot==3){if(state[0]==4){compiled[0]}else{0}}
 else{if(slot==11&&state[1]==4){compiled[1]}else{0}}
};
%%end
