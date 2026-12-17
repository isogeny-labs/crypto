// The original input is hash checked once. All mutations exercise semantic checks.
import assert from 'node:assert/strict';
import { audit, loadArchive } from './controls.mjs';

assert(process.argv[2], 'pass the archived replay directory');
const files = loadArchive(process.argv[2]);
const expected = {
  components: 80, products: 120, identities: 40, distinctFibers: 60,
  reusedTangentIndices: [500,501,502,503,504,505,506,507,508,509,510,511],
  reusedFollowupIndices: [502,503,504,505,506,507,508,509,510,511],
};
assert.deepEqual(audit(files), expected);

const corruptions = [
  ['comparison count', rows => rows.pop()],
  ['panel label', rows => { rows[2].panel = 0; }],
  ['design label', rows => { rows[0].type = 'mixed'; }],
  ['paired components', rows => { rows[1].lines[0].index++; }],
  ['census assignment', rows => { rows[0].lines[1].index = rows[0].lines[0].index; }],
  ['secant record', rows => { rows[0].lines[0].line.reverse(); }],
  ['census trace', rows => { rows[0].lines[0].traces[0].x = '0'; }],
  ['pool assignment', rows => { rows[3].lines[4].index = 500; }],
  ['double contact', rows => { rows[1].lines[4].traces[1].y = '0'; }],
  ['component type', rows => { rows[3].lines[5].tangent = false; }],
  ['core size', rows => { rows[5].control.core--; }],
  ['reported rank', rows => { rows[6].cycleResult.restored++; }],
  ['alternating sum flag', rows => { rows[7].control.alternatingZero = true; }],
  ['product sum', rows => {
    const entry = rows[9].control.rows[1][0];
    entry[1] = String(-Number(entry[1]));
  }],
];
for (const [reason, mutate] of corruptions) {
  const transcript = structuredClone(files['rows.out']);
  mutate(transcript.results);
  assert.throws(() => audit({...files, 'rows.out': transcript}), {
    code: 'ERR_ASSERTION', message: new RegExp('^' + reason),
  });
}
console.log('Matched archived baseline and rejected %d mutations for the expected reasons.', corruptions.length);
