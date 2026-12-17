// Standalone audit of the fixed, finite transcript in PR #8056.
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';

export const ledger = JSON.parse(readFileSync(new URL('ledger.json', import.meta.url)));
export const digest = bytes => createHash('sha256').update(bytes).digest('hex');
export const transcriptHash = '06cb4a7b6b85382e1d8f92226db39e9249f336a320b2d6a16d0eded64894d87f';

const hexagon = [[0,1], [1,2], [2,3], [3,4], [4,5], [5,0]];
const triangles = [[0,1], [1,2], [2,0], [3,4], [4,5], [5,3]];
const key = (i, j) => i < j ? i + '-' + j : j + '-' + i;

function combine(rows, alternate = false) {
  const totals = new Map();
  rows.forEach((row, i) => {
    const sign = alternate && i % 2 ? -1 : 1;
    for (const [id, n] of row) totals.set(id, (totals.get(id) ?? 0) + sign * n);
  });
  return [...totals].filter(([, n]) => n !== 0).sort(([a], [b]) => a - b);
}

function parseRow(entries) {
  const ids = new Set();
  return entries.map(([id, text]) => {
    assert(Number.isSafeInteger(id) && id >= 0 && !ids.has(id), 'invalid column');
    ids.add(id);
    assert.match(text, /^-?[1-4]$/);
    return [id, Number(text)];
  }).sort(([a], [b]) => a - b);
}

// Compare every saved sum before removing coordinates and duplicate line records.
export function extract(transcript) {
  assert.deepEqual(transcript.cycle, hexagon);
  assert.deepEqual(transcript.triangles, triangles);
  assert.equal(transcript.results.length, 20);
  const byLine = new Map();
  const panels = transcript.results.map(test => {
    assert.equal(test.lines.length, 6);
    const rows = test.lines.map(line => parseRow(line.row));
    for (const [edges, observed] of [[hexagon, test.cycleResult], [triangles, test.control]]) {
      assert.equal(observed.rows.length, 6);
      edges.forEach(([a,b], j) => {
        assert.deepEqual(parseRow(observed.rows[j]), combine([rows[a], rows[b]]), 'product sum');
      });
    }
    return test.lines.map((line, i) => {
      const name = JSON.stringify(line.line);
      if (!byLine.has(name)) byLine.set(name, {id: byLine.size, row: rows[i]});
      const record = byLine.get(name);
      assert.deepEqual(record.row, rows[i], 'changed component');
      return record.id;
    });
  });
  return {panels, components: [...byLine.values()].map(record => record.row)};
}

export function verify({panels, components}) {
  assert.equal(panels.length, 20);
  assert.equal(components.length, 80);
  const counts = new Map();
  for (const row of components) {
    for (const [id] of row) counts.set(id, (counts.get(id) ?? 0) + 1);
  }
  // A private unit in each row makes all 80 signed components independent.
  for (const row of components) {
    assert(row.some(([id,n]) => counts.get(id) === 1 && Math.abs(n) === 1), 'missing private unit');
  }

  const products = new Map();
  const pivots = new Set();
  const witnesses = [];
  for (let i = 0; i < 20; i++) {
    const start = Math.floor(i / 2) * 8;
    const offsets = i % 2 ? [0,1,2,3,6,7] : [0,1,2,3,4,5];
    const ids = panels[i];
    assert.deepEqual(ids, offsets.map(k => start + k), 'panel overlap');
    const edge = (a,b) => key(ids[a], ids[b]);
    for (const [a,b] of [...hexagon, ...triangles]) {
      products.set(edge(a,b), combine([components[ids[a]], components[ids[b]]]));
    }
    // Each vector has one edge that appears in no other vector.
    for (const [cycle, pivot] of [[hexagon, edge(4,5)], [[[0,2],[2,3],[3,5],[5,0]], edge(3,5)]]) {
      const names = cycle.map(([a,b]) => edge(a,b));
      assert(names.includes(pivot));
      assert(!pivots.has(pivot));
      assert.deepEqual(combine(names.map(k => products.get(k)), true), [], 'nonzero alternating sum');
      pivots.add(pivot);
      witnesses.push(names);
    }
  }
  for (const names of witnesses) {
    assert.equal(names.filter(name => pivots.has(name)).length, 1);
  }
  assert.equal(products.size, 120);
  assert.equal(new Set([...products.values()].map(row => JSON.stringify(row))).size, 120);
  // Removing the 40 pivot edges leaves ten triangles with five pendant tree edges each.
  // Leaf stripping followed by the odd-cycle argument proves the upper bound.
  const remaining = new Set(products.keys());
  for (const pivot of pivots) assert(remaining.delete(pivot));
  for (let i = 0; i < 80; i += 8) {
    for (const [a,b] of [[3,4],[0,5],[3,6],[0,7],[2,3],[0,1],[1,2],[0,2]]) {
      assert(remaining.delete(key(i+a,i+b)), 'unexpected complement');
    }
  }
  assert.equal(remaining.size, 0);
  return {components: components.length, products: products.size, identities: witnesses.length};
}

if (process.argv[1] && pathToFileURL(process.argv[1]).href === import.meta.url) {
  if (process.argv[2]) {
    const bytes = readFileSync(process.argv[2]);
    assert.equal(digest(bytes), transcriptHash);
    assert.deepEqual(extract(JSON.parse(bytes)), ledger);
  }
  console.log(JSON.stringify(verify(ledger)));
}
