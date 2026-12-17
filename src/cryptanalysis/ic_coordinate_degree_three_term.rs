//! Three-term (`S_4`) versions of the coordinate systems of the parent
//! module (`research/prime_field_msolve_model_sweep_m3_20261215/`).
//!
//! The planted relation is `[9]G + [27]G + [9]G = [45]G`.  The four-variable
//! summation polynomial `S_4` is the dense one of
//! [`super::super::semaev_prime_poly::Curve::summation_poly`] on the short
//! Weierstrass model, substituted into each model's coordinate:
//!
//! - Montgomery `u`: `x = u + a/3` (the shift of the parent's
//!   `short_weierstrass_system`);
//! - quotient `w`: the same on the 2-isogenous curve, with `x = w + a`;
//! - Edwards `y`: the Mobius map `u = (1 + y)/(1 - y)` of the parent's
//!   `to_twisted_edwards`, with denominators cleared.
//!
//! The two affine models chain their two-term addition equations twice
//! (`P_1 + P_2 = A`, `A + P_3 = T`).

use std::collections::BTreeMap;

use super::super::semaev_prime_poly::Curve as ShortWeierstrass;
use super::super::semaev_prime_poly::MPoly;
use super::{
    add_mod, affine, constant, edwards_roots, factor_base_polynomial, inv_mod, montgomery_roots,
    mul_mod, quotient_roots, sub_mod, to_cas_systems, CoordinateSystem, DegreeCasSystem,
    ExpectedOutcome, MatchedFixture, MontgomeryCurve, Point, SparsePolynomial, SweepSpec,
};

/// The scalars of the planted relation `[9]G + [27]G + [9]G = [45]G`.
pub const PLANTED_THIRD: u64 = 9;
pub const PLANTED_TARGET: u64 = 45;

/// The short Weierstrass coefficients of `v^2 = u^3 + a*u^2 + b*u` under
/// `x = u + a/3` (the parent's `short_weierstrass_system` substitution).
fn short_form(a: u64, b: u64, p: u64) -> (u64, u64) {
    let inverse_three = inv_mod(3, p);
    let a_squared = mul_mod(a, a, p);
    let a_cubed = mul_mod(a_squared, a, p);
    (
        sub_mod(b, mul_mod(a_squared, inverse_three, p), p),
        sub_mod(
            mul_mod(mul_mod(2, a_cubed, p), inv_mod(27, p), p),
            mul_mod(mul_mod(a, b, p), inverse_three, p),
            p,
        ),
    )
}

fn pow_mod(mut base: u64, mut exponent: u32, modulus: u64) -> u64 {
    let mut result = 1;
    while exponent != 0 {
        if exponent & 1 == 1 {
            result = mul_mod(result, base, modulus);
        }
        base = mul_mod(base, base, modulus);
        exponent >>= 1;
    }
    result
}

/// `1 + sign * variable[index]`.
fn one_plus(variables: usize, p: u64, index: usize, sign: u64) -> SparsePolynomial {
    let mut polynomial = SparsePolynomial::constant(variables, p, 1);
    let mut exponents = vec![0; variables];
    exponents[index] = 1;
    polynomial.add_term(exponents, sign);
    polynomial
}

/// Expand a dense polynomial by substituting a sparse polynomial for each
/// variable, using the parent's sparse arithmetic only.
fn expand_dense(poly: &MPoly, substitutes: &[SparsePolynomial]) -> SparsePolynomial {
    assert_eq!(poly.vars, substitutes.len());
    let first = &substitutes[0];
    let mut result = SparsePolynomial::zero(first.variables, first.modulus);
    for exponents in poly.support() {
        let mut term = constant(first.variables, first.modulus, poly.coeff(&exponents));
        for (exponent, substitute) in exponents.iter().zip(substitutes) {
            if *exponent > 0 {
                term = term.mul(&substitute.pow(*exponent));
            }
        }
        result = result.add(&term);
    }
    result
}

/// `S_{m+1}(subs[0], ..., subs[m-1]; target_x)` of
/// `y^2 = x^3 + short_a*x + short_b`, as a sparse polynomial.
fn summation_sparse(
    p: u64,
    short_a: u64,
    short_b: u64,
    substitutes: &[SparsePolynomial],
    target_x: u64,
) -> SparsePolynomial {
    let dense =
        ShortWeierstrass::new(p, short_a, short_b).summation_poly(substitutes.len(), target_x);
    expand_dense(&dense, substitutes)
}

