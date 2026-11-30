%%start
f64 pinch_base=0.0;
f64 wheel_pixels=0.0;
f64 wheel_deadline=0.0;

f64 delta=0.0;
i32(i32,f64,f64) classify=fn(command,value,now){
    if(command==0){pinch_base=0.0;wheel_deadline=0.0;delta=0.0;4}
    else{if(command==1){if(value>49.0){-1}else{0}}
    else{if(command==2){if(value<=49.0){-1}else{0}}
    else{if(command==3){
        if(pinch_base==0.0){
            if(value>=12.0){pinch_base=value;1}else{0}
        }else{
            f64 span=pinch_base*0.55;
            delta=(value-pinch_base)/(if(span<48.0){48.0}else{span});
            2
        }
    }
    else{if(command==4||command==5){
        if(pinch_base==0.0){0}else{pinch_base=0.0;if(command==4){3}else{4}}
    }
    else{if(command==6){
        if(value-value!=0.0||value==0.0||now-now!=0.0){0}else{
            bool starting=wheel_deadline==0.0;
            wheel_deadline=now+120.0;
            wheel_pixels=if(starting){0.0-value}else{wheel_pixels-value};
            delta=wheel_pixels/46.0;
            if(starting){5}else{2}
        }
    }
    else{if(command==7){
        if(wheel_deadline!=0.0&&now>=wheel_deadline){wheel_deadline=0.0;3}else{0}
    }
    else{0}}}}}}}
};
%%end
