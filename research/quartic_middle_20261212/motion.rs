mod matrix;
use matrix::*;
fn columns(a:&[M])->M {
    (0..a[0].len()).map(|i|a.iter().flat_map(|g|g[i].clone()).collect()).collect()
}
fn stack(a:&[M])->M {a.iter().flat_map(|v|v.clone()).collect()}
fn parabolic(g:&[M],p:i64)->usize {
    let n=g[0].len();
    let t:Vec<_>=g.iter().cloned().map(dev).collect();
    let mut product=eye(n);
    let mut relation=vec![];
    for (u,v) in g.iter().zip(&t){
        relation.push(mul(&product,v));
        product=mul(&product,u);
    }
    assert_eq!(product,eye(n));
    let local:usize=t.iter().map(|m|rank(m.clone(),p)).sum();
    let coboundaries=rank(stack(&t),p);
    let direct=local-rank(columns(&relation),p)-coboundaries;
    let h0=n-coboundaries;
    let dual=n-rank(columns(&t),p);
    let fixed=g.len()*n-local;
    let euler=(g.len()-2)*n+h0+dual-fixed;
    assert_eq!(direct,euler);
    direct
}
fn torus(a:&M,b:&M,p:i64)->Vec<usize>{
    assert_eq!(mul(a,b),mul(b,a));
    let t=[dev(a.clone()),dev(b.clone())];
    let r=rank(stack(&t),p);
    let s=rank(columns(&t),p);
    vec![a.len()-r,2*a.len()-r-s,a.len()-s]
}
fn pow(a:&M,n:usize)->M {(0..n).fold(eye(a.len()),|v,_|mul(a,&v))}
fn main(){
    for p in [101,1009]{
        for n in [3usize,5,7]{
            let reflection=|k:usize|kron(&cycle(n,|i|(n+k-i)%n),&vec![vec![-1,k as i64],vec![0,1]]);
            let x=reflection(0);let y=reflection(1);
            for a in [&x,&y]{assert_eq!(mul(a,a),eye(2*n));}
            let three=parabolic(&[x.clone(),y.clone(),mul(&y,&x)],p);
            let four=parabolic(&[x.clone(),y.clone(),y.clone(),x.clone()],p);
            let six=parabolic(&[x.clone(),y.clone(),y.clone(),x.clone(),y.clone(),y.clone()],p);
            assert_eq!(three,0);
            assert!(four<=4*2 && six>four);
            println!("prime={p} labels={n} three={three} four={four} six={six}");
        }
        for n in [2usize,3,5]{
            let a=vec![vec![1,1,0],vec![0,1,1],vec![0,0,1]];
            let b=pow(&a,2);
            let u=kron(&cycle(n*n,|i|(i+n)%(n*n)),&a);
            let v=kron(&cycle(n*n,|i|(i/n)*n+(i+1)%n),&b);
            let all=torus(&u,&v,p);
            let one=torus(&pow(&a,n),&pow(&b,n),p);
            assert_eq!(all,one);
            assert!(one[1]<=2*a.len() && one[1]>0 && n*n*one[1]>all[1]);
            println!("prime={p} side={n} torus={all:?} separate={}",n*n*one[1]);
        }
    }
}