/// The `S_{m+1}` of `v^2 = u^3 + a*u^2 + b*u` in its own `u`-coordinate,
/// with fixed target `target_u`.
pub(crate) fn montgomery_summation(
    p: u64,
    a: u64,
    b: u64,
    us: &[SparsePolynomial],
    target_u: u64,
) -> SparsePolynomial {
    let (short_a, short_b) = short_form(a, b, p);
    let shift = mul_mod(a, inv_mod(3, p), p);
    let shifted: Vec<SparsePolynomial> = us
        .iter()
        .map(|u| u.add(&constant(u.variables, p, shift)))
        .collect();
    summation_sparse(p, short_a, short_b, &shifted, add_mod(target_u, shift, p))
}

/// The image of a Montgomery summation polynomial under `u = (1 + y)/(1 - y)`
/// in every summand and in the target, with the denominators cleared:
/// `u_i^e` of a polynomial of degree `deg` in each variable becomes
/// `(1 + y_i)^e (1 - y_i)^(deg - e)`, and the target contributes the
/// constant factor `(1 - y_T)^deg`.
fn mobius_expand(poly: &MPoly, variables: usize, p: u64, target_y: u64) -> SparsePolynomial {
    let deg = poly.deg;
    let target_factor = pow_mod(sub_mod(1, target_y, p), deg as u32, p);
    let mut result = SparsePolynomial::zero(variables, p);
    for exponents in poly.support() {
        let mut term = constant(variables, p, mul_mod(poly.coeff(&exponents), target_factor, p));
        for (index, exponent) in exponents.iter().enumerate() {
            term = term.mul(&one_plus(variables, p, index, 1).pow(*exponent));
            term = term.mul(&one_plus(variables, p, index, p - 1).pow(deg - *exponent));
        }
        result = result.add(&term);
    }
    result
}

/// `u = (1 + y)/(1 - y)` on a value.
fn from_edwards_y(p: u64, y: u64) -> u64 {
    mul_mod(add_mod(1, y, p), inv_mod(sub_mod(1, y, p), p), p)
}

/// The `S_{m+1}` in the Edwards `y`-only coordinate of the curve that is
/// the parent's `to_twisted_edwards` image of `v^2 = u^3 + a*u^2 + u`.
pub(crate) fn edwards_y_summation(
    p: u64,
    a: u64,
    ys: &[SparsePolynomial],
    target_y: u64,
) -> SparsePolynomial {
    let (short_a, short_b) = short_form(a, 1, p);
    let dense = ShortWeierstrass::new(p, short_a, short_b)
        .summation_poly(ys.len(), from_edwards_y(p, target_y));
    mobius_expand(&dense, ys[0].variables, p, target_y)
}

fn negate(curve: MontgomeryCurve, point: Point) -> Point {
    match point {
        Point::Affine { x, y } => Point::Affine { x, y: sub_mod(0, y, curve.p) },
        Point::Infinity => Point::Infinity,
    }
}

/// Every `(i, j, k, signs)` with `s1 P_i + s2 P_j + s3 P_k = T` (bit 2, 1, 0
/// of `signs` set for a negated first, second, third summand), or `= -T`
/// when `up_to_sign`, over all ordered triples of base points whose first
/// two summands have an affine sum.
pub(crate) fn signed_triples(
    curve: MontgomeryCurve,
    base: &[Point],
    target: Point,
    up_to_sign: bool,
) -> Vec<(usize, usize, usize, u8)> {
    let mut found = Vec::new();
    let negative_target = negate(curve, target);
    for (i, first) in base.iter().enumerate() {
        for (j, second) in base.iter().enumerate() {
            for (k, third) in base.iter().enumerate() {
                for signs in 0u8..8 {
                    let signed = |point: &Point, bit: u8| {
                        if signs & bit == 0 { *point } else { negate(curve, *point) }
                    };
                    let partial = curve.add(signed(first, 4), signed(second, 2));
                    if matches!(partial, Point::Infinity) {
                        continue;
                    }
                    let sum = curve.add(partial, signed(third, 1));
                    if sum == target || (up_to_sign && sum == negative_target) {
                        found.push((i, j, k, signs));
                    }
                }
            }
        }
    }
    found
}

