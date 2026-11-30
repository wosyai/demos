%%start
struct copy Hull {i32 id;i32 style;i32 x;i32 y;i32 z;i32 hx;i32 hy;i32 hz;}
Hull(i32,i32,i32,i32,i32,i32,i32,i32) piece=fn(id,style,x,y,z,hx,hy,hz){
    {.id=id;.style=style;.x=x;.y=y;.z=z;.hx=hx;.hy=hy;.hz=hz;}
};
i32(i32) count=fn(node){if(node==1){15}else{if(node==2){18}else{if(node==3){16}else{0}}}};
i32(i32) center=fn(node){if(node==1){44000}else{if(node==2){-36000}else{if(node==3){-10000}else{0}}}};
i32(i32) center_y=fn(node){if(node==1){18000}else{if(node==2){-18000}else{if(node==3){39000}else{0}}}};
i32(i32) center_z=fn(node){if(node==1){-35000}else{if(node==2){-43000}else{if(node==3){31000}else{0}}}};
Hull(i32,Hull) translate=fn(node,b){
 if(b.id==0){b}else{piece(b.id,b.style,center(node)+b.x,center_y(node)+b.y,center_z(node)+b.z,b.hx,b.hy,b.hz)}
};
i32(i32) coupler=fn(node){if(node>=1&&node<=3){node*100+1}else{0}};
Hull(i32) cooling=fn(i){
    Hull[15] table=[
        piece(110,1,0,0,370,3250,1090,920),
        piece(111,2,-2000,0,1370,950,1000,190),
        piece(112,2,0,0,1370,950,1000,190),
        piece(113,2,2000,0,1370,950,1000,190),
        piece(114,3,-2670,2390,-880,95,1475,925),
        piece(115,3,-860,2920,-510,635,1900,95),
        piece(116,3,2610,2480,-570,690,1550,95),
        piece(117,3,-2340,-2110,-650,95,1220,780),
        piece(118,2,0,920,-530,3200,155,175),
        piece(119,2,0,-915,-530,3200,155,175),
        piece(120,2,-2530,0,-530,135,790,155),
        piece(121,2,2610,0,-530,135,790,155),
        piece(101,4,-1300,-500,1700,170,160,90),
        piece(102,5,0,0,1660,280,260,100),
        piece(103,6,620,0,1660,90,125,100)
    ];
    table[core.int_extend<u64>(i)]
};
Hull(i32) relay=fn(i){
    Hull[18] table=[
        piece(210,2,-1740,1530,0,560,99,119),
        piece(211,2,0,-2300,0,1800,210,260),
        piece(212,2,-2300,-215,0,128,1660,123),
        piece(213,2,2170,-1200,0,128,730,123),
        piece(214,2,2170,-390,0,230,199,200),
        piece(215,2,-1400,1530,0,200,119,155),
        piece(216,2,1910,-1910,0,420,420,260),
        piece(217,2,-1910,-1910,0,420,420,260),
        piece(218,1,0,-2550,400,900,400,680),
        piece(219,1,0,-2550,1680,200,200,680),
        piece(220,7,0,-2550,2550,880,780,200),
        piece(221,7,0,-2550,2800,130,130,230),
        piece(222,1,730,-2410,-470,940,735,380),
        piece(223,9,-2360,1120,-790,118,580,852),
        piece(224,9,-2360,-385,-610,118,739,672),
        piece(201,4,-810,-2530,1130,170,160,90),
        piece(202,5,510,-2510,1130,200,180,90),
        piece(203,6,850,-2580,1130,90,100,90)
    ];
    table[core.int_extend<u64>(i)]
};
Hull(i32) power=fn(i){
    Hull[16] table=[
        piece(310,1,0,270,180,4250,110,100),
        piece(311,2,0,0,200,750,970,850),
        piece(312,1,-3050,0,0,240,1600,150),
        piece(313,1,3050,0,0,240,1600,150),
        piece(314,8,-5300,1500,0,2400,340,85),
        piece(315,8,-5300,-1500,0,2400,340,85),
        piece(316,8,5300,1500,0,2400,340,85),
        piece(317,8,5300,-1500,0,2400,340,85),
        piece(318,2,1700,250,1130,180,135,150),
        piece(319,1,0,-275,180,4250,110,100),
        piece(320,1,0,0,-355,4250,98,86),
        piece(321,1,-3050,0,-100,140,300,280),
        piece(322,1,3050,0,-100,140,300,280),
        piece(301,4,840,620,1150,170,160,90),
        piece(302,5,850,250,1150,140,150,90),
        piece(303,6,1380,250,1150,80,100,90)
    ];
    table[core.int_extend<u64>(i)]
};
Hull(i32,i32) hull=fn(node,i){
    if(i<0||i>=count(node)){piece(0,0,0,0,0,0,0,0)}
    else{if(node==1){cooling(i)}else{if(node==2){relay(i)}else{power(i)}}}
};
i32(i32) task=fn(node){if(node>=1&&node<=3){node}else{0}};
i32(i32) fixture_start=fn(node){count(node)-3};
i32(i32) axis_clearance_x=fn(node){
    Hull port=hull(node,fixture_start(node));
    center(node)+port.x
};
i32(i32) stand_off=fn(node){
    Hull port=hull(node,fixture_start(node));
    center_z(node)+port.z+port.hz+1500
};
Hull(i32,i32,i32) hull_at=fn(node,i,steer){
    Hull b=hull(node,i);
    if(node==2&&(i==10||i==11)&&(steer==1||steer== -1)){
        i32 x=if(i==10){410}else{590};
        piece(b.id,b.style,x*steer,b.y,b.z-100,b.hx,b.hy,b.hz)
    }else{b}
};
i32(i32,i32,i32,i32) action=fn(mounted,touched,fixture,stage){
    if(mounted<1||mounted>3||mounted!=touched){stage}else{
        i32 p=coupler(mounted);
        if(fixture==p+1&&stage==0){1}else{if(fixture==p+2&&stage==1){2}else{stage}}
    }
};
%%end
