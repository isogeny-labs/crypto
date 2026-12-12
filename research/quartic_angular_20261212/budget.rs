fn main() {
    let u = 2i64.pow(12) * 3 * 5i64.pow(8) * 7 * 11;
    let b = u / 7;
    let beta = 6 * b;
    let cut = u / 25;
    let endpoint = 9 * u / 56;
    let alpha = 81 * u / 500;
    let mean = 21 * u / 10;
    let strip = 7 * u / 10;
    let core = u / 2;
    let cost = 21 * u / 5;
    for (width, n) in [(strip, 15), (core, 21)] {
        assert_eq!((n * width - mean) / 2, cost);
        assert!(cost + 6 * width <= 42 * u / 5);
    }
    assert_eq!(9 * u / 2 - u * 42 / 10, 3 * u / 10);
    assert!(69 * b < 10 * u && 73 * (3 * u / 22) < 10 * u);
    assert!(64 * 15 * 10 + 14 * 15 < 10000 && 69 * 15 * 10 - 14 * 15 > 10000);
    assert!(69 * 14 * 10 + 13 * 14 < 10000 && 73 * 14 * 10 - 13 * 14 > 10000);
    assert!(9 * u / 2 + 5 * u > u + cost + 6 * strip);
    assert!(9 * u / 2 + 5 * u < u + cost + 7 * strip);
    for t in [0, cut] {
        let y = b - t;
        let m = y + 11 * t / 10;
        let w8 = u - 6 * y - 26 * t / 5;
        let w7 = 3 * u / 2 - 19 * y / 2 - 47 * t / 5;
        let w6 = 2 * u - 10 * y - 26 * t / 5;
        assert!(y > 0);
        assert_eq!(m, b + t / 10);
        assert_eq!(w7, m);
        assert_eq!(w8, b + 4 * t / 5);
        assert!(w6 > m);
    }
    for t in [cut, endpoint, alpha] {
        let y = 3 * u / 22 - 21 * t / 25;
        assert!(y > 0 && y < 3 * u / 22);
        for v in [
            y + 11 * t / 10,
            u - 6 * y - 26 * t / 5,
            3 * u / 2 - 10 * y - 26 * t / 5,
        ] {
            assert!(v > b);
        }
    }
    assert_eq!(8 * endpoint, 9 * b);
    assert!(8 * alpha > 9 * b);
    assert!(u - 4 * endpoint < 37 * u / 100 && u - 4 * endpoint > 35 * u / 100);
    assert_eq!(u - 6 * endpoint, u / 28);
    assert_eq!(u - 6 * alpha, 7 * u / 250);
    assert!(u - 4 * alpha > 35 * u / 100 && u - 4 * alpha < 37 * u / 100);
    assert!(u > 6 * alpha && u / 2 > 2 * alpha);
    for theta in [u / 100, u / 22] {
        assert!(u + 7 * theta + alpha < 2 * u - b);
    }
    assert_eq!(3 * u - 4 * beta / 3, 2 * u - b);
    assert!(3 * u - 133 * beta / 100 > 2 * u - b);
    assert!(u + beta + 7 * u / 1000 > 2 * u - b);
    assert!(u + beta - u / 16 + 7 * u / 1000 < 2 * u - b);
    assert!(5 * u / 2 - 277 * beta / 250 < 2 * u - b && 2 * u - beta / 2 < 2 * u - b);
    for d in [0, u / 16] {
        let q = 3 * d / 2;
        let eta = d / 8;
        assert!(eta <= u / 100 && 2 * q <= 32 * eta);
        assert_eq!(u + 7 * eta + beta - d, 2 * u - b - d / 8);
        assert_eq!(3 * u - 4 * (beta - d) / 3 - q, 2 * u - b - d / 6);
        assert!(5 * u / 2 - 277 * (beta - d) / 250 - q < 2 * u - b);
        assert!(2 * u - (beta - d) / 2 - q < 2 * u - b);
        assert!(3 * u / 2 + q < 2 * u - b);
    }
    println!("units={u} target=1/7 near slopes=[1/10,4/5,1/10] angular cutoff=1/25");
    println!("threshold=9/56 terminal=81/500 mesh=7/250 critical=6/7 fiber gains=[1/8,1/6]");
}
