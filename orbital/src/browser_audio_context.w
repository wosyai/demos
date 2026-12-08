%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
device=namespace orbital "browser_audio_device.w";
i32 native_context=0;
i32 master_gain=0;
bool pending=false;
i32() context=fn{native_context};
i32() master=fn{master_gain};
bool() running=fn{
 if(native_context<=1){false}else{
  i32 value=io.get(native_context,"state");
  i32 length=if(value>1){io.utf8_length(value)}else{0};
  u8[16] bytes=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
  bool valid=length==7&&io.utf8_encode(value,&!bytes,7)==7;
  io.release(value);
  valid&&bytes[0]==114&&bytes[1]==117&&bytes[2]==110&&bytes[3]==110&&bytes[4]==105&&bytes[5]==110&&bytes[6]==103
 }
};
unit(i32,i32) request=fn(success,failure){
 if(!running()&&!pending){
  if(native_context<=1){
   i32 factory=io.root(6);
   if(factory>1){
    native_context=device.room(factory);
    i32 output=io.get(native_context,"destination");
    master_gain=device.bus(native_context);
    device.level(master_gain,0.65);
    device.connect(master_gain,output);
    io.release(output);
   };
   io.release(factory);
  };
  if(native_context>1&&!running()){
   i32 ticket=io.call0(native_context,"resume");
   pending=true;io.settle(ticket,success,failure);
   io.release(ticket);
  };
 };
};
unit() settled=fn{pending=false;};
unit(f64) level=fn(value){if(master_gain>1){device.level(master_gain,value);};};
f64() clock=fn{
 if(!running()){-1.0}else{
  i32 current=io.get(native_context,"currentTime");
  f64 now=io.numeric(current);io.release(current);
  now
 }
};
%%end
