// Node-only native-fetch test port, not included in the browser asset graph.
import {readFile} from "node:fs/promises";
const originalFetch=globalThis.fetch;
const sourceDirectory=new URL("../../web/shaders/",import.meta.url);
globalThis.fetch=function(input,init){
 const url=input instanceof URL?input:null;
 if(url?.protocol==="file:"&&url.href.startsWith(sourceDirectory.href)&&url.pathname.endsWith(".glsl")){
  return readFile(url).then(bytes=>new Response(bytes));
 }
 return originalFetch(input,init);
};

const source=await readFile(new URL("../../components/flight_session/src/opening_shell.w",import.meta.url),"utf8");
const declared=new Map(Array.from(source.matchAll(/slot==(\d+)\)\{opening_publish_asset_name\("((?:web|assets)\/[^"]+)"\)/g),
 ([,slot,path])=>[Number(slot),path]));
export const shaderResource=slot=>{
 const path=declared.get(slot);
 if(!path)throw new ReferenceError("Missing source-declared shader "+slot);
 return new URL("../../"+path,import.meta.url);
};
const {initializeNativePrograms}=await import("../../web/browser-boundary.mjs");
await initializeNativePrograms(shaderResource);
