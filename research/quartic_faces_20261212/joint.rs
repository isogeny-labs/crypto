type V=[usize;6];
fn permutations(q:usize)->Vec<Vec<usize>> {
    let mut ids=vec![usize::MAX;q.pow(6)];
    let mut points=vec![];
    let key=|x:V|x.iter().fold(0,|v,&d|v*q+d);
    for mut j in 1..ids.len() {
        let x:V=std::array::from_fn(|_|{let t=j%q;j/=q;t});
        if x.iter().find(|&&t|t!=0)==Some(&1) {
            ids[key(x)]=points.len();
            points.push(x);
        }
    }
    [(0,1,2),(2,3,2),(1,0,2),(0,1,4)].map(|(a,b,m)|{
        points.iter().map(|&v|{
            let mut x=v;
            x[a]=(x[a]+m*x[b])%q;
            let first=x.iter().copied().find(|&t|t!=0).unwrap();
            let k=(1..q).find(|k|k*first%q==1).unwrap();
            let i=ids[key(x.map(|t|t*k%q))];
            assert!(i<points.len());
            i
        }).collect()
    }).into()
}
fn graph(a:&[usize],b:&[usize],e:u32)->usize {
    let n=a.len();
    let mut seen=vec![false;n.pow(e)];
    let mut count=0;
    for i in 0..seen.len() {
        if seen[i] { continue; }
        let mut stack=vec![i];
        count+=1;
        while let Some(x)=stack.pop(){
            if seen[x] {continue;}
            seen[x]=true;
            for g in [a,b] {
                let y=if e==1 {g[x]} else {g[x/n]*n+g[x%n]};
                if !seen[y] {stack.push(y);}
            }
        }
    }
    count
}
fn lines(q:usize,n:u32)->usize {(q.pow(n)-1)/(q-1)}
fn block(q:usize,e:u32)->usize {
    let (mut sum,mut order)=(0,0);
    for a in 0..q {for b in 0..q {for c in 0..q {for d in 0..q {
        if (a*d+q*q-b*c)%q!=1 {continue;}
        let mut fixed=0;
        for s in 1..q {
            let dim=if a==s&&d==s&&b==0&&c==0 {2}
            else if ((a+q-s)*(d+q-s)+q*q-b*c)%q==0 {1} else {0};
            fixed+=lines(q,dim+4*u32::from(s==1));
        }
        sum+=fixed.pow(e);
        order+=1;
    }}}}
    assert_eq!(order,q*(q*q-1));
    assert_eq!(sum%order,0);
    sum/order
}
fn main(){
    for q in [3usize,5] {
        let p=permutations(q);
        for e in 1..=if q==3 {2} else {1} {
            let x=graph(&p[0],&p[1],e);
            let y=graph(&p[0],&p[2],e);
            let z=graph(&p[0],&p[0],e);
            let f=|k|lines(q,k).pow(e);
            assert_eq!(x*q*q,f(6)+2*(q-1)*f(5)+(q-1).pow(2)*f(4));
            assert_eq!(y,block(q,e));
            assert_eq!(z*q,f(6)+(q-1)*f(5));
            assert_eq!(graph(&p[0],&p[3],e),z);
            assert!(z>x && z>y);
            println!("q={q} e={e} joint={x} block={y} dependent={z}");
        }
    }
}
