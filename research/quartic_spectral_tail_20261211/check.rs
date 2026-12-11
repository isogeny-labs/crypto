//! Finite L6 checks. All numerical assertions use signed 128-bit integers
//! unless a smaller type is explicitly selected. Compile with overflow checks.
mod exponents;
type Z = i128;
const U: Z = 100_000_000_000_000;

fn square_sum(x: &[Z]) -> Z { x.iter().map(|v| v*v).sum() }

fn cycle(r: usize) -> Vec<usize> {
    assert!((2..=r.isqrt()).all(|d| r%d!=0));
    for g in 2..r {
        let mut p = vec![1];
        let mut x = g;
        while x!=1 { p.push(x); x=x*g%r; }
        if p.len()==r-1 { return p; }
    }
    unreachable!()
}

// Reflected cosine enclosure. The radius in units of U is 100000.
fn cosine(i: usize, q: usize) -> Z {
    let a = 628_318_530_717_958*i.min(q-i) as Z/q as Z;
    let (mut t,mut v) = (U,U);
    for k in 1..=13 {
        t = -(t*a/U)*a/U/(2*k*(2*k-1));
        v += t;
    }
    v
}

fn convolve(a: &[Z], b: &[Z]) -> Vec<Z> {
    let mut out = vec![0;a.len()];
    for (i,&x) in a.iter().enumerate() {
        if x==0 { continue; }
        for (j,&y) in b.iter().enumerate() {
            if y!=0 { out[(i+j)%a.len()] += x*y; }
        }
    }
    out
}

struct Spectrum {
    cos: Vec<Z>,
    centers: Vec<Z>,
    error: Z,
    big: Vec<usize>,
    threshold_num: Z,
}

fn spectrum(g: &[usize], l: usize) -> (Spectrum,Vec<Z>) {
    let q = g.len();
    let shifts: Vec<_> = (1..=l).map(|x| g.iter().position(|&v| v==x).unwrap()).collect();
    let mut ratios = vec![0;q];
    for &i in &shifts {
        for &j in &shifts { ratios[(q+i-j)%q] += 1; }
    }
    let cos: Vec<_> = (0..q).map(|i| cosine(i,q)).collect();
    let mut centers = vec![0;q];
    let error = 100_000*(l*l) as Z;
    let threshold_num = 21*(l*l) as Z+5; // over 35
    let mut big = Vec::new();
    for (k,z) in centers.iter_mut().enumerate() {
        for (i,&v) in ratios.iter().enumerate() { *z += v*cos[k*i%q]; }
        if k==0 { assert_eq!(*z,U*(l*l) as Z); continue; }
        assert!(*z>=-error && *z<=U*(l*l) as Z+error);
        if 35*(*z-error)>threshold_num*U { big.push(k); }
        else { assert!(35*(*z+error)<threshold_num*U); }
    }
    assert!(big.iter().all(|&k| big.contains(&(q-k))));
    (Spectrum { cos,centers,error,big,threshold_num },ratios)
}

// Ordinary products as integers, their residue classes, and a separate
// cyclic convolution in the exponents of the ratio distribution.
fn moments(r: usize, l: usize, s: &Spectrum, ratios: &[Z]) -> Vec<Z> {
    let q = r-1;
    let mut integers = vec![0,1];
    let mut circular = vec![0;q];
    circular[0] = 1;
    let mut lower = vec![U;q];
    let mut upper = vec![U;q];
    let mut answer = Vec::new();
    let mut wraps = 0;
    for k in 1u32..=6 {
        let size = l.pow(k);
        let mut next = vec![0;size+1];
        for (n,&v) in integers.iter().enumerate() {
            for d in 1..=l { next[n*d] += v; }
        }
        integers = next;
        let mut residue = vec![0;r];
        for (n,&v) in integers.iter().enumerate() { residue[n%r] += v; }
        assert_eq!(residue[0],0);
        assert_eq!(residue.iter().sum::<Z>(),size as Z);
        let e = square_sum(&integers);
        let modular = square_sum(&residue);
        // Harmonic number <= 1 + floor(log2 L), by dyadic blocks.
        let bound = 4i128.pow(k-1)*size as Z*(1+l.ilog2() as Z).pow((k-1).pow(2));
        assert!(e<=bound && e<=modular && modular<=size.div_ceil(r) as Z*e);
        if size<r { assert_eq!(modular,e); }
        if modular>e { wraps += 1; }
        circular = convolve(&circular,ratios);
        assert_eq!(circular[0],modular);
        let a = q as Z*modular-(size as Z).pow(2);
        assert!(a>=0 && a<q as Z*modular);
        if r==17 && l==4 && k==4 {
            assert_eq!(q as Z*e-(size as Z).pow(2),0);
            assert_eq!(a,13152);
        }
        let variance: Z = residue[1..].iter().map(|&v| (q as Z*v-size as Z).pow(2)).sum();
        assert_eq!(q as Z*a,variance);
        // Direct complex eigenvalue powers with outward rounding.
        for j in 1..q {
            lower[j] = lower[j]*(s.centers[j]-s.error).max(0)/U;
            upper[j] = (upper[j]*(s.centers[j]+s.error)+U-1)/U;
        }
        assert!(lower[1..].iter().sum::<Z>()<=a*U);
        assert!(upper[1..].iter().sum::<Z>()>=a*U);
        let high_lo: Z = s.big.iter().map(|&j| (s.centers[j]-s.error).max(0)).sum();
        assert!(high_lo*s.threshold_num.pow(k-1)<=a*U*35i128.pow(k-1));
        if k==4 { println!("  k4 integer={e} modular={modular} principal={} A4={a}",size*size); }
        answer.push(a);
    }
    if r<=97 { assert!(wraps>0); }
    println!("  moments={answer:?} strict_wrap_cases={wraps}");
    answer
}

