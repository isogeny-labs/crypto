//! Rational checks independent of the floating-point size of the savings.
use std::ops::{Add,Sub,Mul,Div};
use std::cmp::Ordering;

#[derive(Clone,Copy,Debug,Eq,PartialEq)]
struct Q(i128,i128);

fn q(a: i128,b: i128) -> Q {
    assert!(b>0);
    let (mut u,mut v) = (a.abs(),b);
    while v>0 { (u,v)=(v,u%v); }
    Q(a/u,b/u)
}

impl PartialOrd for Q {
    fn partial_cmp(&self,r: &Q) -> Option<Ordering> {
        (self.0*r.1).partial_cmp(&(r.0*self.1))
    }
}
impl Add for Q {
    type Output=Self;
    fn add(self,y: Self) -> Self { q(self.0*y.1+self.1*y.0,self.1*y.1) }
}
impl Sub for Q {
    type Output=Self;
    fn sub(self,y: Self) -> Self { q(self.0*y.1-self.1*y.0,self.1*y.1) }
}
impl Mul for Q {
    type Output=Self;
    fn mul(self,y: Self) -> Self { q(self.0*y.0,self.1*y.1) }
}
impl Div for Q {
    type Output=Self;
    fn div(self,y: Self) -> Self { q(self.0*y.1,self.1*y.0) }
}

// Exponent directly from W sqrt(m) times the short-sum bound / r^(2/3).
fn cost(w: Q, alpha: Q, k: i128) -> Q {
    w+alpha/q(2,1)+w*q(k-1,k)+q(k+1,4*k*k)-q(2,3)
}

pub fn check() {
    let zero = q(0,1);
    let cap = q(5,18);
    let target = q(2,9)+q(1,700);
    let edge = q(145,648);
    let mut best = 1;
    for k in 2..=4096 {
        if cost(cap,target,k)<cost(cap,target,best) { best=k; }
    }
    assert_eq!(best,18);
    assert_eq!(cost(cap,target,best),q(-13,226800));
    assert_eq!(cost(cap,edge,best),zero);
    assert_eq!(edge-q(2,9),q(1,648));
    assert_eq!(q(1,2*best),q(1,18)/q(2,1));
    assert_eq!(q(1,2*best),q(1,70)*q(2*best-1,best));
    println!("target={}/{} k={best} residual=-13/226800 menu_log=1/18 work_log=1/70",target.0,target.1);

    // At a tie in x the two adjacent k must have exactly equal costs.
    // Test the original cost, without plugging in the completed square.
    for k in 2..=4096 {
        let w = q(1,4)+q(1,4*k)+q(1,4*(k+1));
        assert_eq!(cost(w,edge,k),cost(w,edge,k+1));
        assert!(cost(w,edge,k)<cost(w,edge,k-1));
        assert!(cost(w,edge,k)<cost(w,edge,k+2));
        assert!(cost(q(1,4),q(1,3),k)>zero);
    }
    for alpha in [q(1,4),q(3,10),q(8,25),q(33,100)] {
        let mut winner = 0;
        let mut w = q(1,3)-alpha/q(4,1);
        for k in 2..=4096 {
            let candidate = (q(2,3)-alpha/q(2,1)-q(k+1,4*k*k))/q(2*k-1,k);
            if candidate>w { w=candidate; winner=k; }
        }
        let x = w-q(1,4);
        assert!(winner>1 && w<cap && x>zero);
        assert_eq!(cost(w,alpha,winner),zero);
        assert!(x>=q(1,4*winner)+q(1,4*(winner+1)));
        assert!(x<=q(1,4*winner)+q(1,4*(winner-1)));
        assert_eq!(q(2*winner-1,winner)*q(1,4*winner-2),q(1,2*winner));
        println!("alpha={}/{} k={winner} w={}/{} log=1/{}",alpha.0,alpha.1,w.0,w.1,4*winner-2);
    }
}
