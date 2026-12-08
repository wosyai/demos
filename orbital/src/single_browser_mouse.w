%%start
io=namespace orbital "browser_device.w";
facts=namespace orbital "browser_event_facts.w";
engine=namespace orbital "browser_engine_probe.w";
std=namespace std "bootstrap.w";
i32 held=0;
i32[5] listeners=[0,0,0,0,0];
i32 surface=0;
unit(i32) subscribe=fn(canvas){
 if(canvas>1){
  surface=io.retain(canvas);
  listeners=[io.listen(canvas,"pointerdown",81),io.listen(canvas,"pointermove",82),io.listen(canvas,"pointerup",83),io.listen(canvas,"pointercancel",84),io.listen(canvas,"wheel",85)];
 };
};
bool(i32) mouse=fn(observed){
 u8[16] kind=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
 facts.utf8_fact(observed,"pointerType",&!kind)==5&&kind[0]==109&&kind[1]==111&&kind[2]==117&&kind[3]==115&&kind[4]==101
};
bool moved=false;
i32 delivered=0;
i32() clicks=fn{delivered};
unit(i32) wheel=fn(value){
 if(!facts.flag(value,"ctrlKey")&&!facts.flag(value,"altKey")&&!facts.flag(value,"metaKey")&&facts.flag(value,"cancelable")){
  f64 delta=facts.numeric_fact(value,"deltaY");
  f64 mode=facts.numeric_fact(value,"deltaMode");
  i32 fact=io.get(surface,"clientHeight");f64 height=io.numeric(fact);io.release(fact);
  f64 pixels=delta*(if(mode==1.0){16.0}else{if(mode==2.0&&height>1.0){height}else{1.0}});
  if(delta==delta&&pixels!=0.0&&pixels-pixels==0.0){
   facts.consume(value);engine.lens(2.0,pixels);
  };
 };
};
unit(i32,i32) event=fn(callback,value){
 if(callback==85){wheel(value);}
 else{if(callback==84){held=0;moved=false;}
 else{if(mouse(value)){
  if(callback==81&&facts.numeric_fact(value,"button")==0.0){
   held=1;moved=false;
  }else{if(callback==82&&held==1){
   f64 x=facts.numeric_fact(value,"movementX");f64 y=facts.numeric_fact(value,"movementY");
   if(x==x&&y==y&&(x!=0.0||y!=0.0)){
    moved=true;engine.normal_mouse_look(x,y);facts.consume(value);
   };
  }else{if(callback==83&&held==1){
   held=0;
   if(!moved&&facts.numeric_fact(value,"button")==0.0){engine.normal_context();delivered=delivered+1;};
   moved=false;
  };};};
 };};
 };
};
%%end
