// Audit the saved assignments. No section producer is loaded or executed.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { digest, extract, ledger, transcriptHash, verify } from './certificate.mjs';

const pins = {
  'rows.out': transcriptHash,
  'census.json': 'b0b987c6bbb95cf349ec5a8cbee399975499b7793cf09bf7ebb1209627589808',
  'accepted.json': '2d774d5d1e6bfe68122e550daaf23f24d2630d007faaaf52cf520bbf46c74500',
  'first.json': '3c762ff34578548b7af007790a97260ab710aa1882a63dbe87a081a642134074',
};

export function loadArchive(dir) {
  const files = {};
  for (const [name, expected] of Object.entries(pins)) {
    const bytes = readFileSync(join(dir, name));
    assert.equal(digest(bytes), expected, 'unexpected digest for ' + name);
    files[name] = JSON.parse(bytes);
  }
  return files;
}

function checkTotals(summary, expectedRank) {
  assert.equal(summary.core, 6, 'core size');
  for (const name of ['restricted', 'restored', 'full']) {
    assert.equal(summary[name], expectedRank, 'reported rank');
  }
  assert.equal(summary.alternatingZero, expectedRank === 5, 'alternating sum flag');
}

export function audit(files) {
  const transcript = files['rows.out'];
  const census = files['census.json'].degree2;
  const images = files['accepted.json'].images;
  const first = files['first.json'];
  const previous = new Set(first.arms.flatMap(arm => arm.candidates.flatMap(row => row.anchors)));
  const selections = new Map();
  for (const [index, place] of census.entries()) {
    if (!selections.has(place.fiber_index)) selections.set(place.fiber_index, index);
  }
  const indices = [...selections.values()].slice(0, 60);
  assert.equal(indices.length, 60);
  assert.equal(indices[0], first.fixed_index, 'fixed place');
  const overlap = [];
  const followup = [];
  assert.equal(transcript.results.length, 20, 'comparison count');
  for (const [i, test] of transcript.results.entries()) {
    const panel = Math.floor(i / 2);
    const mixed = i % 2 === 1;
    assert.equal(test.panel, panel, 'panel label');
    assert.equal(test.type, mixed ? 'mixed' : 'secants', 'design label');
    assert.equal(test.lines.length, 6, 'component count');
    checkTotals(test.cycleResult, 5);
    checkTotals(test.control, 6);
    if (mixed) {
      const original = transcript.results[i - 1].lines;
      assert.deepEqual(test.lines.slice(0, 4), original.slice(0, 4), 'paired components');
    }
    for (const [position, line] of test.lines.entries()) {
      const tangent = mixed && position >= 4;
      assert.equal(line.tangent, tangent, 'component type');
      if (tangent) {
        const index = 500 + 2 * panel + position - 4;
        assert.equal(line.index, index, 'pool assignment');
        assert.deepEqual(line.traces.slice(0, 2), [images[index].point, images[index].point],
                         'double contact');
        if (previous.has(index)) {
          overlap.push(index);
          if (panel > 0) followup.push(index);
        }
      } else {
        const index = indices[panel * 6 + position];
        assert.equal(line.index, index, 'census assignment');
        assert.deepEqual(line.line, census[index].Y, 'secant record');
        assert.deepEqual(line.traces[0], census[index].trace, 'census trace');
      }
    }
  }
  const extracted = extract(transcript);
  assert.deepEqual(extracted, ledger, 'ledger mismatch');
  const certificate = verify(extracted);
  return { ...certificate, distinctFibers: indices.length, reusedTangentIndices: overlap,
           reusedFollowupIndices: followup };
}

if (process.argv[1] && pathToFileURL(process.argv[1]).href === import.meta.url) {
  assert(process.argv[2], 'pass the archived replay directory');
  console.log(JSON.stringify(audit(loadArchive(process.argv[2]))));
}
