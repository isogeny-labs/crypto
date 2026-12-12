//! Independent equation verifier. Does not load the search field or geometry modules.
use std::collections::BTreeSet;
type U=usize;
type I=i64;
type Counts=[I;3];

struct Field { q:U, plus:Vec<U>, times:Vec<U>, square:Vec<I> }
fn digits(mut x:U,p:U,d:U)->Vec<U> {
    let mut v=vec![];
    for _ in 0..d { v.push(x%p); x/=p; }
    v
}
impl Field {
    fn new(p:U,n:U)->Self {
        let q=p.pow(n as u32);
        let mut plus=vec![0;q*q];
        for i in 0..q {
            for j in 0..q {
                let mut d=1;
                while d<q {
                    plus[i*q+j]+=((i/d%p+j/d%p)%p)*d;
                    d*=p;
                }
            }
        }
        // Find a quotient in which multiplication by T cycles through every
        // nonzero element, so every nonzero residue is a unit.
        for code in (1..q).rev() {
            let coeffs=digits(code,p,n);
            let mut pow=vec![];
            let mut x=1;
            let mut seen=vec![false;q];
            while x!=0 && !seen[x] {
                seen[x]=true;
                pow.push(x);
                let lead=x/(q/p);
                let red=coeffs.iter().rev().fold(0,|z,v|z*p+(lead*v)%p);
                x=plus[(x*p%q)*q+red];
            }
            if x!=1 || pow.len()!=q-1 {continue;}
            let mut times=vec![0;q*q];
            for i in 0..q-1 {
                for j in 0..q-1 {
                    times[pow[i]*q+pow[j]]=pow[(i+j)%(q-1)];
                }
            }
            let mut square=vec![0;q];
            for y in 0..q { square[times[y*q+y]]+=1; }
            println!("  q={q} generator_power={coeffs:?}");
            return Self{q,plus,times,square};
        }
        unreachable!()
    }
    fn add(&self,a:U,b:U)->U { self.plus[self.q*a+b] }
    fn mul(&self,a:U,b:U)->U { self.times[self.q*a+b] }
    fn polynomial(&self,v:&[U],x:U)->U {
        let mut val=0;
        for &c in v.iter().rev() { val=self.add(self.mul(val,x),c); }
        val
    }
    fn plane(&self,poly:&[U])->I {
        let terms:Vec<(U,U,U,U)>=(0..=4).flat_map(|d|
            (0..=d).map(move |i|(i,d-i,4-d))
        ).zip(poly).filter_map(|((i,j,k),&a)| (a!=0).then_some((i,j,k,a))).collect();
        let powers:Vec<_>=(0..self.q).map(|x|{
            let s=self.mul(x,x);
            [1,x,s,self.mul(s,x),self.mul(s,s)]
        }).collect();
        let eval=|x:U,y:U,z:U|->I {
            let mut sum=0;
            for &(i,j,k,a) in &terms {
                if z==0 && k>0 {continue;}
                sum=self.add(sum,self.mul(a,self.mul(powers[x][i],powers[y][j])));
            }
            I::from(sum==0)
        };
        let mut count=eval(0,1,0);
        for y in 0..self.q {
            count+=eval(1,y,0);
            for x in 0..self.q { count+=eval(x,y,1); }
        }
        count
    }
    fn hyper(&self,f:&[U])->I {
        let mut count=if f.len()==8 {1} else {self.square[*f.last().unwrap()]};
        for x in 0..self.q {
            count+=self.square[self.polynomial(f,x)];
        }
        count
    }
}
fn rank(p:U,mut rows:Vec<Vec<U>>)->U {
    let mut k=0;
    for c in 0..rows[0].len() {
        let Some(i)=(k..rows.len()).find(|&j|rows[j][c]!=0) else {continue};
        rows.swap(i,k);
        for j in k+1..rows.len() {
            let (a,b)=(rows[k][c],rows[j][c]);
            if b==0 {continue;}
            for t in c..rows[j].len() {
                rows[j][t]=(a*rows[j][t]+(p-b)*rows[k][t])%p;
            }
        }
        k+=1;
    }
    k
}
fn monomials(d:U)->Vec<[U;3]> {
    (0..=d).flat_map(|x|(0..=d-x).map(move |y|[x,y,d-x-y])).collect()
}
fn check_smooth(p:U,f:&[U]) {
    assert_eq!(f.len(),15);
    // Degree-eight gradient span by coefficient matching, with x-major row order.
    let mut rows=Vec::new();
    for exp in monomials(8) {
        let mut row=Vec::new();
        for m in monomials(5) {
            for j in 0..3 {
                if (0..3).any(|k| exp[k]<m[k]) {row.push(0); continue;}
                let mut e=[0;3];
                for k in 0..3 { e[k]=exp[k]-m[k]; }
                e[j]+=1;
                let d=4-e[2];
                row.push(f[d*(d+1)/2+e[0]]*e[j]%p);
            }
        }
        rows.push(row);
    }
    assert_eq!(rank(p,rows),45);
}
fn check_branch(p:U,f:&[U]) {
    assert!([8,9].contains(&f.len()) && f.last().unwrap()!=&0);
    let d=f.len()-1;
    let mut rows=Vec::new();
    let derivative:Vec<_>=(1..=d).map(|k|k*f[k]%p).collect();
    for v in [f,derivative.as_slice()] {
        for i in 0..=2*d-1-v.len() {
            let mut row=vec![0;2*d-1];
            row[i..i+v.len()].copy_from_slice(v);
            rows.push(row);
        }
    }
    assert_eq!(rank(p,rows),2*d-1);
}
fn effective(p:I,[x,y,z]:Counts)->I {
    assert!(x>=0 && y>=x && z>=x && (y-x)%2==0 && (z-x)%3==0);
    x*(x+1)*(x+2)/6+x*(y-x)/2+(z-x)/3-p*x
}
fn verify_counts(p:I,n:Counts,abc:Counts,r:I) {
    let [x,y,z]=n;
    let a=x-p-1;
    let b=(y-p*p-1+a*a)/2;
    let c=(z-p.pow(3)-1-a.pow(3)+3*a*b)/3;
    assert_eq!([a,b,c],abc);
    assert_eq!(2*b,y-p*p-1+a*a);
    assert_eq!(3*c,z-p.pow(3)-1-a.pow(3)+3*a*b);
    assert_eq!(effective(p,n),r);
}
fn decode(s:&str,p:U)->Vec<U> {
    s.chars().map(|c| c.to_digit(p as u32).unwrap() as U).collect()
}

