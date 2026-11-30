import assert from 'node:assert/strict';
import {createSecondaryAction} from '../web/secondary_action.mjs';
let state=0,enabled=true,paint=0,commands=[];
const engine={secondary_action(i){commands.push(i);return i===0?state:i===state?state:0;}};
const adapter=createSecondaryAction({engine:()=>engine,available:()=>enabled,refresh:()=>paint++});
for(let current=0;current<=6;current++){
 state=current;
 for(let shown=0;shown<=6;shown++){
  commands=[];const prev=paint;const expect=(!shown||current===shown)?current:0;
  assert.equal(adapter.execute(shown),expect);assert.equal(paint-prev,+!!expect);
  assert.deepEqual(commands,shown?[shown]:current?[0,current]:[0]);
 }
}
enabled=false;commands=[];assert.equal(adapter.query(),0);assert.equal(adapter.execute(4),0);assert.deepEqual(commands,[]);
console.log('49 displayed/current pairs and inactive game passed');
