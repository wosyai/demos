const clamp=(x,a,b)=>Math.max(a,Math.min(b,x));
const scalar=(s,pattern)=>{const r=s.match(pattern);return r?Number(r[1]):null;};
export function visorNumbers(value){
 const text=String(value??''),parts=text.split(' · '),first=parts[0]||'';
 const state=/^[0-9.]+\s*m\/s$/u.test(first)?'FLIGHT':first;
 const speed=scalar(text,/(?:^| · )([0-9.]+)\s*m\/s(?= · |$)/u);
 const fuel=text.match(/(?:Propellant|Δv)\s*([0-9.]+)\s*(?:\/\s*([0-9.]+))?/u);
 const air=text.match(/O[₂2]\s*([0-9.]+)\s*(min|%|s|m)?/u);
 const altitude=text.match(/ · ([0-9.]+)\s*km(?: · |$)/u)?.[1]??null;
 return {state,speed,altitude,fuel:fuel?fuel[1]:null,capacity:fuel?.[2]??null,
  fuelRatio:fuel?.[2]&&Number(fuel[2])>0?clamp(Number(fuel[1])/Number(fuel[2]),0,1):null,
  oxygen:air?air[1]+(air[2]??''):null,oxygenRatio:air?.[2]==='%'?clamp(Number(air[1])/100,0,1):null,
  other:speed===null&&!fuel&&!air?parts.slice(1).join(' · '):''};
}
