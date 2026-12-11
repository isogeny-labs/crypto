//! Explicit certificates over three tiny fields using fixed irreducible
//! polynomials. Compare pairs directly, independently of the L4 histograms.
use super::{Z,phi9,prime,value};

struct Field {
    p: Z,
    n: usize,
    lower: [Z;3],
}

impl Field {
    fn digits(&self, mut x: Z) -> [Z;3] {
        let mut v=[0;3];
        for a in &mut v[..self.n] { *a=x%self.p; x/=self.p; }
        v
    }

    fn encode(&self, v: &[Z]) -> Z {
        v[..self.n].iter().rev().fold(0,|s,x| s*self.p+x.rem_euclid(self.p))
    }

    fn sum(&self, x: Z, y: Z) -> Z {
        let a=self.digits(x);
        let b=self.digits(y);
        self.encode(&[a[0]+b[0],a[1]+b[1],a[2]+b[2]])
    }

    fn mul(&self, x: Z, y: Z) -> Z {
        let (a,b)=(self.digits(x),self.digits(y));
        let mut out=[0;5];
        for i in 0..self.n {
            for j in 0..self.n { out[i+j]+=a[i]*b[j]; }
        }
        for i in (self.n..2*self.n-1).rev() {
            for j in 0..self.n { out[i-self.n+j]-=out[i]*self.lower[j]; }
        }
        self.encode(&out)
    }

    fn count(&self, [a,b,c]: [Z;3]) -> Z {
        // Monic polynomials of degrees 2 and 3 are irreducible iff root-free.
        if self.n>1 {
            for x in 0..self.p {
                assert_ne!(self.lower[..self.n].iter().rev().fold(1,|u,v| (u*x+v)%self.p),0);
            }
        }
        let q=self.p.pow(self.n as u32);
        let mut left=Vec::new();
        let mut right=Vec::new();
        for x in 0..q {
            let sq=self.mul(x,x);
            let cube=self.mul(sq,x);
            let f=self.sum(self.sum(self.mul(sq,sq),self.mul(a,sq)),self.sum(self.mul(b,x),c));
            let df=self.sum(self.sum(self.mul(4,cube),self.mul(2*a,x)),b);
            let disc=self.sum(self.mul(27%self.p,self.mul(f,f)),4);
            assert!(df!=0 || disc!=0);
            left.push(self.sum(cube,x));
            right.push(f);
        }
        1+right.iter().map(|v| left.iter().filter(|&u| u==v).count() as Z).sum::<Z>()
    }
}

pub fn panel() {
    for (p,coeffs,quad,cube,expected,r) in [
        (5,[1,1,4],[2,0,0],[1,1,0],[6,30,159],149),
        (7,[1,2,0],[1,0,0],[2,0,0],[10,38,331],397),
        (11,[0,2,8],[1,0,0],[4,1,0],[8,110,1331],881),
    ] {
        let mut n=[0;3];
        for (i,lower) in [[0;3],quad,cube].into_iter().enumerate() {
            n[i]=Field { p,n:i+1,lower }.count(coeffs);
        }
        assert_eq!(n,expected);
        let a=n[0]-1-p;
        let b=(a*a+n[1]-1-p*p)/2;
        let c=(n[2]-1-p.pow(3)-a.pow(3)+3*a*b)/3;
        assert_eq!(2*b,a*a+n[1]-1-p*p);
        assert_eq!(3*c,n[2]-1-p.pow(3)-a.pow(3)+3*a*b);
        let effective=n[0]*(n[0]+1)*(n[0]+2)/6+n[0]*(n[1]-n[0])/2+(n[2]-n[0])/3;
        assert_eq!(effective-p*n[0],r);
        assert!(prime(r) && r==value(p,a,b,c));
        let twist=value(p,-a,b,-c);
        assert_ne!(twist,r);
        assert!(prime(twist));
        let cert=phi9(a,b,c) && c%p!=0 && a!=0;
        assert_eq!(cert,p!=5);
        println!("quartic p={p} counts={n:?} (a,b,c)=({a},{b},{c}) order={r} twist={twist} twist_prime={} criterion={cert}",prime(twist));
    }
}
