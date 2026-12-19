import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { findWitness, localIdeals } from './elimination.mjs';

const arc=JSON.parse(readFileSync(process.argv[2],'utf8'));
const {summary, ledger}=arc;

function fromTraces(traces) {
  const counts=new Map();
  for (const point of traces) {
    if (!point) continue;
    const [x,y]=point;
    assert((y*y-x*x*x+3*x-1)%101===0);
    counts.set(x,(counts.get(x)??0)+(y<=50 ? 1 : -1));
  }
  return new Map([...counts].filter(([,value]) => value));
}
const rows=new Map();
for (const conic of ledger) {
  const row=fromTraces(conic.traces);
  assert.deepEqual([...row].sort(),conic.row.slice().sort());
  const residuals=conic.places.slice(4);
  rows.set(conic.id,{
    id:conic.id,row,residuals,
    keys:residuals.map(place => place.key),
    degrees:residuals.map(place => place.factor.length-1).sort().join('+'),
    nuisance:[...row.keys()].filter(x => x!==0 && x!==30),
  });
}

const witness=summary.connectedWitness;
assert(witness);
const used=witness.rows.map(([id]) => {
  assert(rows.has(id));
  return rows.get(id);
});
const coefficients=new Map();
for (const [id,weight] of witness.rows) {
  for (const [x,value] of rows.get(id).row) {
    coefficients.set(x,(coefficients.get(x)??0)+weight*value);
  }
}
const mod99=n => (n%99+99)%99;
const support=[...coefficients].map(([x,n]) => [x,mod99(n)]).filter(([,n]) => n).sort(([a],[b]) => a-b);
assert.deepEqual(support,[[0,89],[30,1]]);

const incidences=new Map();
for(const row of used) {
  for(const place of row.residuals) {
    if(!incidences.has(place.key)) incidences.set(place.key,{rows:[],points:[]});
    const record=incidences.get(place.key);
    record.rows.push(row.id);
    const original=ledger.find(r=>r.id===row.id);
    const i=original.places.findIndex(p=>p.key===place.key);
    record.points.push(original.traces[i]);
  }
}
const sharing=[...incidences].filter(([,record]) => record.rows.length>1);
const inducedNodes=new Set(sharing.flatMap(([,r]) => r.rows));
const edges=new Set();
for (const [,value] of sharing) {
  const ids=value.rows;
  for(const [i,a] of ids.entries()) for(const b of ids.slice(i+1)) edges.add([a,b].sort().join('/'));
  assert(value.points.every(q=>JSON.stringify(q)===JSON.stringify(value.points[0])));
}
function profile(records) {
  return {
    size:records.length,
    degreePatterns:Object.fromEntries([...new Set(records.map(row=>row.degrees))].sort()
      .map(degree=>[degree,records.filter(row=>row.degrees===degree).length])),
    columns:new Set(records.flatMap(row=>row.nuisance)).size,
    incidences:records.reduce((sum,row)=>sum+row.nuisance.length,0),
  };
}
const baseline=profile(used);
assert.equal(sharing.length,7);
const single=new Map();
for(const row of rows.values()) for(const key of row.keys) {
  if(!single.has(key)) single.set(key,[]);
  single.get(key).push(row);
}
const groups=[...single.values()].filter(rs=>rs.length>1);
const singleSurvives=groups.filter(rs=>localIdeals(rs,true).some((ideal,i)=>ideal<[9,11][i])).length;
assert.equal(singleSurvives,0);
assert.deepEqual(localIdeals([...rows.values()],false),[9,11]);

const result={witness:{...baseline,support,sharing,inducedEdges:edges.size,
  isolatedWithinWitness:used.filter(row=>!inducedNodes.has(row.id)).map(row=>row.id),
  localIdeals:localIdeals(used,true)}, singlePlace:{groups:groups.length,survives:singleSurvives},
  fixedOnly:localIdeals([...rows.values()],false)};
if(process.argv.includes('--controls')) {
  const universe=[...rows.values()].filter(row=>!used.includes(row));
  const compare=(a,b) => a.columnGap-b.columnGap || a.incidenceGap-b.incidenceGap ||
    (a.key<b.key ? -1 : a.key>b.key ? 1 : 0);
  const run=(strict,seed) => {
    let state=seed;
    function sample(length) {
      state^=state<<13;
      state^=state>>>17;
      state^=state<<5;
      return (state>>>0)%length;
    }
    const slots=used.map(w=>universe.filter(row=>row.degrees===w.degrees &&
      (!strict || row.nuisance.length===w.nuisance.length))).sort((a,b)=>a.length-b.length);
    const controls=new Map();
    let completed=0, exact=0;
    for(let trial=0;trial<8192;trial++) {
      const chosen=[];
      const occupied=new Set();
      for(const slot of slots) {
        const eligible=slot.filter(row=>row.keys.every(key=>!occupied.has(key)));
        if(!eligible.length) break;
        const row=eligible[sample(eligible.length)];
        chosen.push(row);
        for(const key of row.keys) occupied.add(key);
      }
      if(chosen.length!==slots.length) continue;
      completed++;
      const key=chosen.map(row=>row.id).sort().join('/');
      if(controls.has(key)) continue;
      const p=profile(chosen);
      const columnGap=Math.abs(p.columns-baseline.columns);
      const incidenceGap=Math.abs(p.incidences-baseline.incidences);
      if(columnGap===0&&incidenceGap===0) exact++;
      controls.set(key,{key,rows:chosen,columnGap,incidenceGap,profile:p});
    }
    const evaluated=[...controls.values()].sort(compare).slice(0,32);
    const panels=evaluated.map(({key,rows,columnGap,incidenceGap,profile:p})=>{
      const ideals=localIdeals(rows,true);
      const survives=ideals[0]<9 || ideals[1]<11;
      return {ids:key.split('/'),columnGap,incidenceGap,profile:p,ideals,survives};
    });
    const positive=panels.findIndex(panel=>panel.survives);
    return {strict,seed,attempts:8192,completed,unique:controls.size,exact,
      panelCount:panels.length,survives:panels.filter(panel=>panel.survives).length,
      panels, exampleWitness: positive<0 ? null : findWitness(evaluated[positive].rows,true)};
  };
  result.controls=[run(true,6727191),run(false,5276907)];
}
console.log(JSON.stringify(result,null,2));