/// The number of solutions each three-term system has by direct enumeration
/// with the repository's curve arithmetic: for the coordinate-only models
/// the ordered triples of base points with some sign pattern summing to
/// `T` or `-T`; for the two affine models the triples and sign patterns
/// summing to `T` exactly (an intermediate sum at infinity has no affine
/// solution).  Panics if the control target has a decomposition.
pub fn three_term_enumeration(spec: &SweepSpec) -> BTreeMap<&'static str, usize> {
    let fixture = three_term_fixture(spec);
    let base = fixture.factor_points();
    let mut coordinate_only = Vec::new();
    for (i, j, k, _) in signed_triples(fixture.curve, &base, fixture.target, true) {
        let tuple = (i, j, k);
        if !coordinate_only.contains(&tuple) {
            coordinate_only.push(tuple);
        }
    }
    let exact = signed_triples(fixture.curve, &base, fixture.target, false).len();
    let control = signed_triples(fixture.curve, &base, fixture.negative_target, true);
    assert!(control.is_empty(), "control target has a three-term decomposition");
    let n = coordinate_only.len();
    BTreeMap::from([
        ("montgomery-u-semaev", n),
        ("montgomery-u-aa", n),
        ("weierstrass-x-semaev", n),
        ("quotient-w-squarefree", n),
        ("quotient-w-raw-norm", n),
        ("edwards-y-semaev", n),
        ("montgomery-affine-slope", exact),
        ("edwards-affine-bilinear", exact),
        ("montgomery-u-unsatisfiable-control", 0),
    ])
}

fn is_ordinary(curve: MontgomeryCurve, point: Point) -> bool {
    match point {
        Point::Affine { x, y } => x != 0 && y != 0 && add_mod(x, 1, curve.p) != 0,
        Point::Infinity => false,
    }
}

/// The parent's [`MatchedFixture::at`] rule with the three-term target
/// `[45]G` and a control target no signed triple of base points sums to.
pub(crate) fn three_term_fixture(spec: &SweepSpec) -> MatchedFixture {
    let p = spec.p;
    assert!(spec.base_scalars.contains(&9) && spec.base_scalars.contains(&27));
    let curve = MontgomeryCurve { p, a: spec.a % p, b: 1, capital_b: 1 };
    let mut chosen = None;
    for x in 1..p {
        let Some(generator) = curve.lift_x(x) else { continue };
        let base: Vec<Point> =
            spec.base_scalars.iter().map(|&s| curve.scalar_mul(s, generator)).collect();
        if !base.iter().copied().all(|point| is_ordinary(curve, point)) {
            continue;
        }
        let target = curve.scalar_mul(PLANTED_TARGET, generator);
        if !is_ordinary(curve, target) {
            continue;
        }
        let mut negative_target = None;
        for s in 37.. {
            let candidate = curve.scalar_mul(s, generator);
            if is_ordinary(curve, candidate)
                && signed_triples(curve, &base, candidate, true).is_empty()
            {
                negative_target = Some(candidate);
                break;
            }
        }
        let distinct = |project: fn(&MontgomeryCurve, Point) -> u64| -> bool {
            let mut values: Vec<u64> =
                base.iter().map(|&point| project(&curve, point)).collect();
            values.sort_unstable();
            values.dedup();
            values.len() == base.len()
        };
        let w_of = |c: &MontgomeryCurve, point: Point| c.w(point);
        let y_of = |c: &MontgomeryCurve, point: Point| affine(c.to_twisted_edwards(point)).1;
        let u_of = |_: &MontgomeryCurve, point: Point| affine(point).0;
        if distinct(u_of) && distinct(w_of) && distinct(y_of) {
            chosen = Some(MatchedFixture {
                curve,
                generator,
                left: curve.scalar_mul(9, generator),
                right: curve.scalar_mul(27, generator),
                target,
                factor_points: base,
                negative_target: negative_target.expect("control target"),
            });
            break;
        }
    }
    chosen.expect("no three-term sweep generator on this curve")
}

fn third_point(fixture: &MatchedFixture) -> Point {
    fixture.curve.scalar_mul(PLANTED_THIRD, fixture.generator)
}

fn variables(n: usize, p: u64) -> Vec<SparsePolynomial> {
    (0..n).map(|i| SparsePolynomial::variable(n, p, i)).collect()
}

