import assert from 'node:assert/strict';

export const p = 101;
export const mod = (n, q = p) => (n % q + q) % q;

function inverse(n) {
  const value = mod(n);
  assert.notEqual(value, 0);
  let result = 1;
  for (let e = p - 2, power = value; e; e >>= 1, power = mod(power * power)) {
    if (e & 1) result = mod(result * power);
  }
  return result;
}

function trim(coefficients) {
  while (coefficients.at(-1) === 0) coefficients.pop();
  return coefficients;
}

function add(a, b) {
  return trim(Array.from({length: Math.max(a.length, b.length)},
    (_, i) => mod((a[i] ?? 0) + (b[i] ?? 0))));
}

const scale = (a, n) => trim(a.map(value => mod(value * n)));
const sub = (a, b) => add(a, scale(b, -1));

function product(a, b) {
  if (!a.length || !b.length) return [];
  const coefficients = Array(a.length + b.length - 1).fill(0);
  for (const [i, x] of a.entries()) {
    for (const [j, y] of b.entries()) coefficients[i + j] += x * y;
  }
  return trim(coefficients.map(value => mod(value)));
}

function power(a, n) {
  let result = [1];
  for (let i = 0; i < n; i++) result = product(result, a);
  return result;
}

function divide(a, b) {
  const leading = inverse(b.at(-1));
  const quotient = Array(Math.max(0, a.length - b.length + 1)).fill(0);
  let remainder = a.slice();
  while (remainder.length >= b.length) {
    const degree = remainder.length - b.length;
    quotient[degree] = mod(remainder.at(-1) * leading);
    remainder = sub(remainder, [...Array(degree).fill(0), ...scale(b, quotient[degree])]);
  }
  return [trim(quotient), remainder];
}

const rem = (a, b) => divide(a, b)[1];
const evaluate = (a, x) => a.reduceRight((value, c) => mod(value * x + c), 0);

function gcd(a, b) {
  while (b.length) [a, b] = [b, rem(a, b)];
  return scale(a, inverse(a.at(-1)));
}

function extension(f) {
  const reduce = a => rem(a, f);
  const multiply = (a, b) => reduce(product(a, b));
  const fieldPower = (a, n) => {
    let result = [1];
    for (; n; n >>= 1, a = multiply(a, a)) {
      if (n & 1) result = multiply(result, a);
    }
    return result;
  };
  const fieldInverse = a => {
    assert(a.length > 0, 'zero residue denominator');
    return fieldPower(a, p ** (f.length - 1) - 2);
  };
  return {reduce, multiply, fieldPower, fieldInverse};
}

function rref(rows, width) {
  const matrix = rows.map(row => row.slice());
  const pivots = [];
  for (let col = 0; col < width; col++) {
    const rank = pivots.length;
    const pivot = matrix.findIndex((row, i) => i >= rank && row[col]);
    if (pivot < 0) continue;
    [matrix[rank], matrix[pivot]] = [matrix[pivot], matrix[rank]];
    const factor = inverse(matrix[rank][col]);
    matrix[rank] = matrix[rank].map(value => mod(value * factor));
    for (const [i, row] of matrix.entries()) {
      if (i === rank || row[col] === 0) continue;
      matrix[i] = row.map((value, j) => mod(value - row[col] * matrix[rank][j]));
    }
    pivots.push(col);
  }
  return {matrix, pivots};
}

const X = [0, 1];
const fixed = [46, 79, 1];
const fixedW = rem([3, 0, 1], fixed);
const curve = [1, 98, 0, 1];

function pointRow(x,w) {
  return [x*x, x*w, w*w, x, w, 1].map(n => mod(n));
}

