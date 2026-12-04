import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import vm from 'node:vm';
const [entry,sessionFile]=process.argv.slice(2);
const source=readFileSync(entry,'utf8');
const [,payload,program]=source.match(/<script data-wosy-shell="([^"]+)">([^]*?)<\/script>/);
assert(payload.length>0);
const session=(await WebAssembly.instantiate(readFileSync(sessionFile))).instance.exports;
const cases=[
 ['',true],['?entry=orbital',false],['?suit=procedural',false],['?entry=orbital&suit=procedural',false],
 ['?entry=other&suit=stock',true],['?entry=Orbital',true],['?suit=Procedural',true],['?entry=orbital&entry=other',false],
];
for(const [search,branded] of cases){
 const root={dataset:{}},events=[];
 const document={currentScript:{dataset:{wosyShell:payload}},documentElement:root,title:'Wosy — A language for agents',addEventListener:(...args)=>events.push(args)};
 const scope={URLSearchParams,location:{search},WebAssembly,Uint8Array,atob,document};
 vm.runInNewContext(program,scope);
 assert.equal(scope.orbitalOpeningReceipt,Number(branded),search);
 assert.equal('wosyOpening' in root.dataset,branded,search);
 assert.equal('wosyBrand' in root.dataset,branded,search);
 assert.equal(events.length,Number(branded),search);
 assert.equal(document.title,branded?'Wosy — A language for agents':'Orbital / Kestrel Station');
 const q=new URLSearchParams(search);
 const pack=session.opening_options(1,q.get('entry')==='orbital',q.get('suit')==='procedural',0,0,0,0,0);
 assert.equal(Boolean(pack&1),branded,search);
}
console.log('PASS same first-paint and session route in eight packaged URL cases');
