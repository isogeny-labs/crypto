import assert from "node:assert/strict";
import fs from "node:fs";
const r = 6277101735386680763835789423176059013767194773182842284081n;
const reduceOrder = x => (x % r + r) % r;
const rowMap = row => new Map(row.map(([id, value]) => [id, BigInt(value)]));
const rank = (matrix, include) => {
  const {removed} = peel(matrix, include, true);
  const basis = new Map();
  for (const [i, entries] of matrix.entries()) {
    if (removed.has(i)) continue;
    const row = new Map([...entries].filter(([id]) => include(id)));
    while (row.size) {
      const id = Math.min(...row.keys());
      const coefficient = row.get(id);
      const pivot = basis.get(id);
      if (!pivot) {
        basis.set(id, row);
        break;
      }
      const pivotCoefficient = pivot.get(id);
      for (const j of row.keys()) row.set(j, reduceOrder(row.get(j) * pivotCoefficient));
      for (const [j, value] of pivot) {
        const updated = reduceOrder((row.get(j) ?? 0n) - coefficient * value);
        if (updated === 0n) row.delete(j);
        else row.set(j, updated);
      }
    }
  }
  return basis.size + removed.size;
};
const peel = (rows, include, returnRemoved = false) => {
  const index = new Map();
  const supports = rows.map((row, i) => {
    const ids = [...row.keys()].filter(include);
    for (const id of ids) {
      if (!index.has(id)) index.set(id, new Set());
      index.get(id).add(i);
    }
    return ids;
  });
  const privateCols = [...index].filter(([, positions]) => positions.size === 1).length;
  const pending = [...index].filter(([, positions]) => positions.size === 1).map(([id]) => id);
  const removed = new Set();
  for (const id of pending) {
    const incidences = index.get(id);
    if (incidences.size !== 1) continue;
    const [i] = incidences;
    removed.add(i);
    for (const j of supports[i]) {
      const hits = index.get(j);
      hits.delete(i);
      if (hits.size === 1) pending.push(j);
    }
  }
  if (returnRemoved) return {removed};
  return {columns: index.size, privateCols, survivingRows: rows.length - removed.size};
};
const first=JSON.parse(fs.readFileSync("first.json","utf8"));
const field=6277101735386680763835789423207666416083908700390324961279n;
const eccMod=x=>(x%field+field)%field;
const inv=x=>{
  let [a,b,u,v]=[field,eccMod(x),0n,1n];
  while (b) {const q=a/b; [a,b,u,v]=[b,a-q*b,v,u-q*v];}
  assert.equal(a,1n);
  return eccMod(u);
};
const ecPoint=trace=>trace.infinity?null:[BigInt(trace.x),BigInt(trace.y)];
const add=(a,b)=>{
  if (!a || !b) return a ?? b;
  const [x,y]=a,[u,v]=b;
  if (x===u && eccMod(y+v)===0n) return null;
  const slope=x===u?eccMod((3n*x*x-3n)*inv(2n*y)):eccMod((v-y)*inv(u-x));
  const X=eccMod(slope*slope-x-u);
  return [X,eccMod(slope*(x-X)-y)];
};
const scalar=(p,n)=>{
  let sum=null;
  if (n<0n) {p=[p[0],eccMod(-p[1])];n=-n;}
  for (;n>0n;n>>=1n,p=add(p,p)) if (n&1n) sum=add(sum,p);
  return sum;
};
const points=first.columns.map(ecPoint);
const key=p=>p.join(',');
const ids=new Map(points.map((p,i)=>[key(p),i]));
const label=trace=>{
  let p=ecPoint(trace);
  if (!p) return [-1,0n];
  let sign=1n;
  if (field-p[1]<p[1]) {p=[p[0],field-p[1]];sign=-1n;}
  const k=key(p);
  if (!ids.has(k)) {ids.set(k,points.length);points.push(p);}
  return [ids.get(k),sign];
};
export {first, rowMap, rank, peel, label, reduceOrder, points, add, scalar};