fn montgomery_x_system(
    fixture: &MatchedFixture,
    name: &'static str,
    control_role: &'static str,
    target: Point,
    expected_outcome: ExpectedOutcome,
) -> CoordinateSystem {
    let p = fixture.curve.p;
    let u = variables(3, p);
    let roots = montgomery_roots(fixture);
    let relation =
        montgomery_summation(p, fixture.curve.a, fixture.curve.b, &u, affine(target).0);
    CoordinateSystem {
        name,
        coordinate_model: "Montgomery x-only u, three-term",
        control_role,
        variable_names: vec!["u1".into(), "u2".into(), "u3".into()],
        equations: vec![
            factor_base_polynomial(&u[0], &roots),
            factor_base_polynomial(&u[1], &roots),
            factor_base_polynomial(&u[2], &roots),
            relation,
        ],
        known_solution: (expected_outcome == ExpectedOutcome::PlantedSolution).then(|| {
            vec![
                affine(fixture.left).0,
                affine(fixture.right).0,
                affine(third_point(fixture)).0,
            ]
        }),
        expected_outcome,
    }
}

fn short_weierstrass_system(fixture: &MatchedFixture) -> CoordinateSystem {
    let p = fixture.curve.p;
    let x = variables(3, p);
    let (short_a, short_b) = short_form(fixture.curve.a, fixture.curve.b, p);
    let shift = mul_mod(fixture.curve.a, inv_mod(3, p), p);
    let to_x = |point: Point| add_mod(affine(point).0, shift, p);
    let roots: Vec<_> = fixture.factor_points().into_iter().map(to_x).collect();
    let relation = summation_sparse(p, short_a, short_b, &x, to_x(fixture.target));
    CoordinateSystem {
        name: "weierstrass-x-semaev",
        coordinate_model: "short Weierstrass x-only, three-term",
        control_role: "matched_model",
        variable_names: vec!["x1".into(), "x2".into(), "x3".into()],
        equations: vec![
            factor_base_polynomial(&x[0], &roots),
            factor_base_polynomial(&x[1], &roots),
            factor_base_polynomial(&x[2], &roots),
            relation,
        ],
        known_solution: Some(vec![
            to_x(fixture.left),
            to_x(fixture.right),
            to_x(third_point(fixture)),
        ]),
        expected_outcome: ExpectedOutcome::PlantedSolution,
    }
}

/// Slope of the addition `left + right` on `v^2 = u^3 + a*u^2 + b*u`.
fn slope(curve: MontgomeryCurve, left: Point, right: Point) -> u64 {
    let p = curve.p;
    let (x1, y1) = affine(left);
    let (x2, y2) = affine(right);
    if x1 == x2 && y1 == y2 {
        let numerator = add_mod(
            add_mod(mul_mod(3, mul_mod(x1, x1, p), p), mul_mod(mul_mod(2, curve.a, p), x1, p), p),
            curve.b,
            p,
        );
        mul_mod(numerator, inv_mod(mul_mod(mul_mod(2, curve.capital_b, p), y1, p), p), p)
    } else {
        mul_mod(sub_mod(y2, y1, p), inv_mod(sub_mod(x2, x1, p), p), p)
    }
}

/// The values of `u1,v1,u2,v2,u3,v3,ua,va,lambda1,lambda2` for a
/// decomposition `first + second + third = T` of the affine-slope system;
/// `None` when `first + second` is at infinity.
pub(crate) fn affine_slope_values(
    curve: MontgomeryCurve,
    first: Point,
    second: Point,
    third: Point,
) -> Option<Vec<u64>> {
    let partial = curve.add(first, second);
    if matches!(partial, Point::Infinity) {
        return None;
    }
    let (a_u, a_v) = affine(partial);
    Some(vec![
        affine(first).0,
        affine(first).1,
        affine(second).0,
        affine(second).1,
        affine(third).0,
        affine(third).1,
        a_u,
        a_v,
        slope(curve, first, second),
        slope(curve, partial, third),
    ])
}

