mod witness {
    include!("dual.rs");
    #[derive(Clone, Copy, Debug, PartialEq)]
    struct Jet([R; 3]);
    impl Add for Jet {
        type Output = Self;
        fn add(self, b: Self) -> Self {
            Self(std::array::from_fn(|i| self.0[i] + b.0[i]))
        }
    }
    impl Sub for Jet {
        type Output = Self;
        fn sub(self, b: Self) -> Self {
            Self(std::array::from_fn(|i| self.0[i] - b.0[i]))
        }
    }
    impl Mul for Jet {
        type Output = Self;
        fn mul(self, b: Self) -> Self {
            Self(std::array::from_fn(|i| {
                (0..=i).fold(c(0), |s, j| s + self.0[j] * b.0[i - j])
            }))
        }
    }
    fn constant(x: R) -> Jet {
        Jet([x, c(0), c(0)])
    }
    fn second(x: R) -> Jet {
        Jet([c(0), c(0), x])
    }
    type Mat = [[Jet; 3]; 3];
    fn product(a: Mat, b: Mat) -> Mat {
        std::array::from_fn(|i| {
            std::array::from_fn(|j| (0..3).fold(constant(c(0)), |s, h| s + a[i][h] * b[h][j]))
        })
    }
    fn stress(sq: Mat) -> Mat {
        let n = sq[0][0] + sq[1][1] + sq[2][2];
        std::array::from_fn(|i| {
            std::array::from_fn(|j| (if i == j { n } else { constant(c(0)) }) - sq[i][j] - sq[i][j])
        })
    }
    pub fn check() {
        main();
        let z = R([0, 1, 0, 0], 1);
        let q = R([4, 0, 1, 1], 2);
        let w = R([2, -1, 2, 1], 5);
        let r = R([-12, 94, 25, -4], 182);
        let a = R([8, -5, 10, -1], 19);
        let b = R([46, -24, 10, -1], 38);
        let il = R([4, -2, -1, 2], 10);
        let ih = R([24, -6, 41, 8], 182);
        assert_eq!(il * (z + q), c(1));
        assert_eq!(ih * (q + w), c(1));
        let zero = constant(c(0));
        let one = constant(c(1));
        let two = constant(c(2));
        let (mut count, mut no_move, mut no_repair) = (0, 0, 0);
        for k in 1..=4 {
            let y = a + c(k) * b;
            let x = z - r;
            let d = (r * y - w * x) * ih;
            let loss = (w * x * x - (z - w) * x * y + (c(1) - z) * y * y) * il * ih;
            for h in -4..=4 {
                for j in -4..=4 {
                    let h = c(h);
                    let j = c(j);
                    let rate = d * j + (d + loss) * h * h;
                    let fix = rate + x * (j + h * h);
                    for repair in [false, true] {
                        let p = Jet([z, x * h, if repair { fix } else { c(0) }]);
                        let q1 = Jet([q, y * h, c(0)]);
                        let m = [
                            [p, zero - one, zero],
                            [zero - one, q1, zero],
                            [zero, zero, zero - p - q1],
                        ];
                        let s = stress(product(m, m));
                        let g = two * (p + q1);
                        let gs = constant(c(2) * (z + q));
                        assert_eq!(s[0][0], g * q1);
                        assert_eq!(s[0][1], g);
                        assert_eq!(s[1][1], g * p);
                        let th = Jet([c(0), h, c(0)]);
                        let dx = second(rate) - constant(r) * th;
                        let dy = th;
                        let der = |v: R, i: usize, l: usize| {
                            let dp = second(x * j * v);
                            let dq = second(y * j * v);
                            let dm = [
                                [dp, zero, zero],
                                [zero, dq, zero],
                                [zero, zero, zero - dp - dq],
                            ];
                            let left = product(m, dm);
                            let right = product(dm, m);
                            let ds = stress(std::array::from_fn(|i| {
                                std::array::from_fn(|j| left[i][j] + right[i][j])
                            }));
                            // quotient rule multiplied through by g squared
                            ds[i][l] * g - s[i][l] * two * (dp + dq)
                        };
                        let tr = s[0][0] + s[1][1] + s[2][2];
                        let mut dropped = [zero; 2];
                        let mut full = [zero; 2];
                        for l in 0..2 {
                            let bulk = if l == 0 { tr - s[1][1] } else { s[1][1] };
                            dropped[l] = (s[0][l] * (constant(z) + dx) + s[1][l] * dy - bulk) * g;
                            full[l] = dropped[l] + der(c(0) - r, 0, l) + der(c(1), 1, l);
                        }
                        assert_eq!(full[0] + constant(w) * full[1], zero);
                        if repair {
                            assert_eq!(full, [zero; 2]);
                            no_move += usize::from(dropped != full);
                            count += 1;
                        } else {
                            assert_eq!(full[1], gs * gs * second(fix));
                            no_repair += usize::from(full != [zero; 2]);
                        }
                    }
                }
            }
        }
        assert!(no_move > 0 && no_repair > 0);
        println!("{count} exact moving witness jets, {no_move} fail without row derivatives, {no_repair} fail without repair");
    }
}
fn main() {
    witness::check()
}
