import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
const path=process.argv[2]??new URL("../.wosy/artifacts/orbital_control_contract/dev/main/main",import.meta.url);
const bytes=readFileSync(path);
const {instance}=await WebAssembly.instantiate(bytes,{
 wasi_snapshot_preview1:{proc_exit(n){throw new Error("Unexpected WASI exit "+n)}},
});
instance.exports.main();
assert.equal(instance.exports.control_contract(),0);
function source(path){return readFileSync(new URL(path,import.meta.url),"utf8");}
const html=source("../index.html");
const css=source("../web/style.css");
const menu=source("../components/menu_presentation/src/menu.w");
const hud=source("../components/flight_hud/src/hud.w");
const plaque=source("../components/plaque/src/plaque.w");
assert.match(css,/#move-stick\{left:/);
assert.match(css,/#elevation-stick\{right:/);
assert.match(html,/id="move-stick" aria-label="Drag vertically for forward or backward thrust"/);
assert.match(html,/id="elevation-stick" aria-label="Drag to strafe, rise, or fall"/);
assert.match(menu,/"Left stick"\);part=1;emit\("FORWARD \/ BACK"/);
assert.match(menu,/"Right stick"\);part=1;emit\("STRAFE \/ VERTICAL"/);
assert.match(hud,/Left stick forward/);
assert.match(hud,/W to thrust/);
assert.match(plaque,/"Left stick","Forward \/ back","Right stick","Strafe \/ rise \/ fall"/);
console.log("PASS W/S forward and reverse, A/D camera yaw, arrow translation, both mobile sticks and camera drag");
