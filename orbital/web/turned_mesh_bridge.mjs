export async function bindTurnedMesh(bytes,engine){
 let model,power=null;
 const output={
  buffer(pointer,length,count){
   model={data:new Float32Array(api.memory.buffer,pointer,length).slice(),count};
  },
  power(_tag,x,y,z,sx,sy,sz,reach){
   position[0]=x;position[1]=y;position[2]=z;extent[0]=sx;extent[1]=sy;extent[2]=sz;
   power={position,extent,reach};
  },
  turn(c,s){rotation[0]=c;rotation[1]=s;}
 };
 const position=new Float32Array(3),extent=new Float32Array(3),rotation=new Float32Array(2);
 const {instance}=await WebAssembly.instantiate(bytes,{scene:{power_part:i=>engine.power_part(i)},mesh:output});
 const api=instance.exports;api.__original_main();
 function read(id){
  model=null;
  const count=api.mesh_model(id);
  if(!model||count!==model.count)throw Error("Unexpected turned mesh schema");
  return model.data;
 }
 return {cartridge:read(1),power:read(2),powerVertices:api.mesh_layout(2,0),
  rotation(yaw){api.cartridge_turn(yaw);return rotation;},
  powerPose(visible){power=null;api.power_pose(Number(visible));return power;}};
}
