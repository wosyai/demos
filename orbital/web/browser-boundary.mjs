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
