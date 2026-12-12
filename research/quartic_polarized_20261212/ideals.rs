// Rows are basis vectors in (1,w,w^2,pi,w*pi,w^2*pi), divided by n.
pub type Z=i128;
pub type Row=[Z;6];
pub type Mat=[Row;6];
pub fn dot(a:&Row,b:&Row)->Z {(0..6).map(|i|a[i]*b[i]).sum()}
pub fn identity()->Mat {std::array::from_fn(|i|std::array::from_fn(|j|Z::from(i==j)))}
pub fn inverse(x:Z,m:Z)->Z {
    let (mut a,mut b,mut u,mut v)=(x.rem_euclid(m),m,1,0);
    while b!=0 {let k=a/b;(a,b)=(b,a-k*b);(u,v)=(v,u-k*v);}
    assert_eq!(a,1);
    u.rem_euclid(m)
}
#[derive(Clone,Copy,Debug)]
pub struct Case {pub p:Z,pub id:Z,pub a:Z,pub b:Z,pub c:Z,pub h:usize}
pub fn cases(p:Z)->Vec<Case>{
    let input=std::fs::read_to_string(format!("counts{p}.csv")).unwrap();
    input.lines().skip(1).map(|s|{
        let v:Vec<Z>=s.split(',').map(|x|x.parse().unwrap()).collect();
        assert_eq!(v[0],p);
        Case{p,id:v[1],a:v[2],b:v[3],c:v[4],h:v[5] as usize}
    }).collect()
}
#[derive(Clone,Copy,Debug,PartialEq)]
pub struct Prime {pub l:Z,pub r:Z}
pub const UNIT:Prime=Prime{l:1,r:0};
impl Case {
    pub fn gram(&self)->Mat {
        let (a,d,e)=(self.a,self.b-3*self.p,self.c-2*self.p*self.a);
        let mut s=[3,-a,a*a-2*d,0,0,0];
        for i in 3..6 {s[i]=-a*s[i-1]-d*s[i-2]-e*s[i-3];}
        std::array::from_fn(|i|std::array::from_fn(|j|{
            let k=i%3+j%3;
            match i/3+j/3 {0=>2*s[k],1=>s[k+1],_=>2*self.p*s[k]}
        }))
    }
    pub fn f(&self,x:Z)->Z {
        let p=self.p;
        [self.a,self.b,self.c,p*self.b,p*p*self.a,p*p*p].into_iter().fold(1,|u,y|u*x+y)
    }
    pub fn primes(&self)->Vec<Prime>{self.bound(997)}
    pub fn bound(&self,limit:Z)->Vec<Prime>{
        let mut out=vec![UNIT];
        for l in 2..=limit {
            if l==self.p || (2..=l.isqrt()).any(|k|l%k==0){continue;}
            for x in 1..l {
                let v=self.f(x);
                if v%l!=0 || (x*x-self.p)%l==0 {continue;}
                let slope=((self.f(x+l)-v)/l).rem_euclid(l);
                if slope==0 {continue;}
                let r=x+l*(-(v/l)*inverse(slope,l)).rem_euclid(l);
                let p=self.p;
                assert_eq!([self.a,self.b,self.c,p*self.b,p*p*self.a,p*p*p].into_iter().fold(1,|z,b|(z*r+b)%(l*l)),0);
                out.push(Prime{l,r});
                break;
            }
        }
        out
    }
    pub fn basis(&self,left:Prime,right:Prime)->(Z,Mat){
        // r lifts the numerator prime at left and the conjugate at right.
        let (l,m)=(left.l,right.l);
        let n=l*m;
        if n==1 {return (n,identity());}
        let r=if m==1 {left.r} else {
            let y=self.p*inverse(right.r,m*m);
            left.r+l*l*((y-left.r)*inverse(l*l,m*m)).rem_euclid(m*m)
        };
        let w=(r+self.p*inverse(r,n*n)).rem_euclid(n*n);
        let s=w%n;
        let (t,u)=(s+self.a,s*s+self.a*s+self.b-3*self.p);
        // (pi-r) h(W)/(W-s) mod n spans the conjugate eigenspace.
        let mut x=[-r*u,-r*t,-r,u,t,1].map(|v|v.rem_euclid(n));
        let at=[1,w,w*w%(n*n),r,r*w%(n*n),(r*w%(n*n))*w%(n*n)];
        let mut b=identity();
        for i in 0..5 {
            b[i][i]=n;
            b[i][0]=if i==0 {n*n} else {-n*(at[i]%n)};
        }
        let shift=dot(&at,&x).rem_euclid(n*n);
        assert_eq!(shift%n,0);
        x[0]-=shift;
        b[5]=x;
        (n,b)
    }
}

