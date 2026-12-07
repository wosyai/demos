import fs from 'node:fs';import assert from 'node:assert/strict';
import {bufferFor,profiles} from './fixtures/audio-synth-before.mjs';
import {bindAudio} from './fixtures/component-interlink.mjs';import {createSuitAudio} from '../web/browser-boundary.mjs';
const wasm=fs.readFileSync(process.env.ORBITAL_AUDIO_WASM??new URL('../components/suit_audio/.wosy/artifacts/app/dev/main/main',import.meta.url));
for(const rate of [44100,48000]){
 let synthesis,nodes=[],gains=[],played=[],contexts=0;const haptics=[];
 const createBuffer=(channels,length,sampleRate)=>{assert.equal(channels,1);const pcm=new Float32Array(length);return {length,sampleRate,getChannelData:()=>pcm};};
 const ctx={sampleRate:rate,state:'running',currentTime:0,destination:{},createBuffer,
   createBufferSource(){const o={stops:0,playbackRate:{},connect:x=>x,disconnect(){},start(){played.push(o)},stop(){o.stops++;o.onended()}};nodes.push(o);return o;},
   createGain(){const g={gain:{value:0},connect:x=>x,disconnect(){}};gains.push(g);return g;},close:async()=>{}};
 const userActivation={isActive:true};
 const device=createSuitAudio({browser:{navigator:{userActivation}},onHapticHint:value=>haptics.push(value),createContext:()=>(contexts++,ctx)});
 const originalSet=device.setSynthesis;device.setSynthesis=value=>{synthesis=value;originalSet(value)};
 let cargo=0,mount=0,live=1;
 const scene={network_route:()=>mount,cargo_event:i=>i===8?cargo:0,field_event:()=>0,suit_event:()=>0,field_event_strength:()=>0,power_part:()=>0,relay_effects:i=>({3:1,4:live,5:0,12:.12}[i]??0)};
 const p=await bindAudio({module:wasm,engine:()=>scene,device,continuousRelay:true});
 assert.equal(p.key,"wosy.orbital.soundMuted");p.sample();
 assert.equal(await device.unlock({type:'pointerdown',isTrusted:false}),false);assert.equal(contexts,0);
 userActivation.isActive=false;
 assert.equal(await device.unlock({type:'pointerdown',isTrusted:true}),false);
 assert.equal(contexts,0);
 delete userActivation.isActive;
 assert.equal(await device.unlock({type:'pointerdown',isTrusted:true}),true);assert.equal(gains[0].gain.value,.65);
 for(const type of ["pointerdown","pointerup","touchend","click","keydown"]){
  assert.equal(synthesis.unlock(type,1,0,-1),1);
  assert.equal(synthesis.unlock(type,0,0,-1),0);
  assert.equal(synthesis.unlock(type,1,1,-1),0);
 }
 for(const type of ["Pointerdown","pointerdowx","pointerupX","touchstart","keyDown","","click\0"])
  assert.equal(synthesis.unlock(type,1,0,-1),0);
 userActivation.isActive=true;
 assert.equal(p.preference(0,1,49),1);
 assert.equal(p.preference(1,0,0),49);
 assert.equal(p.preference(2,0,0),0);
 for(const [n,value] of [[0,0],[1,48],[2,49],[1,121]]){
  assert.equal(p.preference(0,n,value),0);
  assert.equal(p.preference(1,0,0),48);
  assert.equal(p.preference(2,0,0),1);
 }
 const pcmArc=()=>synthesis.output(8,0,0,0,0);
 const historicalIds=["","detent","valve","unlatch","impact","reattach","arc","fracture"];
 const sep={};let max=0,nonExact=0,samples=0;
 for(const [name,profile] of profiles){
  const old=bufferFor(ctx,name,profile).getChannelData(0);const plan=synthesis.renderPlan(historicalIds.indexOf(name),rate,false);const out=new Float32Array(plan.length);assert.equal(plan.channels,1);plan.copyTo(out,0);assert.throws(()=>plan.copyTo(out,1),RangeError);
  assert.equal(out.length,old.length);assert.equal(Math.abs(out[0]),0);assert.equal(Math.abs(out.at(-1)),0);
  for(let i=0;i<out.length;i++){assert.ok(Number.isFinite(out[i])&&Math.abs(out[i])<=1);const delta=Math.abs(out[i]-old[i]);max=Math.max(max,delta);if(delta!==0)nonExact++;samples++;}
  if(name==='arc'){const loop=synthesis.renderPlan(pcmArc(),rate,true),pcm=new Float32Array(loop.length);loop.copyTo(pcm,0);assert.equal(pcm.length,out.length*2);assert.deepEqual(pcm.subarray(0,out.length),out);assert(pcm.subarray(out.length).every(x=>x===0));}
 }
 for(const strength of [0,.001,.12,.45,.68,1])for(const contact of [.48,1]){assert(Math.abs(synthesis.gain(strength,contact)-.25*Math.sqrt(strength)*contact)<1e-12);assert.equal(synthesis.playback(strength),.89+.18*strength);}
 assert(max<0.00000012);
 p.sample();assert.equal(played.length,0);mount=2;p.sample();p.sample();assert.equal(played.length,1);assert.equal(played[0].loop,true);assert.equal(gains[1].gain.value,.12);
 live=0;p.sample();assert.equal(played[0].stops,1);assert.equal(gains[1].gain.value,0);cargo++;ctx.currentTime++;p.sample();assert.equal(played.length,2);assert.equal(played[1].playbackRate.value,.89+.18*.68);
 device.setMuted(true);assert.equal(gains[0].gain.value,0);assert.equal(played[1].stops,1);
 device.setMuted(false);assert.equal(gains[0].gain.value,.65);
 for(const type of ['pointerdown','pointerup','touchend','click','keydown']){
  assert.equal(await device.unlock({type,isTrusted:true}),true);
  assert.equal(await device.unlock({type,isTrusted:true,repeat:true}),false);
 }
 assert.equal(await device.unlock({type:'mousemove',isTrusted:true}),false);
 assert.equal(contexts,1);
 device.setArc(.18);const arc=played.at(-1);assert(arc.loop);
 device.setArc(.25);assert.equal(played.at(-1),arc);
 device.setActive(false);assert.equal(arc.stops,1);
 assert.equal(await device.unlock({type:'pointerdown',isTrusted:true}),false);
 const n=played.length;assert.equal(device.emit(4,1,.5,7,1),0);
 device.setArc(.20);assert.equal(played.length,n);
 device.setActive(true);device.setArc(.18);
 assert.notEqual(played.at(-1),arc);assert.equal(played.at(-1).buffer,arc.buffer);
 ctx.state='suspended';device.setArc(.22);
 assert.equal(played.at(-1).stops,1);assert.equal(device.emit(4,1,.5,7,1),0);
 ctx.state='running';assert.equal(device.emit(4,1,.5,7,1),true);assert.deepEqual(haptics.at(-1),{kind:'contact',strength:.5,serial:7});
 await device.dispose();const disposedCount=played.length;
 await device.dispose();device.setArc(.22);
 assert.equal(played.length,disposedCount);assert.equal(device.emit(4,1,.5,7,1),0);
 assert.equal(await device.unlock({type:'pointerdown',isTrusted:true}),false);
 console.log({rate,samples,nonExact,max,scheduling:'PASS'});
}
