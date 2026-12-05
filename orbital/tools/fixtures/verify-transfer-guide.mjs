import assert from 'node:assert/strict';

export function verifyTransferGuide(engine, guide, sun) {
 assert(Math.abs(Math.hypot(...sun)-1)<1e-7);
 const covered=new Map();
 return {
  sample(visual){
   const packet=engine.mission_message(), code=packet&255, site=packet>>10&3;
   // Inspect only the new navigational mode; existing explicit waypoints retain priority.
   if(site===0||(packet>>8&3)||code<15||code>17||visual[60]!==0)return;
   const row=Array.from({length:engine.network_shape(site,-1,0)},(_,i)=>i)
    .find(i=>engine.network_shape(site,i,0)===site*100+1);
   assert.notEqual(row,undefined);
   const x=engine.network_shape(site,row,1), y=engine.network_shape(site,row,2);
   const fixtureZ=engine.network_shape(site,row,3);
   const z=fixtureZ+engine.network_shape(site,row,6)+.004;
   const eye=visual.slice(38,41);
   const [a,b,c,d]=visual.slice(54,58),[r,s]=visual.slice(46,48),[ox,oy]=visual.slice(44,46);
   const coords=[x-eye[0],y-eye[1],z-eye[2]];
   const right=a*coords[0]+b*coords[2], down=-b*coords[0]+a*coords[2], up=c*coords[1]+d*down;
   const depth=d*coords[1]-c*down;
   const px=(r*right+s*up)*ox,py=(-s*right+r*up)*oy;
   const span=Math.max(Math.abs(px),Math.abs(py));
   const clear=eye[2]>=fixtureZ&&engine.camera_clip(...eye,x,y,z)>=.97;
   const marker=[...guide.waypoint(...eye,a,b,c,d,r,s,ox,oy,1,...visual.slice(60,64))];
   const route=code===15?1000+site:site*100+1;
   const label=code===15?'transfer':'approach';
   const entries=covered.get(site)??{};
   const seen=(k)=>entries[k]=(entries[k]??0)+1;
   if(!clear){
    assert.deepEqual(marker,[0,0,0,0],'do not point through an obstruction');
    seen(label+' blocked');
   }else{
    assert.equal(marker[0],route,'clear mission target must have the correct navigation or coupler marker');
    if(depth>=.05&&span<=depth){
     assert.equal(marker[3],0);
     assert(Math.abs(marker[1]-px/depth)<1e-7&&Math.abs(marker[2]-py/depth)<1e-7);
     seen(label+' on screen');
    }else{
     assert(marker[3]>=1&&marker[3]<=4);
     assert(Math.abs(Math.max(Math.abs(marker[1]),Math.abs(marker[2]))-.86)<1e-7);
     seen(label+' edge');
    }
   }
   if(clear&&code===15){
    // Reuse this real clear line and the same raster optics. Rotate only the view
    // to confirm the indicator changes from an edge arrow to a centered diamond.
    const yaw=Math.atan2(coords[0],-coords[2]);
    const pitch=Math.atan2(coords[1],Math.hypot(coords[0],coords[2]));
    const looked=[...guide.waypoint(...eye,Math.cos(yaw),Math.sin(yaw),Math.cos(pitch),Math.sin(pitch),
      r,s,ox,oy,1,...visual.slice(60,64))];
    assert.equal(looked[0],route);assert.equal(looked[3],0);
    assert(Math.hypot(looked[1],looked[2])<1e-7);
    seen(label+' looked at');
   }
   if(clear&&code!==15){
    // Behind the same actual coupler, do not confuse a silhouette with the front.
    const darkEye=[x-.4*sun[0],y-.4*sun[1],fixtureZ-.4*sun[2]];
    assert(darkEye[2]<fixtureZ&&darkEye.reduce((sum,coord,j)=>sum+(coord-[x,y,fixtureZ][j])*sun[j],0)<0);
    const behind=[...guide.waypoint(...darkEye,a,b,c,d,r,s,ox,oy,1,...visual.slice(60,64))];
    assert.deepEqual(behind,[0,0,0,0],'front-only coupler must not be advertised from behind');
    seen(label+' rear silhouette');
   }
   covered.set(site,entries);
  },
  report(){
   const relay=covered.get(2),power=covered.get(3);
   assert(relay?.['transfer edge']>0,'real far Relay bearing');
   assert(relay?.['transfer looked at']>0,'real far Relay becomes a diamond when aimed at');
   assert(relay?.['transfer blocked']>0,'real far Relay obstruction');
   assert(relay?.['approach on screen']>0,'real near Relay coupler');
   assert(power?.['transfer blocked']>0,'real far Power obstruction');
   assert(power?.['approach edge']>0,'real near Power direction');
   assert(power?.['approach on screen']>0,'real near Power coupler');
   assert(power?.['approach rear silhouette']>0&&relay?.['approach rear silhouette']>0);
   console.log('TRANSFER CUES',JSON.stringify(Object.fromEntries(covered)));
  },
 };
}
