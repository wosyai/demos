import {createFlightTraceTransport,nativeUrlQuery} from "../web/browser-boundary.mjs";
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import vm from 'node:vm';
const [entry,sessionFile]=process.argv.slice(2);
const source=readFileSync(entry,'utf8');
const [,entryTag,payload]=source.match(/(<script [^>]*?data-wosy-shell="([^"]+)"[^>]*>)<\/script>/);
assert.match(entryTag,/src="[^"]+browser-boundary\.[^"]+\.mjs"/);
const bridge=readFileSync(new URL('../web/browser-boundary.mjs',import.meta.url),'utf8');
const boot=bridge.slice(bridge.indexOf('export async function bootOrbitalPage'),bridge.indexOf('const openingNode=')).replace('export ','');
assert(payload.length>0);
assert.match(source,/<html[^>]+data-wosy-opening="selecting"/);
assert.match(source,/@keyframes orbital-opening-delay/);
assert.match(source,/id="opening-transport-warning"/);
const session=(await WebAssembly.instantiate(readFileSync(sessionFile),createFlightTraceTransport(()=>null,()=>null).imports)).instance.exports;
const cases=[
 ['',true],['?entry=orbital',false],['?suit=procedural',false],['?entry=orbital&suit=procedural',false],
 ['?entry=other&suit=stock',true],['?entry=Orbital',true],['?suit=Procedural',true],['?entry=orbital&entry=other',false],
];
for(const [search,branded] of cases){
 const root={dataset:{wosyOpening:"selecting"}},general={textContent:""},brand={textContent:""};
 const document={currentScript:{dataset:{wosyShell:payload}},documentElement:root,title:'Wosy — A language for agents',
   getElementById:id=>({"error":general,"wosy-opening-status":brand})[id]};
 const scope={URLSearchParams,nativeUrlQuery,location:{search},WebAssembly,Uint8Array,atob,document,Error};
 await vm.runInNewContext(boot+'\nbootOrbitalPage(document,document.currentScript,()=>Promise.reject(Error("simulated module failure")))',scope);
 assert.equal(scope.orbitalOpeningReceipt,Number(branded),search);
 assert.equal(scope.orbitalOpeningResource,Number(branded),search);
 const profile=scope.orbitalOpeningAssetMask;
 assert.equal(profile,branded?0x3ffff:0x3dfff,search);
 assert.equal(Object.getOwnPropertyDescriptor(scope,"orbitalOpeningAssetMask").writable,false);
 assert.equal(Object.getOwnPropertyDescriptor(scope,"orbitalOpeningResource").writable,false);
 const fault=scope.orbitalOpeningFault,mode=Number(branded);
 assert.equal(typeof fault,"function");
 assert.equal(fault(0,mode,1,0,0),7);
 assert.equal(fault(0,mode,0,0,0),11);
 assert.equal(fault(1,mode,0,0,0),mode?16:0);
 assert.equal(fault(2,mode,0,0,0),mode?2:0);
 assert.equal('wosyOpening' in root.dataset,branded,search);
 assert.equal('wosyBrand' in root.dataset,branded,search);
 assert.equal(Boolean(general.textContent),!branded);
 assert.equal(Boolean(brand.textContent),branded);
 assert.equal(document.title,branded?'Wosy — A language for agents':'Orbital / Kestrel Station');
 const q=new URLSearchParams(search);
 const option=(key,slot)=>{
  const v=q.get(key)??"";
  return session.session_option_value(slot,v.length,...[0,3,6,9].map(i=>(v.charCodeAt(i)||0)+(v.charCodeAt(i+1)||0)*65536+(v.charCodeAt(i+2)||0)*4294967296));
 };
 assert.equal(option("entry",0),Number(q.get("entry")==="orbital"),search);
 assert.equal(option("suit",1),Number(q.get("suit")==="procedural"),search);
 const pack=session.opening_options(1,option('entry',0),option('suit',1),0,0,0,0,0,0);
 assert.equal(Boolean(pack&1),branded,search);
}
console.log('PASS same first-paint and session route in eight packaged URL cases');
