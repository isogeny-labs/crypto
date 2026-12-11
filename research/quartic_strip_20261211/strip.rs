//! Frozen L10 arithmetic census. All decision boundaries are integral.
type I = i64;

fn prime(n: I) -> bool {
    n >= 2 && (2..=n.isqrt()).all(|d| n % d != 0)
}
fn gcd(mut a: I, mut b: I) -> I {
    while b != 0 { (a,b) = (b,a%b); }
    a
}
fn phi(n: I) -> I {
    (1..=n).filter(|&v| gcd(v,n)==1).count() as I
}
// Check the divisor sum exactly after scaling by phi(n).
fn factor(n: I) -> f64 {
    let tot = phi(n);
    assert_eq!(phi(4*n), 4*tot);
    let mut scaled = 0;
    for d in 1..=n {
        if n%d!=0 || (2..=d.isqrt()).any(|k| d%(k*k)==0) { continue; }
        let t = phi(d);
        assert_eq!(tot%t, 0);
        scaled += tot/t;
    }
    assert_eq!(scaled,n);
    n as f64 / tot as f64
}
fn nearest(p: I, delta: I) -> I {
    let a = p*p+1;
    2*(delta-p*(p+1)/2+a-1).div_euclid(2*a)
}
fn allowed(p: I, a: I) -> bool { a>0 && a%2==0 && 64*a*a<=p }
fn matches_strip(p: I, x: I, y: I) -> bool {
    (x+y)%(4*(p+1))==0 && 16*(x-y).pow(2)<=p.pow(3)
}
fn ordinary(p: I, c: I) -> bool { c%p!=0 }

struct Sieve { lo: I, flags: Vec<bool> }
impl Sieve {
    fn new(lo: I, hi: I) -> Self {
        let top = hi.isqrt() as usize;
        assert!(lo>top as I && hi>=lo);
        let mut flags = vec![true;(hi-lo+1) as usize];
        let mut small = vec![true;top+1];
        for d in 2..=top {
            if !small[d] { continue; }
            for k in (d*d..=top).step_by(d) { small[k]=false; }
            let first = (-lo).rem_euclid(d as I) as usize;
            for k in (first..flags.len()).step_by(d) { flags[k]=false; }
        }
        Self { lo,flags }
    }
    fn has(&self, n: I) -> bool { self.flags[(n-self.lo) as usize] }
}

#[derive(Default,Clone,Copy,Debug,PartialEq)]
struct Bounds { low: I, high: I, area: I, err: I }

// Maintain the prime counts by -y mod q for a monotone moving interval.
struct Window { start: usize, end: usize, hist: Vec<I> }
impl Window {
    fn new(q: I) -> Self { Self { start:0, end:0, hist:vec![0;q as usize] } }
    fn shift(&mut self, ys: &[I], left: I, right: I) {
        let q = self.hist.len() as I;
        while self.end<ys.len() && ys[self.end]<=right {
            self.hist[(-ys[self.end]).rem_euclid(q) as usize]+=1;
            self.end+=1;
        }
        while self.start<self.end && ys[self.start]<left {
            self.hist[(-ys[self.start]).rem_euclid(q) as usize]-=1;
            self.start+=1;
        }
    }
}

fn rectangles(xs:&[I], ys:&[I], start:I, bins:I, h:I, q:I, m:I) -> Bounds {
    assert!(h>=m);
    let mut inner = Window::new(q);
    let mut outer = Window::new(q);
    let mut b = Bounds::default();
    let mut i = 0;
    let d = h-1;
    for bin in 0..bins {
        let base = start+bin*h;
        for j in 0..m {
            let l = base+j*h/m;
            let r = base+(j+1)*h/m-1;
            inner.shift(ys,r-d,l+d);
            outer.shift(ys,l-d,r+d);
            let w = r-l+1;
            let area = w*(2*d+1);
            let e = w*(w-1);
            assert_eq!(area-e,w*(l+d-(r-d)+1));
            assert_eq!(area+e,w*(r+d-(l-d)+1));
            b.area+=area;
            b.err+=e;
            while i<xs.len() && xs[i]<=r {
                assert!(xs[i]>=l);
                let u = xs[i].rem_euclid(q) as usize;
                b.low+=inner.hist[u];
                b.high+=outer.hist[u];
                i+=1;
            }
        }
    }
    assert_eq!(b.area,bins*h*(2*h-1));
    assert!(b.err<=bins*h*((h-1)/m));
    b
}

