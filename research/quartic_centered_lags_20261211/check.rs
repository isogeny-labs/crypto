//! L5 standalone finite identities. No external crates or data.
mod powers;
type Z = i128;

// L4 fixture inputs, nonzero C energy, and the two recorded numerator pairs.
// Per row of scores the order is [uniform, point].
struct Case {
    r: usize,
    b: usize,
    labels: &'static [usize],
    energy: Z,
    scores: [[u64; 2]; 2],
}

const PANEL: [Case; 3] = [
    Case { r: 149, b: 2, labels: &[0,1,99,146,88,64],
           energy: 181124, scores: [[11246,17272],[16212,25005]] },
    Case { r: 397, b: 2, labels: &[0,1,293,62,10,377,76,361,18,244],
           energy: 3001574, scores: [[75450,202559],[143304,379079]] },
    Case { r: 881, b: 3, labels: &[0,1,589,112,550,397,752,613],
           energy: 1204242, scores: [[67774,51541],[155138,104521]] },
];

fn squares(x: &[Z]) -> Z { x.iter().map(|z| z*z).sum() }

fn build(c: &Case) -> (Vec<Z>,Vec<u64>) {
    let (r,p) = (c.r,c.labels);
    let mut weights = vec![0;r];
    for &a in p {
        for &b in p {
            for &d in p { weights[(a+b+d)%r] += 1; }
        }
    }
    assert_eq!(weights[0],7);
    weights[0] = 0;
    let accepted_special: u64 = p.iter().map(|&v| weights[(r-v)%r]).sum();
    assert_eq!(accepted_special,match r {149=>26,397=>118,881=>34,_=>unreachable!()});
    // Fix the distinguished label, allow a base and any third point.
    // Even parity of the number of minus signs gives the frozen patterns.
    let mut counts = vec![0;r];
    for &z in &p[c.b..] {
        let mut set = vec![false;r];
        for &a in &p[..c.b] {
            for &x in p {
                for i in [-1,1] {
                    for j in [-1,1] {
                        let y: Z = i*z as Z + j*a as Z + i*j*x as Z;
                        set[y.rem_euclid(r as Z) as usize] = true;
                    }
                }
            }
        }
        for h in 1..r {
            counts[h] += (0..r).filter(|&i| set[i] && set[(i+h)%r]).count() as Z;
        }
    }
    assert_eq!(squares(&counts[1..]),c.energy);
    (counts,weights)
}

fn prime(n: usize) -> bool {
    n>1 && (2..=n.isqrt()).all(|d| n%d!=0)
}

// Find all powers of a generator of the requested order by enumeration.
fn cycle(p: usize, order: usize) -> Vec<usize> {
    assert!(prime(p));
    for g in 2..p {
        let mut v = vec![1];
        let mut x = g;
        while x != 1 && v.len()<order {
            v.push(x);
            x = x*g%p;
        }
        if x==1 && v.len()==order { return v; }
    }
    unreachable!()
}

fn dot_shift(x: &[Z], shift: usize) -> Z {
    (0..x.len()).map(|i| x[i]*x[(i+shift)%x.len()]).sum()
}

fn apply(x: &[Z], shifts: &[usize]) -> Vec<Z> {
    (0..x.len()).map(|i| shifts.iter().map(|s| x[(i+s)%x.len()]).sum()).collect()
}

// A second route: evaluate both transforms at all roots in a splitting
// prime field. Positive exponents for the transform require negative
// exponents for the forward-shift eigenvalue.
fn transform(x: &[Z], y: &[Z], shifts: &[usize]) -> usize {
    let q = x.len();
    let p = (2..).map(|i| i*q+1).find(|&p| prime(p)).unwrap();
    let root = cycle(p,q);
    for k in 0..q {
        let mut a = 0;
        let mut b = 0;
        for j in 0..q {
            a += x[j]*root[j*k%q] as Z;
            b += y[j]*root[j*k%q] as Z;
        }
        let eig: Z = shifts.iter().map(|&s| root[(q-s)*k%q] as Z).sum();
        assert_eq!((b-eig*a).rem_euclid(p as Z),0);
        if k==0 { assert_eq!((a,b),(0,0)); }
        if k%2==1 { assert_eq!(a.rem_euclid(p as Z),0); }
    }
    p
}

// Integer enclosure of each complex squared eigenvalue. Reflect the
// angle into [0,pi] before evaluating the degree-26 cosine polynomial.
const UNIT: Z = 100_000_000_000_000;
fn cos_fixed(n: usize, q: usize) -> Z {
    let x = 628_318_530_717_958*n.min(q-n) as Z / q as Z;
    let (mut term,mut total) = (UNIT,UNIT);
    for k in 1..=13 {
        term = -(term*x/UNIT)*x/UNIT/(2*k*(2*k-1));
        total += term;
    }
    total
}

