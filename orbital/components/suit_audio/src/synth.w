%%start
sink=extern wasm "sound" {unsafe unit(i32,*?u8,i32) pcm;};
struct copy Profile {f64 low; f64 high; f64 duration; f64 grit;}
Profile[7] data=[
 {.low=470.0;.high=720.0;.duration=0.045;.grit=0.38;},
 {.low=176.0;.high=326.0;.duration=0.075;.grit=0.56;},
 {.low=312.0;.high=567.0;.duration=0.092;.grit=0.34;},
 {.low=84.0;.high=217.0;.duration=0.165;.grit=0.32;},
 {.low=146.0;.high=368.0;.duration=0.138;.grit=0.24;},
 {.low=1370.0;.high=2290.0;.duration=0.115;.grit=0.82;},
 {.low=124.0;.high=645.0;.duration=0.18;.grit=0.57;}
];
f64(f64,f64) min=fn(a,b){if(a<b){a}else{b}};
f64(f64) sine=fn(angle){
 f64 pi=3.141592653589793;
 i32 turns=core.float_to_sint_trunc<i32>(angle/(2.0*pi));
 f64 a=angle-core.sint_to_float<f64>(turns)*(2.0*pi);
 if(a>pi){a=a-2.0*pi;};
 if(a>pi*0.5){a=pi-a;};if(a<0.0-pi*0.5){a=0.0-pi-a;};
 f64 x=a*a;
 a*(1.0+x*(-0.16666666666666666+x*(0.008333333333333333+x*(-0.0001984126984126984+x*(0.0000027557319223985893+x*(-0.00000002505210838544172+x*(0.00000000016059043836821615+x*(-0.0000000000007647163731819816+x*0.0000000000000028114572543455206))))))))
};
f64(f64) decay=fn(x){
 f64 r=x/16.0;
 f64 p=1.0+r*(1.0+r*(0.5+r*(0.16666666666666666+r*(0.041666666666666664+r*(0.008333333333333333+r*(0.001388888888888889+r*(0.0001984126984126984+r*(0.0000248015873015873+r*(0.0000027557319223985893+r*(0.0000002755731922398589+r*(0.00000002505210838544172+r*(0.00000000208767569878681+r*(0.00000000016059043836821615+r*0.000000000011470745597729725)))))))))))));
 p=p*p;p=p*p;p=p*p;p*p
};
f64(f64,f64,f64,f64) spark=fn(t,start,duration,level){
 f64 age=t-start;
 if(age<0.0||age>=duration){0.0}else{level*min(1.0,min(age/0.00075,(duration-age)/0.002))*decay(-age*90.0)}
};
f32[64] chunk=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
u64 seed=0;
f64 last=0.0;
unit(i32,i32,i32,f64,Profile,bool) rows=fn(slot,count,begin,rate,p,arc){
 if(slot<count){
  i32 i=begin+slot;
  f64 t=core.sint_to_float<f64>(i)/rate;
  f64 progress=t/p.duration;
  seed=(seed*1664525+1013904223)%4294967296;
  last=last+(if(arc){0.7}else{0.25})*(core.uint_to_float<f64>(seed)/2147483648.0-1.0-last);
  f64 tau=6.283185307179586;
  f64 tone=0.68*sine(tau*p.low*t)+0.32*sine(tau*p.high*t);
  f64 on=min(1.0,t/0.0015);
  i32 samples=size(p,rate);
  f64 tail=min(1.0,core.sint_to_float<f64>(samples-i-1)/(0.004*rate));
  f64 burst=if(arc){spark(t,0.0,0.018,1.0)+spark(t,0.034,0.013,0.55)+spark(t,0.071,0.009,0.23)}else{decay(-14.0*progress)};
  f64 ring=if(arc){burst}else{decay(-5.0*progress)};
  chunk[core.int_extend<u64>(slot)]=core.float_trunc<f32>(((1.0-p.grit)*tone*ring+p.grit*last*burst)*on*tail);
  rows(slot+1,count,begin,rate,p,arc);
 };
};
i32(Profile,f64) size=fn(p,rate){f64 raw=p.duration*rate;i32 base=core.float_to_sint_trunc<i32>(raw);if(core.sint_to_float<f64>(base)<raw){base+1}else{base}};
i32(i32,f64,i32) length=fn(kind,rate,looping){
 if(kind>=1&&kind<=7&&rate>0.0&&rate*0.18<1073741823.0){
  i32 n=size(data[core.int_extend<u64>(kind-1)],rate);if(kind==6&&looping==1){2*n}else{n}
 }else{0}
};
unit(i32,i32,f64) generate=fn(kind,offset,rate){
 if(kind>=1&&kind<=7&&rate>0.0&&rate*0.18<1073741823.0&&offset>=0){
  Profile p=data[core.int_extend<u64>(kind-1)];
  i32 n=size(p,rate);
  if(offset<n){
   if(offset==0){seed=core.float_to_uint_trunc<u64>(p.low);last=0.0;};
   i32 count=if(n-offset<64){n-offset}else{64};
   rows(0,count,offset,rate,p,kind==6);
   unsafe{sink.pcm(offset,core.pointer_cast<*?u8>(&?chunk[0]),count);};
  };
 };
};
f64(f64,f64,i32) sqrt_step=fn(s,v,n){if(n==0){v}else{sqrt_step(s,(v+s/v)*0.5,n-1)}};
f64(f64,f64) sqrt_normal=fn(s,scale){if(s<0.25){sqrt_normal(s*4.0,scale*0.5)}else{sqrt_step(s,1.0,9)*scale}};
f64(f64,f64) gain=fn(strength,contact){if(strength<=0.0){0.0}else{0.25*sqrt_normal(strength,1.0)*contact}};
f64(f64) playback=fn(strength){0.89+0.18*strength};
f64(f64) arc_gain=fn(level){min(0.22,level)};
f64(i32) master_gain=fn(mute_flag){f64 result=0.65;if(mute_flag==1){result=0.0;};result};
%%end
