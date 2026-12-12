use std::collections::BTreeMap;
type V = [i32; 6];
fn normalize(mut x: V, p: i32) -> V {
    for z in &mut x {
        *z = z.rem_euclid(p);
    }
    let a = *x.iter().find(|&&z| z != 0).unwrap();
    // At 2 and 3 each nonzero element is its own inverse.
    x.map(|z| (z * a) % p)
}
fn classes(moves: &[Vec<usize>]) -> Vec<usize> {
    let n = moves[0].len();
    let mut result = vec![n; n];
    for start in 0..n {
        if result[start] != n {
            continue;
        }
        let mut stack = vec![start];
        while let Some(v) = stack.pop() {
            if result[v] != n {
                continue;
            }
            result[v] = start;
            for m in moves {
                stack.push(m[v]);
            }
        }
    }
    result
}
fn pair(m: &[usize]) -> Vec<usize> {
    m.iter()
        .flat_map(|&i| m.iter().map(move |&j| i * m.len() + j))
        .collect()
}
fn fixed(classes: &[usize], m: &[usize]) -> usize {
    (0..m.len())
        .filter(|&i| classes[i] == i && classes[m[i]] == i)
        .count()
}
fn check(q: i32) {
    let mut points = vec![];
    let mut index = BTreeMap::new();
    for k in 1..q.pow(6) {
        let v = std::array::from_fn(|i| k / q.pow(i as u32) % q);
        if normalize(v, q) == v {
            index.insert(v, points.len());
            points.push(v);
        }
    }
    let perm = |op: &dyn Fn(V) -> V| {
        points
            .iter()
            .map(|&v| index[&normalize(op(v), q)])
            .collect::<Vec<_>>()
    };
    let elliptic = [
        perm(&|mut v| {
            v[0] += v[1];
            v
        }),
        perm(&|mut v| {
            v[1] += v[0];
            v
        }),
    ];
    let single = classes(&elliptic);
    let pairs = classes(&[pair(&elliptic[0]), pair(&elliptic[1])]);
    let mut samples = vec![
        perm(&|v| v),
        perm(&|[a, b, c, d, e, f]| [a, b, -c, -d, -e, -f]),
        perm(&|[a, b, c, d, e, f]| [a, b, e, f, c, d]),
        perm(&|[a, b, c, d, e, f]| [a, b, -c, -d, e, f]),
    ];
    for k in 1..q {
        for l in 0..q {
            samples.push(perm(&|[a, b, c, d, e, f]| {
                [a, b, c + k * d, d, e + l * f, f]
            }));
            samples.push(perm(&|[a, b, c, d, e, f]| {
                [a, b, c + k * e, d, e, f - k * d]
            }));
        }
    }
    let p = q as usize;
    let f = (p.pow(4) - 1) / (p - 1);
    let bound = |r: usize| (2 * p + 1) * r * r + 6 * r + 2;
    let mut strict = 0;
    for (i, m) in samples.iter().enumerate() {
        let r = points
            .iter()
            .enumerate()
            .filter(|(j, x)| x[0] == 0 && x[1] == 0 && m[*j] == *j)
            .count();
        let a = fixed(&single, m);
        let b = fixed(&pairs, &pair(m));
        assert!(a <= 2 * r + 1 && b <= bound(r));
        if b < bound(r) {
            strict += 1;
        }
        if r == f {
            assert_eq!(a, 2 * f + 1);
            assert_eq!(b, bound(f));
            if i == 1 && q == 3 {
                assert!(b > bound(p * p + p + 2));
            }
        } else {
            assert!(r <= p * p + p + 2);
            assert!(a <= 5 * p * p && b <= 14 * p.pow(5));
        }
    }
    println!(
        "q={q} single={} pairs={} samples={} strict pair bounds={strict}",
        2 * f + 1,
        bound(f),
        samples.len()
    );
}
fn main() {
    check(2);
    check(3);
    let m = 3 * 5 * 7;
    let n = 3 * 7 * 11;
    let h = 3 * 7;
    let t = |x: i32| {
        [3, 5, 11]
            .iter()
            .copied()
            .filter(|q| x % q == 0)
            .product::<i32>()
    };
    assert_eq!(t(m) * t(n), t(m * n) * t(h));
    assert!(t(m) * t(n) > t(m * n));
    println!("repeated scalar control passed");
}
