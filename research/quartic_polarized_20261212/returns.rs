pub mod intervals;
pub mod ideals;
use ideals::*;
use std::collections::{BTreeMap,BTreeSet};
type I=i64;
fn cm(q:I,a:I,b:I,c:I)->I {4*q*(b+q).pow(2)-(c+2*q*a).pow(2)}
fn real(q:I,a:I,b:I,c:I)->I {
    let h=a*a-3*(b-3*q);
    let j=2*a.pow(3)-9*a*(b-3*q)-54*q*a+27*c;
    (4*h.pow(3)-j*j)/27
}
fn kernel(mut n:I)->I {
    assert!(n>0);
    let mut k=2;
    while k*k<=n {
        while n%(k*k)==0 {n/=k*k;}
        k+=1;
    }
    n
}

fn coprime(l:I,mut x:Vec<I>,mut y:Vec<I>)->bool {
    while !y.is_empty(){
        let v=inverse(*y.last().unwrap() as Z,l as Z) as I;
        while x.len()>=y.len(){
            let k=x.len()-y.len();
            let c=x.last().unwrap()*v%l;
            for j in 0..y.len(){x[j+k]=(x[j+k]-c*y[j]).rem_euclid(l);}
            while x.last()==Some(&0){x.pop();}
        }
        (x,y)=(y,x);
    }
    x.len()==1
}
// All products of complementary cubic halves indexed by the three high coefficients.
fn products(p:I,l:I)->BTreeSet<[I;3]>{
    let mut out=BTreeSet::new();
    if p==l {return out;}
    for u in 0..l {for v in 0..l {for w in 1..l {
        let inv=inverse(w as Z,l as Z) as I;
        let (r,s,t)=(p*v*inv%l,p*p*u*inv%l,p*p*p*inv%l);
        if coprime(l,vec![w,v,u,1],vec![t,s,r,1]){
            out.insert([(u+r)%l,(v+s+u*r)%l,(w+t+u*s+v*r)%l]);
        }
    }}}
    out
}

fn main(){
    let mut input=Vec::new();
    let mut found=BTreeSet::new();
    let mut csv=String::from("p,id,H,l,max_length,first_possible_q,forced\n");
    for p in [5,7,11,13,17] {for c in cases(p) {
        let (a,b,d)=(c.a as I,c.b as I,c.c as I);
        let key=(kernel(cm(p as I,a,b,d)),kernel(real(p as I,a,b,d)));
        input.push((c,[a,b,d],key));
    }}
    for l in [2_i64,3,5,7,11,13] {
        let by_p:BTreeMap<_,_>=[5,7,11,13,17].map(|p|(p as Z,products(p,l))).into();
        let eligible:Vec<_>=input.iter().filter(|(c,abc,_)|
            by_p[&c.p].contains(&abc.map(|v|v.rem_euclid(l)))).collect();
        let keys:BTreeSet<_>=eligible.iter().map(|e|e.2).collect();
        let mut possible=BTreeMap::new();
        let mut q=l;
        let mut cap=0;
        while q<=64 {
            cap+=1;
            let mut wanted=BTreeMap::new();
            for &(nk,dk) in &keys {
                for i in 1..=((4*q).pow(3)/nk).isqrt() {
                    wanted.entry(nk*i*i).or_insert_with(Vec::new).push((nk,dk));
                }
                for w in 0..=(4*q-1).isqrt(){
                    if w%l!=0 && kernel(4*q-w*w)==nk { possible.entry((nk,dk)).or_insert(q); }
                }
            }
            let mut count=0;
            for a in 0..=(36*q).isqrt(){
                for b in -15*q..=15*q {
                    let col=intervals::column(q,a,b);
                    assert_eq!(col,intervals::sturm_column(q,a,b));
                    let Some((lo,hi))=col else {continue;};
                    for c in lo..=hi {
                        if c%l==0 {continue;}
                        count+=1;
                        let m=cm(q,a,b,c);
                        assert!(m>0 && m<=(4*q).pow(3));
                        if let Some(list)=wanted.get(&m){
                            let det=kernel(real(q,a,b,c));
                            for &key in list {if det==key.1 {possible.entry(key).or_insert(q);}}
                        }
                    }
                }
            }
            println!("l={l} q={q} candidates={count}");
            q*=l;
        }
        let mut short=[0;2];
        let mut yes=[0;2];
        for &(c,_,key) in &eligible {
            let i=(c.a%2) as usize;
            let first=possible.get(key).copied().unwrap_or(0);
            let ok=c.h<=cap && (first==0 || first>l.pow(c.h as u32));
            short[i]+=usize::from(c.h<=cap);
            yes[i]+=usize::from(ok);
            if ok {found.insert((c.p,c.id));}
            csv.push_str(&format!("{},{},{},{l},{cap},{first},{ok}\n",c.p,c.id,c.h));
        }
        println!("l={l} eligible={} within_bound={short:?} forced={yes:?}",eligible.len());
    }
    std::fs::write("returns.csv",csv).unwrap();
    for p in [5,7,11,13,17] {for i in [0,1]{
        let n=input.iter().filter(|(c,_,_)|c.p==p && c.a%2==i && found.contains(&(p,c.id))).count();
        println!("p={p} parity={i}1 forced={n}");
    }}
    println!("union={}",found.len());
}
