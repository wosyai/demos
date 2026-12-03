import {readFileSync} from 'node:fs';
import vm from 'node:vm';
const host=readFileSync(new URL('../../web/host.mjs',import.meta.url),'utf8');
const binding=host.slice(host.indexOf('function createVisorArtTransport('),host.indexOf('async function createFlightHud('));
export const createVisorArtTransport=vm.runInNewContext(binding+'\ncreateVisorArtTransport',{TextDecoder,Uint8Array,Float32Array,Array,Object});
