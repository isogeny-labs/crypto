use std::collections::{BTreeMap,BTreeSet};

fn compatible(a:u8,b:u8)->bool {
    let c=a&b;
    c==0 || c==a || c==b
}
fn flags(edges:[u8;2],v:u8)->Vec<u8> {
    let mut out=vec![!v];
    let mut leaves=v;
    for u in edges {
        if u!=v && u&v==u && !edges.iter().any(|&z| z!=u && z!=v && u&z==u && z&v==z) {
            out.push(u);
            leaves &= !u;
        }
    }
    for j in 0..7 {if leaves>>j&1==1 {out.push(1<<j);}}
    assert_eq!(out.iter().map(|m|m.count_ones()).sum::<u32>(),8);
    out
}
fn chain(a:usize,n:usize)->[i32;6] {
    std::array::from_fn(|i| i32::from(i>=a && i<a+n-1 && (i-a)%2==0))
}
fn main(){
    let splits:Vec<u8>=(1u8..127).filter(|x|x.count_ones()>=2).collect();
    let even=|x:u8|x.count_ones()%2==0;
    let mut direct=BTreeMap::new();
    let mut built=BTreeMap::new();
    let mut parents=BTreeSet::new();
    let (mut disjoint,mut nested,mut triples)=(0,0,0);
    for &a in &splits {
        for &b in &splits {
            if a>=b || !compatible(a,b) {continue;}
            if even(a)&&even(b) {
                let sizes=if a&b==0 {
                    disjoint+=1;
                    [a.count_ones(),b.count_ones(),(!(a|b)).count_ones()]
                }else{
                    nested+=1;
                    [a.count_ones(),(b^a).count_ones(),(!b).count_ones()]
                };
                assert!(sizes.iter().all(|&s|s>=2 && s%2==0));
            }
            for &c in &splits {
                if c<=b || !compatible(a,c) || !compatible(b,c) {continue;}
                triples+=1;
                let face=[a,b,c];
                let odd:Vec<_>=face.into_iter().filter(|&x|!even(x)).collect();
                if odd.len()!=2 {continue;}
                let possible=face.into_iter().map(|x|{
                    face.into_iter().filter(|&y|y!=x).collect::<Vec<_>>()
                }).collect::<BTreeSet<_>>();
                assert_eq!(possible.len(),3);
                assert_eq!(possible.iter().filter(|t|t.iter().all(|&x|!even(x))).count(),1);
                direct.insert(face,[odd[0],odd[1]]);
            }
            if even(a)||even(b) {continue;}
            let pair=[a,b];
            parents.insert(pair);
            for v in [a,b,127] {
                let f=flags(pair,v);
                assert_eq!(f.len(),4);
                for j in 1..4 {
                    let split=f[0]|f[j];
                    let mut face=[a,b,if split>=128 {!split} else {split}];
                    face.sort_unstable();
                    assert!(built.insert(face,pair).is_none());
                }
            }
        }
    }
    assert_eq!(direct,built);
    assert_eq!(built.len(),9*parents.len());
    assert!(nested>0 && disjoint>0 && !built.is_empty());
    println!("triples={triples} single_even={} parents={} nested={nested} disjoint={disjoint}",direct.len(),parents.len());
    let mut count=0;
    for n in [2,4,6] { for m in [2,4,6] {
        for a in 0..7 {for b in a+n..7 {
            if b+m>7 {continue;}
            let u=chain(a,n);
            let v=chain(b,m);
            assert_eq!((0..5).map(|i|u[i]*v[i+1]-u[i+1]*v[i]).sum::<i32>(),0);
            assert_eq!(u[a]*v[b]-v[a]*u[b],1);
            count+=1;
        }}
    }}
    println!("primitive_chain_pairs={count}");
}
