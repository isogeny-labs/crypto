//! Native prime-block audit. No external dependencies.
use std::collections::BTreeMap;
use std::cmp::Ordering;
type Z = u128;

fn prime(p: usize) -> bool {
    p>=2 && (2..=p.isqrt()).all(|d| p%d!=0)
}

// Tiny positive integers of variable length for exact powers and thresholds.
// Input factors fit in a word. Base 10^9 digits, least significant first.
fn power_product(factors: &[(Z,usize)]) -> Vec<Z> {
    const BASE: Z = 1_000_000_000;
    let mut digits = vec![1];
    for &(x,k) in factors {
        if x==0 && k>0 { return vec![0]; }
        for _ in 0..k {
            let mut carry = 0;
            for d in &mut digits {
                let v = *d*x+carry;
                *d=v%BASE;
                carry=v/BASE;
            }
            while carry>0 {
                digits.push(carry%BASE);
                carry/=BASE;
            }
        }
    }
    digits.reverse();
    digits
}

fn compare(a: &[(Z,usize)], b: &[(Z,usize)]) -> Ordering {
    let x=power_product(a);
    let y=power_product(b);
    x.len().cmp(&y.len()).then(x.cmp(&y))
}

fn length(r: usize, num: usize, den: usize) -> usize {
    (2..).find(|&d| compare(&[(d as Z,den)],&[(r as Z,num)]).is_gt()).unwrap()-1
}

fn histogram(l: usize, k: usize) -> BTreeMap<usize,Z> {
    let mut h=BTreeMap::from([(1,1)]);
    for _ in 0..k {
        let mut next=BTreeMap::new();
        for (x,count) in h {
            for d in 1..=l { *next.entry(x*d).or_default()+=count; }
        }
        h=next;
    }
    assert_eq!(h.values().sum::<Z>(),(l as Z).pow(k as u32));
    h
}

// Independent route: extend equal-product ratios in the residue group,
// with no integer histogram, discrete logarithm or polynomial transform.
fn ratio_count(p: usize, l: usize, k: usize) -> Z {
    let mut steps=BTreeMap::new();
    for a in 1..=l {
        let inv=(1..p).find(|&i| a*i%p==1).unwrap();
        for b in 1..=l { *steps.entry(b*inv%p).or_insert(0u128)+=1; }
    }
    let mut h=vec![0;p];
    h[1]=1;
    for _ in 0..k {
        let mut next=vec![0;p];
        for (x,&v) in h.iter().enumerate() {
            if v>0 {
                for (&d,&count) in &steps { next[x*d%p]+=v*count; }
            }
        }
        h=next;
    }
    assert_eq!(h.iter().sum::<Z>(),(l as Z).pow(2*k as u32));
    h[1]
}

fn moment(p: usize, l: usize, k: usize, h: &BTreeMap<usize,Z>) -> (Z,Z) {
    assert!(prime(p) && p>l);
    let mut counts=vec![0;p];
    for (&n,&x) in h { counts[n%p]+=x; }
    assert_eq!(counts[0],0);
    let collision: Z=counts.iter().map(|v| v*v).sum();
    assert_eq!(collision,ratio_count(p,l,k));
    let q=(p-1) as Z;
    let x=(l as Z).pow(k as u32);
    let a=q*collision-x*x;
    let var: Z=counts[1..].iter().map(|v| (q*v).abs_diff(x).pow(2)).sum();
    assert_eq!(q*a,var);
    // Complete additive energy by the Ramanujan kernel at prime p.
    // Each congruent pair contributes p-1 and every other pair -1.
    let additive=q*collision-(x*x-collision);
    assert_eq!(p as Z*a+x*x,q*additive);
    assert!(a<=additive);
    (a,additive)
}

fn block(r: usize, num: usize, den: usize, k: usize) {
    let l=length(r,num,den);
    let h=histogram(l,k);
    let x=(l as Z).pow(k as u32);
    let energy: Z=h.values().map(|d| d*d).sum();
    let z=r as Z;
    let budget=(4*z*z+13*x)*energy;
    let mut data=Vec::new();
    let mut additive=0;
    let mut analytic=0;
    for p in (r..2*r).filter(|&p| prime(p)) {
        let (a,b)=moment(p,l,k,&h);
        additive+=b;
        data.push((a,p));
        if compare(&[(a,12),(z,11)],&[(budget,12)]).is_gt() { analytic+=1; }
    }
    let total: Z=data.iter().map(|v| v.0).sum();
    let n=data.len() as Z;
    assert!(total<=additive && additive<=budget);
    assert!(!compare(&[(analytic,12)],&[(z,11)]).is_gt());
    let diagnostic=data.iter().filter(|v| v.0*n>2*total).count();
    assert!(2*diagnostic<=data.len());
    let (peak,p)=*data.iter().max().unwrap();
    // A sample with n copies of the largest-moment order and one of
    // every other prime puts n/(2n-1) on that singleton. A point mass
    // puts all of its weight there. The uniform prime law puts 1/n.
    assert!(n>2 && n*n>2*n-1 && n*peak>=total);
    println!("R={r} k={k} L={l} primes={n} E={energy} total={total} additive={additive} budget={budget} analytic={analytic} twice={diagnostic} largest={p}:{peak} repeat={n}/{}",2*n-1);
}