pub fn inner(g:&Mat,x:&Row,y:&Row)->Z {
    (0..6).map(|i|x[i]*dot(&g[i],y)).sum()
}
pub fn rescale(g:&Mat,b:&Mat,n:Z)->Mat {
    let mut a=[[0;6];6];
    for i in 0..6 {
        let w=std::array::from_fn(|k|dot(&g[k],&b[i]));
        for j in 0..=i {
            let v=dot(&w,&b[j]);
            assert_eq!(v%(n*n),0);
            a[i][j]=v/(n*n);
            a[j][i]=a[i][j];
        }
    }
    a
}
// Only unimodular changes. No floating-point decision enters the final test.
pub fn reduce(mut g:Mat,mut b:Mat)->(Mat,Mat) {
    let mut mu=[[0.0;6];6];
    let mut d=[0.0;6];
    let mut k=0;
    for _ in 0..2000 {
        if k==6 {return (g,b);}
        for j in 0..k {
            let mut x=g[k][j] as f64;
            for i in 0..j {x-=mu[j][i]*mu[k][i]*d[i];}
            mu[k][j]=x/d[j];
        }
        let mut changed=false;
        for j in (0..k).rev(){
            let t=mu[k][j].round() as Z;
            if t==0 {continue;}
            changed=true;
            for i in 0..j {mu[k][i]-=(t as f64)*mu[j][i];}
            mu[k][j]-=t as f64;
            for i in 0..6 {b[k][i]-=t*b[j][i];}
            g[k][k]+=t*t*g[j][j]-2*t*g[k][j];
            for i in 0..6 {
                if i!=k {g[k][i]-=t*g[j][i];g[i][k]=g[k][i];}
            }
        }
        let mut v=g[k][k] as f64;
        for i in 0..k {v-=mu[k][i]*mu[k][i]*d[i];}
        if k>0 && v<(0.85-mu[k][k-1].powi(2))*d[k-1] {
            g.swap(k,k-1);
            for r in &mut g {r.swap(k,k-1);}
            b.swap(k,k-1);
            k-=1;
        } else if !changed || v>0.0 {
            assert!(v>0.0);
            d[k]=v;
            k+=1;
        }
    }
    panic!("reduction failed")
}

pub fn det(mut a:Mat,size:usize)->Z {
    let mut prev=1;
    for k in 0..size {
        let z=a[k][k];
        assert!(z>0);
        for i in k+1..size {for j in i..size {
            let t=z*a[i][j]-a[k][i]*a[k][j];
            assert_eq!(t%prev,0);
            a[i][j]=t/prev;
        }}
        prev=z;
    }
    prev
}
// If length <=6, Cauchy bounds coordinate i by sqrt(6 (G^-1)_ii).
fn search(g:&Mat,r:&Row,v:&mut Row,k:usize)->bool {
    if k==6 {return *v!=[0;6] && inner(g,v,v)==6;}
    for i in -r[k]..=r[k] {
        v[k]=i;
        if search(g,r,v,k+1){return true;}
    }
    false
}
pub fn collision(g:&Mat,disc:Z)->bool {
    if (0..6).any(|i|g[i][i]==6){return true;}
    let r=std::array::from_fn(|i|{
        let mut sub=*g;
        sub.swap(i,5);
        for row in &mut sub {row.swap(i,5);}
        (6*det(sub,5)/disc).isqrt()
    });
    search(g,&r,&mut [0;6],0)
}
