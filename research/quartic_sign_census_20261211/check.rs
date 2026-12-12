//! Exact sign census. Pass "cross" to repeat the external grid with all F7 signs.
mod field;
mod roots;
mod powers;
mod targets;
mod hyper;
mod plane;
mod smooth;
use field::Field;
use std::io::Write;

fn code(v:Option<&[usize]>)->String {
    v.map_or_else(||"-".to_owned(),|s|s.iter().map(|&x|char::from_digit(x as u32,10).unwrap()).collect())
}
fn main() {
    let cross=std::env::args().nth(1).as_deref()==Some("cross");
    let mut csv=std::fs::File::create(if cross {"cross.csv"} else {"signs.csv"}).unwrap();
    writeln!(csv,"p,orbit,sign,a,b,c,N1,N2,N3,order,other_order,plane,hyper").unwrap();
    for p in [5_usize,7] {
        let list=targets::list(p as i64);
        let idx=targets::Index::new(&list);
        let fields:Vec<_>=(1..=3).map(|n|Field::new(p,n,cross)).collect();
        println!("  polynomials={:?}",fields.iter().map(|v| &v.poly).collect::<Vec<_>>());
        smooth::controls(p);
        let hyp=hyper::search(&fields,&idx,list.len());
        let mark=plane::search(&fields,&idx,list.len(),true,cross);
        let ext=plane::search(&fields,&idx,list.len(),false,cross);
        let mut stats=[[0_usize;9];4];
        for (i,t) in list.iter().enumerate() {
            let [a,b,c]=t.abc;
            let [x,y,z]=t.n;
            let other=list[i^1].r;
            if (p==5 || cross) && x>0 { assert_eq!(mark[i].is_some(),ext[i].is_some(),"p={p} {:?}",t.abc); }
            if x<=0 { assert!(mark[i].is_none()); }
            if hyp[i].is_some() { assert!(b%2!=0 && hyp[i^1].is_some()); }
            let form=mark[i].or(ext[i]);
            let plane=code(form.as_ref().map(|v|v.as_slice()));
            let hyper=code(hyp[i].as_deref());
            let id=i/2+1;
            let sign=if i%2==0 {"+"} else {"-"};
            writeln!(csv,"{p},{id},{sign},{a},{b},{c},{x},{y},{z},{},{other},{plane},{hyper}",t.r).unwrap();
            if p==5 && matches!(t.abc,[-1,-3,7]|[1,-3,-7]|[0,5,7]|[0,5,-7]) {
                println!("  L12 {id}{sign} abc={:?} r={} plane={plane} hyper={hyper}",t.abc,t.r);
            }
            if i%2==1 {continue;}
            let side=|j:usize| usize::from(mark[j].is_some() || ext[j].is_some());
            let planes=side(i)+side(i+1);
            let hyper=usize::from(hyp[i].is_some());
            let row=&mut stats[(2*(a%2)+b.rem_euclid(2)) as usize];
            row[0]+=1;
            row[1]+=planes;
            row[2]+=2*hyper;
            row[3]+=usize::from(planes>0);
            row[4]+=usize::from(planes==2);
            row[5]+=hyper*usize::from(planes>0);
            row[6]+=hyper*planes;
            row[7]+=usize::from(planes==0 && hyper==1);
            row[8]+=usize::from(planes==0 && hyper==0);
            assert!(planes+hyper>0);
        }
        let mut sum=[0;9];
        for (i,row) in stats.iter().enumerate() {
            println!("  parity={}{} {row:?}",i/2,i%2);
            for j in 0..9 { sum[j]+=row[j]; }
        }
        println!("  total={sum:?}");
    }
}
