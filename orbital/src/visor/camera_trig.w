%%start
# SOURCE: Range reduction and sine/cosine kernel coefficients derived from FreeBSD msun / fdlibm.
# SOURCE: Copyright (C) 1993 by Sun Microsystems, Inc. All rights reserved.
# SOURCE: Developed at SunSoft, a Sun Microsystems, Inc. business.
# SOURCE: Permission to use, copy, modify, and distribute this software is freely granted, provided that this notice is preserved.
# OWNERSHIP: Compute the f64 camera sin/cos pair before the native f32 uniform transfer, matching the previous renderer's mathematical operation.
f64(f64,f64) sine_kernel=fn(x,tail){
    f64 z=x*x;
    f64 v=z*x;
    f64 r=8.33333333332248946124e-03+z*(-1.98412698298579493134e-04+z*2.75573137070700676789e-06)
      +z*(z*z)*(-2.50507602534068634195e-08+z*1.58969099521155010221e-10);
    if(tail==0.0){
        x+v*(-1.66666666666666324348e-01+z*r)
    }else{
        x-((z*(0.5*tail-v*r)-tail)-v*(-1.66666666666666324348e-01))
    }
};
f64(f64,f64) cosine_kernel=fn(x,tail){
    f64 z=x*x;
    f64 w=z*z;
    f64 r=z*(4.16666666666666019037e-02+z*(-1.38888888888741095749e-03+z*2.48015872894767294178e-05))
      +w*w*(-2.75573143513906633035e-07+z*(2.08757232129817482790e-09+z*(-1.13596475577881948265e-11)));
    f64 hz=0.5*z;
    f64 first=1.0-hz;
    first+(((1.0-first)-hz)+(z*r-x*tail))
};
(f64,f64)(f64) camera_basis=fn(angle){
    # OWNERSHIP: The camera producer supplies finite yaw within two pi and pitch within pi.
    # OWNERSHIP: Reduce by three split pi/2 terms, then pass the remaining tail to the kernels; a single pi/2 subtraction loses camera basis accuracy near each axis.
    bool negative=angle<0.0;
    f64 magnitude=if(negative){-angle}else{angle};
    if(magnitude<7.450580596923828125e-09){1.0,angle}else{
        i32 quadrant=core.float_to_sint_trunc<i32>(magnitude*6.36619772367581382433e-01+0.5);
        f64 multiples=core.sint_to_float<f64>(quadrant);
        f64 first=magnitude-multiples*1.57079632673412561417e+00;
        f64 second_head=multiples*6.07710050630396597660e-11;
        f64 second=first-second_head;
        f64 second_rounding=(first-second)-second_head;
        f64 third_head=multiples*2.02226624871116645580e-21;
        f64 third=second-third_head;
        f64 third_rounding=(second-third)-third_head;
        f64 tail_term=multiples*8.47842766036889956997e-32-third_rounding-second_rounding;
        f64 primary=third-tail_term;
        f64 tail=(third-primary)-tail_term;
        f64 c=cosine_kernel(primary,tail);
        f64 s=sine_kernel(primary,tail);
        i32 turn=quadrant&3;
        f64 cosine=if(turn==0){c}else{if(turn==1){-s}else{if(turn==2){-c}else{s}}};
        f64 positive_sine=if(turn==0){s}else{if(turn==1){c}else{if(turn==2){-s}else{-c}}};
        cosine,if(negative){-positive_sine}else{positive_sine}
    }
};
%%end
