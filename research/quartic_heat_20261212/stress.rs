use std::ops::{Add, Mul, Sub};
#[derive(Clone, Copy, PartialEq, Debug)]
struct P([i128; 4]);
impl Add for P {
    type Output = P;
    fn add(self, r: P) -> P {
        P(std::array::from_fn(|k| self.0[k] + r.0[k]))
    }
}
impl Sub for P {
    type Output = P;
    fn sub(self, r: P) -> P {
        P(std::array::from_fn(|k| self.0[k] - r.0[k]))
    }
}
impl Mul for P {
    type Output = P;
    fn mul(self, r: P) -> P {
        let mut a = [0i128; 7];
        for i in 0..4 {
            for j in 0..4 {
                a[i + j] += self.0[i] * r.0[j];
            }
        }
        for i in (4..7).rev() {
            a[i - 4] += 4 * a[i];
            a[i - 3] -= 4 * a[i];
        }
        P([a[0], a[1], a[2], a[3]])
    }
}
fn main() {
    let z = P([0, 1, 0, 0]);
    let zero = P([0; 4]);
    let one = P([1, 0, 0, 0]);
    let two = one + one;
    let four = two + two;
    let e = one + z * z;
    let w = two - z;
    let a = two * (z * e - w) * e + z * z * w * w;
    let c = four * w * e - z * z * w * w;
    let b = zero - z * w * (z * e + w);
    assert_eq!(two * w * a - (z * e - w) * c + z * w * b, zero);
    assert_eq!(two * (one - z) * e * c - (z * e - w) * a + z * w * b, zero);
    assert_eq!(z * w * (a + c) + two * e * b, zero);
    let n = a * a + c * c + (a + c) * (a + c) + two * b * b;
    let r = n - two * (a * a + b * b);
    let s = n - two * (c * c + b * b);
    let t = zero - two * b * (a + c);
    assert_eq!(z * r, n - s);
    assert_eq!(z * t, s);

    let rn = four - two * z - z * z;
    let rd = two + two * z * z * z;
    let ax = two * (w + e * z);
    let by = two * z * w;
    let cr = four * e - ax;
    let l = ax * e + by * w;
    let v = cr * rd - by * rn;
    assert_eq!(by * z, cr);
    assert_eq!(rn * l, rd * (by * e + cr * w));
    assert_eq!(v * (r * e + t * w), l * (s * rd - rn * t));
    assert_eq!(
        four * w * e * (one - z) - z * z * w * w - (z * e - w) * (z * e - w),
        zero
    );
    println!("contact, mixed cancellation, two velocity identities and dual diffusivity exact");
    // Independent second-order Taylor arithmetic about arbitrary blocks.
    fn add(a: [i128; 3], b: [i128; 3]) -> [i128; 3] {
        std::array::from_fn(|i| a[i] + b[i])
    }
    fn mul(a: [i128; 3], b: [i128; 3]) -> [i128; 3] {
        std::array::from_fn(|n| (0..=n).map(|j| a[j] * b[n - j]).sum())
    }
    let neg = |a: [i128; 3]| a.map(|x| -x);
    let sq = |x| mul(x, x);
    let one = [1, 0, 0];
    let mut count = 0;
    let mut bad = 0;
    for z in -2i128..=2 {
        for w in -2i128..=2 {
            for rho in -1i128..=2 {
                for k in 1..=3 {
                    for h in -2i128..=2 {
                        for j in -2i128..=2 {
                            for l in -2i128..=2 {
                                let x = [z, rho * h, -l];
                                let y = [0, -h, 0];
                                let vel = [w, -k * h, 0];
                                let sy = [0, 0, -k * (j - h * h)];
                                let sx = sy.map(|v| -rho * v);
                                let mixed = add(add(mul(x, vel), y), neg(sx));
                                let diag = add(add(add(one, neg(vel)), mul(y, vel)), neg(sy));
                                let trace = add(add(x, diag), neg(one));
                                let det = add(
                                    add(
                                        mul(add(one, neg(x)), add(one, neg(diag))).map(|x| 4 * x),
                                        neg(sq(mixed)),
                                    ),
                                    neg(sq(trace)),
                                );
                                let (a, b, c) = (2 * (w + z), 2 * z * w, 4 - 2 * (w + z));
                                let base = 4 * w * (1 - z) - (z * w).pow(2) - (z - w).pow(2);
                                let first =
                                    -(a * rho + b * (rho * w - k * z - 1) + c * (k - w)) * h;
                                let second = (a + b * w) * l
                                    - k * (c - b * rho) * j
                                    - ((rho + w - k).pow(2) + (rho * w - k * z - 1).pow(2)) * h * h;
                                assert_eq!(det, [base, first, second]);
                                assert_eq!(4 * (1 - z) * w - (z * w).pow(2), base + (z - w).pow(2));
                                bad +=
                                    usize::from(second != second + k * (c - b * rho) * (j - h * h));
                                count += 1;
                            }
                        }
                    }
                }
            }
        }
    }
    assert!(bad > 0);
    println!("{count} jets, omitted velocity derivatives change {bad} second coefficients");
}
