import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const compiled=new WebAssembly.Module(readFileSync(process.argv[2]));
const stubs={};
for(const {module,name} of WebAssembly.Module.imports(compiled))(stubs[module]??={})[name]=()=>0;
const app=new WebAssembly.Instance(compiled,stubs).exports;app._start();
let checks=0;
for(let n=0;n<256;n++){
 const [active,playing,station,visible,intro,eva,sky,earth]=Array.from({length:8},(_,i)=>n>>i&1);
 for(let camera=0;camera<4;camera++){
  const scan=active&&playing&&station&&visible;
  const visor=active&&station&&visible&&playing&&!intro;
  const detail=eva&&sky&&earth&&active;
  const expected=+scan|(+visor<<1)|(+detail<<2)|(+((camera===1))<<3);
  assert.equal(app.scene_visibility(active,playing,station,visible,intro,eva,sky,earth,camera),expected);
  checks++;
 }
}
for(let i=0;i<8;i++){
 const [a,d,r]=[0,1,2].map(j=>i>>j&1);
 assert.equal(app.scene_contact_mask(a,d,r),a|(d&&r?2:0)|(d?8:0));
 checks++;
}
const values=[-.48,-.150001,-.15,-.149999,-.080001,-.08,-.079999,-.04,0,.04,.079999,.08,.080001,.149999,.15,.150001,.48];
let seed=18037;
const rnd=()=>((seed=(Math.imul(seed,1664525)+1013904223)>>>0)>>>16)/65536;
for(let i=0;i<20000;i++){
 const [x,y,z,a,b]=Array.from({length:5},()=>values[Math.floor(rnd()*values.length)]);
 const third=i%2;
 assert.equal(app.scene_plaque_dismissal(third,x,y,z,a,b,0,0,0,0,0),+(third||Math.hypot(x,y,z)>.08||Math.hypot(a,b)>.15));
 const base=[1.125,-3.25,0.063,-0.34,0.22], now=[x,y,z,a,b].map((v,j)=>v+base[j]);
 const [dx,dy,dz,da,db]=now.map((v,j)=>v-base[j]);
 assert.equal(app.scene_plaque_dismissal(third,...now,...base),+(third||Math.hypot(dx,dy,dz)>.08||Math.hypot(da,db)>.15));
 checks++;
}
console.log('PASS complete scene visibility/scan masks and plaque exit boundary',checks);

// The real WOSY GPU receipt owns header, destination, bounds, and byte offsets.
assert.equal(app.scene_upload_header(800,120,1,0,0),1);
assert.equal(app.scene_upload_header(800,120,1,1,0),-1);
for(const args of [[799,120,1,0,0],[800,0,1,0,0],[800,121,1,0,0],[800,20040,1,0,0],[800,120,9,0,0],[800,120,1,0,-1]]){
 assert.equal(app.scene_upload_header(...args),0);
}
const receipt=(args,lane,ready=1,...facts)=>app.scene_upload_receipt(...args,ready,lane,...facts);
const slice=[24,6,4,4,3], facts=[4,24,48];
assert.equal(receipt(slice,0,1,...facts),0,'room capacity must come from the successful full commit');
app.scene_upload_commit(1,800,120);
assert.equal(receipt(slice,0,1,...facts),2);
assert.equal(receipt(slice,0,0,...facts),0);
assert.equal(receipt(slice,0,1,5,24,48),0);
assert.equal(receipt(slice,0,1,4,32,48),0);
assert.equal(receipt(slice,0,1,4,24,56),0);
assert.equal(receipt([32,6,4,97,3],0,1,97,24,48),0);
assert.equal(receipt([24,6,4,4,116],0,1,4,928,48),0);
assert.equal(receipt([56,6,4,4,3],0,1,...facts),0);
assert.deepEqual([0,1,2].map(lane=>app.scene_upload_motion(4,lane)),[13,4,5]);
assert.equal(app.scene_upload_offset(0,4),128);
assert.equal(app.scene_upload_offset(1,3),6);
assert.equal(app.scene_upload_offset(0,134217728),4294967296);
assert.deepEqual([0,1,2,3,4,5].map(lane=>receipt([800,120,7,0,0],lane,0,NaN,NaN,NaN)),[1,3,-1,120,0,1]);
assert.deepEqual([0,1,2,3,4,5].map(lane=>receipt(slice,lane,1,...facts)),[2,0,2,6,3,0]);
assert.equal(app.scene_station_draw(0,0,0,1,0),1);
assert.equal(app.scene_station_draw(0,1,0,0,0),2);
assert.equal(app.scene_station_draw(0,1,0,1,0),0);
assert.equal(app.scene_station_draw(0,1,0,1,1),2);
assert.equal(app.scene_station_draw(1,0,0,0,1),0);
assert.equal(app.scene_station_draw(1,0,1,0,0),1);
assert.equal(app.scene_station_draw(1,0,1,1,0),0);
