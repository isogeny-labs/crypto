type Point=[usize;6];
fn code(x:Point,q:usize)->usize {x.iter().fold(0,|s,&a|s*q+a)}
fn lines(q:usize,cluster:usize)->Vec<usize> {
    let mut pts=vec![];
    let mut ids=vec![usize::MAX;q.pow(6)];
    for mut j in 1..ids.len() {
        let x=std::array::from_fn(|_|{let a=j%q;j/=q;a});
        if x.iter().find(|&&i|i!=0)==Some(&1) {
            ids[code(x,q)]=pts.len();
            pts.push(x);
        }
    }
    let mut perm=vec![];
    for mut x in pts {
        if cluster==0 {x[0]=(x[0]+2*q-2*x[1])%q;}
        else {
            for _ in 0..cluster {
                for i in (0..cluster-1).rev() {
                    let a=if i>0 {x[i-1]} else {0};
                    x[i]=(x[i]+a+q-x[i+1])%q;
                }
            }
        }
        let first=x.iter().copied().find(|&a|a!=0).unwrap();
        let inv=(1..q).find(|i|i*first%q==1).unwrap();
        perm.push(ids[code(x.map(|a|a*inv%q),q)]);
    }
    let mut sorted=perm.clone();
    sorted.sort_unstable();
    assert!(sorted.into_iter().eq(0..perm.len()));
    perm
}
fn cycles(a:&[usize],b:&[usize])->[usize;16] {
    let mut seen=vec![false;a.len()*b.len()];
    let mut c=[0;16];
    for i in 0..seen.len() {
        if seen[i] {continue;}
        let (mut j,mut k)=(i/b.len(),i%b.len());
        let mut len=0;
        while !seen[j*b.len()+k] {
            seen[j*b.len()+k]=true;
            j=a[j];k=b[k];len+=1;
        }
        assert_eq!(j*b.len()+k,i);
        c[len]+=1;
    }
    c
}
fn count(q:u64,e:u32)->u64 {
    let n=(q.pow(6)-1)/(q-1);
    let f=n-q.pow(5);
    f.pow(e)+(n.pow(e)-f.pow(e))/q
}
fn gcd(mut a:u64,mut b:u64)->u64 {
    while b!=0 {(a,b)=(b,a%b);}
    a
}
// Base 10^9, most significant limb first.
#[derive(Eq,Ord,PartialEq,PartialOrd)]
struct Big(usize,Vec<u64>);
impl Big {
    fn one()->Self {Self(1,vec![1])}
    fn times(&mut self,m:u64) {
        let mut carry=0;
        for x in self.1.iter_mut().rev() {
            let t=(*x as u128)*(m as u128)+carry;
            *x=(t%1_000_000_000) as u64;
            carry=t/1_000_000_000;
        }
        while carry>0 {
            self.1.insert(0,(carry%1_000_000_000) as u64);
            carry/=1_000_000_000;
        }
        self.0=self.1.len();
    }
}
fn family(p:&[u64],k:u32) {
    let masks:Vec<_>=(1usize..1<<p.len()).filter(|m|m.count_ones()==k).collect();
    let product=|m:usize,offset:u64|p.iter().enumerate().filter(|(i,_)|m>>i&1!=0)
        .map(|(_,q)|q-offset).product::<u64>();
    let (mut total,mut diag,mut fail)=(0,0,0);
    for &a in &masks {
        for &b in &masks {
            let g=gcd(product(a,0),product(b,0));
            total+=g;
            if a==b {diag+=g;}
            let mut actual=Big::one();
            let mut naive=Big::one();
            for (i,&q) in p.iter().enumerate() {
                let e=(((a>>i)&1)+((b>>i)&1)) as u32;
                if e==0 {continue;}
                actual.times(count(q,e));
                naive.times(3*q.pow(4*e));
            }
            if actual>naive {fail+=1;}
            naive.times(g);
            assert!(actual<=naive);
        }
    }
    let (mut all,mut same)=(0,0);
    for d in 0..1<<p.len() {
        let c=masks.iter().filter(|&&m|m&d==d).count() as u64;
        let phi=product(d,1);
        all+=phi*c*c;same+=phi*c;
    }
    assert_eq!((all,same),(total,diag));
    assert!(fail>0);
    println!("k={k} products={} diagonal={diag} off_diagonal={} naive_failures={fail}",masks.len(),total-diag);
}
fn main() {
    for q in [2usize,3,5,7] {
        let a=lines(q,0);
        let c=cycles(&a,&[0]);
        let n=(q.pow(6)-1)/(q-1);
        assert_eq!(a.len(),n);
        for k in [2,4,6] {assert_eq!(c,cycles(&lines(q,k),&[0]));}
        let o=count(q as u64,1) as usize;
        if q==2 {assert_eq!(c[1],n);assert_ne!(o,n);}
        else {
            assert_eq!(c[1],n-q.pow(5));assert_eq!(c[q],q.pow(4));
            assert_eq!(c.iter().sum::<usize>(),o);
        }
        println!("q={q} fixed={} cycles_of_length_q={} odd_prediction={o}",c[1],c[q]);
        if q==3 || q==5 {
            let pair=cycles(&a,&a).iter().sum::<usize>();
            assert_eq!(pair,count(q as u64,2) as usize);
            assert!(pair>o*o);
            println!("q={q} pair_orbits={pair} independent={}",o*o);
        }
    }
    let mixed=cycles(&lines(3,0),&lines(5,0)).iter().sum::<usize>();
    assert_eq!(mixed as u64,count(3,1)*count(5,1));
    println!("mixed={mixed}");
    let primes=[7,11,13,17,19,23,29,31,37];
    family(&primes[..8],3);family(&primes,4);
}