// Secondary hyperelliptic census using the two possible branch partitions.
fn normalized(fields:&[Field],targets:&BTreeSet<Counts>)->BTreeSet<Counts> {
    let p=fields[0].q;
    let cubic=(0..p.pow(3)).map(|k|{
        let mut f=digits(k,p,3);
        f.push(1);
        f
    }).find(|f|(0..p).all(|x| fields[0].polynomial(f,x)!=0)).unwrap();
    let mut result=BTreeSet::new();
    let mut irreducible=[0;2];
    for (i,d) in [5,7].into_iter().enumerate() {
        'next: for code in 0..p.pow(d) {
            let mut f=digits(code,p,d as U);
            f.push(1);
            let mut n=[0;3];
            for (k,e) in fields.iter().enumerate() {
                n[k]=if d==5 {2} else {1};
                for x in 0..e.q {
                    let t=e.polynomial(&f,x);
                    if t==0 && (d==7 || k<2) {continue 'next;}
                    let h=if d==5 {e.mul(t,e.polynomial(&cubic,x))} else {t};
                    n[k]+=e.square[h];
                }
            }
            irreducible[i]+=1;
            let twist=[2*(p as I+1)-n[0],n[1],2*(p.pow(3) as I+1)-n[2]];
            for y in [n,twist] {
                if targets.contains(&y) {result.insert(y);}
            }
        }
        assert_eq!(irreducible[i],(p.pow(d)-p)/(d as U));
    }
    println!("  fixed_cubic={cubic:?} irreducible_5_7={irreducible:?} normalized_signs={}",result.len());
    result
}
fn main() {
    let csv=std::fs::read_to_string("signs.csv").unwrap();
    for p in [5_usize,7] {
        let fields:Vec<_>=(1..=3).map(|n|Field::new(p,n)).collect();
        let mut targets=BTreeSet::new();
        let mut hyper=BTreeSet::new();
        let mut planes=0;
        let mut same=0;
        let mut previous=None;
        for s in csv.lines().skip(1) {
            let cols:Vec<_>=s.split(',').collect();
            assert_eq!(cols.len(),13);
            let v=|i:U|cols[i].parse::<I>().unwrap();
            if v(0)!=p as I {continue;}
            let (pp,abc,n,r,t)=(p as I,[v(3),v(4),v(5)],[v(6),v(7),v(8)],v(9),v(10));
            let [a,b,c]=abc;
            assert!(targets.insert(n) && c%pp!=0);
            assert_eq!(r,pp.pow(3)+1+a*(pp*pp+1)+b*(pp+1)+c);
            assert_eq!(t,pp.pow(3)+1-a*(pp*pp+1)+b*(pp+1)-c);
            for order in [r,t] {
                assert!(order>1 && (2..order).all(|k| order%k!=0));
            }
            let expected=[pp+1+a,pp*pp+1+2*b-a*a,pp.pow(3)+1+3*c-3*a*b+a.pow(3)];
            assert_eq!(n,expected);
            if cols[2]=="+" {
                assert!(previous.is_none() && (a>0 || (a==0 && c>0)));
                previous=Some((v(1),[-a,b,-c],t,r));
            } else {
                assert_eq!(cols[2],"-");
                assert_eq!(previous.take(),Some((v(1),abc,r,t)));
            }
            if cols[11]!="-" {
                let f=decode(cols[11],p);
                check_smooth(p,&f);
                let actual=std::array::from_fn(|k|fields[k].plane(&f));
                assert_eq!(actual,n);
                verify_counts(pp,actual,abc,r);
                planes+=1;
            }
            if cols[12]!="-" {
                let f=decode(cols[12],p);
                check_branch(p,&f);
                let actual=std::array::from_fn(|k|fields[k].hyper(&f));
                assert_eq!(actual,n);
                verify_counts(pp,actual,abc,r);
                let other=[2*(pp+1)-n[0],n[1],2*(pp.pow(3)+1)-n[2]];
                assert_eq!(effective(pp,other),t);
                assert!(hyper.insert(n));
                if cols[11]!="-" {same+=1;}
            }
        }
        assert!(previous.is_none() && !targets.is_empty());
        assert_eq!(normalized(&fields,&targets),hyper);
        println!("p={p} targets={} plane={planes} hyper={} same_polynomial={same}",targets.len(),hyper.len());
    }
}
