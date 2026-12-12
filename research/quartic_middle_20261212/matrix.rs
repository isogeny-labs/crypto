pub type M=Vec<Vec<i64>>;
pub fn eye(n:usize)->M {
    (0..n).map(|i|(0..n).map(|j|i64::from(i==j)).collect()).collect()
}
pub fn dev(mut a:M)->M {
    for (i,r) in a.iter_mut().enumerate(){r[i]-=1;}
    a
}
pub fn mul(a:&M,b:&M)->M {
    a.iter().map(|r|{
        let mut v=vec![0;b[0].len()];
        for (i,&x) in r.iter().enumerate(){
            if x!=0 {for (z,&y) in v.iter_mut().zip(&b[i]){*z+=x*y;}}
        }
        v
    }).collect()
}
pub fn kron(a:&M,b:&M)->M {
    let mut m=vec![];
    for r in a {for s in b {
        m.push(r.iter().flat_map(|x|s.iter().map(move |y|x*y)).collect());
    }}
    m
}
pub fn cycle(n:usize,perm:impl Fn(usize)->usize)->M {
    let mut a=vec![vec![0;n];n];
    for i in 0..n {a[perm(i)][i]=1;}
    a
}
pub fn rank(mut a:M,p:i64)->usize {
    for r in &mut a {for x in r {*x=x.rem_euclid(p);}}
    let mut k=0;
    for j in 0..a[0].len(){
        let Some(i)=(k..a.len()).find(|&i|a[i][j]!=0) else {continue;};
        a.swap(i,k);let v=a[k].clone();
        for r in &mut a[k+1..]{
            let m=r[j];
            if m!=0 {for (x,y) in r.iter_mut().zip(&v){*x=(*x*v[j]-m*y).rem_euclid(p);}}
        }
        k+=1;
    }
    k
}
