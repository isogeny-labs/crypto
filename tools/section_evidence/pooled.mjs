// A proof about the frozen eight-file archive. Local IDs after first.json
// have separate namespaces in the product transcript and the second pass.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { digest } from './certificate.mjs';
import { audit, loadArchive } from './controls.mjs';

const shards = [
  '6553917aa0cefa9ef864dceb787ffd22ea2f1d4a4bc7e5321e7297db5069def5',
  '2e398ca053384232dd2e8b900c8658740256ae6ff502da8c55e4adbd4d043610',
  '98f22bd111964af05b4dd28f8880fe337d91542149102c33853aa6940d196ce7',
  '4af00749ae941e6656d3be4488cd943a77f9bcd8cdd65e0b873c13f9906cd23a',
];
const order = 6277101735386680763835789423176059013767194773182842284081n;

export function loadSecond(dir) {
  return shards.flatMap((expected, index) => {
    const name = 'verified-' + 256 * index + '.jsonl';
    const bytes = readFileSync(join(dir, name));
    assert.equal(digest(bytes), expected, 'unexpected digest for ' + name);
    const records = bytes.toString().trimEnd().split('\n').map(JSON.parse);
    assert.equal(records.length, 256);
    return records;
  });
}

function identity(trace) {
  assert.equal(trace.infinity, false);
  assert.match(trace.x, /^(0|[1-9][0-9]*)$/);
  return trace.x;
}

function checkBaseline(accepted, first) {
  const base = accepted.projected_base;
  assert.equal(base.length, first.base_size);
  assert.deepEqual(base, first.columns.slice(0, base.length));
  assert.equal(accepted.rows.length, 428);
  const counts = Array(base.length).fill(0);
  for (const row of accepted.rows) {
    for (const [id] of row) {
      assert(Number.isInteger(id) && id >= 0 && id < base.length);
      counts[id]++;
    }
  }
  for (const row of accepted.rows) {
    assert(row.some(([id, n]) => counts[id] === 1 && (n === '1' || n === '-1')),
           'missing baseline unit');
  }
}

function checkFirst(first) {
  const rows = first.arms.flatMap(arm => arm.candidates);
  assert.equal(rows.length, 1024);
  assert.deepEqual([first.generator_id, first.target_id], [9977, 9978]);
  const start = first.target_id + 1;
  const owners = new Set();
  for (const record of rows) {
    assert.equal(record.status, 'admitted');
    assert(record.residuals.length > 0);
    const local = new Set();
    for (const {id, sign, trace} of record.residuals) {
      assert(id >= start && !owners.has(id), 'repeated first-pass ID');
      assert.equal(identity(first.columns[id]), identity(trace));
      assert(sign === 1 || sign === -1);
      const term = record.row.filter(entry => entry[0] === id);
      assert.deepEqual(term, [[id, sign === 1 ? '1' : String(order - 1n)]], 'first-pass unit');
      owners.add(id);
      local.add(id);
    }
    for (const [id] of record.row) assert(id < start || local.has(id), 'foreign first-pass ID');
  }
  assert.equal(owners.size, 1915);
  assert.equal(start + owners.size, first.columns.length);
  return rows.length;
}

export function checkArchivedPasses(accepted, first, second) {
  checkBaseline(accepted, first);
  const firstCount = checkFirst(first);
  assert.equal(first.reference.length, 4, 'reference section length');
  for (const id of first.reference) {
    const column = accepted.images[id].projected_index;
    assert(Number.isInteger(column) && column >= 0 && column < first.base_size,
           'reference column outside baseline');
  }
  const earlier = new Set(first.columns.map(identity));
  assert.equal(earlier.size, first.columns.length, 'duplicate archived identity');
  assert.equal(second.length, 1024);
  const next = new Set();
  for (const [i, record] of second.entries()) {
    assert.equal(record.i, i, 'shard order');
    assert.equal(record.status, 'admitted');
    assert(record.anchors.every(id => id >= first.target_id && id < first.columns.length),
           'unknown anchor');
    assert(record.residuals.length > 0);
    for (const {trace} of record.residuals) {
      const x = identity(trace);
      assert(!earlier.has(x) && !next.has(x), 'second-pass collision');
      next.add(x);
    }
  }
  assert.equal(next.size, 1898);
  const prior = accepted.rows.length + firstCount + second.length;
  return {prior, earlier, next};
}

export function pooled(files, second) {
  const {components, products, identities} = audit(files);
  const {prior, earlier, next} = checkArchivedPasses(files['accepted.json'], files['first.json'], second);

  // Bind every component's private unit to a distinct residual identity.
  const lines = new Map();
  for (const record of files['rows.out'].results) {
    for (const line of record.lines) lines.set(JSON.stringify(line.line), line);
  }
  assert.equal(lines.size, components);
  const componentAnchors = new Set([...lines.values()].map(line => identity(line.traces[0])));
  const componentLabels = new Set();
  const counts = new Map();
  for (const line of lines.values()) {
    for (const [id] of line.row) counts.set(id, (counts.get(id) ?? 0) + 1);
  }
  for (const line of lines.values()) {
    const residuals = line.traces.slice(line.tangent ? 2 : 1);
    assert(residuals.length > 0);
    assert.equal(residuals.length, line.residualIds.length);
    for (const [i, trace] of residuals.entries()) {
      const x = identity(trace);
      assert(!earlier.has(x) && !next.has(x) && !componentAnchors.has(x) &&
             !componentLabels.has(x), 'component identity collision');
      componentLabels.add(x);
      const id = line.residualIds[i];
      assert.equal(counts.get(id), 1, 'shared component ID');
      const entry = line.row.find(term => term[0] === id);
      assert(entry[1] === '1' || entry[1] === '-1', 'missing component unit');
    }
  }
  assert.equal(componentLabels.size, 122);
  const rank = prior + components;
  assert.equal(prior + products - rank, identities);
  return {prior, products, componentLabels: componentLabels.size, rows: prior + products,
          rank, identities};
}

if (process.argv[1] && pathToFileURL(process.argv[1]).href === import.meta.url) {
  assert(process.argv[2], 'pass the archive directory');
  console.log(JSON.stringify(pooled(loadArchive(process.argv[2]), loadSecond(process.argv[2]))));
}