fn montgomery_affine_system(fixture: &MatchedFixture) -> CoordinateSystem {
    let p = fixture.curve.p;
    let var = |i: usize| SparsePolynomial::variable(10, p, i);
    let (u1, v1) = (var(0), var(1));
    let (u2, v2) = (var(2), var(3));
    let (u3, v3) = (var(4), var(5));
    let (ua, va) = (var(6), var(7));
    let (lambda1, lambda2) = (var(8), var(9));
    let k = |value: u64| constant(10, p, value);
    let roots = montgomery_roots(fixture);
    let (target_u, target_v) = affine(fixture.target);
    let big_b = fixture.curve.capital_b;
    let curve_equation = |u: &SparsePolynomial, v: &SparsePolynomial| {
        v.pow(2)
            .scale(big_b)
            .sub(&u.pow(3))
            .sub(&u.pow(2).scale(fixture.curve.a))
            .sub(&u.scale(fixture.curve.b))
    };
    CoordinateSystem {
        name: "montgomery-affine-slope",
        coordinate_model: "Montgomery affine (u,v,lambda), two chained additions",
        control_role: "auxiliary_variable_candidate",
        variable_names: [
            "u1", "v1", "u2", "v2", "u3", "v3", "ua", "va", "lambda1", "lambda2",
        ]
        .into_iter()
        .map(str::to_owned)
        .collect(),
        equations: vec![
            factor_base_polynomial(&u1, &roots),
            factor_base_polynomial(&u2, &roots),
            factor_base_polynomial(&u3, &roots),
            curve_equation(&u1, &v1),
            curve_equation(&u2, &v2),
            curve_equation(&u3, &v3),
            curve_equation(&ua, &va),
            lambda1.mul(&u2.sub(&u1)).sub(&v2.sub(&v1)),
            lambda1
                .pow(2)
                .scale(big_b)
                .sub(&k(fixture.curve.a))
                .sub(&u1)
                .sub(&u2)
                .sub(&ua),
            lambda1.mul(&u1.sub(&ua)).sub(&v1).sub(&va),
            lambda2.mul(&u3.sub(&ua)).sub(&v3.sub(&va)),
            lambda2
                .pow(2)
                .scale(big_b)
                .sub(&k(fixture.curve.a))
                .sub(&ua)
                .sub(&u3)
                .sub(&k(target_u)),
            lambda2.mul(&ua.sub(&k(target_u))).sub(&va).sub(&k(target_v)),
        ],
        known_solution: affine_slope_values(
            fixture.curve,
            fixture.left,
            fixture.right,
            third_point(fixture),
        ),
        expected_outcome: ExpectedOutcome::PlantedSolution,
    }
}

fn quotient_system(fixture: &MatchedFixture, raw_norm: bool) -> CoordinateSystem {
    let p = fixture.curve.p;
    let w = variables(3, p);
    let roots = quotient_roots(fixture);
    let quotient = fixture.curve.quotient_curve();
    let shifted: Vec<SparsePolynomial> = w
        .iter()
        .map(|wi| wi.add(&constant(3, p, fixture.curve.a)))
        .collect();
    let target = add_mod(fixture.curve.w(fixture.target), fixture.curve.a, p);
    let square_free = montgomery_summation(p, quotient.a, quotient.b, &shifted, target);
    CoordinateSystem {
        name: if raw_norm { "quotient-w-raw-norm" } else { "quotient-w-squarefree" },
        coordinate_model: if raw_norm {
            "w=u+1/u, unsquare-free norm S_4^4"
        } else {
            "w=u+1/u on the 2-isogenous curve, three-term"
        },
        control_role: if raw_norm { "multiplicity_candidate" } else { "quotient_reference" },
        variable_names: vec!["w1".into(), "w2".into(), "w3".into()],
        equations: vec![
            factor_base_polynomial(&w[0], &roots),
            factor_base_polynomial(&w[1], &roots),
            factor_base_polynomial(&w[2], &roots),
            if raw_norm { square_free.pow(4) } else { square_free },
        ],
        known_solution: Some(vec![
            fixture.curve.w(fixture.left),
            fixture.curve.w(fixture.right),
            fixture.curve.w(third_point(fixture)),
        ]),
        expected_outcome: ExpectedOutcome::PlantedSolution,
    }
}

