type Z = i128;
const P: Z = 1_000_000;
fn poly(c: Z) -> Z {
    let w = c * (c - 2 * P);
    4 * w * w - 5 * w * P * P - 25 * P.pow(4)
}
fn reference(c: Z, x: Z, y: Z) -> Z {
    (3 * c - x - y).pow(2) - (x + y).pow(2) - 6 * (x * x + y * y)
}
fn main() {
    let l = 3_049_863;
    let h = l + 1;
    let a = 780_776;
    let b = a + 1;
    assert!(poly(l) < 0 && poly(h) > 0);
    assert!((4 * a + P).pow(2) < 17 * P * P && (4 * b + P).pow(2) > 17 * P * P);
    let mut count = 0;
    for (x, y) in [(2_500_000, 0), (1_510_000, 1_510_000)] {
        assert!(3 * l > x + y && reference(l, x, y) > 0);
        for (u, v) in [(a, b), (P, P)] {
            let max_q = (x * P - u * (l - y)).abs().max((x * P - v * (h - y)).abs());
            let pure = 4 * (l - x) * (l - y) * u * P - (x * v + y * P).pow(2);
            assert!(x < l && pure > 0 && max_q < 2 * l * P);
            assert!(pure - max_q.pow(2) > 7 * P.pow(4) / 100);
            for i in 0..=100 {
                let k = u + (P - u) * i / 100;
                let t11 = x * P;
                let t22 = y * k + l * (P - k);
                let twice = x * k + y * P;
                let q = t11 + t22 - l * P;
                let det4 = 4 * t11 * t22 - twice * twice;
                let middle = 3 * q * q - 4 * (t11 + t22) * q + det4;
                assert!(middle > 0);
                assert_eq!(
                    middle + q * q,
                    4 * (l * P - t11) * (l * P - t22) - twice * twice
                );
                count += 1;
            }
        }
    }
    assert!(reference(h, 2_520_000, 0) < 0);
    let nx = |c, u| 2 * (P * P + u * u) + c * u;
    let ny = |c, u| P * P + u * u + c * u * (2 * P - u) / P;
    let (x0, x1, y0, y1) = (nx(l, a), nx(h, b), ny(l, a), ny(h, b) + 1);
    assert!(x0 > 0 && 7 * x1 < 10 * y0 && 10 * y1 < 9 * x0 && x1 * x1 + y1 * y1 < 64 * P.pow(4));
    assert!(2 * 8 * 1000 < 20000);
    assert!(2500 * 10 > 2001 * 10 + 1001 && 1510 * 198 > 2001 * 100 + 1001 * 98);
    let height = |x: Z, y: Z| (250 * x).max(200 * x + 100 * y).max(151 * (x + y));
    let mut contacts = 0;
    let test = |x: Z, y: Z| {
        let f = height(x, y);
        assert!(f * f > 210 * 210 * (x * x + y * y) && f * f < 300 * 300 * (x * x + y * y));
        let lhs = 100 * (7 * x + 3 * y);
        assert!(5 * lhs <= 17 * f);
        5 * lhs == 17 * f
    };
    for (x, y) in [(1, 0), (2, 1), (51, 49), (1, 1)] {
        test(x, y);
    }
    for y in 0..=4096 {
        if test(4096, y) {
            contacts += 1;
            assert_eq!(y, 2048);
        }
    }
    assert_eq!(contacts, 1);
    assert!(1000 * (7 * 2 + 3) * 100 > 4 * 849 * height(2, 1));
    assert!(5 * 100 * (7 * 5 + 3) > 17 * 1100);
    println!("stress samples={count} outer determinants > 0.07; axis 2.52 rejected");
    println!("directions=4097 linear support contacts={contacts} at Y/X=1/2");
}
