export async function bindPointerIntent(bytes,camera,look,stick,useRay,view,pickPoint){
 const wasm=(await WebAssembly.instantiate(bytes,{pointer_view:{camera,look,stick,use_ray:useRay,view,pick_point:pickPoint??(()=>{})}})).instance.exports;
 wasm._start();
 return wasm;
}

// Free-touch collection remains at the browser boundary; WOSY owns mouse/joystick contacts.
export function createPointerContacts(policy) {
 const fingers=new Map(),touches=new Set();
 const raw=(e)=>({id:e.pointerId,x:e.clientX,y:e.clientY,sx:e.clientX,sy:e.clientY});
 const span=()=>{
  if(fingers.size!==2)return 0;
  const [a,b]=fingers.values();return policy().pointer_span(a.x-b.x,a.y-b.y);
 };
 return {
  touchDown(id){touches.add(id);policy().pointer_event(1,0,touches.size,0,0,0,0);},
  touchUp(id){touches.delete(id);},
  hasTouch(id){return fingers.has(id);},
  touchCount(){return touches.size;},
  beginFree(e,active){
   if(fingers.has(e.pointerId)||!policy()?.pointer_allowed(0,+active,0,policy().mouse_input(0),0))return false;
   fingers.set(e.pointerId,raw(e));
   return policy().pointer_event(2,0,fingers.size,touches.size,span(),0,0)===1;
  },
  moveFree(e){
   const p=fingers.get(e.pointerId);if(!p)return 0;
   const dx=e.clientX-p.x,dy=e.clientY-p.y;
   const oldX=p.x,oldY=p.y;
   p.x=e.clientX;p.y=e.clientY;
   const receipt=policy().pointer_event(3,0,fingers.size,fingers.size===2?span():dx,dy,p.x-p.sx,p.y-p.sy);
   if(!receipt){p.x=oldX;p.y=oldY;}
   return receipt;
  },
  endFree(e,up){
   const p=fingers.get(e.pointerId);if(!p)return false;
   fingers.delete(e.pointerId);
   return policy().pointer_event(up?4:5,0,fingers.size,0,0,e.clientX-p.sx,e.clientY-p.sy)===1;
  },
  canMouse(active){return Boolean(policy()?.mouse_input(1,0,fingers.size,active));},
  beginMouse(e){return policy().mouse_input(2,e.pointerId,touches.size,0,0,e.clientX,e.clientY);},
  moveMouse(e,phase){policy().mouse_input(3,e.pointerId,0,0,phase,e.clientX,e.clientY);},
  endMouse(e,up){return policy().mouse_input(up?4:5,e.pointerId,0,0,0,e.clientX,e.clientY)===1;},
  clear(){
   policy()?.pointer_event(0,0,0,0,0,0,0);
   fingers.clear();touches.clear();
  }
 };
}