fn edwards_y_system(fixture: &MatchedFixture) -> CoordinateSystem {
    let p = fixture.curve.p;
    let y = variables(3, p);
    let roots = edwards_roots(fixture);
    let edwards_y =
        |point: Point| affine(fixture.curve.to_twisted_edwards(point)).1;
    CoordinateSystem {
        name: "edwards-y-semaev",
        coordinate_model: "twisted Edwards y-only, three-term",
        control_role: "matched_model",
        variable_names: vec!["y1".into(), "y2".into(), "y3".into()],
        equations: vec![
            factor_base_polynomial(&y[0], &roots),
            factor_base_polynomial(&y[1], &roots),
            factor_base_polynomial(&y[2], &roots),
            edwards_y_summation(p, fixture.curve.a, &y, edwards_y(fixture.target)),
        ],
        known_solution: Some(vec![
            edwards_y(fixture.left),
            edwards_y(fixture.right),
            edwards_y(third_point(fixture)),
        ]),
        expected_outcome: ExpectedOutcome::PlantedSolution,
    }
}

/// The values of `x1,y1,t1,x2,y2,t2,x3,y3,t3,xa,ya,ta,q1,q2` for a
/// decomposition `first + second + third = T` of the bilinear system;
/// `None` when `first + second` is at infinity.
pub(crate) fn edwards_bilinear_values(
    curve: MontgomeryCurve,
    first: Point,
    second: Point,
    third: Point,
) -> Option<Vec<u64>> {
    let p = curve.p;
    let partial = curve.add(first, second);
    if matches!(partial, Point::Infinity) {
        return None;
    }
    let e = |point: Point| affine(curve.to_twisted_edwards(point));
    let ((x1, y1), (x2, y2), (x3, y3), (xa, ya)) = (e(first), e(second), e(third), e(partial));
    let t = |x: u64, y: u64| mul_mod(x, y, p);
    Some(vec![
        x1,
        y1,
        t(x1, y1),
        x2,
        y2,
        t(x2, y2),
        x3,
        y3,
        t(x3, y3),
        xa,
        ya,
        t(xa, ya),
        t(t(x1, y1), t(x2, y2)),
        t(t(xa, ya), t(x3, y3)),
    ])
}

fn edwards_bilinear_system(fixture: &MatchedFixture) -> CoordinateSystem {
    let p = fixture.curve.p;
    let var = |i: usize| SparsePolynomial::variable(14, p, i);
    let (x1, y1, t1) = (var(0), var(1), var(2));
    let (x2, y2, t2) = (var(3), var(4), var(5));
    let (x3, y3, t3) = (var(6), var(7), var(8));
    let (xa, ya, ta) = (var(9), var(10), var(11));
    let (q1, q2) = (var(12), var(13));
    let one = constant(14, p, 1);
    let k = |value: u64| constant(14, p, value);
    let roots = edwards_roots(fixture);
    let a = add_mod(fixture.curve.a, 2, p);
    let d = sub_mod(fixture.curve.a, 2, p);
    let curve_equation = |x: &SparsePolynomial, y: &SparsePolynomial, t: &SparsePolynomial| {
        x.pow(2).scale(a).add(&y.pow(2)).sub(&one).sub(&t.pow(2).scale(d))
    };
    let (target_x, target_y) = affine(fixture.curve.to_twisted_edwards(fixture.target));
    CoordinateSystem {
        name: "edwards-affine-bilinear",
        coordinate_model: "twisted Edwards affine + product auxiliary, two chained additions",
        control_role: "bilinear_candidate",
        variable_names: [
            "x1", "y1", "t1", "x2", "y2", "t2", "x3", "y3", "t3", "xa", "ya", "ta", "q1", "q2",
        ]
        .into_iter()
        .map(str::to_owned)
        .collect(),
        equations: vec![
            factor_base_polynomial(&y1, &roots),
            factor_base_polynomial(&y2, &roots),
            factor_base_polynomial(&y3, &roots),
            t1.sub(&x1.mul(&y1)),
            t2.sub(&x2.mul(&y2)),
            t3.sub(&x3.mul(&y3)),
            ta.sub(&xa.mul(&ya)),
            curve_equation(&x1, &y1, &t1),
            curve_equation(&x2, &y2, &t2),
            curve_equation(&x3, &y3, &t3),
            curve_equation(&xa, &ya, &ta),
            q1.sub(&t1.mul(&t2)),
            q2.sub(&ta.mul(&t3)),
            one.add(&q1.scale(d)).mul(&xa).sub(&x1.mul(&y2)).sub(&y1.mul(&x2)),
            one.sub(&q1.scale(d)).mul(&ya).sub(&y1.mul(&y2)).add(&x1.mul(&x2).scale(a)),
            one.add(&q2.scale(d)).scale(target_x).sub(&xa.mul(&y3)).sub(&ya.mul(&x3)),
            one.sub(&q2.scale(d)).scale(target_y).sub(&ya.mul(&y3)).add(&xa.mul(&x3).scale(a)),
        ],
        known_solution: edwards_bilinear_values(
            fixture.curve,
            fixture.left,
            fixture.right,
            third_point(fixture),
        ),
        expected_outcome: ExpectedOutcome::PlantedSolution,
    }
}

