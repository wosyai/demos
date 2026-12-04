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
function tree(rows,level){
 if(!rows.length)return '0';
 const m=rows.length>>1,[a,b,v]=rows[m],pad=' '.repeat(level);
 return `if(c<${a}){\n${pad} ${tree(rows.slice(0,m),level+1)}\n${pad}}else{if(c<=${b}){${v}}else{\n${pad} ${tree(rows.slice(m+1),level+1)}\n${pad}}}`;
}
console.log('%%start');
for(const [name,ranges] of Object.entries(groups))console.log(`i64(i64) ${name}=fn(c){\n ${tree(ranges,1)}\n};`);
console.log('%%end');
