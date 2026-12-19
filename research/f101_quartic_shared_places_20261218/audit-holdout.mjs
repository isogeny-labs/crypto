import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { localIdeals, findWitness } from './elimination.mjs';

const original=JSON.parse(readFileSync(process.argv[2],'utf8')).ledger;
const holdout=JSON.parse(readFileSync(process.argv[3],'utf8')).ledger;
const oldEquations=new Set(original.map(row=>row.conic.join(',')));
const byEquation=row=>row.conic.join(',');
const fresh=holdout.filter(row=>!oldEquations.has(byEquation(row)));

const newPointKeys=new Set(holdout.flatMap(row=>row.places.slice(2,4).map(place=>place.key)));
const earlierPointKeys=new Set(original.flatMap(row=>row.places.slice(2,4).map(place=>place.key)));
assert([...newPointKeys].every(key=>!earlierPointKeys.has(key)));

function check(records) {
  const nodes=records.map(row=>({id:row.id,row:new Map(row.row)}));
  const places=new Map();
  for(const [i,row] of records.entries()) {
    for(const place of row.places.slice(4)) {
      const found=places.get(place.key)??[];
      found.push(i);
      places.set(place.key,found);
    }
  }
  const shared=[...places.values()].filter(indices=>indices.length>1);
  const graph=nodes.map(()=>new Set());
  const seen=new Set();
  for(const indices of shared) {
    for(const i of indices) for(const j of indices) if(i!==j) graph[i].add(j);
  }
  const components=[];
  for(const [i,neighbors] of graph.entries()) {
    if(!neighbors.size || seen.has(i)) continue;
    const component=[i];
    seen.add(i);
    for(const index of component) {
      for(const neighbor of graph[index]) {
        if(seen.has(neighbor)) continue;
        seen.add(neighbor);
        component.push(neighbor);
      }
    }
    components.push(component);
  }
  const singlePlaceFamilies=shared.map(indices=>localIdeals(indices.map(i=>nodes[i]),true));
  const componentResults=components.map(component=>{
    const selected=component.map(i=>nodes[i]);
    const ideals=localIdeals(selected,true);
    const positive=ideals[0]<9||ideals[1]<11;
    const witness=positive?findWitness(selected,true):null;
    if(positive) assert(witness);
    return {size:component.length,ideals,witness};
  });
  return {
    rows:records.length,
    sharedPlaces:shared.length,
    rowsWithReuse:seen.size,
    components:components.length,
    singlePlaceSurviving:singlePlaceFamilies.filter(([nine,eleven])=>nine<9||eleven<11).length,
    positiveComponents:componentResults.filter(result=>result.witness),
    fixedOnlyIdeals:localIdeals(nodes,false),
    withReferenceIdeals:localIdeals(nodes,true),
    sharedPoolIdeals:localIdeals([...seen].map(index=>nodes[index]),true),
    sharedPoolWitness:findWitness([...seen].map(index=>nodes[index]),true),
  };
}
console.log(JSON.stringify({
  disjointVariableAnchors:true, overlappingConicEquations:holdout.length-fresh.length,
  all:check(holdout), fresh:check(fresh),
},null,2));
