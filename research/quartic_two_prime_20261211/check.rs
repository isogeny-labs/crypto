//! L9 exact two-prime and marginal distribution checks.
mod curves;
type Z = i128;
type I = i64;

fn value(p: Z, a: Z, b: Z, c: Z) -> Z { p.pow(3)+1+(p*p+1)*a+(p+1)*b+c }
fn phi9(a: Z, b: Z, c: Z) -> bool { a%2==0 && b%2==0 && c%2!=0 }
fn prime(n: Z) -> bool { n>1 && (2..=n.isqrt()).all(|d| n%d!=0) }
fn ceil(n: I, d: I) -> I { -(-n).div_euclid(d) }
fn gcd(mut a:I,mut b:I)->I {
    while b!=0 { (a,b)=(b,a%b); }
    a
}

struct Sieve { lo: I, flags: Vec<bool> }

impl Sieve {
    fn new(lo: I, hi: I) -> Self {
        let mut flags=vec![true;(hi-lo+1) as usize];
        let top=hi.isqrt() as usize;
        let mut base=vec![true;top+1];
        assert!(lo>top as I);
        for d in 2..=top {
            if !base[d] { continue; }
            for j in (d*d..=top).step_by(d) { base[j]=false; }
            let first=(-lo).rem_euclid(d as I) as usize;
            for j in (first..flags.len()).step_by(d) { flags[j]=false; }
        }
        Self {lo,flags}
    }
    fn has(&self, n:I) -> bool { self.flags[(n-self.lo) as usize] }
}

#[derive(Default)]
struct Bins {
    bins: I, cells: I, left: I, right: I, ll: I, rr: I,
    overlap: I, pairs: I,
}

impl Bins {
    fn add(&mut self, f:&[I], g:&[I], units:I) {
        self.bins+=1;
        self.cells+=units;
        for (&u,&v) in f.iter().zip(g) {
            self.left+=u;
            self.right+=v;
            self.ll+=u*u;
            self.rr+=v*v;
            self.overlap+=u.min(v);
            self.pairs+=u*v;
        }
    }
    fn report(&self, bad:I) {
        let n=self.cells as Z;
        if n==0 { println!("  bins=0"); return; }
        let (l,r)=(self.left as Z,self.right as Z);
        let s=n*self.ll as Z-l*l;
        let t=n*self.rr as Z-r*r;
        let variance=(l*r-(s*t).isqrt()).max(0);
        let by_var=(variance+n-1)/n;
        let by_min=((self.overlap as Z).pow(2)+n-1)/n;
        assert!(by_var<=self.pairs as Z && by_min<=self.pairs as Z);
        let after=(by_var.max(by_min)-l.min(r)).max(0);
        assert!(after<=(self.pairs-bad) as Z && bad<=self.left.min(self.right));
        println!("  bins={} cells={n} L={l} M={r} LL={} MM={} overlap={}",self.bins,self.ll,self.rr,self.overlap);
        println!("  bin_pairs={} nonordinary={bad} retained={} var_lb={by_var} min_lb={by_min} marginal_lb={after}",self.pairs,self.pairs-bad);
    }
}

fn load(data:&[(I,I)], left:bool) -> (Vec<I>,usize) {
    let mut v:Vec<I>=data.iter().map(|&(a,b)| if left {a} else {b}).collect();
    v.sort_unstable();
    let mut counts=Vec::new();
    let mut i=0;
    while i<v.len() {
        let start=i;
        while i<v.len() && v[start]==v[i] { i+=1; }
        counts.push((i-start,v[start]));
    }
    counts.sort_unstable_by(|x,y| y.0.cmp(&x.0).then(x.1.cmp(&y.1)));
    let n=counts.len();
    let k=n.div_ceil(100);
    let s:usize=counts[..k].iter().map(|x|x.0).sum();
    let peak=counts.first().map_or(0,|x|x.0);
    assert!(s<=k*peak && s<=data.len());
    let sign=if left {"plus"} else {"minus"};
    println!("  {sign} distinct={n} peak={peak} top={k} load={s}");
    let mut top:Vec<I>=counts[..k].iter().map(|x|x.1).collect();
    top.sort_unstable();
    (top,s)
}

