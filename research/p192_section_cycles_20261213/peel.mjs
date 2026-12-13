import fs from 'node:fs';
import assert from 'node:assert/strict';
const first=JSON.parse(fs.readFileSync('first.json'));
const rows=first.arms.flatMap(a=>a.candidates);
const seen=new Set(first.columns.slice(0,first.target_id+1).map(p=>p.x));
const pivots=[];
for(const [pass,batch] of [rows,[0,256,512,768].flatMap(i=>fs.readFileSync('verified-'+i+'.jsonl','utf8').trim().split('\n').map(JSON.parse))].entries()){
  const counts=new Map();
  for(const row of batch){
    assert.equal(row.status,'admitted');
    if(pass) for(const id of row.anchors) assert(seen.has(first.columns[id].x));
    for(const {trace} of row.residuals){
      assert(!trace.infinity);
      assert(!seen.has(trace.x));
      counts.set(trace.x,(counts.get(trace.x)??0)+1);
    }
  }
  for(const row of batch){
    const pivot=row.residuals.find(r=>counts.get(r.trace.x)===1);
    assert(pivot);
    pivots.push(pivot.trace.x);
  }
  console.log({pass:pass+1,rows:batch.length,newColumns:counts.size,private:[...counts.values()].filter(n=>n===1).length});
  for(const x of counts.keys()) seen.add(x);
}
assert.equal(new Set(pivots).size,2048);
console.log('2048 distinct signed-unit pivots');
