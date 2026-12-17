import assert from 'node:assert/strict';
import { loadArchive } from './controls.mjs';
import { loadSecond } from './pooled.mjs';
import { checkConics, smoothArchive } from './smooth.mjs';

assert(process.argv[2], 'pass the archive directory');
const files = loadArchive(process.argv[2]);
const second = loadSecond(process.argv[2]);
assert.deepEqual(smoothArchive(files, second), {
  smoothDistinctConics: 2048,
  firstResidualIdentities: 1915,
  secondResidualIdentities: 1898,
  repeatedResidualIdentities: 0,
  firstResidualIdentitiesReusedAsAnchors: 1915,
  reuseOccurrences: 2533,
  firstTraceRows: 1024,
  secondTraceRows: 715,
  smoothRows: 2048,
  smoothRankWithoutFixedTraceAndGenerator: 2048,
  rowsWithBaseline: 2476,
  rankWithBaselineWithoutFixedTraceAndGenerator: 2476,
  leftNullity: 0,
});

const examples = [
  // XY + Z² is smooth even though its leading coefficient is zero.
  { conic: ['0', '1', '0', '0', '0', '1'] },
  // X² + Y² + Z² is smooth and projectively distinct.
  { conic: ['1', '0', '1', '0', '0', '1'] },
];
assert.equal(checkConics(examples), 2);
assert.throws(() => checkConics([...examples, {conic: ['0', '8', '0', '0', '0', '8']}]),
              /duplicate projective conic/);
assert.throws(() => checkConics([{conic: ['1', '0', '0', '0', '0', '1']}]),
              /singular conic/);
assert.throws(() => checkConics([{conic: ['1', '0', '1', '0', '1']}]),
              /conic coefficient count/);
console.log('Matched the archived totals and rejected three altered conic records.');
