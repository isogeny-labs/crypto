//! Supplementary outward-rounded bound for the leading constant.
const UNIT: u128 = 1_000_000_000_000;
const N: usize = 1_000_000;

fn root(n: u128) -> u128 {
    let x = n*UNIT.pow(3)/4;
    let mut l = UNIT;
    let mut r = 2*UNIT;
    while r-l>1 {
        let mid = (l+r)/2;
        if mid.pow(3)<=x { l=mid; } else { r=mid; }
    }
    assert!(l.pow(3)<=x && x<(l+1).pow(3));
    l
}
fn main() {
    let mut prime = vec![true;N+1];
    let mut lo = UNIT;
    let mut hi = UNIT;
    let mut count = 0;
    for p in 2..=N {
        if !prime[p] { continue; }
        count+=1;
        if p<=N/p {
            for x in (p*p..=N).step_by(p) { prime[x]=false; }
        }
        let d = ((p-1) as u128).pow(2);
        lo+=lo/d;
        hi+=hi.div_ceil(d);
    }
    let n = N as u128;
    // Remaining log product <= 1/(N-1), exp(t) <= 1/(1-t).
    hi=(hi*(n-1)).div_ceil(n-2);
    let (a,b) = (root(5),root(7));
    // integral t^3 dt = (7 beta - 5 alpha)/16
    let den = 128*16*UNIT;
    let lower = 3*lo*(7*b-5*(a+1))/den;
    let upper = (3*hi*(7*(b+1)-5*a)).div_ceil(den);
    assert!(0<lower && lower<upper && upper-lower<100_000);
    println!("scale={UNIT} limit={N} primes={count}");
    println!("product=[{lo},{hi}] leading=[{lower},{upper}]");
}
