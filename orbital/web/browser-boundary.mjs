// Shader compilation consumes only authored GLSL and the supplied argument values.
// This API deliberately rejects missing wire slots instead of supplying default GLSL.
export async function readShader(url) {
 const response = await fetch(url);
 if(!response.ok)throw new Error("Shader source unavailable: "+url.pathname+" ("+response.status+")");
 return response.text();
}
export function composeShader(source,...values) {
 return source.replace(/\{\{orbital:(\d+)\}\}/g,(_,slot)=>{
  if(Number(slot)>=values.length)throw new Error("Missing shader source slot "+slot);
  return values[Number(slot)];
 });
}
// Declarative shader input holes name the WOSY packet, lanes, and GLSL lexical precision.
// No coefficient, geometry, mix or choice is implemented by this renderer.
export function bindShader(source,packets,includes={}){
 return source.replace(/\{\{([A-Za-z]+):([A-Za-z]+|\d+)(?::(\d+):(\d+))?\}\}/g,(_,kind,lane,length,places)=>{
  if(kind==="include"){
   if(typeof includes[lane]!=="string")throw Error("Missing shader include "+lane);
   return includes[lane];
  }
  const packet=packets[kind],count=Number(length),start=Number(lane);
  if(!packet||!Number.isInteger(start)||!(count>0)||start+count>packet.length)throw Error("Missing shader packet lanes: "+kind+":"+lane);
  return Array.from(packet.subarray(start,start+count),value=>value.toFixed(Number(places))).join(",");
 });
}
