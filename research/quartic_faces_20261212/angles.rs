use std::collections::BTreeSet;
type V=[i64;3];
const ROOTS:[V;9]=[[2,0,0],[0,2,0],[0,0,2],[1,1,0],[1,-1,0],[1,0,1],[1,0,-1],[0,1,1],[0,1,-1]];
fn dot(u:V,v:V)->i64 {(0..3).map(|i|u[i]*v[i]).sum()}
fn degree(v:V,u:V)->usize {
    let mut values:Vec<i128>=(0..=10).map(|t|ROOTS.iter()
        .map(|&r|(dot(r,v)+t*dot(r,u)) as i128).product()).collect();
    let mut d=0;
    while values.windows(2).any(|x|x[0]!=x[1]) {
        values=values.windows(2).map(|x|x[1]-x[0]).collect();d+=1;
    }
    assert_ne!(values[0],0);
    d
}
fn on_ray(v:V,n:i64)->bool {
    let a:Vec<_>=v.into_iter().map(i64::abs).filter(|&x|x!=0).collect();
    match a.len() {
        0=>true,1=>a[0]%2==0 && a[0]<=2*n,
        2=>a[0]==a[1] && a[0]<=n,_=>false
    }
}
fn main(){
    let mut orbit=vec![];
    for x in -3i64..=3 {for y in -3i64..=3 {for z in -3i64..=3 {
        let mut s=[x.abs(),y.abs(),z.abs()];s.sort_unstable();
        if s==[1,2,3] {orbit.push([x,y,z]);}
    }}}
    assert_eq!(orbit.len(),48);
    for r in ROOTS {
        let k=ROOTS.iter().filter(|&&w|dot(r,w)!=0).count();
        assert!(k<=7);
        for &v in &orbit {assert_eq!(degree(v,r),k);}
    }
    assert_eq!(degree([3,2,1],[3,2,1]),9);
    for n in [8,16,32] {
        let mut a=BTreeSet::new();
        let mut b=BTreeSet::new();
        for &v in &orbit {for r in ROOTS {for t in -n..=n {
            let w:V=std::array::from_fn(|i|v[i]+t*r[i]);
            if w[0]>w[1] && w[1]>w[2] && w[2]>0 {a.insert(w);}
        }}}
        for i in 3..=2*n+3 {for j in 2..i {for k in 1..j {
            let w=[i,j,k];
            if orbit.iter().any(|v|on_ray(std::array::from_fn(|l|w[l]-v[l]),n)) {
                b.insert(w);
            }
        }}}
        assert_eq!(a,b);
        println!("cutoff={n} dominant={}",a.len());
    }
    for n in 2i64..=32 {
        let mut triangle=vec![0;2*n as usize+1];
        for i in 0..n {for j in 0..n {triangle[(n+i-j) as usize]+=1i64;}}
        let norm:i64=triangle.iter().map(|x|x*x).sum();
        let energy:i64=triangle.windows(2).map(|w|(w[1]-w[0]).pow(2)).sum();
        assert_eq!(3*norm,2*n.pow(3)+n);
        assert_eq!(energy,2*n);
        let ordinary=(0..n).count() as i64;
        let one:i64=(0..n).filter(|&i|i+1<n).count() as i64;
        assert_eq!(2*(ordinary-one),2);
        assert!(2*n*n>3*ordinary);
    }
    println!("orders=31 shifted_degrees=5,7 unrestricted_degree=9");
}
