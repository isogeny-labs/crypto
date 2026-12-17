import assert from 'node:assert/strict';
import { loadArchive } from './controls.mjs';
import { loadSecond, pooled } from './pooled.mjs';

assert(process.argv[2], 'pass the archive directory');
const archive = loadArchive(process.argv[2]);
const second = loadSecond(process.argv[2]);
const expected = {prior: 2476, products: 120, componentLabels: 122,
                  rows: 2596, rank: 2556, identities: 40};
assert.deepEqual(pooled(archive, second), expected);

let rejected = 0;
function reject(reason, mutate) {
  const files = structuredClone(archive);
  const copy = structuredClone(second);
  const first = files['first.json'];
  const original = first.arms[0].candidates[0];
  const section = files['rows.out'].results[0].lines[0];
  mutate({accepted: files['accepted.json'], first, original, section, copy});
  assert.throws(() => pooled(files, copy), {code: 'ERR_ASSERTION', message: new RegExp('^' + reason)});
  rejected++;
}

reject('missing baseline unit', ({accepted}) => { accepted.rows[0] = accepted.rows[1]; });
reject('first-pass unit', ({original}) => {
  const id = original.residuals[0].id;
  original.row.find(([col]) => col === id)[1] = '0';
});
reject('shard order', ({copy}) => { copy[1].i = 0; });
reject('unknown anchor', ({copy, first}) => { copy[0].anchors[0] = first.columns.length; });
reject('second-pass collision', ({copy, original}) => {
  copy[0].residuals[0].trace = original.residuals[0].trace;
});
reject('second-pass collision', ({copy}) => {
  copy[0].residuals[0].trace = copy[1].residuals[0].trace;
});
reject('component identity collision', ({copy, section}) => {
  copy[0].residuals[0].trace = section.traces[1];
});
console.log('Matched archived totals and rejected %d altered records.', rejected);
