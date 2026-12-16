use std::collections::{BTreeMap, BTreeSet};

type V = [usize;6];
fn digit(mut code: usize,n: usize,m: usize) -> V {
    let mut v=[0;6];
    for x in &mut v[..n] { *x=code%m; code/=m; }
    v
}
fn pack(v: V,m: usize) -> usize {
    v.into_iter().rev().fold(0,|a,x| m*a+x)
}
fn pair(v: V,w: V,g: usize,m: usize) -> usize {
    (0..g).map(|i| v[i]*w[g+i]+m*m-v[g+i]*w[i]).sum::<usize>()%m
}

// Scale the full vector so its first unit is exactly one.
fn label(v: V,g: usize,l: usize) -> Option<(V,usize)> {
    let m=l*l;
    let a=v.into_iter().find(|&x| x%l!=0)?;
    let inv=(1..m).find(|i| i*a%m==1).unwrap();
    let w=v.map(|x| x*inv%m);
    let low=w.map(|x| x%l);
    Some((low,pair(low,w.map(|x| x/l),g,l)))
}
fn check(g: usize,l: usize) {
    let n=2*g;
    let m=l*l;
    let r=l.pow(n as u32);
    let mut classes=BTreeMap::new();
    for code in 0..r*r {
        let x=digit(code,n,m);
        if let Some(k)=label(x,g,l) {
            let entry=classes.entry(k).or_insert((x,0));
            entry.1+=1;
        }
    }
    let primitive_per_kernel=r-r/l;
    assert_eq!(classes.len(),(r*r-r)/primitive_per_kernel);
    let mut seen=vec![false;r*r];
    let mut lines=BTreeSet::new();
    for (&k,&(x,count)) in &classes {
        assert_eq!(count,primitive_per_kernel);
        lines.insert(k.0);
        // Independently build l times the perpendicular hyperplane
        // by eliminating one pivot in the pairing equation.
        let axis=|i:usize| {let mut v=[0;6];v[i]=1;v};
        let pivot=(0..n).find(|&i| pair(x.map(|a|a%l),axis(i),g,l)!=0).unwrap();
        let mut gens=vec![x];
        for i in 0..n {
            if i==pivot {continue;}
            let mut v=axis(i);
            v[pivot]=(0..l).find(|&c| {
                let mut w=v; w[pivot]=c;
                pair(x.map(|a|a%l),w,g,l)==0
            }).unwrap();
            gens.push(v.map(|a|l*a));
        }
        for &a in &gens {for &b in &gens {assert_eq!(pair(a,b,g,m),0);}}
        // l*x already lies in the hyperplane. Each generator needs l digits.
        let mut killed=0;
        let mut elements=BTreeSet::new();
        for code in 0..r {
            let coeff=digit(code,n,l);
            let y=std::array::from_fn(|j|
                (0..n).map(|i| gens[i][j]*coeff[i]).sum::<usize>()%m);
            let idx=pack(y,m);
            assert!(elements.insert(idx));
            if y.iter().all(|a| a*l%m==0) {
                killed+=1;
            } else {
                assert!(!seen[idx]);
                seen[idx]=true;
                assert_eq!(label(y,g,l),Some(k));
            }
        }
        assert_eq!((elements.len(),killed),(r,r/l));
    }
    let primitive=seen.into_iter().filter(|&b|b).count();
    assert_eq!(primitive,r*r-r);
    assert_eq!(lines.len()*l,classes.len());
    let cyclic=primitive/(m-l);
    assert_eq!(cyclic,classes.len()*l.pow((n-2) as u32));
    assert!(cyclic>classes.len());
    println!("g={g} l={l} primitive={primitive} lines={} kernels={} primitive_each={primitive_per_kernel} killed_each={} cyclic={cyclic}",
        lines.len(),classes.len(),r/l);
}
fn main() {
    check(3,3);
    check(2,5);
}
