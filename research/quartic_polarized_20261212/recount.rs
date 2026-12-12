//! Independent equation verifier. Does not load the search field or geometry modules.
include!("lib.rs");
use std::collections::{BTreeSet,BTreeMap};
type I=i64;
type Counts=[I;3];



struct Check {
    packed:Vec<U>, back:Vec<U>, log:Vec<U>, pow:Vec<U>,
    square:Vec<I>, xs:Vec<(U,U)>,
}
fn expand(mut x:U,p:U,d:U)->Vec<U> {
    let mut v=vec![];
    for _ in 0..d { v.push(x%p); x/=p; }
    v
}
impl Check {
    fn new(p:U,n:U)->Self {
        let q=p.pow(n as u32);
        let packed:Vec<_>=(0..q).map(|i|expand(i,p,n).iter().rev().fold(0,|a,&v|2*p*a+v)).collect();
        let back:Vec<_>=(0..(2*p).pow(n as u32)).map(|i|expand(i,2*p,n).iter().rev().fold(0,|a,&v|p*a+v%p)).collect();
        // Find a quotient in which multiplication by T cycles through every
        // nonzero element, so every nonzero residue is a unit.
        for code in (1..q).rev() {
            let coeffs=expand(code,p,n);
            let mut pow=vec![];
            let mut x=1;
            let mut seen=vec![false;q];
            while x!=0 && !seen[x] {
                seen[x]=true;
                pow.push(x);
                let lead=x/(q/p);
                let red=coeffs.iter().rev().fold(0,|z,v|z*p+(lead*v)%p);
                x=back[packed[x*p%q]+packed[red]];
            }
            if x!=1 || pow.len()!=q-1 {continue;}

            let mut log=vec![0;q];
            for (i,&v) in pow.iter().enumerate(){log[v]=i;}
            pow.extend_from_within(..);
            let mut square=vec![0;q];
            square[0]=1;
            for i in 0..q-1 {square[pow[2*i]]+=1;}
            let mut xs=vec![(0,1)];
            let mut used=vec![false;q-1];
            for i in 0..q-1 {
                if used[i] {continue;}
                let (mut j,mut count)=(i,0);
                while !used[j] {
                    used[j]=true;
                    count+=1;
                    j=j*p%(q-1);
                }
                assert!(j==i && (count==1 || count==n));
                xs.push((pow[i],count));
            }
            println!("  q={q} generator_power={coeffs:?}");
            return Self{packed,back,log,pow,square,xs};
        }
        unreachable!()
    }
    fn add(&self,a:U,b:U)->U {self.back[self.packed[a]+self.packed[b]]}
    fn mul(&self,a:U,b:U)->U {
        if a==0 || b==0 {0} else {self.pow[self.log[a]+self.log[b]]}
    }
    fn polynomial(&self,v:&[U],x:U)->U {
        v.iter().rev().fold(0,|z,&a|self.add(a,self.mul(z,x)))
    }

    fn fiber_sum(&self, f:&[U], cubic:&[U])->Option<I> {
        let mut total=if cubic.is_empty(){1}else{2};
        for &(x,wt) in &self.xs {
            let y=self.polynomial(f,x);
            if y==0 {return None;}
            let value=if cubic.is_empty(){y}else{self.mul(y,self.polynomial(cubic,x))};
            total+=self.square[value]*(wt as I);
        }
        Some(total)
    }
}

type Matrix=[U;4];
// f((ax+b)/(cx+d)) times (cx+d)^deg, scaled to monic.
fn image(p:U,f:&[U],[a,b,c,d]:Matrix)->Vec<U> {
    let n=f.len();
    let mut result=vec![0;n];
    for (i,&k) in f.iter().enumerate() {
        let mut w=vec![0;n];
        w[0]=k;
        for j in 0..n-1 {
            let (s,t)=if j<i {(a,b)}else{(c,d)};
            for h in (1..=j+1).rev(){w[h]=(t*w[h]+s*w[h-1])%p;}
            w[0]=w[0]*t%p;
        }
        for j in 0..n {result[j]=(result[j]+w[j])%p;}
    }
    let inv=power(result[n-1],p-2,p);
    assert!(inv>0);
    result.iter_mut().for_each(|v|*v=*v*inv%p);
    result
}
fn subgroup(p:U,cubic:&[U])->Vec<Matrix>{
    let mut out=vec![];
    for k in 1..p.pow(4) {
        let m:Matrix=expand(k,p,4).try_into().unwrap();
        let [a,b,c,d]=m;
        if (a*d+p*p-b*c)%p!=0 && m.iter().find(|&&u|u!=0)==Some(&1) && image(p,cubic,m)==cubic {
            out.push(m);
        }
    }
    assert_eq!(out.len(),3);
    out
}

