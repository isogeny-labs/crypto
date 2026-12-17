// Inspect the finite set of archived conics. The producers are outside this audit.
import assert from 'node:assert/strict';
import { pathToFileURL } from 'node:url';
import { loadArchive } from './controls.mjs';
import { checkArchivedPasses, loadSecond } from './pooled.mjs';

const p = 6277101735386680763835789423207666416083908700390324961279n;
const mod = n => (n % p + p) % p;

function inverse(n) {
  let [a, b, u, v] = [p, n, 0n, 1n];
  while (b !== 0n) {
    const q = a / b;
    [a, b, u, v] = [b, a - q * b, v, u - q * v];
  }
  assert.equal(a, 1n);
  return mod(u);
}

// Coefficient order is X², XY, Y², XZ, YZ, Z². This is the determinant
// of the doubled symmetric matrix of the homogeneous quadratic form.
function projectiveKey(conic) {
  assert.equal(conic.length, 6, 'conic coefficient count');
  const values = conic.map(text => {
    assert.match(text, /^(0|[1-9][0-9]*)$/);
    const n = BigInt(text);
    assert(n < p, 'coordinate outside the field');
    return n;
  });
  const [a, b, c, d, e, f] = values;
  const determinant = 8n * a * c * f + 2n * b * d * e -
      2n * (a * e * e + c * d * d + f * b * b);
  assert(mod(determinant) !== 0n, 'singular conic');
  const scale = inverse(values.find(n => n !== 0n));
  return values.map(n => mod(n * scale)).join(',');
}

export function checkConics(records) {
  const keys = new Set();
  for (const record of records) {
    const key = projectiveKey(record.conic);
    assert(!keys.has(key), 'duplicate projective conic');
    keys.add(key);
  }
  return keys.size;
}

export function smoothArchive(files, second) {
  const accepted = files['accepted.json'];
  const first = files['first.json'];
  const initial = first.arms.flatMap(arm => arm.candidates);
  const conics = checkConics([...initial, ...second]);
  // This certificate uses a private column per row after reversing the passes.
  // All chosen columns exclude the fixed trace and generator.
  const {prior, next} = checkArchivedPasses(accepted, first, second);

  const residualIds = new Set(initial.flatMap(row => row.residuals.map(r => r.id)));
  const reused = new Set();
  let reuseOccurrences = 0;
  let secondTraceRows = 0;
  for (const row of second) {
    for (const id of row.anchors) {
      if (residualIds.has(id)) {
        reused.add(id);
        reuseOccurrences++;
      }
    }
    // The ordinary reference lies in the baseline. The residuals are fresh,
    // so each occurrence of the fixed trace here comes directly from an anchor.
    if (row.anchors.includes(first.target_id)) secondTraceRows++;
  }

  return {
    smoothDistinctConics: conics,
    firstResidualIdentities: residualIds.size,
    secondResidualIdentities: next.size,
    repeatedResidualIdentities: 0,
    firstResidualIdentitiesReusedAsAnchors: reused.size,
    reuseOccurrences,
    firstTraceRows: initial.filter(row => row.row.some(([id, n]) => id === first.target_id && n !== '0')).length,
    secondTraceRows,
    smoothRows: conics,
    smoothRankWithoutFixedTraceAndGenerator: conics,
    rowsWithBaseline: prior,
    rankWithBaselineWithoutFixedTraceAndGenerator: prior,
    leftNullity: 0,
  };
}

if (process.argv[1] && pathToFileURL(process.argv[1]).href === import.meta.url) {
  assert(process.argv[2], 'pass the archive directory');
  console.log(JSON.stringify(smoothArchive(loadArchive(process.argv[2]), loadSecond(process.argv[2]))));
}
