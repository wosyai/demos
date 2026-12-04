// Source generator: Unicode default lowercase data and contextual case classes.
// Pinned Node Unicode revision; this program is never in the browser closure.
import assert from 'node:assert/strict';
assert.equal(process.versions.unicode,'17.0');
const groups={delta:[],cased:[],ignored:[]};
const propC=/\p{Cased}/u,propI=/\p{Case_Ignorable}/u;
function append(run,c,v){
 if(!v)return;
 const last=run.at(-1);
 if(last&&last[1]+1===c&&last[2]===v)last[1]=c;
 else run.push([c,c,v]);
}
for(let c=0;c<=0x10ffff;c++){
 const raw=String.fromCodePoint(c);
 const mapped=Array.from(raw.toLowerCase(),s=>s.codePointAt(0));
 if(mapped.length!==1)assert.deepEqual([c,...mapped],[0x130,0x69,0x307]);
 append(groups.delta,c,mapped[0]-c);
 append(groups.cased,c,Number(propC.test(raw)));
 append(groups.ignored,c,Number(propI.test(raw)));
}
// One flat range table and a bounded binary search shared by all three
// Unicode properties. The rows are sorted/disjoint within each index window.
const records=[];
const spans={};
for(const [name,ranges] of Object.entries(groups)){
 spans[name]=[records.length,records.length+ranges.length];
 records.push(...ranges);
}
console.log('%%start');
console.log('i64[3]['+records.length+'] case_ranges=[');
for(let i=0;i<records.length;i+=5){
 console.log(' '+records.slice(i,i+5).map(row=>'['+row.join(',')+']').join(',')+(i+5<records.length?',':''));
}
console.log('];');
console.log(`i64(i64,i32,i32) lookup=fn(code,lo,hi){
 if(lo>=hi){0}else{
  i32 middle=lo+(hi-lo)/2;
  u64 row=core.int_extend<u64>(middle);
  i64 first=case_ranges[row][0];i64 last=case_ranges[row][1];
  if(code<first){lookup(code,lo,middle)}else{
   if(code>last){lookup(code,middle+1,hi)}else{case_ranges[row][2]}
  }
 }
};`);
for(const [name,[lo,hi]] of Object.entries(spans))
 console.log('i64(i64) '+name+'=fn(c){lookup(c,'+lo+','+hi+')};');
console.log('%%end');
