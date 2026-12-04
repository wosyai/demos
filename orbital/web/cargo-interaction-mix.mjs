import {readShader} from "./browser-boundary.mjs";
const [glsl1]=await Promise.all([
 readShader(new URL("./shaders/cargo-interaction-mix-interactionMix-1.glsl",import.meta.url))
]);
export const interactionMix=glsl1;