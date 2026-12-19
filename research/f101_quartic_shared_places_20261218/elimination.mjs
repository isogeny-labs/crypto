import assert from 'node:assert/strict';
import { ellipticArithmetic, mod } from './geometry.mjs';

const order = 99;
export const target = [30,34];
export const reference = [0,1];

function buildCurveGroup() {
  const raw = ellipticArithmetic([0,1]);
  const encode = point => point?.map(value => value === 0 ? [] : [value]) ?? null;
  const decode = point => point?.map(value => value[0] ?? 0) ?? null;
  return (a,b) => decode(raw.plus(encode(a),encode(b)));
}

const add = buildCurveGroup();

function multiple(n, point) {
  let sum = null;
  for (n = mod(n, order); n; n >>= 1, point = add(point, point)) {
    if (n & 1) sum = add(sum, point);
  }
  return sum;
}

export function checkGroup() {
  let count = 1;
  for (let x=0; x<101; x++) for (let y=0; y<101; y++) {
    if (mod(y*y - x*x*x + 3*x - 1) === 0) count++;
  }
  assert.equal(count,order);
  for (const point of [target, reference]) {
    let value = point;
    let orderOfPoint = 1;
    while (value) {
      value = add(value,point);
      orderOfPoint++;
      assert(orderOfPoint <= order);
    }
    if (point===target) assert.equal(orderOfPoint,order);
    else assert.equal(order % orderOfPoint,0);
  }
}

export function signedRow(traces) {
  let sum=null;
  const row=new Map();
  for (const point of traces) {
    if (!point) continue;
    const [x,y]=point;
    assert.equal(mod(y*y-x*x*x+3*x-1),0);
    sum=add(sum,point);
    const sign=y<=mod(-y) ? 1 : -1;
    const value=(row.get(x)??0)+sign;
    if (value) row.set(x,value);
    else row.delete(x);
  }
  assert.equal(sum,null,'elliptic section sum');
  return row;
}

function invertUnit(n, modulus) {
  for (let i=1; i<modulus; i++) if (mod(n*i,modulus)===1) return i;
  throw new Error('expected a unit');
}

// Solve over F_11 or Z/9. Over Z/9, if unit pivots run out, divide the
// remaining equations by 3 and solve them over F_3 before back-substitution.
function solve(equations, count, modulus, prime) {
  const matrix=equations.map(row => row.map(n => mod(n,modulus)));
  const pivots=[];
  const used=new Set();
  for (let rowIndex=0; rowIndex<matrix.length; rowIndex++) {
    let col=-1;
    const index=matrix.findIndex((row,i) => {
      if (i<rowIndex) return false;
      col=row.findIndex((n,j) => j<count && !used.has(j) && n%prime!==0);
      return col>=0;
    });
    if (index<0) break;
    [matrix[rowIndex], matrix[index]] = [matrix[index], matrix[rowIndex]];
    const inverse=invertUnit(matrix[rowIndex][col],modulus);
    const pivot=matrix[rowIndex].map(n => mod(n*inverse,modulus));
    matrix[rowIndex]=pivot;
    for (let i=0; i<matrix.length; i++) {
      if (i===rowIndex || !matrix[i][col]) continue;
      const coefficient=matrix[i][col];
      matrix[i]=matrix[i].map((value,j) => mod(value-coefficient*pivot[j],modulus));
    }
    used.add(col);
    pivots.push(col);
  }
  const remaining=matrix.slice(pivots.length);
  if (remaining.some(row => row[count]%prime!==0)) return null;
  let values=Array(count).fill(0);
  if (modulus!==prime && remaining.length) {
    values=solve(remaining.map(row => row.map(n => n/prime)),count,prime,prime);
    if (!values) return null;
  }
  for (const [i,col] of pivots.entries()) {
    const row=matrix[i];
    let rhs=row[count];
    for (let j=0; j<count; j++) if (j!==col) rhs-=row[j]*values[j];
    values[col]=mod(rhs,modulus);
  }
  for (const row of equations) {
    const lhs=values.reduce((sum,value,j) => sum+value*row[j],0);
    assert.equal(mod(lhs-row[count],modulus),0,'linear solution replay');
  }
  return values;
}

function equationsFor(records, targetCoefficient, keepReference) {
  const columns=new Set(records.flatMap(record => [...record.row.keys()]));
  columns.add(target[0]);
  if (keepReference) columns.delete(reference[0]);
  return [...columns].sort((a,b) => a-b).map(x => [
    ...records.map(record => record.row.get(x) ?? 0), x===target[0] ? targetCoefficient : 0,
  ]);
}

function replay(records, coefficients, targetCoefficient, keepReference) {
  const sum=new Map();
  for (const [i, record] of records.entries()) {
    for (const [x,n] of record.row) {
      const value=mod((sum.get(x)??0)+coefficients[i]*n,order);
      if (value) sum.set(x,value);
      else sum.delete(x);
    }
  }
  assert.equal(sum.get(target[0]),targetCoefficient);
  for (const x of sum.keys()) {
    assert(x===target[0] || (keepReference && x===reference[0]),'uncancelled auxiliary');
  }
  const referenceCoefficient=sum.get(reference[0])??0;
  assert.equal(add(multiple(targetCoefficient,target),multiple(referenceCoefficient,reference)),null);
  return {
    targetCoefficient, referenceCoefficient,
    rows: records.flatMap((record,i) => coefficients[i] ? [[record.id,coefficients[i]]] : []),
  };
}

export function findWitness(records, keepReference) {
  // The image on the fixed column is an ideal in Z/99. Each nonzero ideal
  // has one of these proper divisors as its generator.
  for (const targetCoefficient of [1,3,9,11,33]) {
    const equations=equationsFor(records,targetCoefficient,keepReference);
    const modNine=solve(equations,records.length,9,3);
    if (!modNine) continue;
    const modEleven=solve(equations,records.length,11,11);
    if (!modEleven) continue;
    const coefficients=modNine.map((value,i) => mod(55*value+45*modEleven[i],order));
    return replay(records,coefficients,targetCoefficient,keepReference);
  }
  return null;
}

// The returned divisor generates the local ideal of possible target
// coefficients. A divisor equal to the modulus denotes the zero ideal.
export function localIdeals(records, keepReference) {
  const candidates = [
    {modulus: 9, prime: 3, divisors: [1,3]},
    {modulus: 11, prime: 11, divisors: [1]},
  ];
  return candidates.map(({modulus, prime, divisors}) =>
    divisors.find(value => solve(equationsFor(records,value,keepReference),records.length,modulus,prime))
    ?? modulus);
}
