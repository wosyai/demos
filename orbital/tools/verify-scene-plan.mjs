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
