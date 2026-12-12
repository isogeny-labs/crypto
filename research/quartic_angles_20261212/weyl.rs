use std::collections::BTreeMap;
type Z = i128;
type V = [i32; 3];
type Poly = BTreeMap<V, Z>;
const RHO: V = [3, 2, 1];

fn kernels(n: i32) -> Vec<Z> {
    let width = 2*(n-1);
    let mut c = vec![0; (2*width+1) as usize];
    for i in 0..n { for j in 0..n { for k in 0..n { for l in 0..n {
        c[(width+i+j-k-l) as usize] += 1;
    }}}}
    let tri = |i:i32| Z::from((n-i.abs()).max(0));
    for s in -width..=width {
        let alt:Z = (-n..=n).map(|j| tri(j)*tri(s-j)).sum();
        assert_eq!(c[(s+width) as usize],alt);
    }
    assert_eq!(c[0],1);
    assert_eq!(*c.last().unwrap(),1);
    let total = c[width as usize];
    let moment = 2*(total-c[width as usize+1]);
    assert_eq!(3*total,2*tri(0).pow(3)+tri(0));
    assert_eq!(moment,(-n..=n).map(|j| (tri(j+1)-tri(j)).pow(2)).sum::<Z>());
    assert!(moment*tri(0).pow(2)<=4*total);
    let bad = 2*tri(0).pow(2)>4*tri(0);
    assert_eq!(bad,n>2);
    println!("n={n} width={width} integral={total} second={moment}/{total} fejer_fails={bad}");
    c
}
fn sum(a:V,b:V)->V {std::array::from_fn(|i|a[i]+b[i])}
fn neg(a:V)->V {a.map(|x|-x)}
fn mul(a:&Poly,b:&Poly)->Poly {
    let mut c=Poly::new();
    for (&i,&x) in a {for (&j,&y) in b {
        *c.entry(sum(i,j)).or_default()+=x*y;
    }}
    c.retain(|_,x| *x!=0);
    c
}
fn alternant(v:V)->Poly {
    let mut out=Poly::new();
    for i in 0..3 {for j in 0..3 {
        if j==i {continue}
        let s=if j==(i+1)%3 {1} else {-1};
        for x in [-1,1] {for y in [-1,1] {for z in [-1,1] {
            let r=[x*v[i],y*v[j],z*v[3-i-j]];
            assert!(out.insert(r,Z::from(s*x*y*z)).is_none());
        }}}
    }}
    out
}
fn walls()->Poly {
    let mut p=Poly::from([([0;3],1)]);
    for a in [[0,2,0],[0,0,2],[1,1,0],[1,-1,0],[1,0,1],[1,0,-1],
              [0,1,1],[0,1,-1],[2,0,0]] {
        let before=p.clone();
        p=mul(&p,&Poly::from([([0;3],2),(a,-1),(neg(a),-1)]));
        if a==[2,0,0] {assert_ne!(before,p);assert_eq!(before[&[0;3]],48);}
    }
    let alt=alternant(RHO);
    let bar=alt.iter().map(|(&v,&c)|(neg(v),c)).collect();
    assert_eq!(mul(&alt,&bar),p);
    assert_eq!(p[&[0;3]],48);
    println!("alternant={} wall_terms={} constant=48 missing_root_rejected=true",alt.len(),p.len());
    p
}
fn decreasing(hi:&[i32],lo:&[i32],v:&mut Vec<i32>,out:&mut Vec<Vec<i32>>) {
    let i=v.len();
    if i==hi.len() {out.push(v.clone());return}
    for x in lo[i]..=hi[i] {
        v.push(x);
        decreasing(hi,lo,v,out);
        v.pop();
    }
}
// Symplectic branching includes one intermediate interlacing row.
fn paths(v:&[i32],memo:&mut BTreeMap<Vec<i32>,Z>)->Z {
    if v.is_empty() {return 1}
    if let Some(&x)=memo.get(v) {return x}
    let mut mid=Vec::new();
    let mut low=v[1..].to_vec();
    low.push(0);
    decreasing(v,&low,&mut vec![],&mut mid);
    let mut ans=0;
    for r in mid {
        let mut bot=Vec::new();
        decreasing(&r[..r.len()-1],&r[1..],&mut vec![],&mut bot);
        for w in bot {ans+=paths(&w,memo);}
    }
    memo.insert(v.to_vec(),ans);
    ans
}
fn discriminant(v:V)->Z {
    let [a,b,c]=v.map(Z::from);
    a*b*c*(a*a-b*b)*(a*a-c*c)*(b*b-c*c)
}
fn constant(p:&Poly,c:&[Z])->Z {
    // Coordinate symmetry makes c(-i) = c(i).
    let s=p.iter().map(|(&v,&x)| x*v.map(|i| c.get(i.unsigned_abs() as usize).copied().unwrap_or(0))
                                        .into_iter().product::<Z>()).sum::<Z>();
    assert_eq!(s%48,0);
    s/48
}
fn characters(n:i32,c:&[Z],p:&Poly) {
    let w=2*(n-1);
    let mut f=Poly::new();
    for x in -w..=w {for y in -w..=w {for z in -w..=w {
        let v=[x,y,z];
        f.insert(v,v.map(|i| c[(i+w) as usize]).into_iter().product());
    }}}
    let a=mul(&f,&alternant(RHO));
    let mut rebuilt=Poly::new();
    let mut memo=BTreeMap::new();
    let (mut count,mut nz,mut sq,mut value,mut norm,mut dims)=(0,0,0,0,0,0);
    for x in 0..=w {for y in 0..=x {for z in 0..=y {
        count+=1;
        let v=[x,y,z];
        let u=sum(v,RHO);
        let d=paths(&v,&mut memo);
        assert_eq!(discriminant(u),d*discriminant(RHO));
        dims+=d*d;
        let b=a.get(&u).copied().unwrap_or(0);
        if b==0 {continue}
        nz+=1;
        sq+=b*b;
        value+=b*d;
        norm+=b.abs()*d;
        for (i,s) in alternant(u) {assert!(rebuilt.insert(i,b*s).is_none());}
    }}}
    assert_eq!(a,rebuilt);
    let mean=constant(p,&c[w as usize..]);
    assert_eq!(a[&RHO],mean);
    let c2:Vec<Z>=(0..c.len()).map(|j|c.iter().zip(c.iter().skip(j)).map(|(u,v)|u*v).sum()).collect();
    assert_eq!(constant(p,&c2),sq);
    assert_eq!(value,Z::from(n).pow(12));
    assert_ne!(value,mean);
    assert!(norm*norm<=dims*sq);
    println!("width={w} weights={count} nonzero={nz} mean={mean} norm2={sq} absolute_dimension_sum={norm} identity={value}");
}
fn main() {
    let p=walls();
    for n in [2,3,4,5,6,8,16,32,64] {
        let c=kernels(n);
        if n<=6 {characters(n,&c,&p);}
    }
}
