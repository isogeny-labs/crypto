import fs from 'node:fs';
import assert from 'node:assert/strict';

const read = name => JSON.parse(fs.readFileSync(name, 'utf8'));
const model = read('model.json');
const backmap = read('backmap.json');
const accepted = read('accepted.json');
const census = read('census.json');
const result = read('first.json');
const p = BigInt(model.p);
const mod = x => (x % p + p) % p;
const trim = coefficients => {
  while (coefficients.length && coefficients.at(-1) === 0n) coefficients.pop();
  return coefficients;
};
const parse = values => trim(values.map(BigInt));
const sum = (a,b) => trim(Array.from({length:Math.max(a.length,b.length)},
  (_,i) => mod((a[i] ?? 0n) + (b[i] ?? 0n))));
const scale = (a,s) => trim(a.map(v => mod(v*s)));
const product = (a,b) => {
  if (a.length*b.length === 0) return [];
  const out = Array(a.length+b.length-1).fill(0n);
  for (let i=0;i<a.length;i++) {
    for (let j=0;j<b.length;j++) out[i+j] += a[i]*b[j];
  }
  return trim(out.map(mod));
};
const invMemo = new Map([[1n,1n]]);
function inverse(a) {
  if (invMemo.has(a)) return invMemo.get(a);
  let [previous,current] = [p,a];
  let [x,y] = [0n,1n];
  while (current) {
    let q = previous/current;
    [previous,current] = [current,previous-q*current];
    [x,y] = [y,x-q*y];
  }
  assert.equal(previous,1n);
  const result = mod(x);
  invMemo.set(a,result);
  return result;
}
const divrem = (a,b) => {
  let out = [...a];
  const lc = inverse(b.at(-1));
  const quotient=Array(Math.max(0,a.length-b.length+1)).fill(0n);
  while (out.length >= b.length) {
    const j = out.length-b.length;
    const q = mod(out.at(-1)*lc);
    quotient[j]=q;
    for (let i=0;i<b.length;i++) out[j+i] = mod(out[j+i] - q*b[i]);
    trim(out);
  }
  return [trim(quotient),out];
};
const remainder = (a,b) => divrem(a,b)[1];
const gcd = (a,b) => {
  while (b.length) [a,b] = [b,remainder(a,b)];
  return scale(a,inverse(a.at(-1)));
};
const power = (a,k,m) => {
  let out=[1n];
  while (k) {
    if (k & 1n) out=remainder(product(out,a),m);
    k >>= 1n;
    if (k) a=remainder(product(a,a),m);
  }
  return out;
};
const evalPoly = (f,a) => f.reduceRight((carry,c) => mod(carry*a+c),0n);
const powers = a => {
  const list = [[1n],a];
  while (list.length<5) list.push(product(list.at(-1),a));
  return list;
};
const point = id => {
  const {x,y} = accepted.pool.points[id];
  return [BigInt(x),BigInt(y)];
};
const terms = model.terms.map(t => [BigInt(t.coefficient),t.exponents]);
const conicValues = ([a,b,c,d,e,f],x,y) => [
  mod(a*x*x+b*x*y+c*y*y+d*x+e*y+f),
  mod(2n*a*x+b*y+d),
  mod(b*x+2n*c*y+e),
];
const fixed = census.degree2[result.fixed_index];
assert.deepEqual(fixed.trace,result.fixed_trace);
const fixedField = parse(fixed.factor);
const fixedY = parse(fixed.Y);
const variable = [0n,1n];
const mapKeys=['X_numerator','X_denominator','Y_numerator','Y_denominator'];
const mapTerms = mapKeys.map(name => backmap[name].map(
  term => [BigInt(term.coefficient),term.exponents]));