// Project centered output onto the large modes. The projector kernel
// is real by conjugate pairing. Enclose every coordinate to scale D.
fn split(s: &Spectrum, x: &[Z], y: &[Z]) {
    const D: Z = 100_000;
    let q = x.len();
    let energy = square_sum(x);
    assert_eq!(x.iter().sum::<Z>(),0);
    assert_eq!(y.iter().sum::<Z>(),0);
    let kernel: Vec<Z> = (0..q).map(|j| s.big.iter().map(|k| s.cos[j*k%q]).sum()).collect();
    let hi = convolve(y,&kernel);
    let mut max_hi = 0;
    let mut small_energy = 0;
    let radius = if s.big.is_empty() { 0 } else {
        1+(D*y.iter().map(|v| v.abs()).sum::<Z>()+999_999_999)/1_000_000_000
    };
    for (&v,&h) in y.iter().zip(&hi) {
        let est = h*D/(q as Z*U);
        max_hi = max_hi.max(est.abs()+radius);
        small_energy += ((v*D-est).abs()+radius).pow(2);
    }
    let high_lower: Z = s.big.iter().map(|&j| s.centers[j]-s.error).sum();
    // ||large||_infinity^2 <= mean(x^2) sum_large b, and
    // sum(small^2) <= threshold sum(x^2). Prove using interval endpoints.
    assert_eq!(U%(D*D),0);
    assert!(max_hi.pow(2)*q as Z*(U/(D*D))<=energy*high_lower);
    assert!(35*small_energy<=s.threshold_num*energy*D*D);
    println!("  modes={} high_peak_upper={max_hi} small_energy_upper={small_energy}",s.big.len());
}

struct Curve {
    labels: &'static [usize],
    base: usize,
    means: [[u64;2];2],
}

fn incidence(r: usize, c: &Curve) -> (Vec<Z>,Vec<u64>) {
    let p = c.labels;
    let mut seen = vec![vec![false;r];p.len()];
    let mut weights = vec![0;r];
    for i in 0..p.len() {
        for j in 0..p.len() {
            for k in 0..p.len() {
                let a = (p[i]+p[j]+p[k])%r;
                weights[a] += 1;
                if i.min(j).min(k)>=c.base { continue; }
                for z in [i,j,k] {
                    if z<c.base { continue; }
                    seen[z][a]=true;
                    for v in [i,j,k] { seen[z][(r+2*p[v]-a)%r]=true; }
                }
            }
        }
    }
    let mut out = vec![0;r];
    for row in &seen[c.base..] {
        for (i,&yes) in row.iter().enumerate() {
            if !yes { continue; }
            for (j,&ok) in row.iter().enumerate() {
                if ok && i!=j { out[(r+i-j)%r]+=1; }
            }
        }
    }
    assert_eq!(weights[0],7);
    weights[0]=0;
    let special: u64 = p.iter().map(|&x| weights[(r-x)%r]).sum();
    assert_eq!(special,match r {149=>26,397=>118,881=>34,_=>unreachable!()});
    (out,weights)
}

