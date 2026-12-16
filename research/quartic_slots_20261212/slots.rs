use std::collections::BTreeMap;
fn gcd(a: u128, b: u128) -> u128 {
    if b == 0 {
        a
    } else {
        gcd(b, a % b)
    }
}
fn prime(p: u128) -> bool {
    p > 1 && (2..).take_while(|x| x * x <= p).all(|x| p % x != 0)
}
#[derive(Default)]
struct Sample {
    paths: Vec<(u128, u128, u128)>,
    cap: u128,
}
impl Sample {
    fn visit(&mut self, k: u32, i: u32, m: u128, num: u128, den: u128) {
        let y = 32u128.pow(k);
        if i + 1 == k {
            let choices: Vec<_> = (2..=y / m)
                .filter(|&p| prime(p) && m % p != 0 && 2 * m * p >= y)
                .collect();
            let count = choices.len() as u128;
            assert!(count > 0);
            for p in choices {
                self.cap = self.cap.max(p.div_ceil(count));
                self.paths.push((m * p, num, den * count));
            }
            return;
        }
        let pool = if m >= 32u128.pow(i) {
            [31, 29, 23, 19, 17]
        } else {
            [37, 41, 43, 47, 53]
        };
        let mut fresh = pool.into_iter().filter(|&p| m % p != 0);
        let a = fresh.next().unwrap();
        let b = fresh.next().unwrap();
        for (p, w) in [(a, b), (b, a)] {
            self.cap = self.cap.max((w * p).div_ceil(a + b));
            self.visit(k, i + 1, m * p, num * w, den * (a + b));
        }
    }
}
fn ceil_root(h: u128) -> u128 {
    let mut x = 1;
    while x * x < h {
        x += 1
    }
    x
}
fn main() {
    for k in [3u32, 4] {
        let mut s = Sample::default();
        s.visit(k, 0, 1, 1, 1);
        let den = s.paths.iter().fold(1, |x, &(_, _, d)| x / gcd(x, d) * d);
        let mut rows = BTreeMap::new();
        let mut peak = BTreeMap::new();
        let mut div = BTreeMap::new();
        let mut one = 0;
        let mut many = 0;
        let mut badq = 0;
        for &(m, n, d) in &s.paths {
            let w = den / d * n;
            *rows.entry(m).or_insert(0u128) += w;
            let mx = peak.entry(m).or_insert(0u128);
            *mx = (*mx).max(w);
            let mut rem = m;
            let mut ds = vec![1u128];
            let mut bad = 0;
            for p in 2..=m {
                if rem == 1 {
                    break;
                }
                if rem % p == 0 {
                    assert!(prime(p));
                    rem /= p;
                    assert_ne!(rem % p, 0);
                    for i in 0..ds.len() {
                        ds.push(ds[i] * p)
                    }
                    if [29, 37].contains(&p) {
                        bad += 1
                    }
                }
            }
            assert_eq!(ds.len(), 1 << k);
            for a in ds {
                *div.entry(a).or_insert(0u128) += w
            }
            if bad > 0 {
                one += w
            }
            if bad > 1 {
                many += w
            }
            badq += w * (7u128.pow(bad) - 1);
        }
        assert_eq!(rows.values().sum::<u128>(), den);
        assert!(many > 0 && badq > 6 * one);
        let cap = s.cap;
        let rate = cap * (29 + 37);
        let base = 29u128 * 37;
        assert!(badq * base.pow(k) <= den * ((base + 6 * rate).pow(k) - base.pow(k)));
        let fact = (1..=k as u128).product::<u128>();
        assert!(k == 3 || rows.iter().any(|(m, w)| *w > peak[m]));
        for (&m, &w) in &rows {
            assert!(w <= fact * peak[&m]);
            assert!(m * w <= den * fact * cap.pow(k));
        }
        let mut first = 0;
        let mut half = 0;
        let mut diag = 0;
        for (&m, &w) in &rows {
            diag += w * w;
            for (&n, &v) in &rows {
                let h = gcd(m, n);
                first += w * v * h;
                half += w * v * ceil_root(h);
            }
        }
        let mut d1 = 0;
        let mut d2 = 0;
        for (&e, &w) in &div {
            let r = (2..=e.min(150)).filter(|&q| prime(q) && e % q == 0).count() as u32;
            let inj = (k - r + 1..=k).map(u128::from).product::<u128>();
            assert!(w * e <= den * inj * cap.pow(r));
            d1 += w * w * e;
            d2 += w * w * ceil_root(e);
        }
        assert!(first <= d1 && half <= d2);
        assert!(diag <= den * rows.values().max().unwrap());
        println!("k={k} paths={} products={} denominator={den} conditional cap={cap} divisors={} diagonal numerator={diag} first={first} ceil-root={half} bad excess={badq}",s.paths.len(),rows.len(),div.len());
    }
}
