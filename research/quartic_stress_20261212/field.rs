type Z = i128;
const P: Z = 1_000_000;
fn cost(c: Z, u: Z, x: Z, y: Z) -> Z {
    4 * u * (c - x) * (c - y) * P - (x * u + y * P).pow(2) - (x * P + u * (y - c)).pow(2)
}
fn walls() {
    let d = 32i128;
    let mut cases = 0;
    for i in 0..d {
        for j in 0..=i {
            // Half-angle coordinates i/d and j/d. Express coth before multiplying by velocity.
            let angular = |i: Z| {
                if i == 0 {
                    d * d
                } else {
                    (d * d + i * i) * i / i
                }
            };
            for k in [i, j] {
                assert_eq!(d * d - k * k + angular(k), 2 * d * d);
            }
            let root = |a: Z, b: Z| {
                let v = (a + b) * d;
                if v == 0 {
                    d * d + a * b
                } else {
                    // cosh((X+Y)/2) / sinh((X+Y)/2), including signed Y
                    let cos = d * d + a * b;
                    let sin = (a + b) * d;
                    assert_eq!(cos * cos - sin * sin, (d * d - a * a) * (d * d - b * b));
                    cos * v / sin
                }
            };
            assert_eq!(root(i, j) + root(i, -j), 2 * d * d);
            cases += 1;
        }
    }
    println!("reference half-angle pairs={cases} including equal, axis and origin");
}
fn main() {
    walls();
    let sign = |c: Z| {
        let w = c * (c - 2 * P);
        4 * w * w - 5 * w * P * P - 25 * P.pow(4)
    };
    let lo = 3_049_863;
    let hi = lo + 1;
    let u = 780776;
    let v = u + 1;
    assert!(sign(lo) < 0 && sign(hi) > 0 && sign(3_049_000) < 0);
    assert!((4 * u + P).pow(2) < 17 * P * P && (4 * v + P).pow(2) > 17 * P * P);
    assert!(cost(hi, P, 2 * P, P) < 0);
    assert!(cost(hi, 850000, 2 * P, P) < 0);
    assert!(cost(3060000, 850000, 2 * P, P) > 0);
    for (x, y) in [(1510000, 1510000), (2200000, 0)] {
        for (a, b) in [(u, v), (P, P), (850000, 850000)] {
            let q = (x * P + a * (y - lo))
                .abs()
                .max((x * P + b * (y - hi)).abs());
            let bound = 4 * a * (lo - x) * (lo - y) * P - (x * b + y * P).pow(2) - q * q;
            assert!(bound > 7 * P.pow(4) / 100);
            for j in 0..=100 {
                let h = a + (P - a) * j / 100;
                assert!(cost(lo, h, x, y) > 0);
            }
        }
    }
    // Direction n = (1+u^2) p + C (u, u(2-u)).
    let nx = |c, h| 2 * (P * P + h * h) + c * h;
    let ny = |c, h| P * P + h * h + c * h * (2 * P - h) / P;
    let (x0, x1, y0, y1) = (nx(lo, u), nx(hi, v), ny(lo, u), ny(hi, v) + 1);
    assert!(5 * P * P < x0 && x1 < 6 * P * P && 4 * P * P < y0 && y1 < 5 * P * P);
    assert!(10 * y0 > 7 * x1 && 10 * y1 < 9 * x0);
    assert!(x1 * x1 + y1 * y1 < 64 * P.pow(4));
    // Entire tangent disk has radius <8/20000 and diameter <1/1000.
    assert!(2 * 8 * 1000 < 20000);
    assert!(2200 * 10 > 2001 * 10 + 1001);
    assert!(1510 * 198 > 2001 * 100 + 1001 * 98);
    for t in 0i128..=1000 {
        let curved = 2000 * 1000 + 1000 * t;
        let flat = 2_200_000.max(1510 * (1000 + t));
        let h = curved.max(flat);
        assert!(h * h > 2100i128.pow(2) * (1000 * 1000 + t * t));
    }
    // Old linear face has equal heights at (10,5), (11,3), independent directions.
    let p = |x: Z, y: Z| 2 * x + y;
    assert_eq!(p(10, 5), p(11, 3));
    assert!(10 * y0 > 5 * x1 && 11 * y0 > 3 * x1);
    // A discontinuity across Y=tX would contribute a negative singular term
    // for the primitive stress supported on the second complex line.
    let normal = [-1, 10, 0];
    let eig = [1, 0, -1];
    let jump = [0, v - P, 0];
    let singular: Z = (0..3)
        .map(|i| normal[i] * (1 - eig[i] * eig[i]) * jump[i])
        .sum();
    assert!(singular < 0);
    println!("C in ({lo},{hi}) / {P}, u in ({u},{v}) / {P}; wall and contact tests passed");
}
