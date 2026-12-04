import {readShader,composeShader} from "./browser-boundary.mjs";
const [glsl1]=await Promise.all([
 readShader(new URL("./shaders/exterior-sky-airglow-exteriorSky-1.glsl",import.meta.url))
]);
export const exteriorSky = profile => {
const xyz=(i,n,k)=>Array.from(profile.subarray(i,i+n),v=>v.toFixed(k)).join(",");
return composeShader(glsl1,xyz(43,2,1),profile[45].toFixed(3),profile[46].toFixed(1),profile[47].toFixed(9),xyz(43,2,1),xyz(48,1,2),profile[49].toFixed(2),profile[50].toFixed(1),xyz(20,9,7),xyz(37,3,3),xyz(40,3,3),xyz(14,3,2),profile[17].toFixed(8),profile[18].toFixed(8),profile[19].toFixed(7),xyz(33,3,4),xyz(30,3,4),profile[29].toFixed(12),profile[36].toFixed(1));
};
