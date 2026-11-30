%%start
math=namespace orbital "presentation.w";
i32(i32,i32,i32,i32,i32,i32,i32,i32,i32) visibility=fn(active,playing,station,visible,intro,eva,sky,earth,camera){
 bool scan=active!=0&&playing!=0&&station!=0&&visible!=0;
 bool earth_detail=active!=0&&eva!=0&&sky!=0&&earth!=0;
 (if(scan){1}else{0})+(if(scan&&intro==0){2}else{0})+(if(earth_detail){4}else{0})+(if(camera==1){8}else{0})
};
i32(i32,i32,i32) contacts=fn(apple,debris,rock){
 (if(apple!=0){1}else{0})+(if(debris!=0&&rock!=0){2}else{0})+(if(debris!=0){8}else{0})
};
i32(i32,f64,f64,f64,f64,f64) plaque_dismissal=fn(third,dx,dy,dz,dyaw,dpitch){
 if(third!=0||math.norm(dx,dy,dz)>0.08||math.norm(dyaw,dpitch,0.0)>0.15){1}else{0}
};
%%end
