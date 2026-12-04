%%start
std=namespace std "bootstrap.w";
canvas=extern wasm "menu_ink_view" {
    unit(i32) op;
    unit(i32) line_cap;
    unit(i32,f64,f64) point;
    unit(f64,f64,f64,f64,f64) arc;
    unit(i32,i32,i32,i32,f64) color;
    unit(f64) stroke;
    unit(f64,f64,f64,f64) gradient;
    unit(f64,i32,i32,i32,f64) stop;
    unsafe unit(i32,f64,f64,f64,f64,i32,i32,*?u8,u32) text;
    unit(i32,f64,f64,f64) thumb;
};
# OWNERSHIP: The target builder binds this library primitive directly to WASM f64.sqrt.
system=extern wasm "menu_ink_math" {f64(f64) menu_sqrt;};
layout=namespace menu_presentation "layout.w";
f64 pi=3.141592653589793;
f64 tau=6.283185307179586;
struct copy Tone {i32 r;i32 g;i32 b;f64 a;}
Tone(i32,i32,i32,f64) tone=fn(r,g,b,a){{.r=r;.g=g;.b=b;.a=a;}};
Tone aqua=tone(130,231,222,1.0);
Tone pale=tone(216,255,250,1.0);
Tone dim=tone(177,222,223,1.0);
Tone warm=tone(255,202,155,1.0);
Tone calm=tone(186,255,246,1.0);
unit(i32,Tone) color=fn(mode,t){canvas.color(mode,t.r,t.g,t.b,t.a);};
unit(f64,f64,f64,f64,Tone,f64) line=fn(x,y,v,w,t,width){
    canvas.op(0);canvas.point(0,x,y);canvas.point(1,v,w);
    color(1,t);canvas.stroke(width);
};
unit(f64,f64,f64,f64,Tone) truss=fn(x,y,w,h,t){
    f64 e=layout.min(14.0,h*0.31);f64 v=layout.min(72.0,w*0.28);
    color(1,t);
    canvas.op(0);canvas.point(0,x,y+e);canvas.point(1,x+e,y);canvas.point(1,x+v,y);canvas.stroke(1.0);
    canvas.op(0);canvas.point(0,x+w-v,y+h);canvas.point(1,x+w-e,y+h);canvas.point(1,x+w,y+h-e);canvas.stroke(1.0);
};
unit(f64,f64,f64,f64,f64) chamfer=fn(x,y,w,h,c){
    canvas.op(0);canvas.point(0,x+c,y);canvas.point(1,x+w,y);canvas.point(1,x+w,y+h-c);
    canvas.point(1,x+w-c,y+h);canvas.point(1,x,y+h);canvas.point(1,x,y+c);canvas.op(1);
};
std.utf8 control_sans_family="system-ui, sans-serif";
std.utf8 control_mono_family="ui-monospace, Consolas, monospace";
unit(i32,f64,f64,f64,f64,i32,i32,i32,Tone) word=fn(id,x,y,s,max,weight,mono,align,t){
    std.utf8 face=if(mono==0){control_sans_family}else{control_mono_family};
    color(0,t);unsafe{canvas.text(id,x,y,s,max,weight,align,face.data,core.int_trunc<u32>(face.length));};
};
unit(i32,f64,f64,f64) ring=fn(i,cx,cy,r){
    if(i<4){
        f64 a=pi*0.5*core.sint_to_float<f64>(i)+0.10;
        canvas.op(0);canvas.arc(cx,cy,r,a,a+1.35);canvas.stroke(1.0);
        ring(i+1,cx,cy,r);
    };
};
unit(f64,f64,f64,f64,bool,Tone) system_button=fn(x,y,w,h,hi,t){
    chamfer(x,y,w,h,8.0);
    color(0,if(hi){tone(12,63,68,0.67)}else{tone(3,29,39,0.48)});canvas.op(2);
    truss(x+0.5,y+0.5,w-1.0,h-1.0,t);
    canvas.op(3);canvas.line_cap(1);
    f64 cy=y+h*0.5;
    line(x+12.0,cy+4.0,x+23.0,cy+4.0,aqua,1.3);
    line(x+12.0,cy,x+23.0,cy,aqua,1.3);
    line(x+12.0,cy-4.0,x+23.0,cy-4.0,aqua,1.3);
    canvas.op(4);
    word(0,x+33.0,cy+4.0,12.0,w-34.0,600,1,0,t);
};
unit(f64,f64,f64,f64,bool) stick=fn(x,y,w,h,caption){
    f64 cx=x+w*0.5;f64 cy=y+h*0.5;f64 r=layout.min(w,h)*0.43;
    color(0,tone(4,33,39,0.30));canvas.op(0);canvas.arc(cx,cy,r,0.0,tau);canvas.op(2);
    color(1,tone(130,231,222,0.40));ring(0,cx,cy,r);
    Tone tick=tone(139,245,224,0.58);
    line(cx+r-6.0,cy,cx+r+1.0,cy,tick,1.0);
    line(cx,cy+r-6.0,cx,cy+r+1.0,tick,1.0);
    line(cx-r+6.0,cy,cx-r-1.0,cy,tick,1.0);
    line(cx,cy-r+6.0,cx,cy-r-1.0,tick,1.0);
    f64 baseline=if(y>=39.0){y-9.0}else{y+h+14.0};
    f64 text_width=layout.max(90.0,w+26.0);
    if(baseline>0.0&&caption){
        chamfer(cx-text_width*0.5,baseline-14.0,text_width,19.0,4.0);
        color(0,tone(3,18,26,0.86));canvas.op(2);
        word(0,cx,baseline,11.0,text_width-8.0,680,0,1,pale);
    };
};
unit(f64,f64,f64,f64,Tone) flight=fn(x,y,w,h,t){
    canvas.gradient(x,y,x+w,y);canvas.stop(0.0,8,48,56,0.80);canvas.stop(1.0,4,24,34,0.94);
    chamfer(x,y,w,h,9.0);canvas.op(5);canvas.op(2);truss(x+0.5,y+0.5,w-1.0,h-1.0,t);
    word(0,x+w*0.5,y+h*0.5+4.5,13.0,w-15.0,600,0,1,t);
};
unit(f64,f64,f64,f64,bool,bool,bool,bool,Tone) row=fn(x,y,w,h,hi,danger,value,mark,t){
    color(0,if(hi){tone(108,236,213,0.15)}else{tone(16,69,75,0.27)});
    chamfer(x,y,w,h,7.0);canvas.op(2);
    line(x+1.0,y+11.0,x+1.0,y+h-10.0,if(danger){tone(255,191,153,0.8)}else{tone(111,235,213,0.72)},if(hi){2.0}else{1.0});
    if(hi){truss(x+0.5,y+0.5,w-1.0,h-1.0,aqua);};
    word(0,x+13.0,y+h*0.5+5.0,15.0,w-(if(value){140.0}else{27.0}),660,0,0,if(danger){warm}else{t});
    if(value){word(1,x+w-14.0,y+h*0.5+4.0,12.0,119.0,600,1,2,aqua);}
    else{if(mark){word(2,x+w-13.0,y+h*0.5+4.0,12.0,35.0,600,1,2,dim);};};
};
unit(f64,f64,f64,f64) panel=fn(x,y,w,h){
    chamfer(x,y,w,h,18.0);
    canvas.gradient(x,y,x+w,y+h);canvas.stop(0.0,6,33,43,1.0);canvas.stop(0.62,5,32,42,1.0);canvas.stop(1.0,4,25,35,1.0);canvas.op(5);canvas.op(2);
    truss(x+0.5,y+0.5,w-1.0,h-1.0,aqua);
    line(x+15.0,y+88.0,x+w-14.0,y+88.0,tone(140,231,221,0.33),1.0);
    f64 body=layout.max(13.0,layout.min(w*0.058,25.0));
    word(0,x+17.0,y+27.0,12.0,w-36.0,600,1,0,aqua);
    word(1,x+17.0,y+59.0,body,w-35.0,760,0,0,pale);
    word(2,x+17.0,y+80.0,12.0,w-35.0,600,1,0,dim);
};
unit(i32,f64,f64,f64,f64,i32,i32,i32,i32,i32,i32) item=fn(kind,x,y,w,h,focus,hover,caption,danger,value,mark){
    bool hi=focus!=0||hover!=0;
    Tone tint=if(hi){pale}else{calm};
    if(kind==1){system_button(x,y,w,h,hi,tint);}
    else{if(kind==2){stick(x,y,w,h,caption!=0);}
    else{if(kind==3){flight(x,y,w,h,tint);}
    else{if(kind==4){word(0,x+w*0.5,y+h*0.5+4.0,12.0,w,600,1,1,warm);}
    else{if(kind==5){row(x,y,w,h,hi,danger!=0,value!=0,mark!=0,tint);}
    else{if(kind==0){panel(x,y,w,h);};};};};};};
};
unit(i32,f64,f64,f64,f64,f64,f64) knob=fn(index,x,y,w,h,dx,dy){
    canvas.thumb(index,x+w*0.5+dx,y+h*0.5+dy,layout.min(w,h)*0.43*0.34);
};
f64(f64,f64,f64,i32) density=fn(w,h,pixels,paused){
    f64 budget=if(paused!=0){4000000.0}else{3100000.0};
    f64 demand=if(pixels-pixels==0.0){pixels}else{1.0};
    layout.min(layout.max(1.0,demand),layout.min(system.menu_sqrt(budget/(w*h)),4096.0/layout.max(w,h)))
};
f64(i32) veil=fn(paused){if(paused!=0){0.42}else{0.0}};
%%end
