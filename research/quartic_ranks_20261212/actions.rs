type Z = i64;
type Mat = [Z; 4];
fn det([a, b, c, d]: Mat) -> Z {
    a * d - b * c
}
fn blocks(q: Z) -> Vec<Mat> {
    (0..q.pow(4))
        .map(|n| std::array::from_fn(|i| n / q.pow(i as u32) % q))
        .filter(|&a| det(a).rem_euclid(q) == 1)
        .collect()
}
fn eig([a, b, c, d]: Mat, t: Z, q: Z) -> u32 {
    let f = [a - t, b, c, d - t];
    if f.iter().all(|x| x % q == 0) {
        2
    } else {
        u32::from(det(f) % q == 0)
    }
}
fn lines(ms: &[Mat], q: Z) -> Z {
    (1..q)
        .map(|t| {
            let r: u32 = ms.iter().map(|&m| eig(m, t, q)).sum();
            (q.pow(r) - 1) / (q - 1)
        })
        .sum()
}
fn main() {
    for q in [2, 3, 5, 7] {
        let group = blocks(q);
        let eye = [1, 0, 0, 1];
        let minus = [-1, 0, 0, -1];
        let mut checks = 0;
        let mut strict = 0;
        let step = (group.len() / 20).max(1);
        for a in [eye, minus]
            .into_iter()
            .chain(group.iter().copied().step_by(step))
        {
            for b in [eye, minus]
                .into_iter()
                .chain(group.iter().copied().step_by(step))
            {
                let r = lines(&[a, b], q);
                let mut single = 0;
                let mut pair = 0;
                for &h in &group {
                    let f = lines(&[h, a, b], q);
                    single += f;
                    pair += f * f;
                }
                let n = group.len() as Z;
                assert_eq!(single % n, 0);
                assert_eq!(pair % n, 0);
                let cap = (2 * q + 1) * r * r + 6 * r + 2;
                assert!(single / n <= 2 * r + 1 && pair / n <= cap);
                if pair / n < cap {
                    strict += 1;
                }
                if r == (q.pow(4) - 1) / (q - 1) {
                    assert_eq!(pair / n, cap);
                    if a == minus && b == minus && q > 2 {
                        assert!(r > q * q + q + 2);
                    }
                } else {
                    assert!(r <= q * q + q + 2 && pair / n <= 14 * q.pow(5));
                }
                checks += 1;
            }
        }
        println!("q={q} twisted Burnside comparisons={checks} strict={strict}");
    }
}