fn controls() {
    let p = 521;
    let mid = p*(p+1)/2;
    for a in [-2,0,2,4] {
        let tie = mid+(a+1)*(p*p+1);
        assert_eq!(nearest(p,tie),a);
        assert_eq!(nearest(p,tie+1),a+2);
    }
    assert!(!allowed(p,0) && allowed(p,2) && !allowed(p,4));
    assert!(matches_strip(p,1,-1));
    assert!(!matches_strip(p,1,1));
    assert!(!matches_strip(p,2001,-2001));
    assert!(matches_strip(p,p,-p) && !ordinary(p,p));
    // A full toy grid with negative coordinates and both outer endpoints.
    let (h,q,start) = (17,8,-23);
    let xs:Vec<I> = (start..start+2*h).collect();
    let ys:Vec<I> = (start-h..=start+3*h).collect();
    for m in [1,4,16,17] {
        let mut inside = 0;
        let mut outside = 0;
        let mut exact = 0;
        for &x in &xs {
            let base = start+(x-start)/h*h;
            let j = (0..m).find(|j| x<base+(j+1)*h/m).unwrap();
            for &y in &ys {
                if (x+y)%q!=0 { continue; }
                let mut hits = 0;
                let mut size = 0;
                for z in base+j*h/m..base+(j+1)*h/m {
                    hits+=I::from((y-z).abs()<h);
                    size+=1;
                }
                inside+=I::from(hits==size);
                outside+=I::from(hits>0);
                exact+=I::from((y-x).abs()<h);
            }
        }
        let b = rectangles(&xs,&ys,start,2,h,q,m);
        assert_eq!((b.low,b.high),(inside,outside));
        assert!(inside<=exact && exact<=outside);
        if m==h { assert_eq!(inside,outside); }
    }
    println!("controls=ok");
}

