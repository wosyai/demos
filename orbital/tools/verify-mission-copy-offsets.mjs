import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';

// The WOSY catalog publishes one UTF-8 string but also addresses rows by byte
// offsets. Counting UTF-16 characters would silently corrupt captions after “”.
const source=readFileSync(new URL('../src/mission_presentation.w',import.meta.url),'utf8');
const [,quoted]=source.match(/\bmission_copy_catalog=(".*?");/);
const [,decl]=source.match(/\bi32\[(\d+)\] mission_copy_offsets=/);
const [,table]=source.match(/\bmission_copy_offsets=\[([\d,\s]+)\];/);
const bytes=Buffer.from(JSON.parse(quoted),'utf8');
const actual=table.trim().split(/,\s*/).map(Number);
const expected=[0];
for(let i=0;i<bytes.length;i++)if(bytes[i]===10)expected.push(i+1);
expected.push(bytes.length+1); // final row has no stored newline
assert.equal(actual.length,Number(decl));
assert.deepEqual(actual,expected);
console.log(`PASS catalog and UTF-8 byte offsets agree for all ${actual.length-1} mission captions`);
