fn poly(a: [i64; 3], p: i64, q: i64) -> [i64; 7] {
    let mut f = [0; 7];
    f[0] = 1;
    for t in a {
        let mut g = [0; 7];
        for i in 0..5 {
            for (j, x) in [p, -t, 1].into_iter().enumerate() {
                g[i + j] = (g[i + j] + x * f[i]).rem_euclid(q);
            }
        }
        f = g;
    }
    f
}
fn count(f: [i64; 7], q: i64) -> i64 {
    let mut c = 0;
    for j in 0..6 {
        for mut m in 0..q.pow(5 - j) {
            let mut v = [0; 6];
            v[j as usize] = 1;
            for x in v.iter_mut().skip(j as usize + 1) {
                *x = m % q;
                m /= q;
            }
            let y: [i64; 6] = std::array::from_fn(|i| {
                ((if i == 0 { 0 } else { v[i - 1] }) - f[i] * v[5]).rem_euclid(q)
            });
            c += i64::from((0..6).all(|i| y[i] == (v[i] * y[j as usize]) % q));
        }
    }
    c
}
fn main() {
    let (mut cases, mut ramified, mut misses, mut largest) = (0, 0, 0, 0);
    for q in [3, 5, 7, 11i64] {
        for p in 1..q {
            for a in [
                [0, 0, 0],
                [1, 1, 2],
                [1, 2, 3],
                [2, 2, 2],
                [2, 3, 4],
                [0, 1, 4],
                [2, 5, 7],
            ] {
                let f = poly(a, p, q);
                let mut roots = 0;
                let mut hit = false;
                let mut multiple = false;
                for t in 1..q {
                    let (mut value, mut der) = (0, 0);
                    for c in f.into_iter().rev() {
                        der = (der * t + value) % q;
                        value = (value * t + c) % q;
                    }
                    if value == 0 {
                        roots += 1;
                        multiple |= der == 0;
                        hit |= der != 0 && t * t % q != p;
                        if t * t % q == p {
                            assert_eq!(der, 0);
                        }
                    }
                }
                let lines = count(f, q);
                assert_eq!(lines, roots);
                assert!(lines <= 6);
                let minus = poly(a.map(|x| -x), p, q);
                assert_eq!(count(minus, q), lines);
                largest = largest.max(lines);
                cases += 1;
                ramified += usize::from(multiple);
                if !hit && lines > 0 {
                    assert!(multiple);
                    misses += 1;
                }
            }
        }
    }
    assert!(misses > 0);
    let q = 7;
    let f = poly([2; 3], 1, q);
    assert_eq!(count(f, q), 1);
    let scalar = (q.pow(6) - 1) / (q - 1);
    assert!(scalar > 6);
    println!("{cases} cyclic sextics and sign changes, {ramified} with repeated roots, {misses} nonempty misses, maximum {largest}");
    println!("(T-1)^6 mod 7: companion 1, scalar {scalar} stable lines");
    // Enumerate all hyperelliptic subsets and all permutations at each size.
    let (mut checked, mut sep) = (0, 0);
    for size in 1..=6usize {
        let fact = (1..=size).product::<usize>();
        for mut code in 0..fact {
            let mut pool = (0..size).collect::<Vec<_>>();
            let perm = (0..size)
                .map(|i| {
                    let pos = code % (size - i);
                    code /= size - i;
                    pool.remove(pos)
                })
                .collect::<Vec<_>>();
            for bits in 0..1usize << size {
                let hyp = |i: usize| bits >> i & 1 == 1;
                let count = bits.count_ones() as usize;
                let pairs = (0..size).filter(|&i| hyp(i) && hyp(perm[i])).count();
                let good = size - count;
                assert!(pairs + 2 * good >= size);
                if 2 * pairs < size {
                    assert!(4 * good > size);
                }
                for other in 0..=size {
                    let old = 2 * (count + other) < size;
                    let vertex = 2 * count < size;
                    assert!(!old || vertex);
                    sep += usize::from(vertex && !old);
                }
                checked += 1;
            }
        }
    }
    assert!(sep > 0);
    println!("{checked} permutation tests, {sep} abstract differences with extra sources outside the vertex set");
}
