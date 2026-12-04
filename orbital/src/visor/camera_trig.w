%%start
# SOURCE: Split pi/2 constants are from FreeBSD msun / fdlibm.
# SOURCE: Copyright (C) 1993 by Sun Microsystems, Inc. All rights reserved.
# SOURCE: Developed at SunSoft, a Sun Microsystems, Inc. business.
# SOURCE: Permission to use, copy, modify, and distribute this software is freely granted, provided that this notice is preserved.
# OWNERSHIP: Retain a low word through range reduction, multiplication and summation.
# OWNERSHIP: Return the rounded f64 before WebGL's separate f32 conversion, including at a Float32 midpoint.
struct copy DoubleWord { f64 high; f64 low; }
DoubleWord(f64,f64) normalized=fn(top,tail){
    f64 total=top+tail;
    f64 accounted=total-top;
    { .high=total; .low=(top-(total-accounted))+(tail-accounted); }
};
DoubleWord(DoubleWord,DoubleWord) sum=fn(one,two){
    DoubleWord leading=normalized(one.high,two.high);
    normalized(leading.high,leading.low+(one.low+two.low))
};
DoubleWord(DoubleWord,f64) scale=fn(wide,scalar){
    f64 rounded_product=wide.high*scalar;
    f64 split_left=134217729.0*wide.high;
    f64 upper_left=split_left-(split_left-wide.high);
    f64 lower_left=wide.high-upper_left;
    f64 split_right=134217729.0*scalar;
    f64 upper_right=split_right-(split_right-scalar);
    f64 lower_right=scalar-upper_right;
    f64 residual=((upper_left*upper_right-rounded_product)+upper_left*lower_right+lower_left*upper_right)+lower_left*lower_right;
    normalized(rounded_product,residual+wide.low*scalar)
};
DoubleWord(DoubleWord,DoubleWord) product=fn(one,two){
    DoubleWord leading=scale(one,two.high);
    normalized(leading.high,leading.low+one.high*two.low)
};
DoubleWord(DoubleWord,f64) divide_integer=fn(wide,divisor){
    f64 quotient=wide.high/divisor;
    DoubleWord quotient_product=scale({ .high=quotient; .low=0.0; },divisor);
    DoubleWord residual=sum(wide,{ .high=-quotient_product.high; .low=-quotient_product.low; });
    normalized(quotient,(residual.high+residual.low)/divisor)
};
DoubleWord(DoubleWord,i32,i32,DoubleWord,DoubleWord) series=fn(negative_square,order,remaining,current,total){
    if(remaining==0){total}else{
        f64 divisor=core.sint_to_float<f64>((order+1)*(order+2));
        DoubleWord next=divide_integer(product(current,negative_square),divisor);
        series(negative_square,order+2,remaining-1,next,sum(total,next))
    }
};
(f64,f64)(f64,f64) kernels=fn(primary,tail){
    DoubleWord angle={ .high=primary; .low=tail; };
    DoubleWord negative_square=product(angle,{ .high=-primary; .low=-tail; });
    DoubleWord one={ .high=1.0; .low=0.0; };
    # OWNERSHIP: After reduction, thirteen Taylor terms leave a remainder below 1e-28.
    DoubleWord cosine=series(negative_square,0,12,one,one);
    DoubleWord sine=series(negative_square,1,12,angle,angle);
    cosine.high,sine.high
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
        f64 c,f64 s=kernels(primary,tail);
        i32 turn=quadrant&3;
        f64 cosine=if(turn==0){c}else{if(turn==1){-s}else{if(turn==2){-c}else{s}}};
        f64 positive_sine=if(turn==0){s}else{if(turn==1){c}else{if(turn==2){-s}else{-c}}};
        cosine,if(negative){-positive_sine}else{positive_sine}
    }
};
%%end
