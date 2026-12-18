// Verify the published combination from the full point traces and conic entries.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

assert(process.argv[2], 'pass the raw ledger from run.mjs --ledger');
const {summary,ledger}=JSON.parse(readFileSync(process.argv[2],'utf8'));
const {connectedWitness:witness, sharedExample:example}=summary;
const byId=new Map(ledger.map(record => [record.id,record]));
assert.equal(byId.size,ledger.length);
const terms=Array(101).fill(0);
const placeCounts=new Map();
for (const [id,coefficient] of witness.rows) {
  const row=byId.get(id);
  assert(row);
  for (const point of row.traces) {
    if (!point) continue;
    const [x,y]=point;
    assert((y*y-x*x*x+3*x-1)%101===0);
    terms[x]+=coefficient*(y<=50 ? 1 : -1);
  }
  for (const {key} of row.places.slice(4)) {
    placeCounts.set(key,(placeCounts.get(key)??0)+1);
  }
}
const reduced=terms.map(n => (n%99+99)%99);
assert.equal(reduced[30],1);
assert.equal(reduced[0],89);
assert(reduced.every((n,x) => x===30 || x===0 || n===0));
assert.equal([...placeCounts.values()].filter(n=>n>1).length,7);

const [coordinate,polynomial,other]=example.place;
assert.equal(coordinate,'x');
assert.equal(polynomial.length,2);
const x=(101-polynomial[0])%101;
const w=other[0]??0;
assert((w**4-x**3+3*x-1)%101===0);
assert.equal(example.conics.length,2);
for (const {id,conic} of example.conics) {
  const record=byId.get(id);
  assert.deepEqual(conic,record.conic);
  assert(record.places.slice(4).some(place => place.key===JSON.stringify(example.place)));
  const [a,b,c,d,e,f]=conic;
  assert((a*x*x+b*x*w+c*w*w+d*x+e*w+f)%101===0);
}
console.log(JSON.stringify({terms:[[30,1],[0,89]], witnessRows:witness.rows.length,
  sharedResidualsInsideWitness:7, example:[x,w]}));
