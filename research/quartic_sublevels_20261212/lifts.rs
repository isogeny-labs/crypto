type M = [[i128; 4]; 4];
const I: M = [[1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 1, 0], [0, 0, 0, 1]];
const J: M = [[0, 1, 0, 0], [-1, 0, 0, 0], [0, 0, 0, 1], [0, 0, -1, 0]];
fn matrix(f: impl Fn(usize, usize) -> i128) -> M {
    std::array::from_fn(|i| std::array::from_fn(|j| f(i, j)))
}
fn mul(a: M, b: M) -> M {
    matrix(|i, j| (0..4).map(|k| a[i][k] * b[k][j]).sum())
}
fn inv(a: M) -> M {
    let r = mul(mul(J, matrix(|i, j| -a[j][i])), J);
    assert_eq!(mul(a, r), I);
    r
}
fn trans(v: [i128; 4], n: i128) -> M {
    matrix(|i, j| I[i][j] + n * v[i] * (0..4).map(|k| v[k] * J[k][j]).sum::<i128>())
}
fn norms(a: M) -> [i128; 2] {
    let mut w = 0;
    for i in 0..4 {
        for j in 0..i {
            for k in 0..4 {
                for l in 0..k {
                    w += (a[i][k] * a[j][l] - a[i][l] * a[j][k]).pow(2)
                }
            }
        }
    }
    [a.iter().flatten().map(|x| x * x).sum(), w]
}
fn main() {
    let (mut cases, mut noncommuting, mut reversed, mut missing) = (0, 0, 0, 0);
    for s in -3..=3 {
        for t in -3..=3 {
            let g = trans([1, s, t, 1], 1);
            let a = mul(trans([t, 0, 1, s], -1), trans([0, 1, t, 0], 1));
            for j in -5..=5 {
                if j == 0 {
                    continue;
                }
                let gamma = trans([s, 1, 0, t], j);
                let ret = mul(mul(inv(g), gamma), g);
                let v = mul(inv(g), matrix(|i, _| [s, 1, 0, t][i])).map(|row| row[0]);
                assert_eq!(ret, trans(v, j));
                let size = j * v.iter().map(|x| x * x).sum::<i128>();
                assert_eq!(norms(ret), [4 + size * size, 6 + 2 * size * size]);
                for k in [
                    I,
                    J,
                    [[0, 0, 1, 0], [0, 0, 0, 1], [1, 0, 0, 0], [0, 1, 0, 0]],
                ] {
                    let b = mul(mul(ret, a), inv(k));
                    assert_eq!(mul(gamma, mul(g, a)), mul(g, mul(b, k)));
                    assert_eq!(ret, mul(mul(b, k), inv(a)));
                    let (na, nb, nr) = (norms(a), norms(b), norms(ret));
                    assert_eq!(na, norms(inv(a)));
                    for m in 0..2 {
                        assert!(nr[m] <= na[m] * nb[m]);
                    }
                    noncommuting += usize::from(mul(a, b) != mul(b, a));
                    reversed += usize::from(mul(mul(inv(a), b), k) != ret);
                    missing += usize::from(mul(b, inv(a)) != ret);
                    cases += 1;
                }
            }
        }
    }
    assert!(noncommuting > 0 && reversed > 0 && missing > 0);
    println!("{cases} lift pairs, {noncommuting} noncommuting, {reversed} reversed and {missing} dropped isotropy failures");
    let mut count = 0;
    for r in 2..=25i128 {
        for b in 1..=25i128 {
            let mut former = None;
            for a in 0..=b {
                let (c, s, h) = (b * b - a * a, 2 * a * b, b * b + a * a);
                let den = h * r * r;
                // D R D, D=diag(r,1/r), and the shear of size c/h (r²-r^(-2)).
                let prod = [r.pow(4) * c, r * r * s, -r * r * s, c];
                let shear = [den, (r.pow(4) - 1) * c, 0, den];
                let gram = |m: [i128; 4]| {
                    assert_eq!(m[0] * m[3] - m[1] * m[2], den * den);
                    m.into_iter().map(|x| x * x).sum::<i128>()
                };
                assert_eq!(gram(prod), gram(shear));
                assert!((r.pow(4) - 1) * c <= h * (r.pow(4) - 1));
                if let Some((p, q)) = former {
                    assert!(p * h > c * q);
                }
                former = Some((c, h));
                if a == 0 {
                    assert_eq!(shear[1], h * (r.pow(4) - 1))
                }
                if a == b {
                    assert_eq!(shear[1], 0)
                }
                count += 1;
            }
        }
    }
    println!("{count} equal Gram polynomials and sharp shear endpoint checks");
}
