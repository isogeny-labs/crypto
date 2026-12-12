use std::collections::{BTreeMap,BTreeSet};
type Perm=[i32;3];
fn axis(x:i32)->usize {x.unsigned_abs() as usize-1}
fn compose(a:Perm,b:Perm)->Perm {b.map(|x|x.signum()*a[axis(x)])}
fn trace(a:Perm)->i32 {(0..3).filter(|&i|axis(a[i])==i).map(|i|a[i].signum()).sum()}
fn members(s:u64)->impl Iterator<Item=usize> {(0..48).filter(move |i|s>>i&1==1)}
fn closure(s:u64,gen:usize,mul:&[[usize;48];48])->u64 {
    let mut out=s|(1u64<<gen);
    loop {
        let old=out;
        for i in members(old) {for j in members(old) {out|=1u64<<mul[i][j];}}
        if old==out {return out}
    }
}
fn tensor(pairs:&[(Perm,Perm)])->i32 {
    let mut avg=0;
    let mut seen=[false;9];
    let mut fixed=0;
    for &(a,b) in pairs {
        let mut t=0;
        for i in 0..9 {
            let (x,y)=(a[i/3],b[i%3]);
            if axis(x)*3+axis(y)==i {t+=(x*y).signum();}
        }
        assert_eq!(t,trace(a)*trace(b));
        avg+=t;
    }
    for i in 0..9 {
        if seen[i] {continue}
        let mut signs=[0;9];
        let mut good=true;
        for &(a,b) in pairs {
            let (x,y)=(a[i/3],b[i%3]);
            let j=axis(x)*3+axis(y);
            let s=(x*y).signum();
            seen[j]=true;
            if signs[j]==-s {good=false;}
            signs[j]=s;
        }
        fixed+=i32::from(good);
    }
    assert_eq!(avg,pairs.len() as i32*fixed);
    fixed
}
fn main() {
    let mut all=vec![];
    for x in -3i32..=3 {for y in -3i32..=3 {for z in -3i32..=3 {
        let mut tmp=[x.abs(),y.abs(),z.abs()];
        tmp.sort();
        if tmp==[1,2,3] {all.push([x,y,z]);}
    }}}
    assert_eq!(all.len(),48);
    let id=|a|all.iter().position(|&x|x==a).unwrap();
    let one=id([1,2,3]);
    let minus=id([-1,-2,-3]);
    let mul=std::array::from_fn(|i|std::array::from_fn(|j|id(compose(all[i],all[j]))));
    let mut subs=BTreeSet::from([1u64<<one]);
    let mut queue=vec![1u64<<one];
    while let Some(s)=queue.pop() {
        for i in 0..48 {
            if s>>i&1==1 {continue}
            let t=closure(s,i,&mul);
            if subs.insert(t) {queue.push(t);}
        }
    }
    let mut counts=BTreeMap::new();
    let mut cases=vec![];
    for &s in &subs {
        if s>>minus&1==0 {continue}
        let g:Vec<_>=members(s).map(|i|all[i]).collect();
        if g.iter().map(|a|axis(a[0])).collect::<BTreeSet<_>>().len()!=3 {continue}
        for i in members(s) {for j in members(s) {assert_eq!(s>>mul[i][j]&1,1);}}
        let mut lines=0;
        for v in [[1,1,1],[1,1,-1],[1,-1,1],[1,-1,-1]] {
            lines+=usize::from(g.iter().all(|a|{
                let mut w=[0;3];
                for i in 0..3 {w[axis(a[i])]=v[i]*a[i].signum();}
                w==v||w==v.map(|x|-x)
            }));
        }
        let stab=members(s).filter(|&i|all[i][0]==1).fold(0u64,|v,i|v|(1<<i));
        let quotients=subs.iter().filter(|&&u|u&!s==0 && 2*u.count_ones()==s.count_ones()
                                      && u>>minus&1==0 && u&stab==stab).count();
        assert_eq!(lines,quotients);
        let diagonal:Vec<_>=g.iter().map(|&a|(a,a)).collect();
        let norm=tensor(&diagonal);
        assert_eq!(norm==1,lines==0);
        *counts.entry((g.len(),norm,lines)).or_insert(0)+=1;
        cases.push((g,norm));
    }
    let mut paired=0;
    for (a,_) in &cases {for (b,_) in &cases {
        let pairs:Vec<_>=a.iter().flat_map(|&x|b.iter().map(move |&y|(x,y))).collect();
        assert_eq!(tensor(&pairs),0);
        paired+=1;
    }}
    assert!(cases.iter().any(|(_,n)|*n==1)&&cases.iter().any(|(_,n)|*n>1));
    println!("all_subgroups={} selected={} independent_products={paired}",subs.len(),cases.len());
    for ((order,norm,lines),count) in counts {
        println!("order={order} norm={norm} lines={lines} quotients={lines} groups={count}");
    }
}