fn field(p:I, prior:I) {
    assert!(prime(p as Z));
    let base=p.pow(3)+1;
    let step=p*p+1;
    let q=4*(p+1);
    let cap=p.pow(3).isqrt()/8;
    let h=2*cap+1;
    let pow5=(p as Z).pow(5);
    let lo=base+((pow5-1).isqrt()/32) as I;
    let hi=base-1+((9*pow5).isqrt()/32) as I;
    let plus=Sieve::new(lo,hi);
    let units=(1..q).filter(|&i| gcd(i,q)==1).count() as I;
    let mut forward=Vec::new();
    let mut reverse=Vec::new();
    let mut one=0;
    let mut both_bad=0;
    let mut same=0;
    let mut same_bad=0;
    let mut bins=Bins::default();
    for a in (2..=p.isqrt()/8).step_by(2) {
        let up=base+a*step;
        let down=base-a*step;
        let mid=p*(p+1)/2;
        let start=(lo-up).max(mid-step+1);
        let end=(hi-up).min(mid+step);
        if start>end { continue; }
        let minus=Sieve::new(down+start-2*cap,down+end+2*cap);
        let full=(end-start+1)/h;
        assert!(down+end+2*cap<base-1 && q*p>h);
        // Start at the positive order. Intersect the two b intervals.
        for x in start..=end {
            if !plus.has(up+x) { continue; }
            let lower=ceil(x-cap,2*(p+1)).max(ceil(-5*p,16));
            let upper=(x+cap).div_euclid(2*(p+1)).min(13*p/16);
            for j in lower..=upper {
                let b=2*j;
                let c=x-b*(p+1);
                let y=x-2*c;
                let ordinary=c%p!=0;
                if ordinary { one+=1; }
                if !minus.has(down+y) { continue; }
                let ix=(x-start)/h;
                let shared=ix<full && (y-start).div_euclid(h)==ix;
                if !ordinary {
                    both_bad+=1;
                    same_bad+=I::from(shared);
                    continue;
                }
                same+=I::from(shared);
                forward.push((up+x,down+y));
            }
        }
        // Start at the other order. Match a congruence before recovering
        // the unique coefficients and checking the original inequalities.
        for y in start-2*cap..=end+2*cap {
            if !minus.has(down+y) { continue; }
            let left=start.max(y-2*cap);
            let right=end.min(y+2*cap);
            let first=left+(-y-left).rem_euclid(q);
            for x in (first..=right).step_by(q as usize) {
                if !plus.has(up+x) { continue; }
                let b=(x+y)/(2*(p+1));
                let c=(x-y)/2;
                if c%p==0 || 8*b< -5*p || 8*b>13*p { continue; }
                let n=2*(up+x-base)-p*(p+1);
                assert_eq!(a,2*(n+2*step-1).div_euclid(4*step));
                assert!(b%2==0 && c%2!=0 && 64*c*c<=p.pow(3));
                assert_eq!(up+x,value(p as Z,a as Z,b as Z,c as Z) as I);
                assert_eq!(down+y,value(p as Z,-(a as Z),b as Z,-(c as Z)) as I);
                reverse.push((up+x,down+y));
            }
        }
        // Independent marginal histograms. No use of either pair list.
        let mut f=vec![0;q as usize];
        let mut g=vec![0;q as usize];
        for bin in 0..full {
            f.fill(0);
            g.fill(0);
            let s=start+bin*h;
            for v in s..s+h {
                if plus.has(up+v) { f[((up+v)%q) as usize]+=1; }
                if minus.has(down+v) { g[(up-v).rem_euclid(q) as usize]+=1; }
            }
            bins.add(&f,&g,units);
        }
    }
    assert_eq!(one,prior);
    forward.sort_unstable();
    reverse.sort_unstable();
    assert!(forward==reverse);
    assert!(forward.windows(2).all(|w| w[0]!=w[1]));
    assert_eq!(same+same_bad,bins.pairs);
    println!("p={p} H={h} Q={q} one={one} both={} nonordinary={both_bad}",forward.len());
    if let Some(&(r,t))=forward.first() {
        let a=2*(2*(r-base)-p*(p+1)+2*step-1).div_euclid(4*step);
        let b=(r+t-2*base)/(2*(p+1));
        let c=(r-t)/2-a*step;
        for &(u,v) in forward.iter().step_by(100003).chain(forward.last()) {
            assert!(prime(u as Z) && prime(v as Z));
        }
        println!("  first=(a={a},b={b},c={c}) orders=({r},{t})");
    }
    let (u,left)=load(&forward,true);
    let (v,right)=load(&forward,false);
    let retained=forward.iter().filter(|(x,y)|u.binary_search(x).is_err() && v.binary_search(y).is_err()).count();
    assert!(retained+left+right>=forward.len());
    assert!(retained+left.max(right)<=forward.len());
    println!("  retained_after_both_top_sets={retained}");
    bins.report(same_bad);
}

fn controls() {
    let mut a=Bins::default();
    a.add(&[2,2,0,0],&[0,0,2,2],4);
    assert_eq!(a.pairs,0);
    a.report(0);
    let mut b=Bins::default();
    b.add(&[2,2,2,2],&[2,2,2,2],4);
    assert_eq!(b.pairs,16);
    b.report(0);
    for p in [257i64,521,1153,4099] {
        let q=4*(p+1);
        let center=2*(p.pow(3)+1);
        for u in 0..q {
            let v=(center-u).rem_euclid(q);
            assert_eq!(gcd(u,q)==1,gcd(v,q)==1);
            assert_eq!((center-v).rem_euclid(q),u);
        }
    }
    // Nonordinary single-prime control from L8.
    let (p,a,b,c)=(521,2,-284,-521);
    assert!(phi9(a,b,c) && prime(value(p,a,b,c)) && c%p==0);
    // Scaled by 12: two-order target, exception load, residual power.
    assert_eq!(4*12/3-(11+4),1);
    println!("controls=ok");
}

fn main() {
    controls();
    curves::panel();
    for (p,n) in [(257,12),(521,26497),(1153,448258),(4099,21548245)] { field(p,n); }
}