fn run(p:U,expected:U) {
    let field:Vec<_>=(1..=3).map(|n|Check::new(p,n)).collect();
    let cubic=(0..p.pow(3)).rev().map(|k|{
        let mut f=expand(k,p,3); f.push(1); f
    }).find(|f|(0..p).all(|x|field[0].polynomial(f,x)!=0)).unwrap();
    let g=subgroup(p,&cubic);
    let list=targets::list(p as i64);
    let keys:BTreeMap<Counts,U>=list.iter().enumerate().map(|(k,t)|(t.n,k/2)).collect();
    let mut hits=vec![0;list.len()/2];
    let mut weighted=hits.clone();
    let mut fixed=hits.clone();
    for d in [5,7] {
        let factor=if d==5 {&cubic[..]} else {&[]};
        let (mut all,mut reduced,mut exceptional)=(0,0,0);
        'model: for k in 0..p.pow(if d==7 && p==7 {6}else{5}) {
            let mut f=expand(k,p,if d==7 && p==7 {6}else{5});
            if d==7 { f.insert(0,1); if p!=7 {f.push(0);} }
            f.push(1);
            let Some(x)=field[0].fiber_sum(&f,factor) else {continue;};
            let mut weight=1;
            if d==5 || p==7 {
                let mut orbit=BTreeSet::new();
                let matrices=if d==5 {g.clone()} else {
                    (0..p).map(|b|[field[0].polynomial(&f,b),b,0,1]).collect()
                };
                for m in matrices {
                    let v=image(p,&f,m);
                    if v<f {continue 'model;}
                    orbit.insert(v);
                }
                assert!(orbit.contains(&f));
                weight=orbit.len();
            }
            let Some(y)=field[1].fiber_sum(&f,factor) else {continue;};
            let Some(z)=field[2].fiber_sum(&f,factor) else {continue;};
            assert!(if d==5 {weight==3} else {weight==1 || (p==7 && weight==7)});
            let extra=U::from(d==7 && p==7 && weight==1);
            exceptional+=extra;
            reduced+=1;
            all+=weight;
            if let Some(&id)=keys.get(&[x,y,z]) {
                assert_eq!(list[id*2].abc[0]%2,i64::from(d==7));
                hits[id]+=1; weighted[id]+=weight; fixed[id]+=extra;
            }
        }
        let mass=all*if d==5 {1}else if p==7 {6}else{p*(p-1)};
        assert_eq!(mass,(p.pow(d)-p)/(d as U));
        assert_eq!(exceptional,U::from(d==7 && p==7));
        println!("p={p} d={d} mass={mass} normalized={all} classes={reduced} exceptional={exceptional}");
    }
    let raw=std::fs::read_to_string(format!("freq{p}.csv")).unwrap();
    let counts:Vec<U>=raw.lines().map(|s|s.parse().unwrap()).collect();
    assert_eq!(counts,weighted);
    let mut csv=String::from("p,id,a,b,c,H,models,exceptional\n");
    for (i,&h) in hits.iter().enumerate(){
        if h==0 {continue;}
        let [a,b,c]=list[2*i].abc;
        assert!(b%2!=0);
        let mult=if a%2==0 {3} else if p==7 {7} else {1};
        assert_eq!(weighted[i],mult*(h-fixed[i])+fixed[i]);
        csv.push_str(&format!("{p},{},{a},{b},{c},{h},{},{}\n",i+1,weighted[i],fixed[i]));
    }
    assert_eq!(csv.lines().count(),expected+1);
    std::fs::write(format!("counts{p}.csv"),csv).unwrap();
}
fn main(){for (p,h) in [(5,44),(7,65),(11,360),(13,421),(17,1044)] {run(p,h);}}
