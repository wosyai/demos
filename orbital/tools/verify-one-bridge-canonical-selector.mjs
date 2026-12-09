import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {join} from "node:path";
import {createHash} from "node:crypto";
import {browserPort} from "../platform/browser.mjs";
const site=process.argv[2];
const html=readFileSync(join(site,"index.html"),"utf8");
const artifact=html.match(/<meta data-wosy-select-opening="([^"]+)">/)[1];
const file=readFileSync(join(site,"main.wasm"));
const selector=readFileSync(join(site,artifact));
assert.equal(artifact,`./opening-selector.${createHash("sha256").update(selector).digest("hex").slice(0,16)}.wasm`);
assert.deepEqual(selector,readFileSync("components/flight_session/.wosy/artifacts/shell/dev/main/main"));
assert.deepEqual(readFileSync(join(site,"browser.mjs")),readFileSync("platform/browser.mjs"));
function node(){
 const attrs=new Map();
 return {attrs,textContent:"",setAttribute(name,value){attrs.set(name,value)},removeAttribute(name){attrs.delete(name)},getAttribute(name){return attrs.get(name)??null;}};
}
for(const [search,route] of [["?entry=orbital",0],["",1]]){
 const href="https://example.test/orbital/"+search;
 const elements=new Map(["wosy-application","wosy-entry-kicker","wosy-entry-title","wosy-entry-description"].map(id=>[id,node()]));
 const doc={URL:href,title:"Initial",documentElement:node(),getElementById(id){return elements.get(id)??null;},
  querySelector(name){assert.equal(name,"meta[data-wosy-select-opening]");return {getAttribute(){return artifact;}};}};
 const urls=[];
 const api={document:doc,location:{href},URL,WebAssembly,TextDecoder,String,Number,ArrayBuffer,JSON,
  fetch(url){urls.push(url);return Promise.resolve({ok:true,arrayBuffer(){return Promise.resolve(Uint8Array.from(selector).buffer);}});}};
 const port=browserPort(api);
 const {instance}=await WebAssembly.instantiate(file,{...port.imports,
  wasi_snapshot_preview1:{proc_exit(code){throw Error("Unexpected WASI exit "+code)}}});
 const world=instance.exports;port.attach(world);world.main();
 world.browser_start();
 for(let i=0;i<200&&world.opening_selector_state()>0&&world.opening_selector_state()!==2;i++)
  await new Promise(resolve=>setImmediate(resolve));
 assert.equal(world.opening_selector_state(),2,search);
 assert.equal(world.opening_selector_route(),route,search);
 assert.deepEqual(urls,[new URL(artifact,href).href]);
 if(route===0)assert.equal(doc.title,"Orbital / Kestrel Station");
 else {
  assert.equal(doc.documentElement.attrs.get("data-wosy-opening"),"loading");
  assert.equal(elements.get("wosy-entry-title").textContent,"Wosy");
  assert.equal(elements.get("wosy-application").attrs.get("aria-label"),"Wosy station simulation");
 }

}
console.log("PASS packaged one-bridge WOSY loads the unmodified canonical selector and applies both startup routes");
