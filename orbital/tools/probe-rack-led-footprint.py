"""Compare raster sample centers of the original/new lit rack indicators on the Linux mission replay."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile

p = argparse.ArgumentParser()
p.add_argument('receipt', type=Path)
p.add_argument('candidate', type=Path)
p.add_argument('roots', nargs='+', type=Path)
a = p.parse_args()
receipt=json.loads(a.receipt.read_bytes())
assert receipt['source_wosy']=='f7489e94393034c5188ae90b772089454b555f85'
env=os.environ.copy()
for name,key in {'ORBITAL_TEST_WASM':'wasm/engine.wasm','ORBITAL_AUDIO_WASM':'wasm/audio.wasm',
                 'RELAY_PARTS_WASM':'wasm/relay_parts.wasm','TURNED_MESH_WASM':'wasm/turned_mesh.wasm',
                 'ORBITAL_POINTER_WASM':'wasm/pointer.wasm','SPACECRAFT_PROFILE':'wasm/spacecraft.wasm',
                 'RENDER_PROFILE':'wasm/render_scene.wasm','RACK_BASE':'assets/spacecraft-art.mesh'}.items():
    item=receipt['files'][key]
    f=next(r/item['url'] for r in a.roots if (r/item['url']).exists())
    assert hashlib.sha256(f.read_bytes()).hexdigest()==item['sha256'],key
    env[name]=str(f.resolve())
env['RACK_CANDIDATE']=str(a.candidate.resolve())
tools=Path(__file__).resolve().parent
s=(tools/'replay-relay-packet.mjs').read_text()
def insert(anchor,code):
    global s
    assert s.count(anchor)==1,anchor
    s=s.replace(anchor,code+'\n'+anchor)

insert('e=new WebAssembly.Instance(w,im).exports;',r"""
let rackProbeNetwork,rackProbeDirty=false;
im.orbital.indexed=(p,n,q,m,kind)=>{
 if(kind===7){
  rackProbeNetwork=[new Float32Array(e.memory.buffer,p,n).slice(),new Uint16Array(e.memory.buffer,q,m).slice()];
  rackProbeDirty=true;
 }
};
""")
insert('const ephemera=process.env.VERIFY_EPHEMERA?',r"""
const {bindSpacecraftArt}=await import('../web/browser-boundary.mjs');
const {bindPointerIntent}=await import('../web/browser-boundary.mjs');
const {bindSceneRenderPolicy}=await import('../web/browser-boundary.mjs');
const rackProbeNoop=()=>{};let rackProbeLens,rackProbeRanges;
const rackProbePointer=await bindPointerIntent(readFileSync(process.env.ORBITAL_POINTER_WASM),()=>0,rackProbeNoop,rackProbeNoop,()=>0,(x,y,a,b)=>rackProbeLens=[x,y,b/(a+1)],rackProbeNoop);
const rackProbePolicy=await bindSceneRenderPolicy(readFileSync(process.env.RENDER_PROFILE),rackProbeNoop);
const rackProbeOld=readFileSync(process.env.RACK_BASE),rackProbeNew=readFileSync(process.env.RACK_CANDIDATE);
const rackProbeShip=await bindSpacecraftArt(raw,readFileSync(process.env.SPACECRAFT_PROFILE),rackProbeOld.buffer.slice(rackProbeOld.byteOffset,rackProbeOld.byteOffset+rackProbeOld.byteLength));
assert(rackProbeOld.subarray(0,1848).equals(rackProbeNew.subarray(0,1848))&&rackProbeOld.subarray(1848+212608).equals(rackProbeNew.subarray(1848+212608)));
const rackProbeData=[];
const rackProbeTarget=new Set([111,112,113,218,222,311]);
let rackProbeSame=0;
for(let i=0;i<42;i++){
 const table=Array.from({length:11},(_,j)=>rackProbeOld.readFloatLE(i*44+j*4));
 const [id,,,,,,,start,count]=table;
 for(let row=0;row<count;row++){
  const at=1848+32*(start+row), tag=rackProbeOld.readFloatLE(at+28);
  if(!rackProbeTarget.has(id)||tag<1.10||tag>1.15){
   assert(rackProbeOld.subarray(at,at+32).equals(rackProbeNew.subarray(at,at+32)));rackProbeSame++;continue;
  }
  assert.equal(rackProbeOld.readFloatLE(at+8),rackProbeNew.readFloatLE(at+8));
  assert(rackProbeOld.subarray(at+12,at+32).equals(rackProbeNew.subarray(at+12,at+32)));
  assert(row+4<=count);
  const corners=b=>Array.from({length:4},(_,r)=>[0,1,2].map(k=>b.readFloatLE(at+32*r+4*k)));
  const before=corners(rackProbeOld),after=corners(rackProbeNew);
  for(let j=1;j<4;j++)assert.equal(tag,rackProbeOld.readFloatLE(at+32*j+28));
  rackProbeData.push({table,site:Math.floor(id/100),side:Math.sign(before[0][2]-table[3]),bank:Math.round((tag-1.11)*100),before,after});
  row+=3;
 }
}
assert(rackProbeData.length>20);
let rackProbeResults={samples:0,matchedFaces:0,projectedLamps:0,nativeBefore:0,nativeAfter:0,playedBefore:0,playedAfter:0,promotedLamps:0,previouslyMissing:0};
const rackProbeSites={};
function rackSamplePixels(corners,cam,halfW,halfH){
 const {eye:[ex,ey,ez],basis:[cy,sy,cp,sp],roll:[r,s]}=cam;
 const [ox,oy,near]=rackProbeLens;
 const poly=[];
 for(const [px,py,pz] of corners){
  const x=px-ex,y=py-ey,z=pz-ez,qx=cy*x+sy*z,qz=-sy*x+cy*z,ay=cp*y+sp*qz,w=sp*y-cp*qz;
  if(w<=near)return 0;
  poly.push([(1+(r*qx+s*ay)*ox/w)*halfW,(1+(-s*qx+r*ay)*oy/w)*halfH]);
 }
 let count=0;
 const low=Math.max(0,Math.ceil(Math.min(...poly.map(p=>p[1]))-.5));
 const high=Math.min(2*halfH-1,Math.floor(Math.max(...poly.map(p=>p[1]))-.5));
 for(let y=low;y<=high;y++){
  const xs=[];
  for(let j=0;j<4;j++){
   const [a,b]=poly[j],[c,d]=poly[(j+1)%4];
   if(Math.min(b,d)<=y+.5&&y+.5<Math.max(b,d))xs.push(a+(c-a)*(y+.5-b)/(d-b));
  }
  if(xs.length===2)count+=Math.max(0,Math.min(2*halfW-1,Math.floor(Math.max(...xs)-.5))-Math.max(0,Math.ceil(Math.min(...xs)-.5))+1);
 }
 return count;
}
function measureRackProbe(){
 rackProbeResults.samples++;
 if(!rackProbeNetwork)return;
 const flags=rackProbePointer.render_view(V[15],V[32],V[43],V[44],V[45],1,1,1);
 if(!(flags&1))return;
 if(rackProbeDirty){rackProbeRanges=rackProbeShip.assemble(...rackProbeNetwork).ranges;rackProbeDirty=false;}
 const cam={eye:V.slice(38,41),basis:V.slice(54,58),optics:rackProbeLens.slice(0,2),roll:V.slice(46,48)};
 const sites=new Set(rackProbeShip.visible(rackProbeRanges,cam));
 rackProbePolicy.rackLights(0,S[37]);const banks=rackProbePolicy.rackLights(1,0);
 if(!sites.size||!banks)return;
 const descriptor=new Set();
 for(let site=1;site<=3;site++)if(sites.has(rackProbeRanges[site-1])){
  for(let i=0;i<raw.network_shape(site,-1,0);i++)descriptor.add(Array.from({length:7},(_,k)=>raw.network_shape(site,i,k)).join(','));
 }
 for(const r of rackProbeData){
  if(!sites.has(rackProbeRanges[r.site-1])||!descriptor.has(r.table.slice(0,7).join(','))||!(banks&(1<<r.bank))||r.side*(cam.eye[2]-r.before[0][2])<=0)continue;
  rackProbeResults.matchedFaces++;
  const [before,after]=[r.before,r.after].map(p=>rackSamplePixels(p,cam,195,422));
  const [smallBefore,smallAfter]=[r.before,r.after].map(p=>rackSamplePixels(p,cam,130,281));
  assert(after>=before&&smallAfter>=smallBefore);
  if(after>0)rackProbeResults.projectedLamps++;
  for(const row of [rackProbeResults,rackProbeSites[r.site]??={before:0,after:0,smallBefore:0,smallAfter:0,missing:0,readable:0}]){
   if(row===rackProbeResults){
    row.nativeBefore+=before;row.nativeAfter+=after;row.playedBefore+=smallBefore;row.playedAfter+=smallAfter;
    row.previouslyMissing+=+(before===0&&after>0);row.promotedLamps+=+(before<4&&after>=4);
   }else{row.before+=before;row.after+=after;row.smallBefore+=smallBefore;row.smallAfter+=smallAfter;row.missing+=+(before===0&&after>0);row.readable+=+(before<4&&after>=4);}
  }
 }
}
""")
s=s.replace('raw.project_visual(.63,390/844,2);sample();draws++;','raw.project_visual(.63,390/844,2);measureRackProbe();sample();draws++;')
insert(' const coverage=cargo.summary();',r"""
 assert.equal(rackProbeResults.samples,draws);assert(rackProbeResults.projectedLamps>0);
 console.log('RACK_LED_FOOTPRINT',JSON.stringify({sizes:[rackProbeOld.length,rackProbeNew.length],unchangedVertices:rackProbeSame,ledQuads:rackProbeData.length,stats:rackProbeResults,sites:rackProbeSites}));
""")
with tempfile.NamedTemporaryFile(mode='w',suffix='.mjs',dir=tools) as f:
    f.write(s);f.flush()
    subprocess.run(['node',f.name,'--deflect','--power'],env=env,check=True)