const maxX=Math.max(...mapTerms.flatMap(v=>v.map(t=>t[1][0])));
const maxY=Math.max(...mapTerms.flatMap(v=>v.map(t=>t[1][1])));
const ellipticB=2455155546008943817740293915197451784769108058161191238065n;
function affineTrace(field, x, y) {
  const reduce = a => remainder(a,field);
  const mul = (a,b) => reduce(product(a,b));
  const sub = (a,b) => sum(a,scale(b,-1n));
  const divide = (a,b) => {
    let [u,v]=[field,b], [s,t]=[[],[1n]];
    while (v.length) {
      const [q,rem]=divrem(u,v);
      [u,v]=[v,rem];
      [s,t]=[t,sub(s,product(q,t))];
    }
    assert.equal(u.length,1);
    return mul(a,scale(s,inverse(u[0])));
  };
  const powersInField=(a,degree) => {
    const out=[[1n]];
    while (out.length<=degree) out.push(mul(out.at(-1),a));
    return out;
  };
  const xs=powersInField(x,maxX), ys=powersInField(y,maxY);
  const [xn,xd,yn,yd]=mapTerms.map(terms => reduce(terms.reduce(
    (acc,[c,[i,j]]) => sum(acc,scale(product(xs[i],ys[j]),c)),[])));
  if (!xd.length || !yd.length) return undefined;
  const image=[divide(xn,xd),divide(yn,yd)];
  const [ix,iy]=image;
  assert.deepEqual(mul(iy,iy),sum(sum(mul(mul(ix,ix),ix),scale(ix,-3n)),[ellipticB]));
  const add=(A,B) => {
    if (!A || !B) return A ?? B;
    const [ax,ay]=A,[bx,by]=B;
    const delta=sub(bx,ax);
    let slope;
    if (delta.length===0) {
      if (sum(ay,by).length===0) return null;
      assert.deepEqual(ay,by);
      slope=divide(sum(scale(mul(ax,ax),3n),[p-3n]),scale(ay,2n));
    } else {
      slope=divide(sub(by,ay),delta);
    }
    const xx=sub(sub(mul(slope,slope),ax),bx);
    return [xx,sub(mul(slope,sub(ax,xx)),ay)];
  };
  let trace=null, current=image;
  for (let j=1;j<field.length;j++) {
    trace=add(trace,current);
    if (j+1<field.length) current=current.map(c=>power(c,p,field));
  }
  if (!trace) return {infinity:true};
  for (const coordinate of trace) assert.ok(coordinate.length<=1);
  return {infinity:false,x:String(trace[0][0] ?? 0n),y:String(trace[1][0] ?? 0n)};
}
import {first,rank,peel,label,reduceOrder,points,add,scalar} from "./arithmetic.mjs";
const reference=first.reference.map(i=>accepted.images[i].point);
const seenFibers=new Set();
const indices=census.degree2.flatMap((a,i)=>{
  if(seenFibers.has(a.fiber_index)) return [];
  seenFibers.add(a.fiber_index);
  return [i];
});
function combine(rows,weights=rows.map(()=>1n)){
  const out=new Map();
  rows.forEach((row,i)=>{
    for(const [id,n] of row){
      const v=(out.get(id)??0n)+weights[i]*n;
      if(v) out.set(id,v); else out.delete(id);
    }
  });
  return out;
}
function check(row){
  let sum=null;
  for(const [id,n] of row) sum=add(sum,scalar(points[id],n));
  assert.equal(sum,null);
}
function lineSection(index,tangent){
  let line,anchor,expected;
  if(tangent){
    const [x,y]=point(index);
    let dx=0n,dy=0n;
    for(const [v,[i,j]] of terms){
      if(i) dx+=v*BigInt(i)*x**BigInt(i-1)*y**BigInt(j);
      if(j) dy+=v*BigInt(j)*x**BigInt(i)*y**BigInt(j-1);
    }
    const slope=mod(-dx*inverse(mod(dy)));
    line=[mod(y-slope*x),slope];
    anchor=product([mod(-x),1n],[mod(-x),1n]);
    expected=accepted.images[index].point;
  }else{
    const source=census.degree2[index];
    line=parse(source.Y);
    anchor=parse(source.factor);
    expected=source.trace;
  }
  const ys=powers(line),xs=powers(variable);
  const restriction=terms.reduce((acc,[v,[i,j]])=>sum(acc,scale(product(xs[i],ys[j]),v)),[]);
  assert.equal(restriction.length,5);
  const [rem,zero]=divrem(restriction,anchor);
  assert.equal(zero.length,0);
  const q=scale(rem,inverse(rem[2]));
  assert.deepEqual(gcd(anchor,q),[1n]);
  const disc=mod(q[1]*q[1]-4n*q[0]);
  assert(disc);
  let root=1n;
  for(let n=(p+1n)/4n,v=disc;n;n>>=1n,v=mod(v*v)) if(n&1n) root=mod(root*v);
  const residual=mod(root*root)===disc?[root,-root].map(t=>[mod((q[1]+t)*inverse(2n)),1n]):[q];
  const anchors=tangent?[[mod(-point(index)[0]),1n],[mod(-point(index)[0]),1n]]:[anchor];
  const factors=[...anchors,...residual];
  assert.deepEqual(scale(factors.reduce(product),restriction[4]),restriction);
  const traces=factors.map(f=>{
    if(f.length===3) assert.deepEqual(gcd(f,sum(power(variable,p,f),[0n,p-1n])),[1n]);
    const trace=affineTrace(f,remainder(variable,f),remainder(line,f));
    assert(trace && !trace.infinity);
    return trace;
  });
  assert.deepEqual(traces[0],expected);
  const row=combine([...traces,...reference].map(t=>new Map([label(t)])),
    [...traces.map(()=>1n),...reference.map(()=>-1n)]);
  check(row);
  return {index,tangent,line,restriction,factors,traces,row,residualIds:traces.slice(anchors.length).map(t=>label(t)[0])};
}
const cycle=[[0,1],[1,2],[2,3],[3,4],[4,5],[5,0]];
const triangles=[[0,1],[1,2],[2,0],[3,4],[4,5],[5,3]];
const signed=row=>new Map([...row].map(([id,n])=>[id,reduceOrder(n)]));
function evaluate(lines,edges){
  const target=label(lines[0].traces[0])[0];
  const keep=id=>id!==target && id!==first.generator_id;
  const rows=edges.map(([i,j])=>combine([lines[i].row,lines[j].row]));
  rows.forEach(check);
  const canonical=rows.map(row=>[...row].sort(([a],[b])=>a-b).join('|'));
  assert.equal(new Set(canonical).size,6);
  const normalized=rows.map(signed);
  const restricted=rank(normalized,keep);
  const restored=rank(normalized,id=>id!==first.generator_id);
  const full=rank(normalized,()=>true);
  const core=peel(normalized,keep).survivingRows;
  const weights=[1n,-1n,1n,-1n,1n,-1n];
  const alternatingZero=combine(rows,weights).size===0;
  assert.equal(core,6);
  assert.equal(restricted,edges===cycle?5:6);
  assert.equal(alternatingZero,edges===cycle);
  assert.equal(restored,restricted);
  assert.equal(full,restricted);
  return {core,restricted,restored,full,alternatingZero,rows:rows.map(row=>[...row])};
}
const results=[];
for(let i=0;i<10;i++){
  const chords=indices.slice(i*6,i*6+6).map(id=>lineSection(id,false));
  const mixed=[...chords.slice(0,4),lineSection(500+i*2,true),lineSection(501+i*2,true)];
  for(const [type,lines] of [['secants',chords],['mixed',mixed]]){
    const residual=lines.flatMap(line=>line.residualIds);
    assert.equal(new Set(residual).size,residual.length);
    const anchors=new Set(lines.map(line=>label(line.traces[0])[0]));
    assert(residual.every(id=>!anchors.has(id)&&id>=first.columns.length));
    const cycleResult=evaluate(lines,cycle);
    const control=evaluate(lines,triangles);
    results.push({panel:i,type,lines:lines.map(l=>({...l,row:[...l.row]})),cycleResult,control});
  }
}
console.log(JSON.stringify({cycle,triangles,results},(_,v)=>typeof v==='bigint'?String(v):v));
