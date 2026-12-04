import './fixtures/browser-shader-fetch.mjs';
import {bindVisorText} from '../web/visor-holograph-thin.mjs';
import {referenceWords} from './fixtures/visor-text-reference.mjs';
const eq=(a,b,msg)=>{if(JSON.stringify(a)!==JSON.stringify(b))throw Error(msg+': '+JSON.stringify({expected:b,actual:a}));};
const must=(ok,msg)=>{if(!ok)throw Error(msg);};
export async function verify(bytes,ctx,literal){
 const fit=await bindVisorText(bytes);
 const mk=w=>ctx.measureText(w).width;
 const states=[
  'Approach the airlock rail','Fill the coolant cartridge','Open the cargo compartment','Release the filled cartridge',
  'Install the replacement dish','Proceed to the Cooling datacenter','Hold the outer rail','Flip isolation switch',
  'Tap the highlighted control','Use the forward release lever','Thrust sideways','Match drift',
  'EVA / NETWORK SERVICE','Propellant 47.4 / 50 m/s','Use counterthrust to brake','Retrieve the secured holder',
  'FREE FLOAT · 0.1 m/s','O₂ 600 s','Relay impact · 1.9 s · behind you',
 ];
 let priorExact=0;
 for(const text of states)for(const w of [84,95,113,137,160,181,211,252,289,360,460]){
  for(const height of [82,94.999,95,109]){
   const result=fit(ctx,text,w,1,height);
   eq(result,referenceWords(ctx,text,w,height>=95?2:1),`legacy common wrapping ${w}/${height} ${text}`);
   priorExact++;
  }
 }
 for(const text of states)for(const start of [42,58,79]){
  for(const height of [65,72,79,94,115])for(const show of [true,false]){
   const lim=Math.max(1,Math.min(2,Math.floor((height-7-start)/15)+1-Number(show)));
   eq(fit(ctx,text,135,2,height,start,show),referenceWords(ctx,text,135,lim),'help line budget');
   priorExact++;
  }
 }
 eq(fit(ctx,'\uFEFF \t   Reparação\r\n Naïve\u00a0🛰𐍈  ',10000,1,100),['Reparação Naïve 🛰𐍈'],'ECMAScript whitespace collapsed');
 eq(fit(ctx,' 🛰  Reparação 🐈  ',10000),[' 🛰  Reparação 🐈  '],'unwrapped ink is not normalized');
 const whitespace=['\t','\n','\v','\f','\r',' ','\u00a0','\u1680',...Array.from({length:11},(_,i)=>String.fromCodePoint(8192+i)),'\u2028','\u2029','\u202f','\u205f','\u3000','\ufeff'];
 eq(fit(ctx,'x'+whitespace.join('')+'y',10000,1,95),['x y'],'all ECMAScript white spaces');
 eq(fit(ctx,'x\u0085\u180e\u200by',10000,1,95),['x\u0085\u180e\u200by'],'nonwhitespace controls and format characters preserved');
 eq(fit(ctx,whitespace.join(''),200,1,95),[],'all whitespace');
 eq(fit(ctx,'',200),[],'empty');
 eq(fit(ctx,'𐍈',Math.max(0,Math.min(mk('…'),mk('𐍈'))-.01),1,95),[],'nothing fits at sub-ellipsis width');
 for(const s of [literal,'🛰🛰🛰🛰','𐍈𐍈𐍈𐍈','aaaÉ𝄞éiú','a\u0301a\u0301a\u0301','naïveeeeeeee']){
  must(s,'Wosy literal input must be provided');
  for(const threshold of [mk(s),mk(s)-.0001,mk('…'),mk(Array.from(s)[0]+'…'),mk(Array.from(s)[0]+'…')-.0001]){
   const lines=fit(ctx,s,threshold,1,95);
   for(const line of lines){
    must(!line.includes('�'),'must contain no replacement character');
    must(mk(line)<=threshold,'visible line exceeds the actual width');
    must(!/[\uD800-\uDBFF](?![\uDC00-\uDFFF])|(?<![\uD800-\uDBFF])[\uDC00-\uDFFF]/u.test(line),'orphan surrogate');
   }
   if(mk(s)<=threshold)eq(lines,[s],'equality fits exactly');
  }
 }
 const chosen=mk('Launch');
 eq(fit(ctx,'Launch',chosen),['Launch'],'actual equality width');
 must(fit(ctx,'Launch',chosen-.0001)[0]!=='Launch','just below actual glyph width truncates');
 const fragment=Array.from('🛰x𝄞🐈É');
 const allowed=mk(fragment.slice(0,2).join('')+'…');
 const short=fit(ctx,fragment.join('')+'—extra',allowed,1,90)[0];
 eq(short,fragment.slice(0,2).join('')+'…','truncate after a complete multibyte prefix at exact fit');
 const long='🛰'.repeat(1500);
 const out=fit(ctx,long,mk('🛰🛰…'),1,90);
 eq(out,['🛰🛰…'],'single unbreakable word with no arbitrary cap');
 const longSpaced=('a '.repeat(60_000)+'🛰').trim();
 eq(fit(ctx,longSpaced,mk('a a…'),1,90),['a a…'],'traverse a long normalized input without stack or boundary overflow');
 return {priorExact,unbreakable:1500,normalizationCharacters:120001,canvas:ctx.font??null};
}
import {readFileSync} from 'node:fs';
if(process.argv[1]===new URL(import.meta.url).pathname){
 const bytes=readFileSync(process.env.ORBITAL_VISOR_TEXT_WASM??new URL('../.wosy/artifacts/visor_text/dev/main/main',import.meta.url));
 const ctx={measureText(s){return {width:[...s].reduce((n,c)=>n+(c===' '?6:c==='…'?12:c.codePointAt(0)>65535?18:9),0)}}};
 console.log(await verify(bytes,ctx,'Reparação 🛰𐍈'));
}