fn field(p:I, prior:Option<(I,I)>) {
    assert!(prime(p));
    let n = (p as i128).pow(5);
    let left = 1+((n-1).isqrt()/32) as I;
    let right = ((9*n).isqrt()/32) as I;
    let sq = |x:I| (32*x as i128).pow(2);
    assert!(sq(left-1)<n && n<=sq(left) && sq(right)<=9*n && 9*n<sq(right+1));
    let (base,step,mid) = (p.pow(3)+1,p*p+1,p*(p+1)/2);
    let cap = p.pow(3).isqrt()/8;
    let (h,q) = (2*cap+1,4*(p+1));
    assert!(64*cap*cap<=p.pow(3) && 64*(cap+1).pow(2)>p.pow(3));
    let mut width = 0;
    let mut bins = 0;
    let mut regions = [0_i64;4];
    let (mut outside,mut bad,mut bad_tail,mut bad_same) = (0,0,0,0);
    let mut tables = [Bounds::default();3];
    for a in (2..=p.isqrt()/8).step_by(2) {
        let start = (left-1-a*step).max(mid-step+1);
        let end = (right-1-a*step).min(mid+step);
        if end<start { continue; }
        assert!(allowed(p,a));
        let (up,down) = (base+a*step,base-a*step);
        let count = (end-start+1)/h;
        bins+=count;
        width+=end-start+1;
        let plus = Sieve::new(up+start,up+end);
        let minus = Sieve::new(down+start-2*cap,down+end+2*cap);
        let xs:Vec<I> = (start..=end).filter(|x| plus.has(up+x)).collect();
        let ys:Vec<I> = (start-2*cap..=end+2*cap).filter(|y| minus.has(down+y)).collect();
        for (i,m) in [1,4,16].into_iter().enumerate() {
            let b = rectangles(&xs,&ys,start,count,h,q,m);
            tables[i].low+=b.low;
            tables[i].high+=b.high;
            tables[i].area+=b.area;
            tables[i].err+=b.err;
        }
        let mut first = Vec::new();
        for &x in &xs {
            assert_eq!(nearest(p,up+x-base),a);
            let j0 = -(cap-x).div_euclid(2*(p+1));
            let j1 = (x+cap).div_euclid(2*(p+1));
            for j in j0..=j1 {
                let b = 2*j;
                let c = x-b*(p+1);
                assert!(8*b>= -5*p && 8*b<=13*p && c%2!=0 && c.abs()<=cap);
                let y = b*(p+1)-c;
                if minus.has(down+y) { first.push((x,y)); }
            }
        }
        // Independent direction, including pairs that fail ordinarity.
        let mut second = Vec::with_capacity(first.len());
        for &y in &ys {
            let lo = (y-2*cap).max(start);
            let hi = (y+2*cap).min(end);
            for x in (lo+(-lo-y).rem_euclid(q)..=hi).step_by(q as usize) {
                if !plus.has(up+x) { continue; }
                assert!(matches_strip(p,x,y));
                let b = (x+y)/(2*(p+1));
                let c = (x-y)/2;
                assert!(b%2==0 && c%2!=0 && -5*p<=8*b && 8*b<=13*p);
                assert_eq!((up+x)+(down+y),2*base+2*b*(p+1));
                assert_eq!((up+x)-(down+y),2*a*step+2*c);
                second.push((x,y));
            }
        }
        second.sort_unstable();
        assert!(first==second && first.windows(2).all(|w| w[0]<w[1]));
        for &(x,y) in first.iter().step_by(200003).chain(first.last()) {
            assert!(prime(up+x) && prime(down+y));
        }
        for (x,y) in first {
            let i = (x-start)/h;
            let j = (y-start).div_euclid(h);
            let region = if i>=count { 0 } else if i==j { 1 }
                else if j>=0 && j<count { 2 } else { 3 };
            if !ordinary(p,(x-y)/2) {
                bad+=1;
                bad_tail+=I::from(region==0);
                bad_same+=I::from(region==1);
            } else {
                regions[region]+=1;
                outside+=I::from(y<start || y>end);
            }
        }
    }
    let width_check = (left..=right).filter(|v| allowed(p,nearest(p,v-1))).count() as I;
    assert_eq!(width,width_check);
    let [tail,same,cross,edge] = regions;
    let full = regions.iter().sum::<I>();
    if let Some(old) = prior { assert_eq!((full,same),old); }
    let target = full+bad-tail-bad_tail;
    assert_eq!(tables[0].low,same+bad_same);
    assert!(outside<=edge+tail);
    println!("p={p} width={} kept={width} bins={bins} tail_width={}",right-left+1,width-h*bins);
    println!("  raw={} bad={bad} full={full} tail={tail} same={same} cross={cross} edge={edge} outside={outside}",full+bad);
    println!("  complete_raw={target} bad_tail={bad_tail} bad_same={bad_same}");
    let mut prev = (0,I::MAX);
    for (b,m) in tables.iter().zip([1,4,16]) {
        assert!(prev.0<=b.low && b.low<=target && target<=b.high && b.high<=prev.1);
        prev = (b.low,b.high);
        println!("  m={m} low={} high={} area={} error={}",b.low,b.high,b.area,b.err);
    }
    let local = factor(p+1);
    let main = p.pow(3) as f64/(1152.0*(p as f64).ln().powi(2));
    println!("  local={}/{} expected={:.3} full_ratio={:.6} same_ratio={:.6} no_local_ratio={:.6}",
        p+1,phi(p+1),main*local,full as f64/(main*local),2.0*same as f64/(main*local),full as f64/main);
}

fn main() {
    controls();
    field(257,Some((2,0)));
    field(521,Some((4359,2127)));
    field(1153,Some((42374,21094)));
    field(2039,None);
    field(4099,Some((2213413,1105072)));
    field(8191,None);
}
