use std::collections::BTreeSet;
type I=i64;
fn gcd(a:I,b:I)->I {if b==0 {a.abs()} else {gcd(b,a%b)}}
fn squarefree(mut n:I)->I {
    let mut out=1;
    for d in 2..=n.isqrt() {
        let mut odd=false;
        while n%d==0 {n/=d;odd=!odd;}
        if odd {out*=d;}
    }
    out*n
}
fn count_divisors(n:I)->I {
    let mut result=0;
    for i in 1..=n.isqrt() {
        if n%i==0 {result+=if i*i==n {1} else {2};}
    }
    result
}
fn solutions(n:I,d:I)->(I,I) {
    let mut a=vec![];
    let mut b=vec![];
    for x in -n.isqrt()..=n.isqrt() {
        let rest=n-x*x;
        if rest==0 || rest%d!=0 {continue}
        let y=(rest/d).isqrt();
        if d*y*y==rest {a.push((x,y));}
    }
    for y in 1..=(n/d).isqrt() {
        let r=n-d*y*y;
        let x=r.isqrt();
        if x*x==r {
            b.push((x,y));
            if x!=0 {b.push((-x,y));}
        }
    }
    b.sort();
    assert_eq!(a,b);
    (a.len() as I,a.iter().filter(|&&(x,y)|gcd(x,y)>1).count() as I)
}
fn norms(p:I) {
    let mut fields=BTreeSet::new();
    let mut ts=0;
    for t in -(4*p).isqrt()..=(4*p).isqrt() {
        let n=4*p-t*t;
        let s=(1..=n.isqrt()).rev().find(|k|n%(k*k)==0).unwrap();
        let d=n/(s*s);
        assert_eq!(squarefree(n),d);
        fields.insert(d);ts+=1;
    }
    let (mut endpoints,mut total,mut imprimitive,mut zero)=(0,0,0,0);
    for b in -15*p..=15*p {
        let n=4*p*(b+p).pow(2);
        let div=count_divisors(n);
        for d in [1,2,3,5,6,7,11,15,19,23,31,43] {
            let (k,h)=solutions(n,d);
            if n==0 {zero+=1;assert_eq!(k,0);} else {assert!(k<=6*div);}
            total+=k;imprimitive+=h;
        }
        for a in -(36*p).isqrt()..=(36*p).isqrt() {
            for c in [-1,0,1,p] {
                // Norm of h(X) modulo X^2-4p by its multiplication matrix.
                let h=[c-2*p*a,b-3*p,a,1];
                let mut cols=[[0;2];2];
                for i in 0..2 {for j in 0..4 {
                    cols[i][(j+i)%2]+=h[j]*(4*p).pow(((j+i)/2) as u32);
                }}
                let det=cols[0][0]*cols[1][1]-cols[0][1]*cols[1][0];
                assert_eq!(-det,n-(c+2*p*a).pow(2));
                endpoints+=1;
            }
        }
    }
    assert!(imprimitive>0);
    println!("p={p} t={ts} fields={} pairs={total} nonprimitive={imprimitive} zero_rhs={zero} endpoint_checks={endpoints}",fields.len());
}
fn local(q:I) {
    let mut modes=[0;3];
    let mut failed=0;
    for b in 0..q {for c in 0..q {
        // Algebra F_q[X]/(X^2+bX+c), encoded as x+yX.
        let mul=|v:I,w:I| {
            let (x,y,u,z)=(v%q,v/q,w%q,w/q);
            (x*u-c*y*z).rem_euclid(q)+q*(x*z+y*u-b*y*z).rem_euclid(q)
        };
        let roots=(0..q).filter(|x|(x*x+b*x+c)%q==0).count();
        modes[roots]+=1;
        let mut units=0;
        let mut thick=0;
        for v in 0..q*q {
            let inv=(0..q*q).find(|&u|mul(v,u)==1);
            let (x,y)=(v%q,v/q);
            let norm=(x*x-b*x*y+c*y*y).rem_euclid(q);
            assert_eq!(inv.is_some(),norm!=0);
            units+=I::from(inv.is_some());
            for w in 0..q*q {
                // Inverse of v+eps*w must have constant term v^(-1).
                if let Some(i)=inv {
                    let s=mul(mul(i,i),w);
                    let t=(-s%q).rem_euclid(q)+q*(-(s/q)).rem_euclid(q);
                    let (first,second)=(mul(v,t),mul(w,i));
                    assert_eq!((first%q+second%q)%q,0);
                    assert_eq!((first/q+second/q)%q,0);
                    thick+=1;
                }
            }
        }
        let predicted=[q*q-1,q*(q-1),(q-1).pow(2)][roots];
        assert_eq!(units,predicted);
        assert_eq!(thick,units*q*q);
        // Relative proportion = 1 + (1-roots)/q.
        assert_eq!(units,(q-1)*(q+1-roots as I));
        if roots==1 && units!=(q-1).pow(2) {failed+=1;}
    }}
    assert!(failed>0);
    println!("q={q} inert={} repeated={} split={} false_split={failed}",modes[0],modes[1],modes[2]);
}
fn main() {
    for q in [2,3,5,7,11] {local(q);}
    for p in [5,7,11,13,17,19,23,29,31,37,41,43] {norms(p);}
}