function fit(points) {
  const monomials = [product(X,X), product(X,fixedW), product(fixedW,fixedW), X, fixedW, [1]]
    .map(term => rem(term, fixed));
  const conditions = [monomials.map(term => term[0] ?? 0), monomials.map(term => term[1] ?? 0),
                      pointRow(0,1), ...points.map(([x,w]) => pointRow(x,w))];
  const {matrix, pivots} = rref(conditions, 6);
  if (pivots.length !== 5) return null;
  const free = [0,1,2,3,4,5].find(col => !pivots.includes(col));
  const coefficients = Array(6).fill(0);
  coefficients[free] = 1;
  pivots.forEach((col, i) => { coefficients[col] = mod(-matrix[i][free]); });
  const leading = inverse(coefficients.find(Boolean));
  return coefficients.map(n => mod(n * leading));
}

// Coordinates in the basis 1, theta, ..., theta^(degree-1).
function coordinates(theta, values, f) {
  const degree = f.length - 1;
  const basis = Array.from({length: degree}, (_, i) => rem(power(theta, i), f));
  const columns = Array.from({length: degree}, (_, i) =>
    [...basis, ...values].map(term => term[i] ?? 0));
  const {matrix, pivots} = rref(columns, degree);
  assert.equal(pivots.length, degree, 'primitive coordinate');
  return values.map((_, i) => trim(matrix.map(row => row[degree + i])));
}

function minimal(theta, f) {
  const degree = f.length - 1;
  const [lower] = coordinates(theta, [rem(power(theta, degree), f)], f);
  const coefficients = Array.from({length: degree}, (_, i) => mod(-(lower[i] ?? 0)));
  return [...coefficients, 1];
}

const fixedSlope = (() => {
  const {multiply, fieldInverse} = extension(fixed);
  const theta = multiply(sub(fixedW,[1]), fieldInverse(X));
  return minimal(theta, fixed);
})();

function residualFactors(poly) {
  let residual = poly;
  const factors = [];
  for (let root = 0; root < p; root++) {
    if (evaluate(residual, root) !== 0) continue;
    const factor = [mod(-root),1];
    factors.push(factor);
    const [quotient, rest] = divide(residual, factor);
    assert.equal(rest.length, 0);
    residual = quotient;
  }
  if (residual.length > 1) factors.push(scale(residual, inverse(residual.at(-1))));
  return factors;
}

function recoverPlace(f, numX, numW, den) {
  const {reduce, multiply, fieldInverse} = extension(f);
  const reciprocal = fieldInverse(reduce(den));
  const x = multiply(numX, reciprocal);
  const w = multiply(numW, reciprocal);
  assert.deepEqual(reduce(sub(power(w,4),add(sub(power(x,3),scale(x,3)),[1]))), []);
  // Degrees 2 and 3 are prime. A nonconstant coordinate generates the field.
  const useX = f.length === 2 || x.length > 1;
  const theta = useX ? x : w;
  const other = useX ? w : x;
  const [expression] = coordinates(theta, [other], f);
  const key = JSON.stringify([useX ? 'x' : 'w', minimal(theta,f), expression]);
  return {factor: f, x, w, key};
}

const rationalKey = (x,w) => JSON.stringify(['x',[mod(-x),1],trim([w])]);
const fixedKey = JSON.stringify(['x',fixed,fixedW]);

