import {fileURLToPath} from 'node:url';
process.env.TURNED_MESH_WASM??=fileURLToPath(new URL('../components/turned_mesh/.wosy/artifacts/app/dev/main/main',import.meta.url));
process.argv.push(...['--ignore','--power','--tap=390x844'].filter(flag=>!process.argv.includes(flag)));
await import('./replay-relay-packet.mjs');
