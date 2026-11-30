export function emitLegacyBody({shell,box,tube,rig}){
 const navy=[.035,.067,.085,.48], rubber=[.039,.048,.052,.32], white=[.75,.74,.66,.18], panel=[.24,.30,.32,.50], gold=[.42,.25,.09,.92], pale=[.83,.86,.83,.64], red=[.64,.18,.055,.54];

 shell(0,[0,-.38,0],.26,.325,.16,white);
 shell(0,[0,-.39,.102],.205,.21,.126,panel);
 const seam=[.59,.59,.53,.22],trim=[.098,.138,.144,.49],knuckle=[.236,.216,.174,.24],leather=[.099,.110,.102,.19];
 tube(0,[[0,-.169,.013],[0,-.143,.013],[0,-.126,.013]],[.112,.118,.106],trim,false,24);
 tube(0,[[0,-.141,.013],[0,-.132,.013]],[.119,.116],pale,false,20);
 for(const side of [-1,1]){
  tube(0,[[side*.157,-.186,.044],[side*.173,-.223,.120],[side*.165,-.295,.190],[side*.144,-.368,.199]],.013,trim,false,10);
  box(0,[side*.166,-.250,.150],[.027,.019,.024],panel,false,.006);
 }
 shell(0,[0,-.37,-.14],.135,.104,.066,navy);
 shell(0,[0,-.37,-.196],.092,.042,.015,panel);
 for(const s of [-1,1]){
  shell(0,[s*.16,-.66,0],.112,.102,.125,rubber);
  shell(0,[s*.155,-.86,.007],.10,.234,.111,white);
  shell(0,[s*.166,-1.102,.013],.094,.087,.101,navy);
  shell(0,[s*.171,-1.237,.014],.083,.184,.089,white);
  shell(0,[s*.173,-1.409,-.044],.100,.103,.158,navy);
  shell(0,[s*.173,-1.417,-.093],.089,.065,.148,panel);
  for(const y of [-.995,-1.020,-1.040])tube(0,[[s*.163,y-.006,.012],[s*.164,y+.006,.012]],[.091,.092],seam,false,16);
  box(0,[s*.165,-1.091,.103],[.065,.047,.020],navy,false,.015);
  box(0,[s*.173,-1.393,.091],[.078,.027,.021],trim,false,.009);
  box(0,[s*.173,-1.449,-.057],[.095,.015,.142],rubber,false,.014);
  for(let n=0;n<4;n++)box(0,[s*.173,-1.461,-.128+n*.055],[.077,.007,.014],navy,false,.004);
 }
 shell(1,[0,.009,.01],.148,.166,.155,pale);
 shell(1,[0,-.019,-.099],.125,.092,.079,navy);
 shell(1,[0,-.020,-.129],.106,.069,.056,gold);
 box(1,[0,-.016,.148],[.033,.020,.015],navy,false,.006);
 box(1,[0,-.015,.164],[.013,.006,.004],red,false,.003);
 for(let i=0;i<2;i++){
  const j=4+3*i;
  shell(j,[0,0, .11],.098,.098,.171,white);
  shell(j,[0,0,.225],.082,.081,.069,panel);
  shell(j+1,[0,0,.018],.072,.074,.062,seam);
  tube(j+1,[[0,0,.014],[0,0,.046],[0,0,.103],[0,0,.156],[0,0,.176]],[.077,.080,.077,.067,.060],white,true,26);
  for(const z of [.045,.062,.081,.101,.121,.141])tube(j+1,[[0,0,z-.004],[0,0,z],[0,0,z+.004]],[.077-(z-.045)*.09,.081-(z-.045)*.10,.077-(z-.045)*.09],white,'close',22);
  tube(j+1,[[0,0,.158],[0,0,.180],[0,0,.212],[0,0,.227]],[.063,.073,.065,.051],navy,true,28);
  tube(j+1,[[0,0,.176],[0,0,.183],[0,0,.189]],[.073,.074,.071],gold,true,26);
  tube(j+1,[[0,0,.193],[0,0,.197]],[.072,.071],red,true,24);
  box(j+1,[0,.068,.116],[.034,.012,.041],panel,'close',.009);
  box(j+1,[0,.081,.116],[.023,.002,.024],navy,'close',.005);
  box(j+1,[.007,.084,.124],[.011,.001,.004],gold,'close',.002);
  if(i){
   shell(j+2,[0,0,.040],.047,.039,.058,panel);
   shell(j+2,[.037,-.012,.044],.021,.026,.042,rubber);
   for(let f=0;f<4;f++)shell(j+2,[(f-1.5)*.021,.001,.079],.013,.020,.037,rubber);
  }else{
   // The broad silhouette suffices while holding the controller. Draw
   // individual digits only for a reach, release, or a necessary lift.
   shell(j+2,[0,0,.040],.047,.039,.058,panel,true,'rest');
   shell(j+2,[-.037,-.012,.044],.021,.026,.042,rubber,true,'rest');
   for(let f=0;f<4;f++)shell(j+2,[(f-1.5)*.021,.001,.079],.013,.020,.037,rubber,true,'rest');
   shell(j+2,[0,0,.035],.046,.027,.042,panel,true,'grip');
   shell(j+2,[0,.022,.037],.040,.010,.030,leather,true,'grip');
   for(const [segment,[l,rad]] of rig.handPolicy.proceduralDigits().entries()){
    const jnt=12+segment;
    shell(jnt,[0,0,l*.50],rad,rad*.92,l*.55,rubber,true,'grip');
    shell(jnt,[0,rad*.73,l*.49],rad*.76,.0047,l*.34,knuckle,'close','grip');
   }
   shell(24,[0,0,.018],.015,.014,.023,rubber,true,'grip');
   shell(25,[0,0,.016],.013,.012,.021,rubber,true,'grip');
  }
 }

}

