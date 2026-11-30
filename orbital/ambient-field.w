%%start
math=namespace orbital "presentation.w";
hubs=namespace orbital "constellation.w";
i32 total=12;
i32[12] models=[2,7,3,5,1,4,3,6,7,4,2,5];
f64[7] radii=[0.42,0.115,0.125,0.38,0.32,0.41,0.16];
f64[7] masses=[80.0,4.0,0.6,9.0,18.0,95.0,2.0];
f64[4] cluster_x=[5.80,4.70,-4.90,5.10];
f64[4] cluster_y=[5.80,3.35,-3.10,4.00];
f64[4] cluster_z=[-11.0,7.70,8.00,8.80];
f64[3] offset_x=[-1.15,0.25,1.70];f64[3] offset_y=[0.45,-0.35,0.20];f64[3] offset_z=[-0.25,0.80,-0.45];
f64[17] blank=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
f64[17][12] snapshots=[blank,blank,blank,blank,blank,blank,blank,blank,blank,blank,blank,blank];
f64 last_time=-1.0;
f64(f64) cycle=fn(angle){
    f64 turns=core.sint_to_float<f64>(core.float_to_sint_trunc<i64>(angle/math.TAU));
    angle-turns*math.TAU
};
unit(i32,f64) fill=fn(index,t){
    if(index<total){
        u64 i=core.int_extend<u64>(index);i32 group_id=index/3;u64 g=core.int_extend<u64>(group_id);u64 member=core.int_extend<u64>(index%3);
        f64 group_n=core.sint_to_float<f64>(group_id);f64 member_n=core.uint_to_float<f64>(member);
        i32 mesh=models[i];u64 m=core.int_extend<u64>(mesh-1);
        f64 rate=0.052+group_n*0.003;
        f64 ph=cycle(group_n*1.45+member_n*0.04+t*rate);
        f64 cp=math.cos(ph);f64 sp=math.sin(ph);
        f64 twice=cycle(ph*2.0+member_n*0.15);f64 ct=math.cos(twice);f64 st=math.sin(twice);
        f64 hub=if(group_id==0){0.0}else{0.001*core.sint_to_float<f64>(hubs.center(group_id))};
        f64 hub_y=0.001*core.sint_to_float<f64>(hubs.center_y(group_id));f64 hub_z=0.001*core.sint_to_float<f64>(hubs.center_z(group_id));
        f64 x=hub+cluster_x[g]+offset_x[member]+2.0*cp;
        f64 y=hub_y+cluster_y[g]+offset_y[member]+0.45*st;
        f64 z=hub_z+cluster_z[g]+offset_z[member]+1.60*sp;
        f64 spin=cycle(0.79*core.sint_to_float<f64>(index)+t*(0.27+0.075*member_n));
        f64 bank=cycle(0.34*member_n+t*(0.04+0.013*group_n));
        f64 cs=math.cos(spin);f64 ss=math.sin(spin);f64 cb=math.cos(bank);f64 sb=math.sin(bank);
        f64[17] data=[core.sint_to_float<f64>(mesh),x,y,z,cs,0.0,-ss,ss*sb,cb,cs*sb,radii[m],
            -2.0*rate*sp,0.90*rate*ct,1.60*rate*cp,masses[m],group_n+1.0,8001.0+core.sint_to_float<f64>(index)];
        snapshots[i]=data;
        fill(index+1,t);
    };
};
f64(i32,i32,f64) value=fn(index,field,t){
    if(index<0||index>=total||field<0||field>16){0.0}else{
        if(last_time!=t){fill(0,t);last_time=t;};
        snapshots[core.int_extend<u64>(index)][core.int_extend<u64>(field)]
    }
};
%%end
