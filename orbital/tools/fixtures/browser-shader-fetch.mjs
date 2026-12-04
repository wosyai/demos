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

const {initializeNativePrograms}=await import("../../web/browser-boundary.mjs");
await initializeNativePrograms();