export function collect(offset = 0) {
  assert.equal(residualFactors(fixed).length, 1);
  const points = [];
  for (let x=1; x<p && points.length<offset+32; x++) {
    for (let w=0; w<p && points.length<offset+32; w++) {
      if (mod(w**4 - x**3 + 3*x - 1) === 0) points.push([x,w]);
    }
  }
  const anchors = points.slice(offset,offset+32);
  assert.equal(anchors.length,32);
  const records = [];
  const stats = {pairs: 0, nonunique: 0, singular: 0, chart: 0, repeated: 0, duplicate: 0, admitted: 0};
  const seen = new Set();

  for (let i=0; i<anchors.length; i++) {
    for (let j=i+1; j<anchors.length; j++) {
      stats.pairs++;
      const u=anchors[i], v=anchors[j];
      const conic=fit([u,v]);
      if (!conic) { stats.nonunique++; continue; }
      const [a,b,c,d,e,f]=conic;
      const determinant=8*a*c*f+2*b*d*e-2*(a*e*e+c*d*d+f*b*b);
      if (mod(determinant) === 0) { stats.singular++; continue; }
      const gradientX=mod(b+d), gradientW=mod(2*c+e);
      if (gradientW === 0) { stats.chart++; continue; }
      const den=trim([a,b,c]);
      const linear=trim([gradientX,gradientW]);
      const numX=scale(linear,-1);
      const numW=sub(den,product(linear,X));
      const restriction=sub(power(numW,4),
        add(sub(product(power(numX,3),den),scale(product(numX,power(den,3)),3)),power(den,4)));
      if (restriction.length !== 9 || gcd(restriction,den).length !== 1) {
        stats.chart++; continue;
      }
      const derivative=trim(restriction.slice(1).map((n,k) => mod(n*(k+1))));
      if (gcd(restriction,derivative).length !== 1) { stats.repeated++; continue; }
      const known=[fixedSlope,[mod(gradientX*inverse(gradientW)),1],
        ...[u,v].map(([x,w]) => [mod((1-w)*inverse(x)),1])];
      const [residual, remainder]=divide(restriction,known.reduce(product));
      assert.deepEqual(remainder,[]);
      assert.equal(residual.length,4);
      const factors=[...known,...residualFactors(residual)];
      assert.deepEqual(scale(factors.reduce(product),restriction.at(-1)),restriction);
      for (const factor of factors) {
        if (factor.length>2) {
          // An irreducible quadratic or cubic over this field has no rational root.
          assert.equal(factor.length<=4 && residualFactors(factor).length===1,true);
        }
      }
      const places=factors.map(factor => recoverPlace(factor,numX,numW,den));
      for (const {factor,x,w} of places) {
        const value=[
          scale(product(x,x),a), scale(product(x,w),b), scale(product(w,w),c),
          scale(x,d), scale(w,e), [f],
        ].reduce(add,[]);
        assert.deepEqual(rem(value,factor),[],'conic incidence');
      }
      assert.equal(new Set(places.map(place => place.key)).size,places.length);
      assert.deepEqual(places.slice(0,4).map(s => s.key),
        [fixedKey,rationalKey(0,1),rationalKey(...u),rationalKey(...v)]);
      if (seen.has(conic.join(','))) { stats.duplicate++; continue; }
      seen.add(conic.join(','));
      records.push({id: i + '-' + j, conic, places});
      stats.admitted++;
    }
  }
  assert.equal(stats.pairs,Object.entries(stats)
    .filter(([name]) => name !== 'pairs')
    .reduce((sum,[,count]) => sum+count,0));
  return {stats, records};
}

export function ellipticArithmetic(f) {
  const {multiply, fieldPower, fieldInverse} = extension(f);
  function plus(left, right) {
    if (!left || !right) return left ?? right;
    const [x,y]=left, [u,v]=right;
    const difference=sub(u,x);
    let numerator, denominator;
    if (difference.length) {
      numerator=sub(v,y);
      denominator=difference;
    } else {
      if (!add(y,v).length) return null;
      assert.deepEqual(y,v);
      numerator=sub(scale(multiply(x,x),3),[3]);
      denominator=scale(y,2);
    }
    const slope=multiply(numerator,fieldInverse(denominator));
    const resultX=sub(sub(multiply(slope,slope),x),u);
    return [resultX,sub(multiply(slope,sub(x,resultX)),y)];
  }
  return {plus, multiply, fieldPower};
}

export function trace(place) {
  const {plus, multiply, fieldPower}=ellipticArithmetic(place.factor);
  const imageY=multiply(place.w,place.w);
  let projected=[place.x,imageY], sum=null;
  for (let i=1; i<place.factor.length; i++) {
    sum=plus(sum,projected);
    projected=projected.map(coordinate => fieldPower(coordinate,p));
  }
  if (!sum) return null;
  assert(sum.every(coordinate => coordinate.length<=1));
  return sum.map(coordinate => coordinate[0] ?? 0);
}
