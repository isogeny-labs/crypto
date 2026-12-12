// Coordinates are e_1,...,e_g,f_1,...,f_g. Matrices act on columns.
type V = [i32; 6];
type Matrix = [V; 6];

fn vectors(n: usize, q: i32) -> Vec<V> {
    (0..q.pow(n as u32)).map(|mut a| {
        std::array::from_fn(|_| { let b = a % q; a /= q; b })
    }).collect()
}

fn pair(x: V, y: V, g: usize, q: i32) -> i32 {
    (0..g).map(|i| x[i]*y[g+i]-y[i]*x[g+i]).sum::<i32>().rem_euclid(q)
}

fn apply(a: &Matrix, x: V, q: i32) -> V {
    a.map(|r| (0..6).map(|i| r[i]*x[i]).sum::<i32>().rem_euclid(q))
}

fn nullity(mut rows: Vec<V>, n: usize, q: i32) -> u32 {
    let mut r = 0;
    for j in 0..n {
        if let Some(k) = (r..rows.len()).find(|&k| rows[k][j] != 0) {
            rows.swap(r,k);
            let a = rows[r];
            for b in &mut rows[r+1..] {
                let c = b[j];
                for i in j..n { b[i] = (a[j]*b[i]-c*a[i]).rem_euclid(q); }
            }
            r += 1;
        }
    }
    (n-r) as u32
}

#[derive(Default)]
struct Totals {
    samples: i64, misses: i64, lines: i64, squares: i64, own: i64, flags: i64,
    no_self: i64, no_lifts: i64,
}

fn examine(a: Matrix, g: usize, q: i32, m: i32, space: &[V], stats: &mut Totals) {
    let n = 2*g;
    for i in 0..n {
        for j in 0..n {
            let col = |k: usize| a.map(|r| r[k]);
            let expected = if j==i+g {m} else if i==j+g {q-m} else {0};
            assert_eq!(pair(col(i),col(j),g,q),expected);
        }
    }
    let mut miss = true;
    let (mut lines,mut own,mut flags,mut independent) = (0,0,0,0);
    for t in 1..q {
        let mut b = a;
        for (i,r) in b.iter_mut().enumerate().take(n) { r[i] = (r[i]+q-t)%q; }
        let dim = nullity(b.to_vec(),n,q);
        let sq = b.map(|r| std::array::from_fn(|j|
            (0..n).map(|i| r[i]*b[i][j]).sum::<i32>()%q));
        let simple = nullity(sq.to_vec(),n,q)==1;
        if g==3 { assert_eq!(simple,(0..n).filter(|&i| a[i][i]==t).count()==1); }
        if simple && t*t%q!=m { miss=false; }
        if dim==0 { continue; }
        let mut counted = 0;
        for &x in space {
            let Some(h) = x.iter().position(|&u| u!=0) else {continue};
            if x[h]!=1 || apply(&b,x,q)!=[0;6] { continue; }
            counted += 1;
            // y perpendicular to x and (A-t)y in span(x).
            let perp = std::array::from_fn(|i| if i<g {(q-x[g+i])%q}
                else if i<n {x[i-g]} else {0});
            let mut rows = vec![perp];
            for r in 0..n {
                rows.push(std::array::from_fn(|j| (b[r][j]-x[r]*b[h][j]).rem_euclid(q)));
            }
            let over = (q.pow(nullity(rows,n,q)-1)-1)/(q-1);
            if g==2 {
                let mut direct = 0;
                for &y in space {
                    if pair(x,y,g,q)!=0 || (0..n).all(|i| y[i]==x[i]*y[h]%q) { continue; }
                    let z = apply(&b,y,q);
                    if (0..n).all(|i| z[i]==x[i]*z[h]%q) { direct+=1; }
                }
                assert_eq!(direct,over*q*(q-1));
            }
            flags += i64::from(over);
            let mut eig = b.to_vec();
            eig.push(perp);
            independent += i64::from((q.pow(nullity(eig,n,q)-1)-1)/(q-1));
        }
        assert_eq!(counted,(q.pow(dim)-1)/(q-1));
        lines += i64::from(counted);
        if t*t%q==m { own += i64::from(counted); }
    }
    if miss {
        assert!(lines<=own+flags);
        stats.misses+=1;
        stats.no_self+=i64::from(lines>flags);
        stats.no_lifts+=i64::from(lines>own+independent);
    }
    stats.samples+=1;
    stats.lines+=lines;
    stats.squares+=lines*lines;
    stats.own+=own;
    stats.flags+=flags;
}

fn report(n: usize, m: i32, s: &Totals) {
    println!("n={n} m={m} samples={} misses={} sum_X={} sum_X2={} self={} flags={} omit_self_fail={} eigen_only_fail={}",
        s.samples,s.misses,s.lines,s.squares,s.own,s.flags,s.no_self,s.no_lifts);
}

fn main() {
    let v = vectors(4,3);
    for m in 1..3 {
        let mut s = Totals::default();
        for &e in &v {
            for &f in v.iter().filter(|&&x| pair(e,x,2,3)==m) {
                let rest: Vec<_> = v.iter().copied().filter(|&x|
                    pair(x,e,2,3)==0 && pair(x,f,2,3)==0).collect();
                for &u in &rest {
                    for &w in rest.iter().filter(|&&x| pair(u,x,2,3)==m) {
                        examine(std::array::from_fn(|i| [e[i],u[i],f[i],w[i],0,0]),2,3,m,&v,&mut s);
                    }
                }
            }
        }
        assert_eq!(s.samples,81*8*80);
        assert_eq!((s.lines,s.squares,2*s.flags),(s.samples,3*s.samples,s.samples));
        assert_eq!(s.own,if m==1 {s.samples} else {0});
        assert!(if m==1 {s.no_self>0} else {s.no_lifts>0});
        report(4,m,&s);
    }
    let v = vectors(6,5);
    let mut failures = 0;
    for m in 1..5 {
        let mut s = Totals::default();
        for d in vectors(3,5).into_iter().filter(|d| !d[..3].contains(&0)) {
            for bits in vectors(3,2) {
                let mut a = [[0;6];6];
                for i in 0..3 { a[i][i]=d[i]; }
                a[0][1]=bits[0]; a[0][2]=bits[1]; a[1][2]=bits[2];
                // Solve A^t B = m I by forward substitution.
                for j in 0..3 {
                    for i in 0..3 {
                        let rhs = if i==j {m} else {0};
                        let sum = (0..i).map(|k| a[k][i]*a[k+3][j+3]).sum::<i32>();
                        a[i+3][j+3] = ((rhs-sum)*d[i].pow(3)).rem_euclid(5);
                    }
                }
                examine(a,3,5,m,&v,&mut s);
            }
        }
        assert_eq!(s.samples,512);
        failures+=s.no_lifts;
        report(6,m,&s);
    }
    assert!(failures>0);
}
