%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
f64(i32,std.utf8) numeric_fact=fn(event,field){
 i32 value=io.get(event,field);
 f64 result=io.numeric(value);io.release(value);
 result
};
bool(i32,std.utf8) flag=fn(event,field){
 i32 value=io.get(event,field);
 bool result=value==3;io.release(value);
 result
};
unit(i32) consume=fn(event){io.release(io.call0(event,"preventDefault"));};
i32(i32,std.utf8,*!(u8[16])) utf8_fact=fn(event,field,destination){
 i32 value=io.get(event,field);
 i32 length=if(value<=1){0}else{io.utf8_length(value)};
 i32 result=if(length<=0||length>16){0}else{io.utf8_encode(value,&!(*destination),length)};
 io.release(value);
 result
};
%%end
