type B = [i128; 4];
type G = [B; 2];
const P: [i128; 4] = [3, 5, 7, 11];
fn scalar(g: G, s: i128, q: i128) -> bool {
    g.into_iter()
        .all(|[a, b, c, d]| [a - s, b, c, d - s].into_iter().all(|x| x % q == 0))
}
fn difference([a, b, c, d]: B, [e, f, g, h]: B) -> B {
    [d * e - b * g, d * f - b * h, a * g - c * e, a * h - c * f]
}
fn product(mask: usize) -> i128 {
    (0..4)
        .filter(|i| mask >> i & 1 == 1)
        .map(|i| P[i])
        .product()
}
fn main() {
    let l = 105;
    let id = [1, 0, 0, 1];
    let mut cases = vec![];
    for s in [-1, 1] {
        cases.push(([[s, s * l, 0, s], id.map(|x| s * x)], s));
    }
    let shift = |s| [1 + s * l * l, l, s * l, 1];
    cases.push(([shift(1), shift(-1)], 0));
    for a in 2..l {
        if (a * a - 1) % l != 0 {
            continue;
        }
        let d = (1..l * l).find(|d| (a * d - 1) % (l * l) == 0).unwrap();
        cases.push(([[a, l, (a * d - 1) / l, d]; 2], 0));
    }
    let (mut pairs, mut mixed, mut special, mut lost, mut packed) = (0, 0, 0, 0, 0);
    for &(g, unip) in &cases {
        for [a, b, c, d] in g {
            assert_eq!(a * d - b * c, 1);
        }
        let trace: i128 = g.iter().map(|r| r[0] + r[3]).sum();
        let mut mask = 0;
        for (i, q) in P.into_iter().enumerate() {
            if let Some(s) = [1, -1].into_iter().find(|&s| scalar(g, s, q)) {
                if unip != 0 {
                    assert_eq!(s, unip);
                }
                assert_eq!((trace - 4 * s) % (q * q), 0);
                mask |= 1 << i;
            }
        }
        let c = product(mask);
        assert_eq!(c, l);
        if !scalar(g, 1, c) && !scalar(g, -1, c) {
            mixed += 1;
        }
        if trace.abs() != 4 {
            assert_eq!((trace * trace - 16) % (c * c), 0);
        } else if unip == 0 {
            let det: i128 = g
                .iter()
                .map(|r| 2 - trace.signum() * (r[0] + r[3]))
                .product();
            assert_ne!(det, 0);
            assert_eq!(det % c.pow(4), 0);
            special += 1;
        }
        let mate = g.map(|[a, b, c, d]| [a, a * l + b, c, c * l + d]);
        assert!(scalar(
            [difference(g[0], mate[0]), difference(g[1], mate[1])],
            1,
            c
        ));
        packed += 1;
        for m in 1..16 {
            for n in 1..16 {
                let h = product(m & n);
                let exact = h * product(m & mask) * product(n & mask);
                let once = h * product((m | n) & mask);
                let level = product(m & n & mask);
                assert_eq!(exact, once * level);
                let sum: i128 = (0..16)
                    .filter(|a| a & (m & n & mask) == *a)
                    .map(product)
                    .sum();
                assert!(exact <= once * sum);
                lost += usize::from(exact > once);
                pairs += 1;
            }
        }
    }
    assert!(mixed > 0 && special > 0 && lost > 0);
    println!("principal differences {packed}, mixed signs {mixed}, determinant fallback {special}");
    println!("ordered pairs {pairs}, shared factor required {lost}");
}
