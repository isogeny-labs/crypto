pub mod ideals;
use ideals::*;
use std::collections::BTreeMap;
fn bounds(path:String)->BTreeMap<Z,(usize,usize)>{
    let csv=std::fs::read_to_string(path).unwrap();
    csv.lines().skip(1).map(|s|{
        let f:Vec<_>=s.split(',').collect();
        (f[0].parse().unwrap(),(f[1].parse().unwrap(),f[3].split_whitespace().count()))
    }).collect()
}
fn main(){
    let mut ext=bounds("extended17.csv".into());
    let mut returns=BTreeMap::<(Z,Z),Vec<Z>>::new();
    for s in std::fs::read_to_string("returns.csv").unwrap().lines().skip(1){
        let f:Vec<_>=s.split(',').collect();
        let get=|i:usize|f[i].parse::<Z>().unwrap();
        if f[6]=="true"{returns.entry((get(0),get(1))).or_default().push(get(3));}
    }
    let mut n=0;
    for p in [5,7,11,13,17]{
        let mut initial=bounds(format!("prime{p}.csv"));
        let mut out=String::from("id,parity,H,initial,source,lower,return_primes\n");
        let mut stats=[[0_usize;5];2];
        for c in cases(p){
            let id=c.id;
            let (h,first)=initial.remove(&id).unwrap();
            assert_eq!(c.h,h);
            let (tag,k)=if first>h {("base",first)} else if p==17 {
                let (old,k)=ext.remove(&id).unwrap();
                assert_eq!(old,h);
                ("more",k)
            } else {
                ("scale",match (p,id){(5,100)=>4,(7,105)=>2,(11,656)=>5,_=>unreachable!()})
            };
            assert_eq!(k,h+1);
            let ls=returns.remove(&(p,id)).unwrap_or_default();
            let parity=(c.a%2) as usize;
            let s=&mut stats[parity];
            s[0]+=1;s[1]+=h;s[2]+=usize::from(first>h);s[3]+=usize::from(!ls.is_empty());s[4]+=k;
            let keys=ls.iter().map(|v|v.to_string()).collect::<Vec<_>>().join(" ");
            out.push_str(&format!("{id},{parity}1,{h},{first},{tag},{k},{keys}\n"));
            n+=1;
        }
        for (i,[total,h,base,short,lower]) in stats.into_iter().enumerate(){
            println!("p={p} parity={i}1 total={total} H_sum={h} initial={base} return={short} lower_sum={lower} forced={total}");
        }
        assert!(initial.is_empty());
        std::fs::write(format!("pred{p}.csv"),out).unwrap();
    }
    assert!(ext.is_empty() && returns.is_empty() && n==1934);
}
