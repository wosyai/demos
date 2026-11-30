// The compositor supplies device density. Bound only by hard WebGL framebuffer capabilities.
export function nativeDpr(width,height,dpr,maxWidth,maxHeight){
 return Math.min(dpr>0&&Number.isFinite(dpr)?dpr:1,maxWidth/Math.max(1,width),maxHeight/Math.max(1,height));
}
export function wheelPixels(delta,mode,height){
 return Number.isFinite(delta)?delta*(mode===1?16:mode===2?Math.max(1,height):1):0;
}
export const magnifiedOptics=(optics,scale)=>scale===1?optics:[optics[0]*scale,optics[1]*scale];
