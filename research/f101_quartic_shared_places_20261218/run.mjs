import assert from 'node:assert/strict';
import { collect, trace } from './geometry.mjs';
import { checkGroup, findWitness, reference, signedRow, target } from './elimination.mjs';

checkGroup();
const offset = process.argv.includes('--holdout') ? 32 : 0;
const {stats, records}=collect(offset);
const incidence=new Map();
for (const record of records) {
  record.traces=record.places.map(trace);
  assert.deepEqual(record.traces.slice(0,2),[target,reference]);
  record.row=signedRow(record.traces);
  for (const place of record.places.slice(4)) {
    if (!incidence.has(place.key)) incidence.set(place.key,[]);
    incidence.get(place.key).push(record);
  }
}

const shared=[...incidence].filter(([,rows]) => rows.length>1);
const rowsWithReuse=new Set(shared.flatMap(([,rows]) => rows));
const sharedPairs=new Set();
const neighbors=new Map([...rowsWithReuse].map(row => [row,new Set()]));
for (const [,rows] of shared) {
  for (const [i,a] of rows.entries()) {
    for (const b of rows.slice(i+1)) {
      sharedPairs.add([a.id,b.id].sort().join('/'));
      neighbors.get(a).add(b);
      neighbors.get(b).add(a);
    }
  }
}
const sharedWitnesses=[];
for (const [place,rows] of shared) {
  const witness=findWitness(rows,true);
  if (witness) sharedWitnesses.push({place, familySize: rows.length, ...witness});
}
sharedWitnesses.sort((a,b) => a.rows.length-b.rows.length || a.place.localeCompare(b.place));
const witness=sharedWitnesses[0]??null;
const remaining=new Set(rowsWithReuse);
const components=[];
for (const root of remaining) {
  remaining.delete(root);
  const component=[root];
  for (const row of component) {
    for (const neighbor of neighbors.get(row)) {
      if (remaining.delete(neighbor)) component.push(neighbor);
    }
  }
  components.push(component);
}
components.sort((a,b) => b.length-a.length);
const componentWitnesses=[];
for (const component of components) {
  const candidate=findWitness(component,true);
  if (!candidate) continue;
  // Reduce this witness's support by trying to delete each contributing row.
  let support=component.filter(row => candidate.rows.some(([id]) => id===row.id));
  let reduced=candidate;
  for (const row of support.slice()) {
    const smaller=support.filter(other => other!==row);
    const replacement=findWitness(smaller,true);
    if (replacement?.targetCoefficient!==candidate.targetCoefficient) continue;
    support=smaller;
    reduced=replacement;
  }
  componentWitnesses.push({componentSize:component.length,...reduced});
}
componentWitnesses.sort((a,b) => a.rows.length-b.rows.length || a.componentSize-b.componentSize);
const connectedWitness=componentWitnesses[0]??null;
const usedIds=new Set(connectedWitness?.rows.map(([id]) => id));
const sharedInsideWitness=shared.filter(([,rows]) => rows.filter(row => usedIds.has(row.id)).length>1);
const [examplePlace,exampleRows]=shared[0];
const sharedExample={place:JSON.parse(examplePlace),
  conics:exampleRows.slice(0,2).map(({id,conic}) => ({id,conic}))};
const targetOnly=findWitness(records,false);
assert.equal(targetOnly,null);

const summary={
  ...stats,
  fixedTrace:target,
  retainedReference:reference,
  groupOrder:99,
  residualIdentities:incidence.size,
  sharedResidualIdentities:shared.length,
  sharedResidualIdentitiesByDegree:[1,2,3].map(degree =>
    shared.filter(([key]) => JSON.parse(key)[1].length===degree+1).length),
  rowsWithSharedResiduals:rowsWithReuse.size,
  sharingPairs:sharedPairs.size,
  sharedExample,
  sharingComponents:components.map(component => component.length),
  componentsWithWitness:componentWitnesses.length,
  connectedWitness,
  familiesWithWitness:sharedWitnesses.length,
  witness,
  residualPlacesSharedWithinWitness:sharedInsideWitness.length,
  targetOnly,
};
const ledger=records.map(record => ({...record,row:[...record.row]}));
if (process.argv.includes('--ledger')) console.log(JSON.stringify({summary,ledger},null,2));
else console.log(JSON.stringify(summary,null,2));
