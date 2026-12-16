// The shared lattice builder provides untrusted basis hints only.
pub mod ideals;
use ideals::*;

// In order conjugate(pi)^2, conjugate(pi), 1, pi, pi^2, pi^3.
fn powers(p:Z,[a,b,c,d,e,f]:Row)->Row{
    [c,b+p*f,a+2*p*c+p*e,b+d+2*p*f,c+e,f]
}
fn pairing(c:Case)->Mat {
    let p=c.p;
    let coeff=[1,c.a,c.b,c.c,p*c.b,p*p*c.a];
    let mut tr=[0;6];
    tr[0]=6;
    for i in 1..6 {
        tr[i]=-(i as Z)*coeff[i];
        for j in 1..i {tr[i]-=coeff[j]*tr[i-j];}
    }
    std::array::from_fn(|i|std::array::from_fn(|j|{
        let (a,b)=(i as i32-2,j as i32-2);
        let k=if a*b<=0 {0}else{a.abs().min(b.abs())};
        p.pow(k as u32)*tr[(a-b).unsigned_abs() as usize]
    }))
}
fn determinant(c:Case)->Z{
    let (a,b,d)=(c.a,c.b-3*c.p,c.c-2*c.p*c.a);
    let real=a*a*b*b-4*b.pow(3)-4*a.pow(3)*d-27*d*d+18*a*b*d;
    real*real*(4*c.p*(c.b+c.p).pow(2)-(c.c+2*c.p*c.a).pow(2))
}
// Multiply by pi^2, a unit at each prime in use. The result is a polynomial
// in pi divisible modulo l by F(T)/(T-s), and zero at lifted r modulo l^2.
fn local(c:Case,b:&Mat,t:Prime,reverse:bool){
    if t==UNIT {return;}
    let l=t.l;
    let p=c.p;
    let r=if reverse {p*inverse(t.r,l*l)%(l*l)}else{t.r};
    let s=p*inverse(r,l)%l;
    assert_ne!(s,r%l);
    let f=[p.pow(3),c.a*p*p,c.b*p,c.c,c.b,c.a,1];
    let eval=|v:&[Z],x:Z,m:Z|v.iter().rev().fold(0,|z,k|(z*x+k).rem_euclid(m));
    assert_eq!(eval(&f,r,l*l),0);
    let mut h=[0;6];
    h[5]=1;
    for j in (0..5).rev(){h[j]=(s*h[j+1]+f[j+1]).rem_euclid(l);}
    assert_eq!((f[0]+s*h[0])%l,0);
    assert_ne!(eval(&h,s,l),0);
    for &v in b {
        let mut y=v;
        y[0]*=p*p;y[1]*=p;
        assert_eq!(eval(&y,r,l*l),0);
        for j in 0..5 {assert_eq!((y[j]-y[5]*h[j])%l,0);}
    }
}
// Fraction-free elimination. For each row the corresponding completed-square
// term is (sum_j A_ij x_j)^2 / (D_i D_{i-1}), with D_-1=1.
fn enumerate(a:&Mat,g:&Mat,x:&mut Row,k:usize)->bool{
    if k==0 {
        let mut norm=0;
        for i in 0..6 {for j in 0..6 {norm+=x[i]*x[j]*g[i][j];}}
        assert!(norm==0 || norm>=6);
        return norm==6;
    }
    let i=k-1;
    let prev=if i==0 {1}else{a[i-1][i-1]};
    let d=a[i][i];
    let lim=(6*prev*d).isqrt();
    let shift:Z=(k..6).map(|j|x[j]*a[i][j]).sum();
    for t in -(lim+shift).div_euclid(d)..=(lim-shift).div_euclid(d){
        x[i]=t;
        if enumerate(a,g,x,i){return true;}
    }
    false
}
fn check(c:Case,left:Prime,right:Prime)->bool{
    let (n,raw)=c.basis(left,right);
    assert_eq!(n,left.l*right.l);
    let (_,v)=reduce(rescale(&c.gram(),&raw,n),raw);
    let b=v.map(|r|powers(c.p,r));
    local(c,&b,left,false);
    local(c,&b,right,true);
    let form=pairing(c);
    let mut g=[[0;6];6];
    for i in 0..6 {
        let w=form.map(|r|dot(&r,&b[i]));
        for j in 0..6 {
            let num=dot(&w,&b[j]);
            assert_eq!(num%(n*n),0);
            g[i][j]=num/(n*n);
        }
    }
    triangles(c,g)
}
fn triangles(c:Case,g:Mat)->bool {
    let mut a=g;
    let mut last=1;
    for i in 0..6 {
        let d=a[i][i];
        assert!(d>0);
        for j in i+1..6 {for k in i+1..6 {
            let m=d*a[j][k]-a[j][i]*a[i][k];
            assert_eq!(m%last,0);
            a[j][k]=m/last;
        }}
        last=d;
    }
    assert_eq!(last,determinant(c));
    enumerate(&a,&g,&mut [0;6],6)
}
fn main(){
    if std::env::args().nth(1).as_deref()==Some("extra"){extras();return;}
    let extended=std::env::args().nth(1).as_deref()==Some("extend");
    let prefix=if extended {"extended"}else{"prime"};
    for p in [5,7,11,13,17] {
        if extended && p!=17 {continue;}
        let data=std::fs::read_to_string(format!("{prefix}{p}.csv")).unwrap();
        let mut rows=data.lines().skip(1);
        let (mut tested,mut rejected,mut proved)=(0,0,0);
        for c in cases(p){
            if extended && ![229,269,293,310,385,829,1379].contains(&c.id){continue;}
            let fields:Vec<_>=rows.next().unwrap().split(',').collect();
            assert_eq!(fields[0],c.id.to_string());
            assert_eq!(fields[1],c.h.to_string());
            let mut kept=vec![];
            let mut tried=0;
            'outer: for t in c.bound(if extended {3001}else{997}){
                tried+=1;
                for &u in &kept {
                    tested+=1;
                    if check(c,t,u){rejected+=1; continue 'outer;}
                }
                kept.push(t);
                if kept.len()>c.h {proved+=1;break;}
            }
            assert_eq!(fields[2],tried.to_string());
            assert_eq!(fields[3],kept.iter().map(|t|t.l.to_string()).collect::<Vec<_>>().join(" "));
        }
        assert!(rows.next().is_none());
        println!("p={p} tested={tested} rejected={rejected} forced={proved}");
    }
}

