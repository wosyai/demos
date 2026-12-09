%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
types=extern wasm "browser" {i32(i32) kind;};

# SOURCE: Transport for the canonical callbacks, not a second Flight Session.
# OWNERSHIP: Only a complete actual runtime receives imports; no fallback facts.
i32 provider=0;
i32(i32) install=fn(candidate){
 if(candidate<=1||provider>1||types.kind(candidate)!=7){0}else{
  i32 lf=io.get(candidate,"lifecycle_fact");i32 le=io.get(candidate,"lifecycle_effect");
  i32 ff=io.get(candidate,"frame_fact");i32 fe=io.get(candidate,"frame_effect");
  bool complete=types.kind(lf)==9&&types.kind(le)==9&&types.kind(ff)==9&&types.kind(fe)==9;
  io.release(fe);io.release(ff);io.release(le);io.release(lf);
  if(complete){provider=io.retain(candidate);1}else{0}
 }
};
bool() available=fn{provider>1};
f64(i32) lifecycle_fact=fn(lane){
 i32 out=io.call1(provider,"lifecycle_fact",io.scalar(core.sint_to_float<f64>(lane)));
 f64 value=io.numeric(out);io.release(out);value
};
unit(i32,f64,f64,f64,f64) lifecycle_effect=fn(op,a,b,c,d){
 io.release(io.call5(provider,"lifecycle_effect",io.scalar(core.sint_to_float<f64>(op)),io.scalar(a),io.scalar(b),io.scalar(c),io.scalar(d)));
};
i32(i32) frame_fact=fn(lane){
 i32 out=io.call1(provider,"frame_fact",io.scalar(core.sint_to_float<f64>(lane)));
 f64 value=io.numeric(out);io.release(out);
 core.float_to_sint_trunc<i32>(value)
};
f64(i32,f64,f64) frame_effect=fn(op,a,b){
 i32 out=io.call3(provider,"frame_effect",io.scalar(core.sint_to_float<f64>(op)),io.scalar(a),io.scalar(b));
 f64 value=io.numeric(out);io.release(out);value
};
%%end
