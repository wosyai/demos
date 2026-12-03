import {readFileSync} from 'node:fs';
const host=readFileSync(new URL('../../web/host.mjs',import.meta.url),'utf8');
const binding=host.slice(host.indexOf('function createVisorArtTransport('),host.indexOf('async function createFlightHud('));
export const createVisorArtTransport=Function(binding+'\nreturn createVisorArtTransport')();
