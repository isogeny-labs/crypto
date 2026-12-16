use std::collections::HashMap;
type V = [i32; 6];
fn vector(mut n: i32, q: i32) -> V {
    std::array::from_fn(|_| { let x=n%q; n/=q; x })
}
fn dot(a: V,b: V,q: i32) -> i32 {
    (0..3).map(|i| a[i]*b[i+3]-a[i+3]*b[i]).sum::<i32>().rem_euclid(q)
}
fn scale(a: V,x: i32,q: i32) -> V { a.map(|v| (v*x).rem_euclid(q)) }
fn inv(x:i32,q:i32)->i32 { (1..q).find(|y| (x*y)%q==1).unwrap() }
fn unit(v: V,q: i32)->V {
    scale(v,inv(v.into_iter().find(|&x| x!=0).unwrap(),q),q)
}
fn lines(q:i32)->Vec<V> {
    (1..q.pow(6)).map(|i| vector(i,q)).filter(|v| *v==unit(*v,q)).collect()
}
fn dirs()->Vec<V> {
    let mut a=vec![];
    for i in 0..6 {a.push(std::array::from_fn(|j| (i==j) as i32));}
    for i in 0..6 {for j in i+1..6 {a.push(std::array::from_fn(|k| (k==i||k==j) as i32));}}
    a
}
fn trans(v:V,d:V,q:i32)->V {
    let f=dot(v,d,q);
    std::array::from_fn(|i| (v[i]+d[i]*f)%q)
}
fn components(n:usize,ops:usize,act:impl Fn(usize,usize)->usize)->Vec<Vec<usize>> {
    let mut seen=vec![false;n];
    let mut result=vec![];
    for i in 0..n {
        if seen[i] {continue}
        let mut orb=vec![i];
        seen[i]=true;
        let mut head=0;
        while head<orb.len() {
            for g in 0..ops {
                let j=act(orb[head],g);
                if !seen[j] {seen[j]=true;orb.push(j);}
            }
            head+=1;
        }
        result.push(orb);
    }
    result
}
fn pairs(q:i32)->Vec<Vec<usize>> {
    let l=lines(q);
    let n=l.len();
    let index:HashMap<_,_>=l.iter().enumerate().map(|(i,&v)|(v,i)).collect();
    let ops:Vec<Vec<_>>=dirs().into_iter().map(|d| l.iter().map(|&v| index[&unit(trans(v,d,q),q)]).collect()).collect();
    let orbs=components(n*n,ops.len(),|i,g| ops[g][i/n]*n+ops[g][i%n]);
    let kind=|i:usize| if i/n==i%n {0} else if dot(l[i/n],l[i%n],q)==0 {1} else {2};
    let mut sizes=[0;3];
    for o in &orbs {
        let k=kind(o[0]);
        assert!(o.iter().all(|&i| kind(i)==k));
        sizes[k]+=o.len();
    }
    let plane=((q.pow(5)-1)/(q-1)) as usize;
    assert_eq!(n,plane+q.pow(5) as usize);
    assert_eq!(sizes,[n,n*(plane-1),n*(n-plane)]);
    assert_eq!(orbs.len(),3);
    assert!(components(n,1,|i,_|index[&unit(scale(l[i],q-1,q),q)]).len()>1);
    println!("q={q} lines={n} orbits={} pair_sizes={sizes:?} scalar_orbits={n}",orbs.len());
    ops
}
fn joint() {
    let a=pairs(2);
    let b=pairs(3);
    let n=b[0].len();
    let orbs=components(n*a[0].len(),a.len()*2,|i,g|{
        let mut z=i;
        for _ in 0..2+g%2 {z=a[g/2][z/n]*n+b[g/2][z%n];}
        if g%2==0 {assert_eq!(z/n,i/n)} else {assert_eq!(z%n,i%n)}
        z
    });
    assert_eq!(orbs.len(),1);
    println!("joint_lines={} orbits={}",orbs[0].len(),orbs.len());
}
// Matrices use images of basis vectors as columns.
type Matrix=[V;6];
fn kernel(mut a:Matrix,x:i32,q:i32)->u32 {
    for i in 0..6 {a[i][i]=(a[i][i]-x).rem_euclid(q);}
    let mut k=0;
    for c in 0..6 {
        if let Some(i)=(k..6).find(|&j|a[j][c]!=0) {
            a.swap(i,k);
            let r=scale(a[k],inv(a[k][c],q),q);
            for row in &mut a[k+1..] {
                let t=row[c];
                for j in c..6 {row[j]=(row[j]-t*r[j]).rem_euclid(q);}
            }
            k+=1;
        }
    }
    (6-k) as u32
}
// Expand det(XI-A) by assigning one row to each successive column.
fn characteristic(a:Matrix,q:i32)->[i32;7] {
    let mut dp=[[0;7];64];
    dp[0][0]=1;
    for mask in 0usize..63 {
        let k=mask.count_ones() as usize;
        for j in 0..6 {
            if mask&(1<<j)!=0 {continue}
            let next=mask|(1<<j);
            let sign=if (mask>>(j+1)).count_ones()%2==0 {1} else {-1};
            for i in 0..=k {
                let t=sign*dp[mask][i];
                dp[next][i]=(dp[next][i]-t*a[k][j]).rem_euclid(q);
                if j==k {dp[next][i+1]=(dp[next][i+1]+t).rem_euclid(q);}
            }
        }
    }
    assert_eq!(dp[63][6],1);
    dp[63]
}
fn degrees(mut f:Vec<i32>,q:i32)->usize {
    let mut g:Vec<_>=(1..f.len()).map(|i| (i as i32*f[i])%q).collect();
    loop {
        while g.last()==Some(&0) {g.pop();}
        if g.is_empty() {return f.len()-1}
        while f.len()>=g.len() {
            let c=f.last().unwrap()*inv(*g.last().unwrap(),q)%q;
            let offset=f.len()-g.len();
            for j in 0..g.len() {f[offset+j]=(f[offset+j]-c*g[j]).rem_euclid(q);}
            f.pop();
        }
        std::mem::swap(&mut f,&mut g);
    }
}
fn inspect(a:Matrix,l:&[V],q:i32,m:i32)->(usize,bool,bool) {
    for i in 0..6 {for j in 0..6 {
        let std=if i+3==j {1} else if j+3==i {-1} else {0};
        assert_eq!(dot(a[i],a[j],q),(m*std).rem_euclid(q));
    }}
    let mut tally=[0usize;5];
    for &v in l {
        let w:V=std::array::from_fn(|j|(0..6).map(|i| a[i][j]*v[i]).sum::<i32>()%q);
        let x=w[v.iter().position(|&t|t!=0).unwrap()];
        if w==scale(v,x,q) {tally[x as usize]+=1;}
    }
    let f=characteristic(a,q);
    let repeated=degrees(f.to_vec(),q)>0;
    let mut hit=false;
    for x in 1..q {
        let k=kernel(a,x,q);
        assert_eq!(tally[x as usize],((q.pow(k)-1)/(q-1)) as usize);
        let (mut y,mut dy)=(0,0);
        for &t in f.iter().rev() {dy=(x*dy+y)%q;y=(x*y+t)%q;}
        assert_eq!(y==0,k>0);
        if k>0 && dy!=0 {assert_ne!(x*x%q,m);assert_eq!(k,1);hit=true;}
        if k>0 && dy==0 {assert!(repeated);}
    }
    let lines=tally.iter().sum();
    if lines>0 && !hit {assert!(repeated);}
    (lines,hit,repeated)
}
fn matrices(q:i32) {
    let l=lines(q);
    let (mut count,mut hits,mut repeated,mut peak,mut false_pos)=(0,0,0,0,0);
    for m in 1..q {
        let mut a:Matrix=std::array::from_fn(|i|std::array::from_fn(|j| if i!=j {0} else if i<3 {1} else {m}));
        for (index,d) in std::iter::once([0;6]).chain(dirs()).enumerate() {
            a=a.map(|v| trans(v,d,q));
            let result=inspect(a,&l,q,m);
            assert_eq!(result,inspect(a.map(|v|scale(v,-1,q)),&l,q,m));
            let (n,h,r)=result;
            if index==0 && m==1 {assert_eq!(result,(l.len(),false,true));}
            count+=1; hits+=h as usize; repeated+=r as usize;
            peak=peak.max(n); false_pos+=(n>0 && !h) as usize;
        }
    }
    assert!(false_pos>0 && hits>0);
    println!("q={q} matrices={count} hits={hits} repeated={repeated} peak={peak} fixed_without_hit={false_pos}");
}
fn main() {
    joint();
    matrices(3); matrices(5);
    let (mut small,mut large)=(0,0);
    for mut n in 0..65536 {
        let a:[i32;8]=std::array::from_fn(|_|{let x=[0,1,2,8][n%4];n/=4;x});
        if a.iter().filter(|&&x|x>0).count()>2 {continue}
        if (a.iter().sum::<i32>()-8).abs()>=4 {small+=1;} else {
            assert!(a.iter().map(|x| x*x).sum::<i32>()>8);
            large+=1;
        }
    }
    let control=[1i32;8];
    assert!(control.iter().filter(|&&x|x!=0).count()>2);
    assert_eq!(control.iter().sum::<i32>(),8);
    assert_eq!(control.iter().map(|x| x*x).sum::<i32>(),8);
    println!("deviation={small} square_only={large} unsupported_control=1");
}
