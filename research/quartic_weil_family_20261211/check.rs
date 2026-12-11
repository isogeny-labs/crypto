//! Exact finite checks for the L8 construction. Standalone Rust.
mod curves;
type Z = i128;

fn prime(n: Z) -> bool {
    n>1 && (2..=n.isqrt()).all(|i| n%i!=0)
}

fn ceil(x: Z, d: Z) -> Z { -(-x).div_euclid(d) }

fn nearest_even(n: Z, d: Z) -> Z {
    2*(n+d-1).div_euclid(2*d)
}

fn value(p: Z, a: Z, b: Z, c: Z) -> Z {
    p.pow(3)+1+(p*p+1)*a+(p+1)*b+c
}

// Test h at -2 sqrt(p), -sqrt(p), sqrt(p), 2 sqrt(p) in conjugate
// pairs by comparing squares. No rounding at the interval boundaries.
fn real_box(p: Z, a: Z, b: Z, c: Z) -> bool {
    [1,2].into_iter().all(|s: Z| {
        let odd = s*((s*s-3)*p+b);
        let even = (s*s-2)*a*p+c;
        (if s==1 { odd<0 } else { odd>0 }) && odd*odd*p>even*even
    })
}

fn phi9(a: Z, b: Z, c: Z) -> bool {
    a%2==0 && b%2==0 && c%2!=0
}

fn binary_remainder(mut n: u32, d: u32) -> u32 {
    while n>=d || n.leading_zeros()==d.leading_zeros() {
        n^=d<<(d.leading_zeros()-n.leading_zeros());
    }
    n
}

fn controls() {
    let phi=(1<<6)|(1<<3)|1;
    // No monic polynomial of degree one to three divides Phi_9.
    for d in 2..16 { assert_ne!(binary_remainder(phi,d),0); }
    assert_eq!((1..=9).find(|i| binary_remainder(1<<i,phi)==1),Some(9));
    // No permutation of eight branch points has order divisible by nine.
    fn visit(n: usize, product: usize) {
        if n==0 { assert_ne!(product%9,0); return; }
        for i in 1..=n {
            // A 9-factor would require a cycle whose length is divisible
            // by 9. Use the lcm to avoid counting two disjoint 3-cycles.
            let mut k = product;
            while k%i!=0 { k+=product; }
            visit(n-i,k);
        }
    }
    visit(8,1);
    let p=521;
    let c=-p;
    let b=(-300..=800).find(|&b| phi9(2,b,c) && real_box(p,2,b,c)
        && prime(value(p,2,b,c))).unwrap();
    assert_eq!(c%p,0);
    println!("nonordinary p={p} a=2 b={b} c={c} r={}",value(p,2,b,c));
    assert!(phi9(0,0,1) && real_box(5,0,0,1) && prime(value(5,0,0,1)));
    assert!(!real_box(521,2,4*521,1));
    assert!(!phi9(2,1,1));
    assert_eq!(nearest_even(-3,1),-4);
    assert_eq!(nearest_even(5,1),4);
    println!("Phi9 binary_irreducible=true root_order=9 S8_excluded=true");
}

// For each p enumerate the entire interval by a segmented sieve.
fn orders(p: Z) -> (Z,Vec<bool>) {
    assert!(prime(p));
    let z=p.pow(5);
    let lo=p.pow(3)+(z-1).isqrt()/32+1;
    let hi=p.pow(3)+(9*z).isqrt()/32;
    assert!((32*(lo-p.pow(3))).pow(2)>=z);
    assert!((32*(lo-1-p.pow(3))).pow(2)<z);
    assert!((32*(hi-p.pow(3))).pow(2)<=9*z);
    assert!((32*(hi+1-p.pow(3))).pow(2)>9*z);
    let mut flags=vec![true;(hi-lo+1) as usize];
    let top=hi.isqrt() as usize;
    let mut small=vec![true;top+1];
    for d in 2..=top {
        if !small[d] { continue; }
        for j in (d*d..=top).step_by(d) { small[j]=false; }
        let start=(-lo).rem_euclid(d as Z) as usize;
        for i in (start..flags.len()).step_by(d) { flags[i]=false; }
    }
    (lo,flags)
}

// Count by intersecting the b interval with the c interval and
// subtracting a single residue class for nonordinary polynomials.
fn independent(p: Z, delta: Z, cap: Z) -> (Z,Z) {
    let step=2*(p+1);
    let lo=ceil(-5*p,16).max(ceil(delta-cap,step));
    let hi=(13*p/16).min((delta+cap).div_euclid(step));
    if lo>hi { return (0,0); }
    let residue=(delta*((p+1)/2)).rem_euclid(p);
    let bad=(hi-residue).div_euclid(p)-(lo-1-residue).div_euclid(p);
    assert!(bad<=1);
    (hi-lo+1-bad,bad)
}

fn audit(p: Z) {
    let (lo,flags)=orders(p);
    let hi=lo+flags.len() as Z-1;
    let cap=p.pow(3).isqrt()/8;
    let (mut primes,mut skipped,mut empty,mut bad,mut total)=(0,0,0,0,0);
    let (mut fewest,mut most)=(Z::MAX,0);
    let mut example=None;
    for (i,ok) in flags.into_iter().enumerate() {
        if !ok { continue; }
        let r=lo+i as Z;
        primes+=1;
        if primes==1 || primes%100003==0 { assert!(prime(r)); }
        let n=2*(r-p.pow(3)-1)-p*(p+1);
        let d=2*(p*p+1);
        let a=nearest_even(n,d);
        assert!(d*(a-1)<n && n<=d*(a+1));
        if a<=0 || 64*a*a>p { skipped+=1; continue; }
        let delta=r-value(p,a,0,0);
        let mid=delta.div_euclid(2*(p+1));
        let radius=cap/(2*(p+1))+2;
        let (mut count,mut reject)=(0,0);
        for j in mid-radius..=mid+radius {
            let b=2*j;
            let c=delta-(p+1)*b;
            if 8*b< -5*p || 8*b>13*p || c.abs()>cap { continue; }
            if c%p==0 { reject+=1; continue; }
            assert!(phi9(a,b,c) && real_box(p,a,b,c));
            assert_eq!(value(p,a,b,c),r);
            let twist=value(p,-a,b,-c);
            assert!(twist<p.pow(3) && twist>0);
            assert_eq!(twist+r,2*(p.pow(3)+1+b*(p+1)));
            // Direct sextic evaluation at t=2 agrees with t^3 h(t+p/t).
            let t: Z=2;
            let u=t*t+p;
            let lhs=t.pow(6)+a*t.pow(5)+b*t.pow(4)+c*t.pow(3)+p*b*t*t+p*p*a*t+p.pow(3);
            let rhs=u.pow(3)+a*t*u*u+(b-3*p)*t*t*u+(c-2*p*a)*t.pow(3);
            assert_eq!(lhs,rhs);
            if example.is_none() { example=Some((r,a,b,c,twist)); }
            count+=1;
        }
        assert_eq!((count,reject),independent(p,delta,cap));
        total+=count;
        bad+=reject;
        if count==0 { empty+=1; }
        fewest=fewest.min(count);
        most=most.max(count);
    }
    if p>=4096 { assert_eq!(skipped+empty,0); }
    if fewest==Z::MAX { fewest=0; }
    println!("p={p} range=[{lo},{hi}] primes={primes} skipped_a={skipped} empty={empty} nonordinary={bad} classes={total} min={fewest} max={most}");
    println!("  first (r,a,b,c,twist)={example:?}");
}

fn main() {
    controls();
    curves::panel();
    for p in [257,521,1153,4099] { audit(p); }
}
