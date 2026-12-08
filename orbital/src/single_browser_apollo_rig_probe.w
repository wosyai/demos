%%start
rig=namespace orbital "single_browser_apollo_rig.w";
i32(i32,i32) browser_event=fn(event,value){if(event==0&&rig.load(value)){1}else{0}};
i32(i32) rig_load=fn(value){if(rig.load(value)){1}else{0}};
f64(i32,i32,i32) rig_read=fn(a,b,c){rig.read(a,b,c)};
f64(i32,i32,i32,i32) rig_fact=fn(a,b,c,d){rig.fact(a,b,c,d)};
f64(i32,i32,i32) rig_knuckle=fn(a,b,c){rig.knuckle(a,b,c)};
unit(i32,i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) rig_write=fn(kind,j,a,b,c,d,e,f,g,h,i,k,l,m,n,o,p,q){
 rig.Matrix mx={.words=[a,b,c,d,e,f,g,h,i,k,l,m,n,o,p,q];};rig.update(kind,j,mx);
};
i32(i32,i32,i32) rig_upload=fn(d,b,r){if(rig.upload(d,b,r!=0)){1}else{0}};
%%end
