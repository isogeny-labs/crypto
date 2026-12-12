// Polynomial integrals on [0,1], multiplied by a common denominator.
type P = [i128; 14];
fn add(a: P, b: P) -> P {
    std::array::from_fn(|i| a[i] + b[i])
}
fn scale(a: P, k: i128) -> P {
    a.map(|x| k * x)
}
fn mul(a: P, b: P) -> P {
    let mut c = [0; 14];
    for (i, x) in a.iter().enumerate() {
        for (j, y) in b.iter().enumerate() {
            if x * y != 0 {
                c[i + j] += x * y;
            }
        }
    }
    c
}
fn derivative(a: P) -> P {
    std::array::from_fn(|i| {
        if i + 1 < 14 {
            (i + 1) as i128 * a[i + 1]
        } else {
            0
        }
    })
}
const D: i128 = 360360;
fn integral(a: P) -> i128 {
    a.iter()
        .enumerate()
        .map(|(i, x)| {
            let k = (i + 1) as i128;
            assert_eq!(D % k, 0);
            x * (D / k)
        })
        .sum()
}
fn boundary(a: P) -> i128 {
    D * (a.iter().sum::<i128>() - a[0])
}
fn main() {
    let mut x = [0; 14];
    x[1] = 1;
    let mut one = [0; 14];
    one[0] = 1;
    let u = add(x, scale(mul(x, x), -1));
    let t = add(scale(x, 2), scale(one, -1));
    let mut count = 0;
    for k in 1..=12 {
        let p = add(one, scale(u, k));
        let dp = derivative(p);
        // F-gx = -log p, J=constant+p*u*(2x-1). The unweighted
        // constant term integrates to zero against F'-g by periodicity.
        let corr = integral(scale(mul(dp, mul(u, t)), -1));
        assert_eq!(corr * 30, k * D);
        let flux = add(scale(one, 10), mul(p, mul(u, t)));
        for a in -4..=4 {
            for b in -3..=3 {
                let j = add(scale(flux, a), scale(x, b));
                let dj = derivative(j);
                let left = integral(scale(mul(dp, j), -1));
                let right = integral(mul(p, dj)) - boundary(mul(p, j));
                assert_eq!(left, right);
                if b != 0 {
                    assert_ne!(left, integral(mul(p, dj)));
                }
                if a != 0 && b == 0 {
                    let wrong = integral(scale(mul(p, mul(dp, j)), -1));
                    assert_ne!(wrong, integral(mul(mul(p, p), dj)));
                }
                count += 1;
            }
        }
    }
    println!("{count} common-weight identities, covariance k/30 for 1..12");
    println!("omitted boundary and squared-weight controls rejected");
}
