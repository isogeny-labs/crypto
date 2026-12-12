type Matrix=Vec<Vec<i64>>;
fn rank(mut rows:Matrix,p:i64)->usize {
    let mut r=0;
    for j in 0..rows[0].len() {
        let Some(i)=(r..rows.len()).find(|&i|rows[i][j]!=0) else { continue; };
        rows.swap(i,r);
        let v=rows[r].clone();
        for u in &mut rows[r+1..] {
            if u[j]==0 {continue;}
            let c=u[j];
            for (x,&y) in u.iter_mut().zip(&v) {*x=(*x*v[j]-c*y).rem_euclid(p);}
        }
        r+=1;
    }
    r
}
fn identity(n:usize)->Matrix {
    (0..n).map(|i|(0..n).map(|j|i64::from(i==j)).collect()).collect()
}
fn tensor(a:&Matrix,b:&Matrix)->Matrix {
    let mut out=vec![];
    for u in a {for v in b {
        out.push(u.iter().flat_map(|&x|v.iter().map(move |y|x*y)).collect());
    }}
    out
}
// Cusp cycles map into their quotient by constants on each connected component.
// Complete the target with the parabolic summand using Euler characteristic.
fn cusp(a:&[usize],b:&[usize])->(Matrix,usize) {
    let n=a.len();
    let ab:Vec<_>=b.iter().map(|&j|a[j]).collect();
    let mut labels=vec![n;n];
    let mut h=0;
    for i in 0..n {
        if labels[i]!=n {continue;}
        let mut s=vec![i];
        while let Some(j)=s.pop(){
            if labels[j]!=n {continue;}
            labels[j]=h;
            s.extend([a[j],b[j]]);
        }
        h+=1;
    }
    let mut cycles=vec![];
    for g in [a,b,&ab] {
        let mut seen=vec![false;n];
        for i in 0..n {
            if seen[i] {continue;}
            cycles.push(labels[i]);
            let mut j=i;
            while !seen[j] {seen[j]=true;j=g[j];}
        }
    }
    let mut rows=vec![vec![0;n+h];cycles.len()];
    let mut k=0;
    for j in 0..cycles.len() {
        let first=cycles.iter().position(|&c|c==cycles[j]).unwrap();
        if j!=first {
            rows[j][k]=1;rows[first][k]=-1;k+=1;
        }
    }
    // Mix the target basis independently of the kernel calculation.
    for row in &mut rows {
        for i in 1..row.len() {row[i]+=row[i-1];}
    }
    (rows,h)
}
fn main(){
    let maps=[cusp(&[0],&[0]),cusp(&[1,0],&[1,0]),
              cusp(&[1,2,0],&[1,2,0]),cusp(&[0,1],&[0,1])];
    for ids in [[0,0,0],[0,1,2],[3,2,1],[2,2,2]] {
        let t=ids.map(|i|&maps[i]);
        let n=t.map(|m|m.0[0].len());
        let l=t.map(|m|m.0.len()-m.1);
        let mut all=vec![];
        let mut single=0;
        for i in 0..3 {
            let mut product=vec![vec![1]];
            let mut count=t[i].1;
            for j in 0..3 {
                if i==j {product=tensor(&product,&t[i].0);}
                else {product=tensor(&product,&identity(n[j]));count*=n[j];}
            }
            single+=count;
            all.extend(product);
        }
        let pair:usize=(0..3).map(|i|n[i]*l[(i+1)%3]*l[(i+2)%3]).sum();
        let triple=l.iter().product::<usize>();
        let expected=single+pair-triple;
        assert!(expected>single && triple>0);
        for p in [101,1009] {
            let mut m=all.clone();
            for row in &mut m {for x in row {*x=x.rem_euclid(p);}}
            let nullity=m.len()-rank(m,p);
            assert_eq!(nullity,expected);
        }
        println!("case={ids:?} individual={single} pair={pair} triple={triple} kernel={expected}");
    }
}