fn spectrum(x: &[Z], y: &[Z], shifts: &[usize]) {
    let q = x.len();
    let l = shifts.len() as Z;
    assert_eq!(apply(x,shifts),y);
    let a: Vec<_> = (0..q).map(|s| dot_shift(x,s)).collect();
    for s in 0..q {
        let mut value = 0;
        for &i in shifts {
            for &j in shifts { value += a[(q+s+j-i)%q]; }
        }
        assert_eq!(value,dot_shift(y,s));
    }
    let p = transform(x,y,shifts);
    let cos: Vec<_> = (0..q).map(|j| cos_fixed(j,q)).collect();
    let mut best = 0;
    let mut even = 0;
    let mut trace = 0;
    let err = l*l*(UNIT/1_000_000_000);
    for k in 0..q {
        let mut v = 0;
        for &i in shifts {
            for &j in shifts { v += cos[(q+i-j)*k%q]; }
        }
        assert!(v>=-err && v<=l*l*UNIT+err);
        trace += v;
        if k==0 { assert_eq!(v,l*l*UNIT); continue; }
        best = best.max(v);
        if k%2==0 { even = even.max(v); }
    }
    assert!((trace-q as Z*l*UNIT).abs()<=q as Z*err);
    assert!(squares(y)*UNIT<=squares(x)*(even+err));
    let aligned = (2..q).step_by(2).find(|k| shifts.iter().all(|s| k*s%q==0));
    if aligned.is_some() { assert_eq!(even,l*l*UNIT); }
    else { assert!(even+err<l*l*UNIT); }
    let mut spike = vec![-1;q];
    spike[0] += q as Z;
    assert_eq!(squares(&apply(&spike,shifts)),q as Z*l*(q as Z-l));
    assert_eq!(apply(&vec![1;q],shifts),vec![l;q]);
    println!("  split={p} C2={} H2={} max2={best} even2={even} radius={err} aligned={aligned:?}",squares(x),squares(y));
}

// Exhaust every pair. The point-law weights stay attached to the input
// coordinate even when a multiplier permutes the lag arguments.
fn menu(h: &[Z], weights: &[u64], score: u64, point_law: bool) {
    let r = h.len();
    let q = (r-1) as Z;
    let single: Z = h.iter().sum();
    let variance = q*squares(h)-single*single;
    let active: Vec<_> = (1..r).filter(|&g| weights[g]>0).collect();
    let data: Vec<Vec<_>> = (1..r).map(|u| {
        active.iter().map(|&g| u64::try_from(h[u*g%r]).unwrap()*weights[g]).collect()
    }).collect();
    let mut peak = 0;
    let mut winner = (0,0);
    for i in 0..data.len() {
        for j in i+1..data.len() {
            let value: u64 = data[i].iter().zip(&data[j]).map(|(&a,&b)| a.max(b)).sum();
            if value>peak { peak=value; winner=(i+1,j+1); }
        }
    }
    assert_eq!(peak,score);
    let mass: u64 = weights.iter().sum();
    let all = *h.iter().max().unwrap();
    assert!((1..r).all(|g| (1..r).map(|u| h[u*g%r]).max()==Some(all)));
    if !point_law {
        assert_eq!(mass as Z,q);
        assert!((peak as Z-single).pow(2)<=variance);
        assert!((q*all-single).pow(2)<=(q-1)*variance);
        assert!((1..r).all(|g| h[g]==h[r-g]));
    } else {
        let unweighted: Z = (1..r).map(|g| h[g*winner.0%r].max(h[g*winner.1%r])).sum();
        assert!(peak as Z<=unweighted*(*weights.iter().max().unwrap() as Z));
    }
    println!("  point={point_law} pair={winner:?} mean={peak}/{mass} all={all}");
}

fn panel(c: &Case) {
    let (r,q) = (c.r,c.r-1);
    let (counts,weights) = build(c);
    let mut uniform = vec![1;r];
    uniform[0] = 0;
    let g = cycle(r,q);
    let sum: Z = counts.iter().sum();
    let x: Vec<_> = g.iter().map(|&t| q as Z*counts[t]-sum).collect();
    for (i,w) in [3,1+r.isqrt().isqrt()].into_iter().enumerate() {
        let l = w-1;
        let shifts: Vec<_> = (1..=l).map(|d| g.iter().position(|&t| t==d).unwrap()).collect();
        let h: Vec<Z> = (0..r).map(|t| (1..=l).map(|d| counts[t*d%r]).sum()).collect();
        let y: Vec<_> = g.iter().map(|&t| q as Z*h[t]-l as Z*sum).collect();
        println!("r={r} W={w} primitive={} shifts={shifts:?}",g[1]);
        spectrum(&x,&y,&shifts);
        menu(&h,&uniform,c.scores[i][0],false);
        menu(&h,&weights,c.scores[i][1],true);
    }
}

fn main() {
    powers::check();
    // Even nonprincipal character modulo 17, with 2 a square.
    let chi: Vec<Z> = (1..17).map(|a| if (1..17).any(|x| x*x%17==a) {1} else {-1}).collect();
    assert_eq!(chi.iter().sum::<Z>(),0);
    for g in 1..17 {
        assert_eq!(chi[g-1],chi[16-g]);
        assert_eq!(chi[g-1]+chi[2*g%17-1],2*chi[g-1]);
    }
    println!("aligned r=17 L=2 eigenvalue=2");
    for c in &PANEL { panel(c); }
}