export function emitLegacyEquipment({box,tube,neutralControls}){
 const add=(a,b)=>a.map((x,i)=>x+b[i]);
 const titanium=[.39,.44,.46,.77],plate=[.73,.75,.70,.65],dark=[.026,.044,.050,.40],rubber=[.028,.040,.046,.36];
 const teal=[.06,.37,.44,.68],gold=[.79,.36,.08,.72],bright=[.73,.74,.66,.80],ceramic=[.23,.27,.26,.46],warning=[.34,.13,.06,.48];
 const back=(c,h,m,r)=>box(84,c,h,m,false,r);
 // Split main pack, rear pressure canisters and removable louver panel.
 back([0,-.49,.24],[.278,.205,.094],dark,.032);
 back([0,-.485,.325],[.258,.190,.057],plate,.033);
 back([0,-.433,.386],[.228,.104,.019],titanium,.018);
 back([0,-.432,.408],[.158,.069,.012],dark,.014);
 back([0,-.625,.375],[.185,.036,.022],ceramic,.012);
 for(let n=0;n<6;n++)back([0,-.480+n*.020,.422],[.140,.004,.006],titanium,.003);
 for(const x of [-.195,.195]){
  tube(84,[[x,-.646,.405],[x,-.617,.431],[x,-.342,.431],[x,-.317,.407]],[.047,.067,.067,.043],ceramic,false,16,true);
  for(const y of [-.591,-.390])tube(84,[[x,y-.011,.431],[x,y+.011,.431]],[.071,.071],titanium,false,14);
  for(const y of [-.579,-.286])tube(84,[[x,y,.381],[x,y,.412]],[.012,.009],bright,false,8);
 }
 for(const [i,sign] of [-1,1].entries()){
  const x=t=>sign*t,j=85+i,accent=i?teal:gold;
  back([x(.302),-.480,.268],[.055,.145,.082],plate,.019);
  back([x(.328),-.617,.308],[.054,.038,.053],titanium,.012);
  const hose=[[x(.259),-.312,.368],[x(.327),-.296,.326],[x(.370),-.321,.232],[x(.372),-.391,.151],[x(.339),-.421,.095]];
  tube(84,hose,.020,rubber,false,12);
  tube(84,hose.map(p=>add(p,[0,-.039,.015])),.012,warning,false,10);
  for(const y of [-.585,-.450]){
   tube(84,[[x(.374),y,.287],[x(.396),y,.287],[x(.415),y,.287],[x(.422),y,.287]],[.037,.044,.039,.029],titanium,false,14);
   tube(84,[[x(.421),y,.287],[x(.429),y,.287]],[.024,.020],dark,false,14,true);
  }
  // Parallel support channel, outer hinge, captive bolts and a controller bellows.
  box(84,[x(.309),-.345,-.083],[.033,.029,.372],titanium,true,.014);
  box(84,[x(.311),-.319,-.142],[.024,.011,.298],plate,true,.008);
  box(84,[x(.287),-.290,-.451],[.043,.045,.071],dark,true,.015);
  box(84,[x(.285),-.243,-.446],[.025,.008,.046],accent,true,.005);
  for(const z of [-.436,-.400])tube(84,[[x(.310),-.245,z],[x(.310),-.236,z]],[.009,.008],bright,true,8);
  const {stem,handle:anchor}=neutralControls[i];
  tube(84,[add(stem,[0,-.036,.009]),stem],[.044,.032],titanium,true,16);
  tube(j,[stem,add(stem,[0,-.014,-.012]),add(stem,[0,-.016,-.023]),add(stem,[0,-.031,-.039]),anchor],[.023,.027,.021,.023,.018],rubber,true,14);
  tube(j,[add(anchor,[0,-.017,.005]),anchor,add(anchor,[0,.044,-.028])],[.026,.029,.022],dark,true,16);
  const cap=add(anchor,[0,.048,-.028]);
  tube(j,[add(cap,[0,-.011,0]),cap,add(cap,[0,.008,-.005])],[.023,.025,.020],accent,true,14,true);
 }
}
