%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
loader=namespace orbital "browser_component_load.w";
resources=namespace orbital "single_browser_opening_resources.w";

# SOURCE: The opening selector chooses the first Flight Session resource;
# SOURCE: the pinned document owns its URL. Instantiation is a separate gate.
i32 stage=0;
i32 module=0;
i32(i32,i32) start=fn(selector,route){
 if(stage!=0||selector<=1||route<0||route>1){-1}else{
  i32 count=io.call3(selector,"opening_download_slot",io.scalar(core.sint_to_float<f64>(route)),io.scalar(0.0),io.scalar(-1.0));
  f64 entries=io.numeric(count);io.release(count);
  i32 receipt=if(entries==1.0){io.call3(selector,"opening_download_slot",io.scalar(core.sint_to_float<f64>(route)),io.scalar(0.0),io.scalar(0.0))}else{0};
  f64 slot=io.numeric(receipt);io.release(receipt);
  i32 url=if(slot>=0.0&&slot<=255.0){resources.url(selector,core.float_to_sint_trunc<i32>(slot))}else{0};
  if(url<=1){io.release(url);stage=-1;-1}else{
   i32 fetch=io.root(16);i32 request=io.invoke1(fetch,io.handle(url));
   stage=1;io.settle(request,510,513);
   io.release(request);io.release(fetch);io.release(url);1
  }
 }
};
unit(i32,i32) event=fn(tag,value){
 if(tag==510&&stage==1){
  if(loader.bytes(value,511,513)!=1){stage=-1;}else{stage=2;};
 }else{if(tag==511&&stage==2){
  stage=3;loader.compile(value,512,513);
 }else{if(tag==512&&stage==3){
  module=io.retain(value);stage=4;
 }else{if(tag==513&&stage>=1&&stage<=3){stage=-1;};};};};
};
i32() state=fn{stage};
i32() compiled=fn{if(stage==4){module}else{0}};
%%end