// w on the power basis, expressed in the original coordinates.
fn times_w(c:Case,x:Row)->Row{
    let mut z=[0;6];
    for i in [0,3] {
        z[i]=(2*c.p*c.a-c.c)*x[i+2];
        z[i+1]=x[i]+(3*c.p-c.b)*x[i+2];
        z[i+2]=x[i+1]-c.a*x[i+2];
    }
    z
}
fn extras(){
    for (p,id,y,l,r,primes) in [
        (5,100,2,557_i128,167,vec![1,29]),
        (7,105,2,397,63,vec![1]),
        (11,656,-2,409,152,vec![1,29,41,97])
    ]{
        let x=if p==7 {-2} else {2};
        let c=cases(p).into_iter().find(|v|v.id==id).unwrap();
        let keys:Vec<_>=c.primes().into_iter().filter(|t|primes.contains(&t.l)).collect();
        assert_eq!(keys.len(),primes.len());
        for (j,&t) in keys.iter().enumerate(){
            for &s in &keys[..j]{assert!(!check(c,t,s));}
        }
        assert!((2..=l.isqrt()).all(|k|l%k!=0) && l!=p && !primes.contains(&l));
        let w=(r+p*inverse(r,l))%l;
        assert_eq!((w*w+y*w+x)%l,0);
        assert_eq!(c.f(r)%l,0);
        assert_ne!((r*r-p)%l,0);
        let a=identity().map(|v|{
            let s=times_w(c,v);
            let t=times_w(c,s);
            std::array::from_fn::<Z,6,_>(|j|x*v[j]+y*s[j]+t[j])
        });
        let [i,j,k,_,_,_]=a;
        let tr=i[0]+j[1]+k[2];
        let mid=i[0]*j[1]+j[1]*k[2]+k[2]*i[0]-i[1]*j[0]-i[2]*k[0]-j[2]*k[1];
        assert!(tr>0 && mid>0);
        let base=pairing(c);
        let rows=identity().map(|v|powers(p,v));
        let mut g=[[0;6];6];
        for t in 0..6 {
            // Cayley-Hamilton gives l/u = u^2 - tr*u + mid.
            let mut v=[0;6];
            for m in 0..6 {
                for h in 0..6 {v[m]+=a[t][h]*a[h][m];}
                v[m]-=tr*a[t][m];
            }
            v[t]+=mid;
            for m in 0..6 {
                let n:Z=(0..6).map(|h|v[h]*a[h][m]).sum();
                assert_eq!(n,if t==m {l}else{0});
                g[t][m]=inner(&base,&powers(p,v),&rows[m]);
            }
        }
        let eval=[1,w,w*w,r,r*w,r*w*w];
        for (left,right) in keys.iter().map(|&t|(UNIT,t)).chain(keys.iter().skip(1).take(usize::from(p==5)).map(|&t|(t,UNIT))){
            let (n,b)=c.basis(left,right);
            let mut v=reduce(rescale(&c.gram(),&b,n),b).1;
            let h=(0..6).rev().find(|&j|dot(&v[j],&eval)%l!=0).unwrap();
            let m=inverse(dot(&v[h],&eval),l);
            for j in 0..6 {
                if j==h {continue;}
                let delta=(-m*dot(&v[j],&eval)).rem_euclid(l);
                for t in 0..6 {v[j][t]+=delta*v[h][t];}
            }
            for t in 0..6 {v[h][t]*=l;}
            let small=reduce(rescale(&g,&v,n),v).1;
            local(c,&small.map(|v|powers(p,v)),left,false);
            local(c,&small.map(|v|powers(p,v)),right,true);
            assert!(small.iter().all(|v|dot(v,&eval)%l==0));
            let checked=small.map(|v|small.map(|t|{
                let val=inner(&g,&v,&t);
                assert_eq!(val%(l*n*n),0);
                val/(l*n*n)
            }));
            assert!(!triangles(c,checked));
        }
        let bound=keys.len()+if p==5 {2}else{1};
        assert!(bound>c.h);
        println!("p={p} id={id} lower={bound} H={} norm={l} root={r} checks=pass",c.h);
    }
}
