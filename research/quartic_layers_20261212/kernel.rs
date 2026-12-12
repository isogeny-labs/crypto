fn mul(x: &[i128], y: &[i128]) -> Vec<i128> {
    let mut a = vec![0; x.len() + y.len() - 1];
    for (i, r) in x.iter().enumerate() {
        for (j, s) in y.iter().enumerate() {
            a[i + j] += r * s;
        }
    }
    a
}
fn power(x: &[i128], n: usize) -> Vec<i128> {
    (0..n).fold(vec![1], |a, _| mul(&a, x))
}
fn permutations() -> Vec<([i32; 3], i128)> {
    let mut v = Vec::new();
    for a in 1..=3 {
        for b in 1..=3 {
            if a == b {
                continue;
            }
            let c = 6 - a - b;
            v.push((
                [a, b, c],
                if (a - b) * (b - c) * (c - a) > 0 {
                    1
                } else {
                    -1
                },
            ));
        }
    }
    v
}
fn main() {
    for n in 2..=9i128 {
        let d = vec![1; n as usize];
        for s in [5, 6] {
            let diff = mul(&power(&d, s), &power(&[1, -1], 5));
            let moment = diff.iter().map(|x| x * x).sum::<i128>();
            assert_eq!(moment, if s == 6 { 252 * n } else { 252 });
            assert_eq!(moment * n.pow(11) > 252 * n.pow(2 * s as u32), s == 5);
        }
        let f = power(&d, 12);
        let mid = f.len() as i32 / 2;
        let coeff = |j: i32| f.get((mid + j) as usize).copied().unwrap_or(0);
        let mut gram = 0;
        let mut orbit = Vec::new();
        for (p, s) in permutations() {
            gram += s
                * (0..3)
                    .map(|i| {
                        let k = i as i32 + 1;
                        coeff(k - p[i]) - coeff(k + p[i])
                    })
                    .product::<i128>();
            for mask in 0..8u32 {
                let a =
                    std::array::from_fn::<_, 3, _>(
                        |i| if mask >> i & 1 == 0 { p[i] } else { -p[i] },
                    );
                orbit.push((a, s * (-1i128).pow(mask.count_ones())));
            }
        }
        let mut ct = 0;
        for (a, s) in &orbit {
            for (b, t) in &orbit {
                let e = std::array::from_fn::<_, 3, _>(|i| a[i] - b[i]);
                assert_eq!(e.iter().sum::<i32>() % 2, 0);
                ct += s * t * e.map(coeff).iter().product::<i128>();
            }
        }
        assert_eq!(ct, 48 * gram);
        assert!(gram > 0 && gram <= n.pow(15) * 1000000);
        let mut count = 0;
        for i in 1..=mid + 3 {
            for j in 1..i {
                for k in 1..j {
                    let dims = [i, j, k, i - j, i + j, i - k, i + k, j - k, j + k];
                    let dim = dims.map(i128::from).iter().product::<i128>();
                    assert_eq!(dim % 720, 0);
                    assert!(dim <= (12 * n).pow(9));
                    if (i + j + k) % 2 == 0 {
                        count += 1
                    }
                }
            }
        }
        assert!(count <= (6 * n).pow(3));
        println!(
            "n={n} Haar numerator={gram} denominator={} central-even candidates={count}",
            n.pow(36)
        );
    }
}
