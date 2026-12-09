%%start
math = namespace orbital "presentation.w";
i32 physical=0;
i32 queued=0;
bool pressed=false;
bool coasting=false;
bool seen=false;
f64 dx=0.0;
f64 dy=0.0;
f64 thrust_x=0.0; f64 thrust_y=0.0;
f64 elevation=0.0;
i32(u64) binding=fn(physical_slot){
    # SOURCE: W/S forward and back; A/D yaw; arrows translate horizontally and vertically.
    i32[12] masks=[0,1,0,2,4,16,8,32,0,0,256,256];
    masks[physical_slot]
};
i32(i32,i32) logical=fn(i,mask){
    if(i<12){
        i32 b=if((physical&(1<<i))!=0){binding(core.int_extend<u64>(i))}else{0};
        logical(i+1,mask|b)
    }else{mask}
};
unit(i32,i32) key=fn(slot,held){
    if(slot>=0&&slot<12){
        i32 mask=1<<slot;
        if(held==0){physical=physical&(-1-mask);}else{physical=physical|mask;};
    };
};
struct copy InputEvent { f64 at; i32 kind; i32 slot; i32 held; f64 width; f64 x; f64 y; }
InputEvent[](u64) input_storage=fn(n){InputEvent[n] events; events};
InputEvent[] pending_inputs=input_storage(1);
u64 input_capacity=1;
u64 input_count=0;
unit(u64,u64,*!(InputEvent[])) copy_inputs=fn(lo,hi,target){
    if(lo<hi){
        if(hi-lo==1){(*target)[lo]=pending_inputs[lo];}else{
            u64 mid=lo+(hi-lo)/2;
            copy_inputs(lo,mid,&!(*target));copy_inputs(mid,hi,&!(*target));
        };
    };
};
u64(u64,u64,f64) after_time=fn(lo,hi,at){
    if(lo==hi){lo}else{
        u64 mid=lo+(hi-lo)/2;
        if(pending_inputs[mid].at<=at){after_time(mid+1,hi,at)}else{after_time(lo,mid,at)}
    }
};
unit(u64,u64) shift_right=fn(lo,hi){
    if(lo<hi){
        if(hi-lo==1){pending_inputs[lo+1]=pending_inputs[lo];}else{
            u64 mid=lo+(hi-lo)/2;
            shift_right(mid,hi);shift_right(lo,mid);
        };
    };
};
unit(InputEvent) enqueue_input=fn(event){
    if(input_count==input_capacity){
        u64 capacity=input_capacity*2;
        InputEvent[] expanded=input_storage(capacity);
        copy_inputs(0,input_count,&!expanded);
        pending_inputs=expanded;
        input_capacity=capacity;
    };
    u64 i=after_time(0,input_count,event.at);
    shift_right(i,input_count);
    pending_inputs[i]=event;
    input_count=input_count+1;
};
unit(i32,i32,f64) key_at=fn(slot,held,at){
    InputEvent event={.at=at;.kind=0;.slot=slot;.held=held;.width=0.0;.x=0.0;.y=0.0;};enqueue_input(event);
};
unit(f64,f64,i32,f64) pointer_at=fn(x,y,touch,at){
    InputEvent event={.at=at;.kind=1;.slot=touch;.held=0;.width=0.0;.x=x;.y=y;};enqueue_input(event);
};
unit(i32,f64,f64,f64,f64) stick_at=fn(slot,width,x,y,at){
    InputEvent event={.at=at;.kind=2;.slot=slot;.held=0;.width=width;.x=x;.y=y;};enqueue_input(event);
};
unit(i32,f64) release_at=fn(slot,at){
    InputEvent event={.at=at;.kind=3;.slot=slot;.held=0;.width=0.0;.x=0.0;.y=0.0;};enqueue_input(event);
};
unit(f64) coast_at=fn(at){
    InputEvent event={.at=at;.kind=4;.slot=0;.held=0;.width=0.0;.x=0.0;.y=0.0;};enqueue_input(event);
};
unit(InputEvent) apply_input=fn(event){
    if(event.kind==0){key(event.slot,event.held);};
    if(event.kind==1){pointer(event.x,event.y,event.slot);};
    if(event.kind==2){stick(event.slot,event.width,event.x,event.y);};
    if(event.kind==3){release(event.slot);};
    if(event.kind==4){action(1);};
};
unit(u64,u64) apply_inputs=fn(lo,hi){
    if(lo<hi){
        if(hi-lo==1){apply_input(pending_inputs[lo]);}else{
            u64 mid=lo+(hi-lo)/2;
            apply_inputs(lo,mid);apply_inputs(mid,hi);
        };
    };
};
unit(u64,u64,u64) shift_left=fn(lo,hi,prefix){
    if(lo<hi){
        if(hi-lo==1){pending_inputs[lo]=pending_inputs[lo+prefix];}else{
            u64 mid=lo+(hi-lo)/2;
            shift_left(lo,mid,prefix);shift_left(mid,hi,prefix);
        };
    };
};
unit() discard_inputs=fn{input_count=0;};
unit(f64) inputs_through=fn(at){
    u64 applied=after_time(0,input_count,at);
    if(applied!=0){
        apply_inputs(0,applied);
        shift_left(0,input_count-applied,applied);
        input_count=input_count-applied;
    };
};
unit(i32) action=fn(command){
    if(queued==0){if(command==0){queued=64;};if(command==3){queued=1088;};};
    if(command==1){coasting=!coasting;};
    if(command==2){coasting=false;};
};
unit() clear_momentary=fn{
    input_count=0;physical=0;queued=0;pressed=false;dx=0.0;dy=0.0;
    thrust_x=0.0;thrust_y=0.0;elevation=0.0;
};
unit() clear=fn{clear_momentary();coasting=false;};
unit(i32) release=fn(zone){
    if(zone==1){thrust_x=0.0;elevation=0.0;}else{thrust_y=0.0;};
};
unit(f64,f64,i32) pointer=fn(x,y,touch){
    if(touch==1&&math.abs(x)+math.abs(y)>3.0){seen=true;};
    dx=dx+x*0.0033;dy=dy-y*0.0033;
};
unit(i32,f64,f64,f64) stick=fn(zone,width,dx0,dy0){
    f64 radius=math.clamp(width*0.105,32.0,48.0);
    f64 x=if(zone==1){dx0/radius}else{0.0};f64 y=dy0/radius;
    f64 length=math.norm(x,y,0.0);
    f64 amount=math.clamp((length-0.10)/0.90,0.0,1.0);
    f64 x0=if(length==0.0){0.0}else{x/length*amount};
    f64 y0=if(length==0.0){0.0}else{y/length*amount};
    if(zone==1){thrust_x=x0;elevation= -y0;}else{thrust_y=y0;};
};
f64(i32,i32) digital=fn(positive,negative){
    (if((physical&positive)!=0){1.0}else{0.0})-(if((physical&negative)!=0){1.0}else{0.0})
};
i32() status=fn{
    (if(seen){1}else{0})|(if(coasting){2}else{0})|(if(dx!=0.0||dy!=0.0||(physical&5)!=0){4}else{0})
};
i32() command_mask=fn{
    i32 mask=logical(0,0);
    if((mask&63)!=0||math.norm(thrust_x,thrust_y,0.0)>0.01||math.abs(elevation)>0.01){coasting=false;};
    if(coasting){mask|512}else{mask}
};
i32() contact_pulse=fn{
    bool edge=queued!=0&&!pressed;
    i32 intent=if(edge){queued}else{0};
    if(edge){queued=0;};
    pressed=edge;
    intent
};
f64() rotation_key=fn{digital(4,1)};
f64(i32) axis=fn(lane){
    f64 keyed_x=rotation_key();
    if(lane==0){thrust_x}else{if(lane==1){-thrust_y}else{
    if(lane==2){math.clamp(dx/0.045+keyed_x,-1.0,1.0)}else{if(lane==3){math.clamp(dy/0.045,-1.0,1.0)}else{
    if(lane==4){dx+math.clamp(keyed_x*0.58,-1.0,1.0)*0.033}else{if(lane==5){dy}else{elevation}}}}}}
};
unit() consume_pointer=fn{dx=0.0;dy=0.0;};
%%end
