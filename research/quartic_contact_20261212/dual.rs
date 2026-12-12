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
    println!("dual block {a:?} {c:?} {b:?}, kernel and two stress identities exact");
    // Independent rational eigenframes. Rotate diag(l,k,0) through a 3-4-5 frame.
    // The T entries are in units 1/25. Reconstruct both compression determinants.
    let mut frames = 0;
    for l in -7i128..=13 {
        for k in -7i128..=13 {
            let x = 9 * l + 16 * k;
            let y = 16 * l + 9 * k;
            let h = 12 * (l - k);
            let q = x + y - 25;
            let direct = (50 - 2 * y) * (50 - 2 * x) * 2 - 2 * q * q - 8 * h * h;
            // For M=[[2(25-y),-q,2h],[-q,2(25-x),2h],[2h,2h,50]]
            // det(M) = 50 times det of compression in the trace-free basis.
            let aa = 2 * (25 - y);
            let cc = 2 * (25 - x);
            let top = 2 * h;
            let determinant = aa * (50 * cc - top * top)
                + q * (-50 * q - top * top)
                + top * (-q * top - cc * top);
            let compressed = (50 * l - 2 * q) * (50 * k - 2 * q) - q * q;
            assert_eq!(determinant, 50 * compressed);
            assert_eq!(direct, 2 * compressed);
            for i in -3i128..=3 {
                for j in -3i128..=3 {
                    let norm = i * i + j * j + (i + j) * (i + j);
                    let a = 9 * i + 16 * j;
                    let c = 16 * i + 9 * j;
                    let b = 12 * (i - j);
                    let value = 2
                        * (x * (a * a + b * b) + y * (c * c + b * b) + 2 * h * b * (a + c))
                        - q * 625 * norm;
                    assert_eq!(value, 625 * (50 * (l * i * i + k * j * j) - q * norm));
                    frames += 1;
                }
            }
        }
    }
    println!("{frames} rational trace-free comparisons");
    // Axis determinant and square completion, common denominator 100.
    let d = 100i128;
    for x in 60..=100i128 {
        for v in 0..=130i128 {
            let det = 4 * v * (d - x) * d * d - x * x * v * v - (x - v).pow(2) * d * d;
            assert_eq!(
                det * (d * d + x * x),
                d * d * (4 * d.pow(4) - 4 * x * d.pow(3) - x.pow(4))
                    - ((d * d + x * x) * v - (2 * d - x) * d * d).pow(2)
            );
            for y in 0..=10i128 {
                let shifted = 4 * v * (d - x) * (d - y) * d
                    - (x * v + y * d).pow(2)
                    - (x * d + v * (y - d)).pow(2);
                assert_eq!(
                    det - shifted,
                    2 * v * d * (2 * d - v) * y + (d * d + v * v) * y * y
                );
            }
        }
    }
    let (x, v, d) = (862i128, 653i128, 1000i128);
    let (a, c, b) = (32, 100, -37);
    let loss = v * d * a * a + (d - x) * d * c * c - (x - v) * d * a * c
        + d * d * b * b
        + x * v * b * (a + c);
    assert!(loss < 0);
    println!("forbidden slope 862/1000, half-form numerator {loss}");
}
