//! Tiny deterministic incidence certificates. Arithmetic is over the stated
//! prime field except for extension counts and the rank test modulo r.
type I = i64;
type Point = (I, I);

#[derive(Clone, Copy, Debug)]
struct Curve { p: I, a: I, b: I, c: I }

fn inv(x: I, p: I) -> I {
    (1..p).find(|i| x*i % p == 1).unwrap()
}

fn trim(f: &mut Vec<I>, p: I) {
    for x in f.iter_mut() { *x = x.rem_euclid(p); }
    while f.last() == Some(&0) { f.pop(); }
}

fn coprime(mut a: Vec<I>, mut b: Vec<I>, p: I) -> bool {
    trim(&mut a,p);
    trim(&mut b,p);
    while !b.is_empty() {
        let k = inv(*b.last().unwrap(),p);
        while a.len() >= b.len() {
            let n = a.len() - b.len();
            let s = a.last().unwrap()*k % p;
            for i in 0..b.len() { a[n+i] -= s*b[i]; }
            trim(&mut a,p);
        }
        std::mem::swap(&mut a,&mut b);
    }
    a.len() == 1
}

fn prime(n: I) -> bool {
    n > 1 && (2..).take_while(|d| d*d <= n).all(|d| n%d != 0)
}

// Polynomial basis, little-endian digit encoding. Degrees at most three.
struct Field { p: I, d: usize, q: I, modulus: Vec<I> }

impl Field {
    fn new(p: I, d: usize) -> Field {
        let q = p.pow(d as u32);
        let mut f = Field { p,d,q,modulus:vec![] };
        if d == 1 { f.modulus = vec![0]; return f; }
        for i in 1..q {
            let m = f.digits(i);
            if (0..p).all(|x| m.iter().rev().fold(1,|s,a| (s*x+a)%p) != 0) {
                f.modulus = m;
                return f;
            }
        }
        unreachable!()
    }

    fn digits(&self, mut x: I) -> Vec<I> {
        (0..self.d).map(|_| { let v = x%self.p; x /= self.p; v }).collect()
    }

    fn encode(&self, v: &[I]) -> I {
        v.iter().rev().fold(0,|s,a| s*self.p+a.rem_euclid(self.p))
    }

    fn add(&self, x: I, y: I) -> I {
        let mut v = self.digits(x);
        for (a,b) in v.iter_mut().zip(self.digits(y)) { *a += b; }
        self.encode(&v)
    }

    fn mul(&self, x: I, y: I) -> I {
        let (a,b) = (self.digits(x),self.digits(y));
        let mut v = [0;5];
        for i in 0..self.d {
            for j in 0..self.d { v[i+j] += a[i]*b[j]; }
        }
        for i in (self.d..2*self.d-1).rev() {
            for j in 0..self.d { v[i-self.d+j] -= v[i]*self.modulus[j]; }
        }
        self.encode(&v[..self.d])
    }

    fn count(&self, c: Curve) -> I {
        let mut left = vec![0;self.q as usize];
        for y in 0..self.q {
            left[self.add(self.mul(self.mul(y,y),y),y) as usize] += 1;
        }
        let mut n = 1;
        for x in 0..self.q {
            let xx = self.mul(x,x);
            let rhs = self.add(self.mul(xx,self.add(xx,c.a)),self.add(self.mul(x,c.b),c.c));
            n += left[rhs as usize];
        }
        n
    }
}

fn order([n,m,l]: [I;3], p: I) -> I {
    let (s,t,u) = (1+p-n,1+p*p-m,1+p*p*p-l);
    let (e2,e3) = ((s*s-t)/2,(s*s*s-3*s*t+2*u)/6);
    let r = 1-s+e2-e3+p*e2-p*p*s+p*p*p;
    assert_eq!((m-n)%2,0);
    assert_eq!((l-n)%3,0);
    let effective = n*(n+1)*(n+2)/6+n*(m-n)/2+(l-n)/3;
    assert_eq!(r,effective-p*n);
    r
}

// Coefficient of t^n in the specified low-degree function.
fn jet(c: Curve, x: &[I;9], y: &[I;9], n: usize) -> ([I;6],I) {
    let (mut xx,mut xy,mut yy,mut yyy,mut xxxx) = (0,0,0,0,0);
    for i in 0..=n {
        xx += x[i]*x[n-i];
        xy += x[i]*y[n-i];
        yy += y[i]*y[n-i];
        for j in 0..=n-i {
            yyy += y[i]*y[j]*y[n-i-j];
            for k in 0..=n-i-j { xxxx += x[i]*x[j]*x[k]*x[n-i-j-k]; }
        }
    }
    let one = I::from(n==0);
    ([one,x[n],y[n],xx,xy,yy],
     (yyy+y[n]-xxxx-c.a*xx-c.b*x[n]-one*c.c).rem_euclid(c.p))
}