fn pair(h: &[Z], weights: &[u64]) -> u64 {
    let r = h.len();
    let active: Vec<_> = (1..r).filter(|&g| weights[g]>0).collect();
    let table: Vec<Vec<_>> = (1..r).map(|a| {
        active.iter().map(|&g| u64::try_from(h[a*g%r]).unwrap()*weights[g]).collect()
    }).collect();
    let mut peak = 0;
    for (i,v) in table.iter().enumerate() {
        for w in &table[i+1..] {
            let total: u64 = w.iter().zip(v).map(|(&x,&y)| x.max(y)).sum();
            peak = peak.max(total);
        }
    }
    peak
}

// For a uniform mean, delta is the numerator above the constant mode.
// Compare with the top m-1 sum and all six moment estimates.
fn bound(delta: Z, m: usize, energy: Z, s: &Spectrum, a: &[Z]) {
    let q = s.centers.len();
    let mut lower: Vec<_> = s.centers[1..].iter().map(|v| (v-s.error).max(0)).collect();
    lower.sort_unstable_by(|x,y| y.cmp(x));
    let top: Z = lower[..m-1].iter().sum();
    let num = delta*delta*q as Z;
    assert!(delta>=0 && num*U<=energy*top);
    let ratio_up = (64*num+energy-1)/energy;
    for k in 1u32..=6 {
        let rhs = 64i128.pow(k)*((m-1) as Z).pow(k-1)*a[k as usize-1];
        assert!(ratio_up.pow(k)<=rhs);
    }
}

fn run(r: usize, lengths: &[usize], curve: Option<Curve>) {
    let q = r-1;
    let g = cycle(r);
    let (c,weights) = match &curve {
        Some(panel) => incidence(r,panel),
        None => {
            let mut impulse = vec![0;r];
            impulse[1]=1;
            (impulse,vec![])
        }
    };
    let total: Z = c.iter().sum();
    let x: Vec<_> = g.iter().map(|&a| q as Z*c[a]-total).collect();
    for (i,&l) in lengths.iter().enumerate() {
        println!("r={r} L={l} primitive={}",g[1]);
        let (s,ratios) = spectrum(&g,l);
        let a = moments(r,l,&s,&ratios);
        let h: Vec<Z> = (0..r).map(|v| (1..=l).map(|d| c[d*v%r]).sum()).collect();
        let dc = total*l as Z;
        assert_eq!(h.iter().sum::<Z>(),dc);
        let y: Vec<_> = g.iter().map(|&t| q as Z*h[t]-dc).collect();
        split(&s,&x,&y);
        let mut uniform = vec![1;r];
        uniform[0]=0;
        let best = pair(&h,&uniform);
        let all = *h[1..].iter().max().unwrap();
        assert!((1..r).all(|z| (1..r).map(|u| h[u*z%r]).max()==Some(all)));
        bound(best as Z-dc,2,square_sum(&x),&s,&a);
        bound(all*q as Z-dc,q,square_sum(&x),&s,&a);
        if let Some(panel) = &curve {
            let point = pair(&h,&weights);
            assert_eq!([best,point],panel.means[i]);
            println!("  uniform={best}/{q} point={point}/{} full={all}",weights.iter().sum::<u64>());
        } else {
            assert_eq!(square_sum(&y),(q*l*(q-l)) as Z);
            println!("  impulse uniform={best}/{q} full={all}");
        }
    }
}

fn main() {
    exponents::verify();
    run(149,&[2,3],Some(Curve {labels:&[0,1,99,146,88,64],base:2,
        means:[[11246,17272],[16212,25005]]}));
    run(397,&[2,4],Some(Curve {labels:&[0,1,293,62,10,377,76,361,18,244],base:2,
        means:[[75450,202559],[143304,379079]]}));
    run(881,&[2,5],Some(Curve {labels:&[0,1,589,112,550,397,752,613],base:3,
        means:[[67774,51541],[155138,104521]]}));
    for (r,l) in [(17,4),(31,5),(97,8)] { run(r,&[l],None); }
    let g = cycle(17);
    let (s,_) = spectrum(&g,2);
    let chi: Vec<Z> = (0..16).map(|i| if i%2==0 {1} else {-1}).collect();
    let d = g.iter().position(|&v| v==2).unwrap();
    let lag = |x: &[Z]| (0..16).map(|j| x[j]+x[(j+d)%16]).collect::<Vec<_>>();
    assert_eq!(lag(&[1;16]),vec![2;16]);
    assert_eq!(lag(&chi),chi.iter().map(|v| 2*v).collect::<Vec<_>>());
    assert!(s.big.contains(&8));
    println!("aligned r=17 L=2 character=8 constant=2");
    split(&s,&chi,&lag(&chi));
}
