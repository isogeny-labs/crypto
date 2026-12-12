include!("lib.rs");
use std::collections::BTreeSet;
fn extract(root:&str)->String {
    let mut baseline=BTreeSet::new();
    for s in std::fs::read_to_string(format!("{root}/certificate.csv")).unwrap().lines().skip(1){
        let t:Vec<_>=s.split(',').collect();
        if t[6]=="true"{baseline.insert((t[0].parse::<U>().unwrap(),t[1].parse::<U>().unwrap()));}
    }
    assert_eq!(baseline.len(),190);
    let mut out=String::from("p,id,plane_mask,hyper_mask,baseline\n");
    for p in [5,7,11,13,17]{
        let ts=targets::list(p as i64);
        let mut flags=vec![None;ts.len()];
        for i in 0..4 {
            let data=std::fs::read_to_string(format!("{root}/p{p}_{i:02b}.csv")).unwrap();
            for s in data.lines().skip(1){
                let t:Vec<_>=s.split(',').collect();
                let k=2*(t[0].parse::<U>().unwrap()-1)+match t[1]{"+"=>0,"-"=>1,_=>unreachable!()};
                assert_eq!(ts[k].abc,[2,3,4].map(|j:usize|t[j].parse::<i64>().unwrap()));
                assert_eq!(ts[k].r.to_string(),t[5]);
                assert!(flags[k].replace([U::from(t[6]!="-"),U::from(t[7]!="-")]).is_none());
            }
        }
        for (j,v) in flags.chunks_exact(2).enumerate(){
            let id=j+1;
            let [a,b]=[0,1].map(|k|v[0].unwrap()[k]+2*v[1].unwrap()[k]);
            let prior=U::from(baseline.remove(&(p,id)));
            out.push_str(&format!("{p},{id},{a},{b},{prior}\n"));
        }
    }
    assert!(baseline.is_empty());
    out
}
fn main(){
    if let Some(root)=std::env::args().nth(1){
        std::fs::write("reference.csv",extract(&root)).unwrap();
    }
    let csv=std::fs::read_to_string("reference.csv").unwrap();
    let mut rows=csv.lines().skip(1);
    let mut baseline=0;
    for p in [5,7,11,13,17]{
        let ts=targets::list(p as i64);
        let preds=std::fs::read_to_string(format!("pred{p}.csv")).unwrap();
        let mut ids=BTreeSet::new();
        let mut aux=BTreeSet::new();
        for s in preds.lines().skip(1){
            let t:Vec<_>=s.split(',').collect();
            let id=t[0].parse::<U>().unwrap();
            assert!(ids.insert(id));
            assert!(t[2].parse::<U>().unwrap()<t[5].parse::<U>().unwrap());
            if t[6].split_whitespace().any(|l|l=="2"){aux.insert(id);}
        }
        let (mut old,mut both,mut one)=(0,0,0);
        for id in 1..=ts.len()/2 {
            let t:Vec<U>=rows.next().unwrap().split(',').map(|v|v.parse().unwrap()).collect();
            assert_eq!(&t[..2],&[p,id]);
            let hit=ids.remove(&id);
            assert_eq!(t[3],if hit {3}else{0});
            if t[4]==1 {assert!(hit && aux.contains(&id)); old+=1;}
            if hit {match t[2]{3=>both+=1,1|2=>one+=1,_=>panic!("no plane")}}
        }
        assert!(ids.is_empty());
        baseline+=old;
        println!("p={p} prior={old} hyper_orbits={} both_plane_signs={both} one_plane_sign={one}",both+one);
    }
    assert_eq!(baseline,190);
    assert!(rows.next().is_none());
}