impl Curve {
    fn smooth(self) -> bool {
        let f = [self.c,self.b,self.a,0,1];
        let mut g = vec![4,0,0,0,0,0,0,0,0];
        for i in 0..5 {
            for j in 0..5 { g[i+j] += 27*f[i]*f[j]; }
        }
        coprime(g,vec![self.b,2*self.a,0,4],self.p)
    }

    fn points(self) -> Vec<Point> {
        let mut v = Vec::new();
        for x in 0..self.p {
            for y in 0..self.p {
                if (y.pow(3)+y-x.pow(4)-self.a*x*x-self.b*x-self.c)%self.p == 0 {
                    v.push((x,y));
                }
            }
        }
        v
    }

    fn local(self, (a,b): Point) -> Vec<[I;6]> {
        let mut x = [0;9];
        let mut y = [0;9];
        x[0] = a;
        y[0] = b;
        let dy = (3*b*b+1)%self.p;
        let dx = (-4*a.pow(3)-2*self.a*a-self.b).rem_euclid(self.p);
        if dy != 0 { x[1] = 1; } else { y[1] = 1; }
        let mut rows = Vec::new();
        for n in 0..8 {
            if n != 0 {
                let err = jet(self,&x,&y,n).1;
                if dy != 0 { y[n] = (-err*inv(dy,self.p)).rem_euclid(self.p); }
                else { x[n] = (-err*inv(dx,self.p)).rem_euclid(self.p); }
            }
            let (v,res) = jet(self,&x,&y,n);
            assert_eq!(res,0);
            rows.push(v);
        }
        rows
    }
}

// Reduced row echelon form with the pivot columns returned in order.
fn reduce(a: &mut [Vec<I>], cols: usize, p: I) -> Vec<usize> {
    let mut pivots = Vec::new();
    for col in 0..cols {
        let k = pivots.len();
        let Some(i) = (k..a.len()).find(|&i| a[i][col] != 0) else { continue };
        a.swap(k,i);
        let scale = inv(a[k][col],p);
        for j in col..cols { a[k][j] = a[k][j]*scale%p; }
        for i in 0..a.len() {
            if i == k { continue; }
            let v = a[i][col];
            for j in col..cols { a[i][j] = (a[i][j]-v*a[k][j]).rem_euclid(p); }
        }
        pivots.push(col);
    }
    pivots
}

fn divisors(jets: &[Vec<[I;6]>], p: I) -> Vec<Vec<I>> {
    fn visit(jets: &[Vec<[I;6]>], p: I, a: &mut Vec<I>, i: usize, d: usize,
             rows: &mut Vec<Vec<I>>) {
        if i < a.len() {
            for v in 0..=8-d {
                a[i] = v as I;
                visit(jets,p,a,i+1,d+v,rows);
            }
            return;
        }
        let poles = [0,3,4,6,7,8];
        if d==0 || !poles.contains(&d) { return; }
        let n = poles.iter().filter(|&&x| x<=d).count();
        let mut mat: Vec<_> = a.iter().zip(jets).flat_map(|(&k,j)| {
            j[..k as usize].iter().map(|v| v[..n].iter().map(|x| x%p).collect())
        }).collect();
        if reduce(&mut mat,n,p).len() < n { rows.push(a.clone()); }
    }
    let mut rows = Vec::new();
    visit(jets,p,&mut vec![0;jets.len()],0,0,&mut rows);
    rows
}

fn labels(rows: &[Vec<I>], n: usize, r: I) -> Option<Vec<usize>> {
    let mut mat = rows.to_vec();
    let cols = reduce(&mut mat,n,r);
    assert!(cols.len() < n);
    if cols.len()+1 != n { return None; }
    let free = (0..n).find(|i| !cols.contains(i)).unwrap();
    let mut v = vec![1;n];
    for (i,&j) in cols.iter().enumerate() { v[j] = (-mat[i][free]).rem_euclid(r); }
    let scale = inv(v[0],r);
    for x in &mut v { *x = *x*scale % r; }
    assert!(rows.iter().all(|a| a.iter().zip(&v).map(|(x,y)| x*y).sum::<I>()%r == 0));
    Some(std::iter::once(0).chain(v.into_iter().map(|x| x as usize)).collect())
}

pub struct Fixture {
    pub p: usize,
    pub r: usize,
    pub labels: Vec<usize>,
    pub weights: Vec<u128>,
}