// The geometric panel's frequencies depend only on the prime order and
// length. Recheck its L6 eighth moments at the original two horizons.
fn panel() {
    for (p,second,prior) in [(149,3,[10104,88011]),(397,4,[27464,1556480]),
                             (881,5,[61344,9072015])] {
        let mut values=Vec::new();
        for l in [2,second] {
            let a=moment(p,l,4,&histogram(l,4)).0;
            values.push(a);
        }
        assert_eq!(values,prior);
        let r=1usize<<p.ilog2();
        let mut pair=Vec::new();
        for (num,den,k) in [(5,18,7),(101,400,8)] {
            let l=length(r,num,den);
            pair.push(moment(p,l,k,&histogram(l,k)).0);
        }
        println!("panel order={p} L6={values:?} block_moments={pair:?}");
    }
}

// Synthetic coefficient boxes only. A candidate integer triple need
// not be a Weil polynomial or be realized by a smooth quartic.
fn boxes() {
    let mut all=BTreeMap::new();
    for p in [5i64,7,11] {
        let (a,b,c)=((36*p).isqrt(),15*p,(400*p.pow(3)).isqrt());
        let mut counts=BTreeMap::new();
        for i in -a..=a {
            for j in -b..=b {
                let center=p.pow(3)+1+(p*p+1)*i+(p+1)*j;
                for h in -c..=c {
                    let r=center+h;
                    if r>=p.pow(3) && r<2*p.pow(3) {
                        *counts.entry(r).or_insert(0i64)+=1;
                    }
                }
            }
        }
        // For fixed r, at most the product of the integer interval sizes.
        let bound=(1+2*((p+1)*b+c)/(p*p+1))*(1+2*c/(p+1));
        let mut peak=0;
        let mut primes=0;
        for (&r,&n) in &counts {
            if !prime(r as usize) { continue; }
            let mut predicted=0;
            for i in -a..=a {
                let t=r-p.pow(3)-1-(p*p+1)*i;
                for j in -b..=b { predicted+=i64::from((t-(p+1)*j).abs()<=c); }
            }
            assert_eq!(predicted,n);
            assert!(n<=bound);
            peak=peak.max(n);
            primes+=1;
            *all.entry(r).or_insert(0i64)+=n;
        }
        assert!(peak>1);
        println!("box p={p} prime_values={primes} max_multiplicity={peak} bound={bound}");
    }
    assert!(!all.is_empty());
}

// Supplemental positive control for the diagnostic threshold. These
// coefficients are an arithmetic progression, not a lag-product sequence.
fn concentrated() {
    let mut rows=Vec::new();
    let mut additive=0;
    for p in (64..128).filter(|&p| prime(p)) {
        let mut counts=vec![0u128;p];
        for j in 0..128 { counts[(1+67*j)%p]+=1; }
        let units: Z=counts[1..].iter().sum();
        let a=(p-1) as Z*counts[1..].iter().map(|x| x*x).sum::<Z>()-units*units;
        let b=p as Z*counts.iter().map(|x| x*x).sum::<Z>()-128*128;
        let principal=(p as Z*counts[0]).abs_diff(128);
        assert_eq!(p as Z*a+principal.pow(2),(p-1) as Z*b);
        additive+=b;
        rows.push((p,a));
    }
    let total: Z=rows.iter().map(|v| v.1).sum();
    let hits: Vec<_>=rows.iter().filter(|v| v.1*rows.len() as Z>2*total).map(|v| v.0).collect();
    assert_eq!(hits,[67]);
    assert!(total<=additive && additive<=(4*64*64+13*(1+67*127))*128);
    println!("progression total={total} additive={additive} twice_mean_hits={hits:?}");
}

// Twice k times the residual, on a grid covering the rational powers.
fn powers() {
    const D:i128=33600;
    for d in [2,3,5,12,18,21,72,84,400,840,4800] {
        assert_eq!((3*D)%d,0);
    }
    let unit=3*D;
    let saving=unit/12;
    let cost=|w:i128,a:i128,k:i128| {
        k*(3*w-4*unit/3+a)+(2*unit).max(k*w)-unit+saving-a
    }; // 2*k*unit*F
    for (w,a,k,den) in [(5*unit/18,2*unit/5,7,840),(101*unit/400,unit/2,8,4800)] {
        assert_eq!(cost(w,a,k)*den,-2*k*unit);
        for j in 1..=4096 { assert!(cost(w,a,j)*k>=cost(w,a,k)*j); }
    }
    assert_eq!(cost(unit/4,43*unit/84,8),0);
    assert_eq!(cost(5*unit/18,29*unit/72,7),0);
    for k in 1..=4096 {
        for w in [unit/4,5*unit/18] {
            for a in [0,unit] {
                let candidate=if k<=7 {7} else {8};
                assert!(cost(w,a,k)*candidate>=cost(w,a,candidate)*k);
            }
        }
    }
    println!("saving=1/12 residuals=-1/840,-1/4800 cap=29/72 gap=43/84");
}

fn main() {
    powers();
    for r in [64,128,256,512,1024,2048] {
        block(r,5,18,7);
        block(r,101,400,8);
    }
    panel();
    boxes();
    concentrated();
}
