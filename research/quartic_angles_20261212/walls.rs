use std::collections::BTreeSet;
type V=[i32;3];
type Z=i128;
fn dist(t:i32,n:i32)->i32 {
    let k=t.rem_euclid(n);
    k.min(n-k)
}
fn mass([x,y,z]:V,n:i32)->(Z,i32) {
    let d=[2*x,2*y,2*z,x-y,x+y,x-z,x+z,y-z,y+z].map(|t|dist(t,n));
    (d.map(Z::from).into_iter().product(),*d.iter().min().unwrap())
}
fn check(v:V,n:i32)->Z {
    let (p,_)=mass(v,n);
    let mut u=v.map(|t|dist(t,n));
    u.sort();
    let [x,y,z]=u;
    assert_eq!(p==0,x==0 || z==n/2 || x==y || y==z);
    assert_eq!(mass([-v[2],v[0],-v[1]],n).0,p);
    let mut q=1;
    for i in 0..3 {
        q*=Z::from(2*u[i].min(n/2-u[i]));
        for j in 0..i {
            let (a,b)=if u[i]+u[j]<=n/2 {(u[i],u[j])} else {(n/2-u[j],n/2-u[i])};
            q*=Z::from(a*a-b*b);
        }
    }
    assert_eq!(q,p);
    p
}
fn cube(r:std::ops::Range<i32>,step:usize)->Vec<V> {
    let mut out=vec![];
    for x in r.clone().step_by(step) {for y in r.clone().step_by(step) {
        for z in r.clone().step_by(step) {out.push([x,y,z]);}
    }}
    out
}
fn add(v:V,h:V,n:i32)->V {std::array::from_fn(|i|(v[i]+h[i]).rem_euclid(n))}
fn small(n:i32) {
    let grid=cube(0..n,1);
    let shifts=cube(-1..2,1);
    let w:Vec<_>=grid.iter().map(|&x|check(x,n)).collect();
    let least=*w.iter().filter(|&&p|p>0).min().unwrap();
    let zeros=w.iter().filter(|&&p|p==0).count();
    let total:Z=w.iter().map(|p|p*p).sum();
    assert!(total>0);
    for t in [2*least,8*least] {
        let mut enlarged=BTreeSet::new();
        let mut initial=0;
        for (&v,&p) in grid.iter().zip(&w) {
            if p>t {continue}
            initial+=1;
            for &h in &shifts {enlarged.insert(add(v,h,n));}
        }
        assert!(enlarged.len()>=initial);
        if initial<grid.len() {assert!(enlarged.len()>initial);}
        if t==2*least {assert!(initial<grid.len());}
        let mut walls=0;
        for &v in &enlarged {for &h in &shifts {
            let (s,d)=mass(add(v,h,n),n);
            assert!(s<=512*t || d<=8);
            walls+=usize::from(d<=8);
        }}
        println!("n={n} singular={zeros}/{} singular_weight=0/{total} t={t} initial={initial} enlarged={} wall_shifts={walls}/{}",
                 grid.len(),enlarged.len(),enlarged.len()*shifts.len());
    }
}
fn wide() {
    let grid=cube(0..96,4);
    let shifts=cube(-2..3,1);
    let mut w:Vec<_>=grid.iter().map(|&v|check(v,192)).collect();
    w.sort();
    let t=w[w.len()/2];
    assert!(t>0);
    let (mut retained,mut away,mut crossing)=(0,0,0);
    for v in grid {
        if mass(v,192).0>t {continue}
        retained+=1;
        for &h in &shifts {
            let (s,d)=mass(add(v,h,192),192);
            if d<=8 {continue}
            away+=1;
            crossing+=usize::from(s>t);
            assert!(s<=512*t);
        }
    }
    assert!(away>0 && crossing>0);
    println!("wide=192 t={t} retained={retained} shifts={} away={away} crossing={crossing}",retained*shifts.len());
}
fn misses() {
    let (mut count,mut centered_zero,mut weight)=(0,0,0);
    let (mut direct,mut first,mut diag,mut off)=(0,0,0,0);
    for mut k in 0..5usize.pow(8) {
        let a:[Z;8]=std::array::from_fn(|_|{let x=[0,1,2,8,32][k%5];k/=5;x});
        if a.iter().filter(|&&x|x>0).count()>2 {continue}
        let b=[1,2,5,17][count%4];
        count+=1;
        let s:Z=a.iter().sum();
        let q:Z=a.iter().map(|x|x*x).sum();
        centered_zero+=usize::from(s==8);
        weight+=b;
        direct+=b*(s-8).pow(2);
        if s>4 {assert!(q>8)} else {assert!((s-8).pow(2)>=16)}
        for i in 0..8 {
            first+=b*a[i];
            diag+=b*a[i]*a[i];
            for j in 0..8 {if j!=i {off+=b*a[i]*a[j];}}
        }
    }
    assert_eq!(direct,diag+off-16*first+64*weight);
    assert!(centered_zero>0 && 16*weight<=direct+2*diag);
    let control=[1_i128;8];
    assert!(control.iter().sum::<Z>()>4);
    assert_eq!(control.iter().map(|x|x*x).sum::<Z>(),8);
    println!("lists={count} centered_zero={centered_zero} weight={weight} first={first} same={diag} distinct={off} centered={direct}");
}
fn main() {
    for n in [12,16,24] {small(n);}
    wide(); misses();
}
