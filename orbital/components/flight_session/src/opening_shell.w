%%start
i32(i32,i32) opening_shell=fn(orbital,procedural){
 if(orbital!=0||procedural!=0){0}else{1}
};
# Query names are the browser wire. Recognized values and their meaning live here.
i32(i32,i32,f64,f64,f64,f64) opening_value=fn(option,n,a,b,c,d){
 i32 matched=0;
 if((option==0)&&n==7&&a==420914266223.0&&b==416619429993.0&&c==108.0&&d==0.0){matched=1;};
 if((option==1)&&n==10&&a==476748841072.0&&b==429503348835.0&&c==416619298933.0&&d==108.0){matched=1;};
 if((option==2)&&n==1&&a==49.0&&b==0.0&&c==0.0&&d==0.0){matched=1;};
 if((option==3)&&n==4&&a==463864135782.0&&b==108.0&&c==0.0&&d==0.0){matched=1;};
 if((option==4||option==5||option==6)&&n==6&&a==442388250732.0&&b==519697530977.0&&c==0.0&&d==0.0){matched=1;};
 if((option==7)&&n==6&&a==468158316660.0&&b==442388840553.0&&c==0.0&&d==0.0){matched=1;};
 matched
};
i32(i32,f64,f64,f64,f64,i32,f64,f64,f64,f64) opening_request=fn(en,ea,eb,ec,ed,sn,sa,sb,sc,sd){
 opening_shell(opening_value(0,en,ea,eb,ec,ed),opening_value(1,sn,sa,sb,sc,sd))
};
%%end
