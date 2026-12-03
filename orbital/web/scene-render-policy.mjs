export async function bindSceneRenderPolicy(bytes,shadow_bias){
 let wire,eyeRow,wasm,packet={};
 const {instance}=await WebAssembly.instantiate(bytes,{render_scene_browser:{
  shadow_bias,
  suit_wire(p,n,e,m){
   if(n!==38||m!==3)throw Error("Bad suit packet");
   wire=new Float64Array(wasm.memory.buffer,p,n);
   eyeRow=new Float64Array(wasm.memory.buffer,e,m);
  }
 }});
 wasm=instance.exports;
 wasm._start();wasm.scene_suit_wire();
 return {
  spark:wasm.scene_spark,bias:wasm.scene_shadow_bias,shade:wasm.scene_shade,appleDirty:wasm.scene_apple_dirty,appleDrawn:wasm.scene_apple_drawn,
  plan:wasm.scene_plan,material:wasm.scene_material,photo:wasm.scene_photo,mesh:wasm.scene_mesh,sky:wasm.scene_sky,skyDrawn:wasm.scene_sky_drawn,
  epoch:wasm.scene_epoch,selection:wasm.scene_selection,pick:wasm.scene_pick,frame:wasm.scene_frame,
  suit(viewport,transfer,pose,eye){
   const flags=wasm.scene_suit_packet(viewport,transfer);
   if(flags&1){
    wire.set(pose);eyeRow.set(eye);wasm.scene_suit_rebase();
    pose=wire;eye=eyeRow;
   }
   packet.flags=flags;packet.pose=pose;packet.eye=eye;return packet;
  }
 };
}