fn three_term_systems(fixture: &MatchedFixture) -> Vec<CoordinateSystem> {
    vec![
        montgomery_x_system(
            fixture,
            "montgomery-u-semaev",
            "reference",
            fixture.target,
            ExpectedOutcome::PlantedSolution,
        ),
        montgomery_x_system(
            fixture,
            "montgomery-u-aa",
            "aa_control",
            fixture.target,
            ExpectedOutcome::PlantedSolution,
        ),
        short_weierstrass_system(fixture),
        montgomery_affine_system(fixture),
        quotient_system(fixture, false),
        quotient_system(fixture, true),
        edwards_y_system(fixture),
        edwards_bilinear_system(fixture),
        montgomery_x_system(
            fixture,
            "montgomery-u-unsatisfiable-control",
            "negative_control",
            fixture.negative_target,
            ExpectedOutcome::Inconsistent,
        ),
    ]
}

/// The nine three-term systems on the curve and factor base of `spec`.
/// Input-only, like [`super::sweep_cas_systems`].
pub fn three_term_sweep_cas_systems(spec: &SweepSpec) -> Vec<DegreeCasSystem> {
    to_cas_systems(three_term_systems(&three_term_fixture(spec)))
}

/// The sparse three-term systems, for the enumeration tests.
pub(crate) fn three_term_sparse_systems(spec: &SweepSpec) -> Vec<CoordinateSystem> {
    three_term_systems(&three_term_fixture(spec))
}

/// Deterministic sample points from a small LCG.
fn samples(n: usize, p: u64, seed: u64) -> Vec<Vec<u64>> {
    let mut state = seed;
    (0..n)
        .map(|_| {
            (0..3)
                .map(|_| {
                    state = state
                        .wrapping_mul(6364136223846793005)
                        .wrapping_add(1442695040888963407);
                    (state >> 33) % p
                })
                .collect()
        })
        .collect()
}

/// `f = c g` with one `c`, on 200 fixed sample points.
fn proportional(f: &SparsePolynomial, g: &SparsePolynomial, p: u64) -> bool {
    let points = samples(200, p, 0x5eed_1234);
    let Some(anchor) = points.iter().find(|pt| g.evaluate(pt) != 0 && f.evaluate(pt) != 0) else {
        return false;
    };
    let ratio = mul_mod(f.evaluate(anchor), inv_mod(g.evaluate(anchor), p), p);
    points
        .iter()
        .all(|pt| f.evaluate(pt) == mul_mod(ratio, g.evaluate(pt), p))
}

