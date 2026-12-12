mod matrix;
use matrix::*;

fn jordan(n:usize)->M{
    let mut a=eye(n);
    for i in 1..n {a[i-1][i]=1;}
    a
}
fn cohom(g:&[M],image:bool,p:i64)->Vec<usize>{
    let n=g[0].len();
    let t:Vec<_>=g.iter().cloned().map(dev).collect();
    for a in &t {for b in &t {assert_eq!(mul(a,b),mul(b,a));}}
    let group=|d:usize|(0usize..1<<g.len()).filter(|m|m.count_ones() as usize==d).collect::<Vec<_>>();
    let mut prev=0;
    let mut out=vec![];
    for d in 0..=g.len(){
        let from=group(d);let to=group(d+1);
        let mut a=vec![vec![0;n*from.len()];n*to.len()];
        let mut dim=0;
        for (j,&m) in from.iter().enumerate(){
            // Generate the image summand inside the ambient source space.
            let mut v=eye(n);
            if image {for (i,u) in t.iter().enumerate(){if m>>i&1==1 {v=mul(u,&v);}}}
            dim+=rank(v.clone(),p);
            for (i,u) in t.iter().enumerate(){
                let b=1<<i;
                if m&b!=0 {continue;}
                let k=to.iter().position(|&x|x==m|b).unwrap();
                let sign=(-1i64).pow((m&(b-1)).count_ones());
                let w=mul(u,&v);
                for r in 0..n {for s in 0..n {a[n*k+r][n*j+s]=sign*w[r][s];}}
            }
        }
        let next=if a.is_empty(){0}else{rank(a,p)};
        out.push(dim-prev-next);prev=next;
    }
    out
}
fn main(){
    for p in [101,1009]{
        let mut count=0;
        for k in 1..=3 {
            for mask in 0usize..1<<k {
                let lens:Vec<_>=(0..k).map(|i|2+(mask>>i&1)).collect();
                let g:Vec<_>=(0..k).map(|i|{
                    lens.iter().enumerate().fold(eye(1),|a,(j,&n)|{
                        let b=if i==j {jordan(n)}else{eye(n)};
                        kron(&a,&b)
                    })
                }).collect();
                let mut predicted=vec![1];
                for _ in 0..k {predicted.push(0);for j in (1..predicted.len()).rev(){predicted[j]+=predicted[j-1];}}
                assert_eq!(cohom(&g,false,p),predicted);
                let mut clean=vec![0;k+1];clean[0]=1;
                assert_eq!(cohom(&g,true,p),clean);
                count+=1;
            }
        }
        let a=jordan(3);
        let minus:M=eye(3).into_iter().map(|v|v.into_iter().map(|x|-x).collect()).collect();
        let mixed=kron(&cycle(3,|i|(i+1)%3),&a);
        for image in [false,true]{
            assert_eq!(cohom(&[a.clone(),minus.clone()],image,p),[0,0,0]);
            assert_eq!(cohom(&[mixed.clone()],image,p),[1,usize::from(!image)]);
        }
        let bad=cohom(&[a.clone(),a],true,p);
        assert!(bad[1]>0);
        println!("prime={p} independent={count} sign=acyclic cycle_invariants=1 repeated={bad:?}");
    }
}
