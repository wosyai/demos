import assert from "node:assert/strict";
import {nativeDownload} from "../web/browser-boundary.mjs";

const effects=[];
let revoke;
const realm={
 Blob,
 URL:{
  createObjectURL(blob){effects.push(["create",blob]);return "blob:observed";},
  revokeObjectURL(url){effects.push(["revoke",url]);}
 },
 setTimeout(callback,hold){effects.push(["hold",hold]);revoke=callback;},
};
let abort=false;
const document={defaultView:realm,createElement(tag){
 assert.equal(tag,"a");
 return {click(){
  effects.push(["click",this.download,this.href]);
  if(abort)throw Error("cancelled by test");
 }};
}};
nativeDownload(document,["name,value\nalpha,3\n"],"labels.csv","text/csv",25);
assert.equal(effects[0][1].type,"text/csv");
assert.equal(await effects[0][1].text(),"name,value\nalpha,3\n");
assert.deepEqual(effects.slice(1),[["click","labels.csv","blob:observed"],["hold",25]]);
revoke();
assert.deepEqual(effects.at(-1),["revoke","blob:observed"]);
assert.throws(()=>nativeDownload(document,[],"","text/csv",2),RangeError);
assert.equal(effects.length,4);
abort=true;
assert.throws(()=>nativeDownload(document,["report"],"work.txt","text/plain",3),/cancelled by test/);
assert.deepEqual(effects.at(-1),["hold",3]);
revoke();
assert.deepEqual(effects.at(-1),["revoke","blob:observed"]);
console.log("PASS unchanged browser download transport for unrelated CSV and text inputs");