// Independent line restrictions. Synthetic division counts repeated roots.
fn roots(mut f: Vec<I>, p: I) -> Vec<I> {
    let mut out = Vec::new();
    for x in 0..p {
        while f.len()>1 {
            let mut q = f.clone();
            for i in (1..q.len()).rev() { q[i-1] = (q[i-1]+x*q[i]).rem_euclid(p); }
            if q[0] != 0 { break; }
            f = q[1..].to_vec();
            out.push(x);
        }
    }
    out
}

fn line_check(c: Curve, pts: &[Point], v: &[usize], r: usize) -> Option<Vec<u128>> {
    use std::collections::BTreeMap;
    let index = |pt| pts.iter().position(|&x| x==pt).unwrap()+1;
    let mut lines = vec![vec![0;4]];
    for a in 0..c.p {
        let rhs = a.pow(4)+c.a*a*a+c.b*a+c.c;
        let mut line = vec![0];
        for y in roots(vec![-rhs,1,0,1],c.p) { line.push(index((a,y))); }
        lines.push(line);
        for b in 0..c.p {
            let f = vec![b.pow(3)+b-c.c,3*a*b*b+a-c.b,3*a*a*b-c.a,a.pow(3),-1];
            lines.push(roots(f,c.p).iter().map(|&x| index((x,(a*x+b)%c.p))).collect());
        }
    }
    let mut omitted = BTreeMap::new();
    for l in lines {
        if l.len()<4 { continue; }
        assert_eq!(l.len(),4);
        if l.iter().map(|&i| v[i]).sum::<usize>()%r != 0 { return None; }
        for i in 0..4 {
            let mut tri = l.clone();
            let j = tri.remove(i);
            tri.sort_unstable();
            if omitted.insert(tri,j).is_some_and(|old| old!=j) { return None; }
        }
    }
    let mut by_class = BTreeMap::new();
    let mut weights = vec![0u128;r];
    let (mut special,mut zero_special,mut ordinary) = (0,0,0);
    for i in 0..v.len() {
        for j in 0..v.len() {
            for k in 0..v.len() {
                let h = (v[i]+v[j]+v[k])%r;
                let mut tri = vec![i,j,k];
                tri.sort_unstable();
                let id = if let Some(&q) = omitted.get(&tri) {
                    if (h+v[q])%r != 0 { return None; }
                    special += 1;
                    zero_special += usize::from(h==0);
                    vec![q]
                } else {
                    if v.contains(&((r-h)%r)) { return None; }
                    ordinary += 1;
                    tri
                };
                if by_class.insert(h,id.clone()).is_some_and(|old| old!=id) { return None; }
                weights[h] += 1;
            }
        }
    }
    assert_eq!(weights[0],zero_special as u128);
    weights[0] = 0;
    println!("ordered special={special} rejected={zero_special} ordinary={ordinary} accepted={} support={}",
             weights.iter().sum::<u128>(),weights.iter().filter(|&&x| x!=0).count());
    Some(weights)
}

fn choose(p: I) -> Option<Fixture> {
    let fields = [1,2,3].map(|d| Field::new(p,d));
    let mut skip = [0;4];
    for a in 0..p {
        for b in 0..p {
            for c in 0..p {
                let curve = Curve {p,a,b,c};
                if !curve.smooth() { skip[0]+=1; continue; }
                let points = curve.points();
                if points.len()<5 { skip[1]+=1; continue; }
                let counts = fields.each_ref().map(|f| f.count(curve));
                assert_eq!(counts[0] as usize,points.len()+1);
                let r = order(counts,p);
                if !prime(r) { skip[2]+=1; continue; }
                let jets: Vec<_> = points.iter().map(|&pt| curve.local(pt)).collect();
                let rows = divisors(&jets,p);
                let Some(v) = labels(&rows,points.len(),r) else { skip[3]+=1; continue; };
                let r = r as usize;
                println!("{curve:?} skipped={skip:?} extension_moduli={:?}",
                         fields.each_ref().map(|f| &f.modulus));
                println!("counts={counts:?} r={r} affine={points:?}");
                println!("rows={} rank={} labels={v:?}",rows.len(),points.len()-1);
                let mut bad = v.clone();
                bad[1] = 0;
                assert!(line_check(curve,&points,&bad,r).is_none());
                let weights = line_check(curve,&points,&v,r).unwrap();
                return Some(Fixture { p:p as usize,r,labels:v,weights });
            }
        }
    }
    None
}

pub fn panel() -> Vec<Fixture> {
    // -4/27 is the singular value of the squared right side at x=0.
    assert!(!(Curve {p:7,a:0,b:0,c:2}).smooth());
    let out: Vec<_> = [5,7,11,13,17,19,23].into_iter().filter_map(choose).take(3).collect();
    assert_eq!(out.len(),3);
    out
}
