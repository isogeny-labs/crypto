import fs from 'node:fs';
import assert from 'node:assert/strict';

const read = name => JSON.parse(fs.readFileSync(name, 'utf8'));
const model = read('model.json');
const backmap = read('backmap.json');
const accepted = read('accepted.json');
import {first,rowMap,rank,peel,label,reduceOrder} from "./arithmetic.mjs";
const observations=read('rows.out');
const old=accepted.rows.map(rowMap);
const earlier=first.arms.flatMap(a=>a.candidates.map(c=>rowMap(c.row)));
const rows=[...old,...earlier];
const signs=new Map([[first.target_id,label(first.fixed_trace)[1]]]);
for(const c of first.arms.flatMap(a=>a.candidates)) for(const f of c.residuals) signs.set(f.id,BigInt(f.sign));
const addColumn=(row,id,n)=>row.set(id,reduceOrder((row.get(id)??0n)+n));
for(const start of [0,256,512,768]){
  for(const line of fs.readFileSync('verified-'+start+'.jsonl','utf8').trim().split('\n')){
    const c=JSON.parse(line);
    const row=new Map();
    for(const id of c.anchors) addColumn(row,id,signs.get(id));
    for(const i of first.reference){
      const image=accepted.images[i];
      addColumn(row,image.projected_index,-2n*BigInt(image.sign));
    }
    for(const f of c.residuals) addColumn(row,...label(f.trace));
    rows.push(row);
  }
}
const prior=rows.length;
const components=new Map(), incidence=[];
const sectionKeys=new Set(),rowKeys=new Set();
for(const test of observations.results){
  for(const edges of [observations.cycle,observations.triangles]){
    for(const [i,j] of edges){
      const lines=[test.lines[i],test.lines[j]];
      const key=lines.map(l=>l.line.join(',')).sort().join('|');
      if(sectionKeys.has(key)) continue;
      sectionKeys.add(key);
      const edge=new Map();
      for(const l of lines){
        const k=l.line.join(",");
        if(!components.has(k)) components.set(k,components.size);
        edge.set(components.get(k),1n);
      }
      incidence.push(edge);
      const row=new Map();
      for(const l of lines){
        for(const trace of l.traces) addColumn(row,...label(trace));
        for(const idx of first.reference){
          const [id,sign]=label(accepted.images[idx].point);
          addColumn(row,id,-sign);
        }
      }
      for(const [id,n] of row) if(!n) row.delete(id);
      const canonical=[...row].sort(([a],[b])=>a-b).join('|');
      assert(!rowKeys.has(canonical));
      rowKeys.add(canonical);
      rows.push(row);
    }
  }
}
const newRows=rows.slice(prior);
const componentRank=rank(incidence,()=>true);
assert.equal(componentRank,80);
const fullRank=rank(rows,()=>true);
const nuisanceRank=rank(rows,id=>id!==first.target_id&&id!==first.generator_id);
const addedRank=rank(newRows,()=>true);
assert.equal(fullRank,nuisanceRank);
assert.equal(fullRank,prior+addedRank);
console.log(JSON.stringify({prior,componentRank,distinctSections:newRows.length,addedRank,pooledRows:rows.length,fullRank,nuisanceRank,nullity:rows.length-fullRank,core:peel(newRows,id=>id!==first.target_id&&id!==first.generator_id).survivingRows}));