/// Check the three-term systems of `spec` against direct enumeration with
/// the repository's curve arithmetic: every planted solution satisfies its
/// system; each coordinate-only system vanishes exactly on the ordered
/// triples of base points that some sign pattern sums to `T` or `-T` (the
/// control on none); every enumerated exact decomposition gives a solution
/// of each affine system.  Returns the number of solutions per system.
pub fn three_term_enumeration_check(spec: &SweepSpec) -> Result<BTreeMap<&'static str, usize>, String> {
    let fixture = three_term_fixture(spec);
    let curve = fixture.curve;
    let p = spec.p;
    let base = fixture.factor_points();
    let expected = three_term_enumeration(spec);
    let systems = three_term_systems(&fixture);
    let mut tuples = Vec::new();
    for (i, j, k, _) in signed_triples(curve, &base, fixture.target, true) {
        if !tuples.contains(&(i, j, k)) {
            tuples.push((i, j, k));
        }
    }
    let exact = signed_triples(curve, &base, fixture.target, false);
    for system in &systems {
        if system.expected_outcome == ExpectedOutcome::PlantedSolution
            && !system.validates_known_solution()
        {
            return Err(format!("{}: the planted solution does not satisfy the system", system.name));
        }
        if system.variables() != 3 {
            continue;
        }
        let coordinate = |point: Point| -> u64 {
            match system.name {
                "montgomery-u-semaev" | "montgomery-u-aa" => affine(point).0,
                "weierstrass-x-semaev" => {
                    add_mod(affine(point).0, mul_mod(curve.a, inv_mod(3, p), p), p)
                }
                "quotient-w-squarefree" | "quotient-w-raw-norm" => curve.w(point),
                "edwards-y-semaev" => affine(curve.to_twisted_edwards(point)).1,
                "montgomery-u-unsatisfiable-control" => affine(point).0,
                _ => unreachable!(),
            }
        };
        let roots: Vec<u64> = base.iter().map(|&point| coordinate(point)).collect();
        let mut vanishing = 0;
        for r1 in &roots {
            for r2 in &roots {
                for r3 in &roots {
                    if system.equations.iter().all(|e| e.evaluate(&[*r1, *r2, *r3]) == 0) {
                        vanishing += 1;
                    }
                }
            }
        }
        if vanishing != expected[system.name] {
            return Err(format!(
                "{}: {} solutions over the base, enumeration gives {}",
                system.name,
                vanishing,
                expected[system.name]
            ));
        }
    }
    for (name, values) in [
        (
            "montgomery-affine-slope",
            affine_slope_values as fn(MontgomeryCurve, Point, Point, Point) -> Option<Vec<u64>>,
        ),
        ("edwards-affine-bilinear", edwards_bilinear_values),
    ] {
        let system = &systems.iter().find(|s| s.name == name).expect(name);
        for (i, j, k, signs) in &exact {
            let signed = |index: usize, bit: u8| {
                let point = base[index];
                if signs & bit == 0 { point } else { negate(curve, point) }
            };
            let values = values(curve, signed(*i, 4), signed(*j, 2), signed(*k, 1))
                .ok_or("intermediate sum at infinity")?;
            if !system.equations.iter().all(|e| e.evaluate(&values) == 0) {
                return Err(format!("{name}: an enumerated decomposition is not a solution"));
            }
        }
    }
    Ok(expected)
}

#[cfg(test)]
mod tests {
    use super::super::{matched_systems, MatchedFixture};
    use super::*;

    #[test]
    fn shifted_s3_is_the_montgomery_f3() {
        let p = 4_099u64;
        let u = variables(2, p);
        let s3 = montgomery_summation(p, 5, 1, &u, 1000);
        let f3 = montgomery_f3(&u[0], &u[1], &constant(2, p, 1000), 5, 1);
        assert!(proportional(&s3, &f3, p));
    }

    #[test]
    fn two_term_edwards_and_weierstrass_relations_match_the_summation_polynomials() {
        let p = 4_099u64;
        let spec = SweepSpec { p, a: 5, base_scalars: vec![9, 27] };
        let fixture = MatchedFixture::at(&spec);
        let two_term: BTreeMap<_, _> =
            matched_systems(&fixture).into_iter().map(|s| (s.name, s)).collect();
        let x = variables(2, p);
        let (short_a, short_b) = short_form(fixture.curve.a, fixture.curve.b, p);
        let shift = mul_mod(fixture.curve.a, inv_mod(3, p), p);
        let s3 = summation_sparse(
            p,
            short_a,
            short_b,
            &x,
            add_mod(affine(fixture.target).0, shift, p),
        );
        assert!(proportional(&s3, &two_term["weierstrass-x-semaev"].equations[2], p));
        let y = variables(2, p);
        let target_y = affine(fixture.curve.to_twisted_edwards(fixture.target)).1;
        let cleared = edwards_y_summation(p, fixture.curve.a, &y, target_y);
        assert!(
            proportional(&cleared, &two_term["edwards-y-semaev"].equations[2], p),
            "the cleared Mobius image of S_3 is not the two-term Edwards relation"
        );
    }

    #[test]
    fn three_term_systems_agree_with_direct_enumeration() {
        for base_scalars in [
            vec![9, 27],
            vec![9, 27, 1],
            vec![9, 27, 1, 2],
            vec![9, 27, 1, 2, 3, 4],
            vec![9, 27, 1, 2, 3, 4, 5, 6],
        ] {
            let spec = SweepSpec { p: 1019, a: 5, base_scalars };
            three_term_enumeration_check(&spec).expect("enumeration check");
        }
    }
}
