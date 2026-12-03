export async function bindSceneRenderPolicy(bytes,shadow_bias){
 let poseWire,eyeWire,wasm;
 const {instance}=await WebAssembly.instantiate(bytes,{render_scene_browser:{
  shadow_bias,
  suit_wire(p,n,e,m){
   if(n!==38||m!==3)throw Error("Invalid suit render packet");
   poseWire=new Float64Array(wasm.memory.buffer,p,n);
   eyeWire=new Float64Array(wasm.memory.buffer,e,m);
  }
 }});
 wasm=instance.exports;
 wasm._start();wasm.scene_suit_wire();
 const packet={};
 return {
  bias:wasm.scene_shadow_bias,shade:wasm.scene_shade,appleDirty:wasm.scene_apple_dirty,appleDrawn:wasm.scene_apple_drawn,
  plan:wasm.scene_plan,mesh:wasm.scene_mesh,sky:wasm.scene_sky,skyDrawn:wasm.scene_sky_drawn,
  pick:wasm.scene_pick,presented:wasm.scene_presented,
  suit(viewport,transfer,pose,eye){
   const flags=wasm.scene_suit_packet(viewport,transfer);
   if(flags&1){
    poseWire.set(pose);eyeWire.set(eye);wasm.scene_suit_rebase();
    pose=poseWire;eye=eyeWire;
   }
   packet.flags=flags;packet.pose=pose;packet.eye=eye;return packet;
  }
 };
}
