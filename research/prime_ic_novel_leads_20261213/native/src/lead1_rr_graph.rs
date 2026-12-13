//! Lead 1: Riemann-Roch Rational-Graph Factor Bases g(x)y = h(x) via Binary
//! Miller-Divisor Trees + Degree-Preserving Quotient-Horner m=2 and m=3 Solvers.
//!
//! Eliminates the exponential (d-1)! splitting-search wall of polynomial
//! split-graph bases y = h(x) while preserving exact degree d = B/2 in x and
//! degree 2d-2 in slope m (zero degree overhead, zero spurious pole roots when
//! gcd(h, g) = 1).

use crate::curve::{negation_pollard_rho_solve, Curve, Point};
use crate::field::{
    solve_linear_system_mod, sylvester_resultant, Fp, OpCounter, Poly,
};
use crate::sha256::FrozenRng;
use std::collections::{HashMap, HashSet};

/// A Riemann-Roch rational-graph factor base:
/// B = {P_1, ..., P_{2d}} with sum P_i = O, distinct x-coordinates, and
/// phi(x, y) = h(x) - g(x)*y in L(2d*O) vanishing precisely on B.
#[derive(Clone, Debug)]
pub struct RrRationalGraph {
    pub d: usize,
    pub points: Vec<Point>,
    pub x_to_idx: HashMap<u64, usize>,
    pub h: Poly,
    pub g: Poly,
}

/// Element h(x) - g(x)*y in F_p[x][y] / (y^2 - f(x)).
#[derive(Clone, Debug)]
struct CoordFunc {
    h: Poly,
    g: Poly,
}

impl CoordFunc {
    fn mul(&self, other: &CoordFunc, f_poly: &Poly, fp: Fp, c: &mut OpCounter) -> CoordFunc {
        // (h1 - g1 y)(h2 - g2 y) = (h1 h2 + g1 g2 f) - (h1 g2 + g1 h2) y
        let h1h2 = self.h.mul(&other.h, fp, c);
        let g1g2 = self.g.mul(&other.g, fp, c);
        let g1g2f = g1g2.mul(f_poly, fp, c);
        let h = h1h2.add(&g1g2f, fp, c);
        let h1g2 = self.h.mul(&other.g, fp, c);
        let g1h2 = self.g.mul(&other.h, fp, c);
        let g = h1g2.add(&g1h2, fp, c);
        CoordFunc { h, g }
    }

    fn div_linear_exact(&self, r: u64, fp: Fp, c: &mut OpCounter) -> CoordFunc {
        let h = if self.h.is_zero() {
            Poly::zero()
        } else {
            self.h
                .div_linear_exact(r, fp, c)
                .expect("exact Miller-tree cancellation in h(x)")
        };
        let g = if self.g.is_zero() {
            Poly::zero()
        } else {
            self.g
                .div_linear_exact(r, fp, c)
                .expect("exact Miller-tree cancellation in g(x)")
        };
        CoordFunc { h, g }
    }
}

/// Tree node representing div(func) = D_leaf + (-pending_q) - k*O (or D_leaf - k*O if None).
#[derive(Clone, Debug)]
struct MillerNode {
    func: CoordFunc,
    pending_q: Option<Point>,
}

fn line_through(curve: &Curve, q1: Point, q2: Point, c: &mut OpCounter) -> (CoordFunc, Point) {
    let fp = curve.fp;
    match (q1, q2) {
        (Point::Affine(x1, y1), Point::Affine(x2, y2)) => {
            if x1 == x2 && fp.add(y1, y2, c) == 0 {
                // Vertical line x - x1
                let h = Poly::from_coeffs(vec![fp.neg(x1, c), 1]);
                return (
                    CoordFunc {
                        h,
                        g: Poly::zero(),
                    },
                    Point::Inf,
                );
            }
            let lam = if x1 == x2 {
                c.group_dbls += 1;
                let num = fp.add(fp.mul(3 % fp.p, fp.sqr(x1, c), c), curve.a, c);
                let den = fp.add(y1, y1, c);
                fp.mul(num, fp.inv(den, c).unwrap(), c)
            } else {
                c.group_adds += 1;
                let num = fp.sub(y2, y1, c);
                let den = fp.sub(x2, x1, c);
                fp.mul(num, fp.inv(den, c).unwrap(), c)
            };
            let x3 = fp.sub(fp.sub(fp.sqr(lam, c), x1, c), x2, c);
            let y3 = fp.sub(fp.mul(lam, fp.sub(x1, x3, c), c), y1, c);
            // Line y - y1 - lam*(x - x1) = 0  <=>  (-lam*x + (lam*x1 - y1)) - (-1)*y = 0
            let h0 = fp.sub(fp.mul(lam, x1, c), y1, c);
            let h1 = fp.neg(lam, c);
            let func = CoordFunc {
                h: Poly::from_coeffs(vec![h0, h1]),
                g: Poly::constant(fp.neg(1, c)),
            };
            (func, Point::Affine(x3, y3))
        }
        _ => unreachable!("line_through requires affine points"),
    }
}

fn merge_nodes(
    curve: &Curve,
    f_poly: &Poly,
    left: MillerNode,
    right: MillerNode,
    c: &mut OpCounter,
) -> MillerNode {
    let fp = curve.fp;
    let prod = left.func.mul(&right.func, f_poly, fp, c);
    match (left.pending_q, right.pending_q) {
        (None, None) => MillerNode {
            func: prod,
            pending_q: None,
        },
        (Some(q), None) | (None, Some(q)) => MillerNode {
            func: prod,
            pending_q: Some(q),
        },
        (Some(ql), Some(qr)) => {
            let (xl, yl) = match ql {
                Point::Affine(x, y) => (x, y),
                Point::Inf => unreachable!(),
            };
            let (xr, yr) = match qr {
                Point::Affine(x, y) => (x, y),
                Point::Inf => unreachable!(),
            };
            if xl == xr && fp.add(yl, yr, c) == 0 {
                // -ql + (-qr) = ql + (-ql) = div(x - xl)
                let reduced = prod.div_linear_exact(xl, fp, c);
                MillerNode {
                    func: reduced,
                    pending_q: None,
                }
            } else {
                let (line, q_sum) = line_through(curve, ql, qr, c);
                let with_line = prod.mul(&line, f_poly, fp, c);
                let r1 = with_line.div_linear_exact(xl, fp, c);
                let r2 = r1.div_linear_exact(xr, fp, c);
                let pending = match q_sum {
                    Point::Inf => None,
                    pt => Some(pt),
                };
                MillerNode {
                    func: r2,
                    pending_q: pending,
                }
            }
        }
    }
}

/// Select B = 2d distinct-abscissa finite points summing to O on curve (deterministic from seed or small-x).
pub fn select_zero_sum_factor_base(
    curve: &Curve,
    d: usize,
    mode: &str,
    rng: &mut FrozenRng,
    c: &mut OpCounter,
) -> Vec<Point> {
    assert!(d >= 2);
    let target_free = 2 * d - 1;
    let p = curve.fp.p;

    for attempt in 0..1000u64 {
        let mut pts = Vec::with_capacity(2 * d);
        let mut used_x = HashSet::new();
        let mut sum = Point::Inf;

        if mode == "small_x" {
            let start_x = 1 + attempt;
            let mut x = start_x;
            while pts.len() < target_free && x < p {
                if let Some(pt) = curve.lift_x(x, c) {
                    if let Point::Affine(px, py) = pt {
                        if py != 0 && !used_x.contains(&px) {
                            let chosen = if rng.next_u64() & 1 == 0 {
                                pt
                            } else {
                                curve.neg(pt, c)
                            };
                            pts.push(chosen);
                            used_x.insert(px);
                            sum = curve.add(sum, chosen, c);
                        }
                    }
                }
                x += 1;
            }
        } else {
            while pts.len() < target_free {
                let x = rng.gen_range(p);
                if used_x.contains(&x) {
                    continue;
                }
                if let Some(pt) = curve.lift_x(x, c) {
                    if let Point::Affine(px, py) = pt {
                        if py != 0 {
                            let chosen = if rng.next_u64() & 1 == 0 {
                                pt
                            } else {
                                curve.neg(pt, c)
                            };
                            pts.push(chosen);
                            used_x.insert(px);
                            sum = curve.add(sum, chosen, c);
                        }
                    }
                }
            }
        }

        if pts.len() == target_free {
            let closing = curve.neg(sum, c);
            if let Point::Affine(cx, cy) = closing {
                if cy != 0 && !used_x.contains(&cx) {
                    pts.push(closing);
                    return pts;
                }
            }
        }
    }
    panic!("failed to select zero-sum factor base of size 2d={}", 2 * d);
}

/// Build the Riemann-Roch rational-graph representation g(x)y = h(x) of any
/// zero-sum distinct-abscissa factor base B of size 2d via a Binary Miller-Divisor Tree.
pub fn build_rr_rational_graph(
    curve: &Curve,
    points: Vec<Point>,
    c: &mut OpCounter,
) -> RrRationalGraph {
    let b_len = points.len();
    assert!(b_len >= 4 && b_len.is_multiple_of(2), "need even B = 2d >= 4");
    let d = b_len / 2;
    let fp = curve.fp;
    let f_poly = Poly::from_coeffs(vec![curve.b, curve.a, 0, 1]);

    // Leaves for the first 2d - 1 points; the 2d-th point appears automatically as -pending_q!
    let mut layer: Vec<MillerNode> = points[..b_len - 1]
        .iter()
        .map(|&pt| {
            let (px, _) = match pt {
                Point::Affine(x, y) => (x, y),
                Point::Inf => panic!("factor base must be affine"),
            };
            MillerNode {
                func: CoordFunc {
                    h: Poly::from_coeffs(vec![fp.neg(px, c), 1]),
                    g: Poly::zero(),
                },
                pending_q: Some(pt),
            }
        })
        .collect();

    while layer.len() > 1 {
        let mut next = Vec::with_capacity(layer.len().div_ceil(2));
        let mut it = layer.into_iter();
        while let Some(left) = it.next() {
            if let Some(right) = it.next() {
                next.push(merge_nodes(curve, &f_poly, left, right, c));
            } else {
                next.push(left);
            }
        }
        layer = next;
    }

    let root = layer.pop().unwrap();
    let expected_closing = curve.neg(root.pending_q.expect("non-empty pending_q"), c);
    assert_eq!(
        expected_closing,
        points[b_len - 1],
        "Miller-divisor tree closing point mismatch"
    );

    // Normalize so h is monic (or g monic if h is zero — impossible for distinct x).
    let inv_lc = fp.inv(root.func.h.lc(), c).expect("h nonzero");
    let h = root.func.h.scale(inv_lc, fp, c);
    let g = root.func.g.scale(inv_lc, fp, c);

    assert!(h.deg().unwrap_or(0) <= d, "deg(h) must be <= d");
    assert!(
        g.is_zero() || g.deg().unwrap() <= d - 2,
        "deg(g) must be <= d - 2"
    );

    let mut x_to_idx = HashMap::with_capacity(b_len);
    for (idx, &pt) in points.iter().enumerate() {
        if let Point::Affine(px, _) = pt {
            x_to_idx.insert(px, idx);
        }
    }

    RrRationalGraph {
        d,
        points,
        x_to_idx,
        h,
        g,
    }
}

/// Verify all mathematical invariants of a Riemann-Roch rational-graph base:
/// (1) gcd(h, g) == 1 (zero spurious poles),
/// (2) h(x_i) == g(x_i) * y_i for all P_i in B,
/// (3) h(x)^2 - g(x)^2 * f(x) == lc * prod(x - x_i).
pub fn certify_rr_graph(curve: &Curve, graph: &RrRationalGraph) -> bool {
    let fp = curve.fp;
    let mut c = OpCounter::default();
    let f_poly = Poly::from_coeffs(vec![curve.b, curve.a, 0, 1]);
    let gcd_hg = graph.h.gcd(&graph.g, fp, &mut c);
    if gcd_hg.deg() != Some(0) {
        return false;
    }
    let mut xs = Vec::with_capacity(graph.points.len());
    for &pt in &graph.points {
        let (x, y) = match pt {
            Point::Affine(x, y) => (x, y),
            Point::Inf => return false,
        };
        let lhs = graph.h.eval(fp, x, &mut c);
        let rhs = fp.mul(graph.g.eval(fp, x, &mut c), y, &mut c);
        if lhs != rhs {
            return false;
        }
        xs.push(x);
    }
    let norm = graph
        .h
        .mul(&graph.h, fp, &mut c)
        .sub(&graph.g.mul(&graph.g, fp, &mut c).mul(&f_poly, fp, &mut c), fp, &mut c)
        .make_monic(fp, &mut c);
    let expected = Poly::from_roots(&xs, fp, &mut c).make_monic(fp, &mut c);
    norm == expected
}

/// Evaluate poly(x) mod Q_R(x, m) = x^2 + c1(m)*x + c0(m), returning (A1(m), A0(m))
/// such that poly(x) == A1(m)*x + A0(m) (mod Q_R(x, m)).
fn horner_mod_quad(
    poly: &Poly,
    c1: &Poly,
    c0: &Poly,
    fp: Fp,
    c: &mut OpCounter,
) -> (Poly, Poly) {
    if poly.is_zero() {
        return (Poly::zero(), Poly::zero());
    }
    let d = poly.deg().unwrap();
    let mut a1 = Poly::zero();
    let mut a0 = Poly::constant(poly.coeffs[d]);
    for k in (0..d).rev() {
        // (a1*x + a0)*x = a1*(-c1*x - c0) + a0*x = (a0 - c1*a1)*x + (-c0*a1)
        let new_a1 = a0.sub(&c1.mul(&a1, fp, c), fp, c);
        let mut new_a0 = c0.mul(&a1, fp, c).neg(fp, c);
        let pk = poly.coeffs[k];
        if pk != 0 {
            new_a0 = new_a0.add(&Poly::constant(pk), fp, c);
        }
        a1 = new_a1;
        a0 = new_a0;
    }
    (a1, a0)
}

/// A verified m=2 relation: s1 * P_{i1} + s2 * P_{i2} == target_pt.
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct Rel2 {
    pub i1: usize,
    pub s1: i8,
    pub i2: usize,
    pub s2: i8,
}

impl Rel2 {
    pub fn canonical(i1: usize, s1: i8, i2: usize, s2: i8) -> Self {
        if (i1, s1) <= (i2, s2) {
            Self { i1, s1, i2, s2 }
        } else {
            Self {
                i1: i2,
                s1: s2,
                i2: i1,
                s2: s1,
            }
        }
    }
}

fn recover_m2_from_slopes(
    curve: &Curve,
    graph: &RrRationalGraph,
    target: Point,
    slopes: &[u64],
    c: &mut OpCounter,
) -> Vec<Rel2> {
    let fp = curve.fp;
    let (r, s) = match target {
        Point::Affine(x, y) => (x, y),
        Point::Inf => return vec![],
    };
    let mut out = Vec::new();
    for &m in slopes {
        // Q_R(x, m) = x^2 + (r - m^2)x + (r^2 + A + r*m^2 + 2*s*m) = 0
        let m2 = fp.sqr(m, c);
        let c1 = fp.sub(r, m2, c);
        let r2 = fp.sqr(r, c);
        let c0 = fp.add(
            fp.add(fp.add(r2, curve.a, c), fp.mul(r, m2, c), c),
            fp.mul(fp.add(s, s, c), m, c),
            c,
        );
        let disc = fp.sub(fp.sqr(c1, c), fp.mul(4 % fp.p, c0, c), c);
        let sd = match fp.sqrt(disc, c) {
            Some(v) => v,
            None => continue,
        };
        let inv2 = fp.inv(2, c).unwrap();
        let nc1 = fp.neg(c1, c);
        let x1 = fp.mul(fp.add(nc1, sd, c), inv2, c);
        let x2 = fp.mul(fp.sub(nc1, sd, c), inv2, c);
        let (Some(&i1), Some(&i2)) = (graph.x_to_idx.get(&x1), graph.x_to_idx.get(&x2)) else {
            continue;
        };
        // Line through -R = (r, -s) has y(x) = m*(x - r) - s.
        // Collinearity of P1, P2, -R means P1 + P2 + (-R) = O <=> P1 + P2 = R.
        let y1 = fp.sub(fp.mul(m, fp.sub(x1, r, c), c), s, c);
        let y2 = fp.sub(fp.mul(m, fp.sub(x2, r, c), c), s, c);
        let p1_base = graph.points[i1];
        let p2_base = graph.points[i2];
        let s1 = match p1_base {
            Point::Affine(_, by) if by == y1 => 1i8,
            Point::Affine(_, by) if fp.add(by, y1, c) == 0 => -1i8,
            _ => continue,
        };
        let s2 = match p2_base {
            Point::Affine(_, by) if by == y2 => 1i8,
            Point::Affine(_, by) if fp.add(by, y2, c) == 0 => -1i8,
            _ => continue,
        };
        // Certify exact group relation on E!
        let ep1 = if s1 == 1 { p1_base } else { curve.neg(p1_base, c) };
        let ep2 = if s2 == 1 { p2_base } else { curve.neg(p2_base, c) };
        if curve.add(ep1, ep2, c) == target {
            out.push(Rel2::canonical(i1, s1, i2, s2));
        }
    }
    out.sort_unstable();
    out.dedup();
    out
}

/// Riemann-Roch rational-graph m=2 Quotient-Horner decomposition solver.
/// - `include_opposite`: false => solves ONLY same-sign (+,+) and (-,-) at degree 2d-2 (half degree!);
///   true => solves ALL 4 sign branches (+,+), (-,-), (+,-), (-,+) from the SAME Horner reduction!
pub fn rr_m2_decompose(
    curve: &Curve,
    graph: &RrRationalGraph,
    target: Point,
    include_opposite: bool,
    rng: &mut FrozenRng,
    c: &mut OpCounter,
) -> Vec<Rel2> {
    let fp = curve.fp;
    let (r, s) = match target {
        Point::Affine(x, y) => (x, y),
        Point::Inf => return vec![],
    };
    if !curve.is_on_curve(target, c) {
        return vec![];
    }

    // Q_R(x, m) = x^2 + c1(m)*x + c0(m)
    let c1 = Poly::from_coeffs(vec![r, 0, fp.neg(1, c)]);
    let c0_0 = fp.add(fp.sqr(r, c), curve.a, c);
    let c0_1 = fp.add(s, s, c);
    let c0 = Poly::from_coeffs(vec![c0_0, c0_1, r]);

    let (h1, h0) = horner_mod_quad(&graph.h, &c1, &c0, fp, c);
    let (g1, g0) = horner_mod_quad(&graph.g, &c1, &c0, fp, c);

    // U(x, m) = g(x) * (m*x - (m*r + s)) mod Q_R(x, m)
    // First x*g(x) == (g0 - c1*g1)*x + (-c0*g1)
    let xg1 = g0.sub(&c1.mul(&g1, fp, c), fp, c);
    let xg0 = c0.mul(&g1, fp, c).neg(fp, c);
    let lin_const = Poly::from_coeffs(vec![s, r]); // m*r + s
    let u1 = xg1.shift(1).sub(&lin_const.mul(&g1, fp, c), fp, c);
    let u0 = xg0.shift(1).sub(&lin_const.mul(&g0, fp, c), fp, c);

    let mut slopes = Vec::new();

    // Branch (+,+): gcd(H1 - U1, H0 - U0), degree <= 2d - 2
    let p1 = h1.sub(&u1, fp, c);
    let p0 = h0.sub(&u0, fp, c);
    let d_pos = p1.pseudo_gcd(&p0, fp, c);
    if d_pos.deg().unwrap_or(0) >= 1 {
        slopes.extend(d_pos.roots_fp(fp, rng, c));
    }

    // Branch (-,-): gcd(H1 + U1, H0 + U0), degree <= 2d - 2
    let n1 = h1.add(&u1, fp, c);
    let n0 = h0.add(&u0, fp, c);
    let d_neg = n1.pseudo_gcd(&n0, fp, c);
    if d_neg.deg().unwrap_or(0) >= 1 {
        slopes.extend(d_neg.roots_fp(fp, rng, c));
    }

    if include_opposite {
        // Opposite-sign (+,-) & (-,+):
        // W1 = 2*(H0*H1 - U0*U1) - c1*(H1^2 - U1^2)
        // W0 = (H0^2 - U0^2) - c0*(H1^2 - U1^2)
        // Note: W1, W0 share factor D_pos * D_neg; pseudo_gcd finds all remaining slopes.
        let h1_sq = h1.mul(&h1, fp, c);
        let u1_sq = u1.mul(&u1, fp, c);
        let diff_1sq = h1_sq.sub(&u1_sq, fp, c);

        let h0h1 = h0.mul(&h1, fp, c);
        let u0u1 = u0.mul(&u1, fp, c);
        let two_cross = h0h1.sub(&u0u1, fp, c).scale(2 % fp.p, fp, c);
        let w1 = two_cross.sub(&c1.mul(&diff_1sq, fp, c), fp, c);

        let h0_sq = h0.mul(&h0, fp, c);
        let u0_sq = u0.mul(&u0, fp, c);
        let diff_0sq = h0_sq.sub(&u0_sq, fp, c);
        let w0 = diff_0sq.sub(&c0.mul(&diff_1sq, fp, c), fp, c);

        let d_opp = w1.pseudo_gcd(&w0, fp, c);
        if d_opp.deg().unwrap_or(0) >= 1 {
            slopes.extend(d_opp.roots_fp(fp, rng, c));
        }
    }

    // Handle doubles 2*P = R (where Q_R(x, m) = (x - x1)^2 has a double root, so Delta_Q(m) = 0):
    // Delta_Q(m) = c1(m)^2 - 4*c0(m) = m^4 - 6*r*m^2 - 8*s*m - (3*r^2 + 4*A) (degree 4, O(1) cost!).
    let delta_q = c1
        .mul(&c1, fp, c)
        .sub(&c0.scale(4 % fp.p, fp, c), fp, c);
    slopes.extend(delta_q.roots_fp(fp, rng, c));

    slopes.sort_unstable();
    slopes.dedup();
    recover_m2_from_slopes(curve, graph, target, &slopes, c)
}

/// Norm-polynomial x-only m=2 Quotient-Horner baseline:
/// reduces N(x) = prod(x - x_i) (degree 2d) mod Q_R(x, m) -> single degree 4d-2 GCD covering all 4 signs.
pub fn norm_m2_decompose(
    curve: &Curve,
    graph: &RrRationalGraph,
    norm_poly: &Poly,
    target: Point,
    rng: &mut FrozenRng,
    c: &mut OpCounter,
) -> Vec<Rel2> {
    let fp = curve.fp;
    let (r, s) = match target {
        Point::Affine(x, y) => (x, y),
        Point::Inf => return vec![],
    };
    let c1 = Poly::from_coeffs(vec![r, 0, fp.neg(1, c)]);
    let c0 = Poly::from_coeffs(vec![
        fp.add(fp.sqr(r, c), curve.a, c),
        fp.add(s, s, c),
        r,
    ]);
    let (n1, n0) = horner_mod_quad(norm_poly, &c1, &c0, fp, c);
    let g = n1.pseudo_gcd(&n0, fp, c);
    let mut slopes = if g.deg().unwrap_or(0) >= 1 {
        g.roots_fp(fp, rng, c)
    } else {
        vec![]
    };
    let delta_q = c1
        .mul(&c1, fp, c)
        .sub(&c0.scale(4 % fp.p, fp, c), fp, c);
    slopes.extend(delta_q.roots_fp(fp, rng, c));
    slopes.sort_unstable();
    slopes.dedup();
    recover_m2_from_slopes(curve, graph, target, &slopes, c)
}

/// Honest O(B) Montgomery batch-inversion subtraction m=2 decomposition baseline.
pub fn batch_subtraction_m2_decompose(
    curve: &Curve,
    graph: &RrRationalGraph,
    target: Point,
    c: &mut OpCounter,
) -> Vec<Rel2> {
    let mut out = Vec::new();
    let pairs = curve.batch_add_sub_x(target, &graph.points, c);
    for (i1, &(opt_x_sub, opt_x_add)) in pairs.iter().enumerate() {
        // R - P_{i1} == +- P_{i2}  =>  P_{i1} +- P_{i2} == R
        if let Some(x_sub) = opt_x_sub {
            if let Some(&i2) = graph.x_to_idx.get(&x_sub) {
                let p1 = graph.points[i1];
                let p2 = graph.points[i2];
                if curve.add(p1, p2, c) == target {
                    out.push(Rel2::canonical(i1, 1, i2, 1));
                } else if curve.add(p1, curve.neg(p2, c), c) == target {
                    out.push(Rel2::canonical(i1, 1, i2, -1));
                }
            }
        }
        // R + P_{i1} == +- P_{i2}  =>  -P_{i1} +- P_{i2} == R
        if let Some(x_add) = opt_x_add {
            if let Some(&i2) = graph.x_to_idx.get(&x_add) {
                let np1 = curve.neg(graph.points[i1], c);
                let p2 = graph.points[i2];
                if curve.add(np1, p2, c) == target {
                    out.push(Rel2::canonical(i1, -1, i2, 1));
                } else if curve.add(np1, curve.neg(p2, c), c) == target {
                    out.push(Rel2::canonical(i1, -1, i2, -1));
                }
            }
        }
    }
    // Check rare collision where x(target) == x(P_i) (2P = R or O)
    if let Point::Affine(rx, _) = target {
        if let Some(&i1) = graph.x_to_idx.get(&rx) {
            let p1 = graph.points[i1];
            let np1 = curve.neg(p1, c);
            if curve.add(p1, p1, c) == target {
                out.push(Rel2::canonical(i1, 1, i1, 1));
            }
            if curve.add(np1, np1, c) == target {
                out.push(Rel2::canonical(i1, -1, i1, -1));
            }
        }
    }
    out.sort_unstable();
    out.dedup();
    out
}

/// Exhaustive ground-truth m=2 solver for bijection auditing.
pub fn exhaustive_m2_ground_truth(
    curve: &Curve,
    graph: &RrRationalGraph,
    target: Point,
    same_sign_only: bool,
) -> Vec<Rel2> {
    let mut c = OpCounter::default();
    let mut out = Vec::new();
    let b = graph.points.len();
    for i1 in 0..b {
        for i2 in i1..b {
            let p1 = graph.points[i1];
            let p2 = graph.points[i2];
            for &s1 in &[1i8, -1i8] {
                for &s2 in &[1i8, -1i8] {
                    if same_sign_only && s1 != s2 {
                        continue;
                    }
                    let q1 = if s1 == 1 { p1 } else { curve.neg(p1, &mut c) };
                    let q2 = if s2 == 1 { p2 } else { curve.neg(p2, &mut c) };
                    if curve.add(q1, q2, &mut c) == target {
                        out.push(Rel2::canonical(i1, s1, i2, s2));
                    }
                }
            }
        }
    }
    out.sort_unstable();
    out.dedup();
    out
}

/// Gray-code barycentric Frobenius polynomial split-graph builder (PR #2755 baseline).
/// Tries to find a polynomial h(x) of degree d such that h(x)^2 - f(x) splits completely into 2d roots.
/// Returns Some((RrRationalGraph with g=1, trials)) or None if cap exceeded!
pub fn build_poly_split_graph_baseline(
    curve: &Curve,
    d: usize,
    max_trials: usize,
    rng: &mut FrozenRng,
    c: &mut OpCounter,
) -> (Option<RrRationalGraph>, usize) {
    let fp = curve.fp;
    let f_poly = Poly::from_coeffs(vec![curve.b, curve.a, 0, 1]);
    let mut trials = 0usize;

    while trials < max_trials {
        // Sample d + 1 distinct affine curve points (reseeded every 32 Gray flips)
        let mut nodes_x = Vec::with_capacity(d + 1);
        let mut nodes_y = Vec::with_capacity(d + 1);
        let mut used = HashSet::new();
        while nodes_x.len() < d + 1 {
            let x = rng.gen_range(fp.p);
            if used.contains(&x) {
                continue;
            }
            if let Some(Point::Affine(px, py)) = curve.lift_x(x, c) {
                if py != 0 {
                    used.insert(px);
                    nodes_x.push(px);
                    nodes_y.push(py);
                }
            }
        }
        let nodal = Poly::from_roots(&nodes_x, fp, c);

        // Precompute Lagrange basis polynomials L_k(x) for Gray-code sign flipping
        let mut lag_basis = Vec::with_capacity(d + 1);
        for k in 0..=d {
            let mut ys = vec![0u64; d + 1];
            ys[k] = 1;
            lag_basis.push(Poly::interpolate(&nodes_x, &ys, fp, c));
        }

        let mut signs = vec![1i8; d + 1];
        let mut h = Poly::zero();
        for k in 0..=d {
            h = h.add(&lag_basis[k].scale(nodes_y[k], fp, c), fp, c);
        }

        let batch = 32usize.min(1usize << d.min(16)).min(max_trials - trials);
        let mut gray_prev = 0usize;
        for step in 0..batch {
            if step > 0 {
                let gray = step ^ (step >> 1);
                let bit = (gray ^ gray_prev).trailing_zeros() as usize;
                gray_prev = gray;
                if bit <= d {
                    signs[bit] = -signs[bit];
                    let delta = fp.add(nodes_y[bit], nodes_y[bit], c);
                    if signs[bit] < 0 {
                        h = h.sub(&lag_basis[bit].scale(delta, fp, c), fp, c);
                    } else {
                        h = h.add(&lag_basis[bit].scale(delta, fp, c), fp, c);
                    }
                }
            }
            trials += 1;
            if h.deg() != Some(d) {
                continue;
            }
            let h2_minus_f = h.mul(&h, fp, c).sub(&f_poly, fp, c);
            let (resid, rem) = h2_minus_f.div_rem(&nodal, fp, c);
            debug_assert!(rem.is_zero());
            if resid.deg() != Some(d - 1) {
                continue;
            }
            // Fast Frobenius screening: X^p == X mod resid(X)
            if resid.splits_completely_distinct(fp, c) {
                let extra_roots = resid.roots_fp(fp, rng, c);
                if extra_roots.len() == d - 1
                    && extra_roots.iter().all(|x| !used.contains(x))
                {
                    let mut pts = Vec::with_capacity(2 * d);
                    let mut x_to_idx = HashMap::with_capacity(2 * d);
                    let mut ok = true;
                    for k in 0..=d {
                        let y = if signs[k] > 0 {
                            nodes_y[k]
                        } else {
                            fp.neg(nodes_y[k], c)
                        };
                        x_to_idx.insert(nodes_x[k], pts.len());
                        pts.push(Point::Affine(nodes_x[k], y));
                    }
                    for &rx in &extra_roots {
                        let ry = h.eval(fp, rx, c);
                        if ry == 0 || !curve.is_on_curve(Point::Affine(rx, ry), c) {
                            ok = false;
                            break;
                        }
                        x_to_idx.insert(rx, pts.len());
                        pts.push(Point::Affine(rx, ry));
                    }
                    if ok && pts.len() == 2 * d {
                        return (
                            Some(RrRationalGraph {
                                d,
                                points: pts,
                                x_to_idx,
                                h,
                                g: Poly::constant(1),
                            }),
                            trials,
                        );
                    }
                }
            }
        }
    }
    (None, trials)
}

/// Exact m=3 same-sign decomposition via Riemann-Roch Parabola Quotient-Horner
/// + Multipoint-Interpolated Sylvester Elimination in u (zero F4 matrices!).
///
/// For parabola y = (x-r)(u*x + w) - s through -R = (r, -s):
/// residual cubic C_R(x; u, w) = u^2 x^3 + (2uw - r u^2 - 1)x^2 + (w^2 - 2ruw - 2su - r)x + (-r w^2 - 2sw - r^2 - A).
/// Intersecting with g(x)*y = eps*h(x) gives Psi_eps(x; u, w) of degree d = B/2 in x!
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct Rel3 {
    pub i1: usize,
    pub i2: usize,
    pub i3: usize,
    pub sign: i8,
}

impl Rel3 {
    pub fn canonical(mut a: usize, mut b: usize, mut cc: usize, sign: i8) -> Self {
        let mut arr = [a, b, cc];
        arr.sort_unstable();
        a = arr[0];
        b = arr[1];
        cc = arr[2];
        Self {
            i1: a,
            i2: b,
            i3: cc,
            sign,
        }
    }
}

/// Reduce poly_in_x (with coefficients in F_p[w]) modulo monic cubic x^3 + c2(w)x^2 + c1(w)x + c0(w).
fn horner_mod_cubic_w(
    coeffs_x_of_w: &[Poly],
    c2: &Poly,
    c1: &Poly,
    c0: &Poly,
    fp: Fp,
    c: &mut OpCounter,
) -> (Poly, Poly, Poly) {
    let mut r2 = Poly::zero();
    let mut r1 = Poly::zero();
    let mut r0 = Poly::zero();
    for px in coeffs_x_of_w.iter().rev() {
        // (r2*x^2 + r1*x + r0)*x = r2*(-c2*x^2 - c1*x - c0) + r1*x^2 + r0*x
        let new_r2 = r1.sub(&c2.mul(&r2, fp, c), fp, c);
        let new_r1 = r0.sub(&c1.mul(&r2, fp, c), fp, c);
        let new_r0 = px.sub(&c0.mul(&r2, fp, c), fp, c);
        r2 = new_r2;
        r1 = new_r1;
        r0 = new_r0;
    }
    (r2, r1, r0)
}

/// Evaluate the w-remainder triple (R2(w), R1(w), R0(w)) for fixed u != 0 on branch `sign` (+1 or -1).
fn eval_m3_cubic_rem_at_u(
    curve: &Curve,
    graph: &RrRationalGraph,
    r: u64,
    s: u64,
    u: u64,
    sign: i8,
    c: &mut OpCounter,
) -> (Poly, Poly, Poly) {
    let fp = curve.fp;
    let inv_u2 = fp.inv(fp.sqr(u, c), c).unwrap();
    // Monic cubic coefficients in w:
    // c2(w) = (2u*w - r*u^2 - 1) / u^2
    let c2 = Poly::from_coeffs(vec![
        fp.neg(fp.add(fp.mul(r, fp.sqr(u, c), c), 1, c), c),
        fp.add(u, u, c),
    ])
    .scale(inv_u2, fp, c);
    // c1(w) = (w^2 - 2ru*w - (2su + r)) / u^2
    let two_ru = fp.mul(2 % fp.p, fp.mul(r, u, c), c);
    let c1 = Poly::from_coeffs(vec![
        fp.neg(fp.add(fp.mul(fp.add(s, s, c), u, c), r, c), c),
        fp.neg(two_ru, c),
        1,
    ])
    .scale(inv_u2, fp, c);
    // c0(w) = (-r*w^2 - 2s*w - (r^2 + A)) / u^2
    let c0 = Poly::from_coeffs(vec![
        fp.neg(fp.add(fp.sqr(r, c), curve.a, c), c),
        fp.neg(fp.add(s, s, c), c),
        fp.neg(r, c),
    ])
    .scale(inv_u2, fp, c);

    // Psi_eps(x; u, w) = eps*h(x) - g(x)*(u*x^2 + (w - r*u)*x + (-r*w - s))
    // Build coefficient array in x, where each entry is a Poly in w (degree <= 1).
    let deg_x = graph.d;
    let mut coeffs_x = vec![Poly::zero(); deg_x + 1];
    for (k, &hk) in graph.h.coeffs.iter().enumerate() {
        let v = if sign > 0 { hk } else { fp.neg(hk, c) };
        coeffs_x[k] = Poly::constant(v);
    }
    let p_x2 = Poly::constant(u);
    let p_x1 = Poly::from_coeffs(vec![fp.neg(fp.mul(r, u, c), c), 1]);
    let p_x0 = Poly::from_coeffs(vec![fp.neg(s, c), fp.neg(r, c)]);
    for (k, &gk) in graph.g.coeffs.iter().enumerate() {
        if gk == 0 {
            continue;
        }
        coeffs_x[k] = coeffs_x[k].sub(&p_x0.scale(gk, fp, c), fp, c);
        if k < deg_x {
            coeffs_x[k + 1] = coeffs_x[k + 1].sub(&p_x1.scale(gk, fp, c), fp, c);
        }
        if k + 2 <= deg_x {
            coeffs_x[k + 2] = coeffs_x[k + 2].sub(&p_x2.scale(gk, fp, c), fp, c);
        }
    }
    horner_mod_cubic_w(&coeffs_x, &c2, &c1, &c0, fp, c)
}

/// Measure exact w-degree of (R2, R1, R0) for rational-graph g(x)y=h(x) vs x-only norm N(x).
pub fn measure_m3_remainder_degrees(
    curve: &Curve,
    graph: &RrRationalGraph,
    target: Point,
) -> (usize, usize) {
    let mut c = OpCounter::default();
    let (r, s) = match target {
        Point::Affine(x, y) => (x, y),
        Point::Inf => return (0, 0),
    };
    let (r2, r1, r0) = eval_m3_cubic_rem_at_u(curve, graph, r, s, 3 % curve.fp.p, 1, &mut c);
    let deg_rr = r2
        .deg()
        .unwrap_or(0)
        .max(r1.deg().unwrap_or(0))
        .max(r0.deg().unwrap_or(0));

    // Compare against x-only norm N(x) (degree 2d) mod C_R(x; u, w)
    let fp = curve.fp;
    let xs: Vec<u64> = graph
        .points
        .iter()
        .map(|pt| match *pt {
            Point::Affine(x, _) => x,
            Point::Inf => 0,
        })
        .collect();
    let norm = Poly::from_roots(&xs, fp, &mut c);
    let u = 3 % fp.p;
    let inv_u2 = fp.inv(fp.sqr(u, &mut c), &mut c).unwrap();
    let c2 = Poly::from_coeffs(vec![
        fp.neg(fp.add(fp.mul(r, fp.sqr(u, &mut c), &mut c), 1, &mut c), &mut c),
        fp.add(u, u, &mut c),
    ])
    .scale(inv_u2, fp, &mut c);
    let two_ru = fp.mul(2 % fp.p, fp.mul(r, u, &mut c), &mut c);
    let c1 = Poly::from_coeffs(vec![
        fp.neg(fp.add(fp.mul(fp.add(s, s, &mut c), u, &mut c), r, &mut c), &mut c),
        fp.neg(two_ru, &mut c),
        1,
    ])
    .scale(inv_u2, fp, &mut c);
    let c0 = Poly::from_coeffs(vec![
        fp.neg(fp.add(fp.sqr(r, &mut c), curve.a, &mut c), &mut c),
        fp.neg(fp.add(s, s, &mut c), &mut c),
        fp.neg(r, &mut c),
    ])
    .scale(inv_u2, fp, &mut c);
    let norm_w: Vec<Poly> = norm.coeffs.iter().map(|&v| Poly::constant(v)).collect();
    let (n2, n1, n0) = horner_mod_cubic_w(&norm_w, &c2, &c1, &c0, fp, &mut c);
    let deg_norm = n2
        .deg()
        .unwrap_or(0)
        .max(n1.deg().unwrap_or(0))
        .max(n0.deg().unwrap_or(0));

    (deg_rr, deg_norm)
}

/// Solve m=3 same-sign decompositions (+,+,+) and (-,-,-) for arbitrary rational-graph base
/// via multipoint-interpolated Sylvester resultants in u (zero F4 matrices, exact bijection!).
pub fn rr_m3_same_sign_decompose(
    curve: &Curve,
    graph: &RrRationalGraph,
    target: Point,
    rng: &mut FrozenRng,
    c: &mut OpCounter,
) -> Vec<Rel3> {
    let fp = curve.fp;
    let (r, s) = match target {
        Point::Affine(x, y) => (x, y),
        Point::Inf => return vec![],
    };
    let d = graph.d;
    // Upper bound on degree of u^(2*(d-2)*deg_w) * Res_w(R2, R1) in u:
    // Each division step introduces factor 1/u^2, and R_i has degree <= d in w and
    // cleared numerator has degree <= 2d in u -> cleared resultant has degree <= 4*d^2;
    // Actually let's use exact cleared-denominator evaluation: multiply R_i by u^(2*(d-2))
    // so Res_w(u^(2(d-2)) R2, u^(2(d-2)) R1) is a polynomial in u!
    // Check tight degree bound: R_i cleared has deg_u <= 2*(d-2) + 1 = 2d - 3, deg_w <= d - 1.
    // Wait: let's measure exact cleared degree conservatively:
    // For R2, R1 of w-deg <= d-1 and u-deg <= 2d-2, Sylvester matrix has size <= 2d-2,
    // wait: instead of clearing with u^(2(d-2)) per row, notice each step of monic division
    // introduces at most 1/u^2, so for d <= 6, max degree in u of cleared Res_w is small,
    // OR even cleaner: keep exact u-rational-function check? No, for d = 3..6 and p > 100,
    // multiplying each R_i(w) by u^(2*(d-2)) guarantees a genuine polynomial in u!
    // Let's compute exact polynomial degree bound:
    // deg_w(R_i) <= d - 1 (actually <= d - 2 for g=1, <= d - 1 for rational graph).
    // Wait: c2 has deg_u = 2 (cleared by u^2), c1 has deg_u = 1 (cleared by u^2), c0 has deg_u = 0.
    // After d - 2 steps, cleared R_i has deg_u <= 2*(d - 2) + 1 = 2d - 3!
    // Wait: Sylvester resultant of two polynomials of w-deg <= m_w and u-deg <= m_u has u-deg <= 2 * m_w * m_u!
    // For d = 3: m_w = 2, m_u = 3 => 12!
    // For d = 4: m_w = 3, m_u = 5 => 30!
    // For d = 5: m_w = 4, m_u = 7 => 56!
    // For d = 6: m_w = 5, m_u = 9 => 90!
    let mut out = Vec::new();
    for &sign in &[1i8, -1i8] {
        // Probe u=1 to get exact w-degrees (or max over 2 probes to guard accidental drop)
        let (p2, p1, p0) = eval_m3_cubic_rem_at_u(curve, graph, r, s, 2 % fp.p, sign, c);
        let dw2 = p2.deg().unwrap_or(0);
        let dw1 = p1.deg().unwrap_or(0);
        let dw0 = p0.deg().unwrap_or(0);
        if dw2 == 0 && dw1 == 0 && dw0 == 0 {
            continue;
        }
        let u_clear_pow = 2 * d.saturating_sub(2);
        let m_u = u_clear_pow + 2;
        let deg_e21 = (dw2 + dw1) * m_u;
        let deg_e20 = (dw2 + dw0) * m_u;
        let n_pts = deg_e21.max(deg_e20) + 2;
        assert!(
            (n_pts as u64) < fp.p,
            "need p > {} for exact multipoint resultant interpolation at d={}",
            n_pts,
            d
        );

        let mut us = Vec::with_capacity(n_pts);
        let mut vals_21 = Vec::with_capacity(n_pts);
        let mut vals_20 = Vec::with_capacity(n_pts);
        for idx in 1..=(n_pts as u64) {
            let u = idx;
            let (r2, r1, r0) = eval_m3_cubic_rem_at_u(curve, graph, r, s, u, sign, c);
            let scale_u = fp.pow(u, u_clear_pow as u64, c);
            let s2 = r2.scale(scale_u, fp, c);
            let s1 = r1.scale(scale_u, fp, c);
            let s0 = r0.scale(scale_u, fp, c);
            let mut a2 = vec![0u64; dw2 + 1];
            let mut a1 = vec![0u64; dw1 + 1];
            let mut a0 = vec![0u64; dw0 + 1];
            for (k, v) in a2.iter_mut().enumerate() {
                *v = s2.coeff(k);
            }
            for (k, v) in a1.iter_mut().enumerate() {
                *v = s1.coeff(k);
            }
            for (k, v) in a0.iter_mut().enumerate() {
                *v = s0.coeff(k);
            }
            let res21 = sylvester_resultant(&a2, &a1, fp, c);
            let res20 = sylvester_resultant(&a2, &a0, fp, c);
            us.push(u);
            vals_21.push(res21);
            vals_20.push(res20);
        }

        let e21 = Poly::interpolate(&us, &vals_21, fp, c);
        let e20 = Poly::interpolate(&us, &vals_20, fp, c);
        let gu = e21.pseudo_gcd(&e20, fp, c);
        if gu.deg().unwrap_or(0) == 0 {
            continue;
        }
        let u_roots = gu.roots_fp(fp, rng, c);
        for u in u_roots {
            if u == 0 {
                continue;
            }
            let (r2, r1, r0) = eval_m3_cubic_rem_at_u(curve, graph, r, s, u, sign, c);
            let gw = r2.pseudo_gcd(&r1, fp, c).pseudo_gcd(&r0, fp, c);
            if gw.deg().unwrap_or(0) == 0 {
                continue;
            }
            let w_roots = gw.roots_fp(fp, rng, c);
            for w in w_roots {
                // Factor C_R(x; u, w) in F_p
                let u2 = fp.sqr(u, c);
                let inv_u2 = fp.inv(u2, c).unwrap();
                let c2_v = fp.mul(
                    fp.sub(fp.sub(fp.mul(2 % fp.p, fp.mul(u, w, c), c), fp.mul(r, u2, c), c), 1, c),
                    inv_u2,
                    c,
                );
                let c1_v = fp.mul(
                    fp.sub(
                        fp.sub(
                            fp.sub(fp.sqr(w, c), fp.mul(2 % fp.p, fp.mul(r, fp.mul(u, w, c), c), c), c),
                            fp.mul(fp.add(s, s, c), u, c),
                            c,
                        ),
                        r,
                        c,
                    ),
                    inv_u2,
                    c,
                );
                let c0_v = fp.mul(
                    fp.neg(
                        fp.add(
                            fp.add(fp.mul(r, fp.sqr(w, c), c), fp.mul(fp.add(s, s, c), w, c), c),
                            fp.add(fp.sqr(r, c), curve.a, c),
                            c,
                        ),
                        c,
                    ),
                    inv_u2,
                    c,
                );
                let cubic = Poly::from_coeffs(vec![c0_v, c1_v, c2_v, 1]);
                let xs = cubic.roots_fp(fp, rng, c);
                if xs.len() != 3 {
                    continue;
                }
                let (Some(&i1), Some(&i2), Some(&i3)) = (
                    graph.x_to_idx.get(&xs[0]),
                    graph.x_to_idx.get(&xs[1]),
                    graph.x_to_idx.get(&xs[2]),
                ) else {
                    continue;
                };
                let p1 = if sign > 0 {
                    graph.points[i1]
                } else {
                    curve.neg(graph.points[i1], c)
                };
                let p2 = if sign > 0 {
                    graph.points[i2]
                } else {
                    curve.neg(graph.points[i2], c)
                };
                let p3 = if sign > 0 {
                    graph.points[i3]
                } else {
                    curve.neg(graph.points[i3], c)
                };
                let sum = curve.add(curve.add(p1, p2, c), p3, c);
                if sum == target {
                    out.push(Rel3::canonical(i1, i2, i3, sign));
                }
            }
        }
    }
    out.sort_unstable();
    out.dedup();
    out
}

/// Exhaustive ground-truth distinct-abscissa same-sign m=3 triples summing to target.
pub fn exhaustive_m3_same_sign_ground_truth(
    curve: &Curve,
    graph: &RrRationalGraph,
    target: Point,
) -> Vec<Rel3> {
    let mut c = OpCounter::default();
    let mut out = Vec::new();
    let b = graph.points.len();
    for &sign in &[1i8, -1i8] {
        for i1 in 0..b {
            let p1 = if sign > 0 {
                graph.points[i1]
            } else {
                curve.neg(graph.points[i1], &mut c)
            };
            for i2 in (i1 + 1)..b {
                let p2 = if sign > 0 {
                    graph.points[i2]
                } else {
                    curve.neg(graph.points[i2], &mut c)
                };
                let p12 = curve.add(p1, p2, &mut c);
                for i3 in (i2 + 1)..b {
                    let p3 = if sign > 0 {
                        graph.points[i3]
                    } else {
                        curve.neg(graph.points[i3], &mut c)
                    };
                    if curve.add(p12, p3, &mut c) == target {
                        out.push(Rel3::canonical(i1, i2, i3, sign));
                    }
                }
            }
        }
    }
    out.sort_unstable();
    out.dedup();
    out
}

#[derive(Clone, Debug)]
pub struct E2eArmResult {
    pub arm: String,
    pub d: usize,
    pub b: usize,
    pub recovered: bool,
    pub scalar: Option<u64>,
    pub setup_ops: OpCounter,
    pub rel_ops: OpCounter,
    pub la_ops: OpCounter,
    pub descent_ops: OpCounter,
    pub total_ops: OpCounter,
    pub walk_trials: u64,
    pub rels_collected: usize,
}

#[derive(Clone, Copy, Debug)]
pub enum IcM2Arm {
    RrSame2,
    RrAll4,
    PolySplitAll4,
    BatchSubAll4,
}

/// Complete cold coordinate-only `eval_point(E, G, Q)` ECDLP solver!
/// Receives ONLY public curve, generator G, and target point Q = (x(Q), y(Q)) (zero scalar access).
/// Charges base construction, relation collection (including misses), F_r linear algebra,
/// target descent, and final [d_hat]G == Q verification!
pub fn eval_point_ic_m2(
    curve: &Curve,
    g: Point,
    q: Point,
    d: usize,
    arm: IcM2Arm,
    seed_domain: &str,
) -> E2eArmResult {
    let mut setup_ops = OpCounter::default();
    let mut rel_ops = OpCounter::default();
    let mut la_ops = OpCounter::default();
    let mut descent_ops = OpCounter::default();
    let mut rng = FrozenRng::from_domain(seed_domain);

    let arm_name = match arm {
        IcM2Arm::RrSame2 => "rr-qq-same2-m2",
        IcM2Arm::RrAll4 => "rr-qq-all4-m2",
        IcM2Arm::PolySplitAll4 => "poly-split-graph-m2",
        IcM2Arm::BatchSubAll4 => "batch-subtraction-m2",
    }
    .to_string();

    // Phase 1: Setup (factor base + algebraic representation)
    let graph = match arm {
        IcM2Arm::PolySplitAll4 => {
            let (opt_g, _) = build_poly_split_graph_baseline(curve, d, 20_000, &mut rng, &mut setup_ops);
            match opt_g {
                Some(gr) => gr,
                None => {
                    return E2eArmResult {
                        arm: arm_name,
                        d,
                        b: 2 * d,
                        recovered: false,
                        scalar: None,
                        setup_ops,
                        rel_ops,
                        la_ops,
                        descent_ops,
                        total_ops: setup_ops,
                        walk_trials: 0,
                        rels_collected: 0,
                    };
                }
            }
        }
        IcM2Arm::BatchSubAll4 => {
            // Plain factor base: no polynomial tree needed!
            let pts = select_zero_sum_factor_base(curve, d, "small_x", &mut rng, &mut setup_ops);
            let mut x_to_idx = HashMap::with_capacity(pts.len());
            for (idx, &pt) in pts.iter().enumerate() {
                if let Point::Affine(px, _) = pt {
                    x_to_idx.insert(px, idx);
                }
            }
            RrRationalGraph {
                d,
                points: pts,
                x_to_idx,
                h: Poly::zero(),
                g: Poly::zero(),
            }
        }
        IcM2Arm::RrSame2 | IcM2Arm::RrAll4 => {
            let pts = select_zero_sum_factor_base(curve, d, "small_x", &mut rng, &mut setup_ops);
            build_rr_rational_graph(curve, pts, &mut setup_ops)
        }
    };

    let b = graph.points.len();
    let r = curve.order;

    // Cheap 1-addition-per-step walk: start from random [a0]G and step by +G each trial!
    // (1 scalar_mul for start, then 1 curve.add per trial — no 32-scalar-mul table tax!)
    let mut cur_a = 1 + rng.gen_range(r - 1);
    let mut cur_pt = curve.scalar_mul(cur_a, g, &mut rel_ops);

    let mut rows: Vec<Vec<u64>> = Vec::new();
    let mut rhs: Vec<u64> = Vec::new();
    let mut walk_trials = 0u64;
    let target_rows = b + 4;
    let max_trials = 25 * r + 500;

    // Online incremental rank check (every time we reach >= b rows, check full rank)
    let mut fb_logs: Option<Vec<u64>> = None;

    while walk_trials < max_trials {
        walk_trials += 1;
        let rels = match arm {
            IcM2Arm::RrSame2 => rr_m2_decompose(curve, &graph, cur_pt, false, &mut rng, &mut rel_ops),
            IcM2Arm::RrAll4 | IcM2Arm::PolySplitAll4 => {
                rr_m2_decompose(curve, &graph, cur_pt, true, &mut rng, &mut rel_ops)
            }
            IcM2Arm::BatchSubAll4 => {
                batch_subtraction_m2_decompose(curve, &graph, cur_pt, &mut rel_ops)
            }
        };
        for rel in rels {
            let mut row = vec![0u64; b];
            let v1 = if rel.s1 > 0 { 1 } else { r - 1 };
            let v2 = if rel.s2 > 0 { 1 } else { r - 1 };
            row[rel.i1] = (row[rel.i1] + v1) % r;
            row[rel.i2] = (row[rel.i2] + v2) % r;
            rows.push(row);
            rhs.push(cur_a % r);
        }
        if rows.len() >= target_rows && (rows.len() == target_rows || rows.len().is_multiple_of(4)) {
            if let Some(sol) = solve_linear_system_mod(&rows, &rhs, b, r, &mut la_ops) {
                fb_logs = Some(sol);
                break;
            }
        }
        cur_a = (cur_a + 1) % r;
        if cur_a == 0 {
            cur_a = 1;
            cur_pt = g;
        } else {
            cur_pt = curve.add(cur_pt, g, &mut rel_ops);
        }
    }

    let mut recovered = false;
    let mut recovered_scalar = None;

    if let Some(logs) = fb_logs {
        // Phase 3: Target descent on Q + [t]G (coordinate-only Q!)
        let mut cur_q = q;
        for t in 0..max_trials {
            walk_trials += 1;
            let rels = match arm {
                IcM2Arm::RrSame2 => {
                    rr_m2_decompose(curve, &graph, cur_q, false, &mut rng, &mut descent_ops)
                }
                IcM2Arm::RrAll4 | IcM2Arm::PolySplitAll4 => {
                    rr_m2_decompose(curve, &graph, cur_q, true, &mut rng, &mut descent_ops)
                }
                IcM2Arm::BatchSubAll4 => {
                    batch_subtraction_m2_decompose(curve, &graph, cur_q, &mut descent_ops)
                }
            };
            if let Some(rel) = rels.first() {
                let l1 = if rel.s1 > 0 {
                    logs[rel.i1]
                } else {
                    (r - logs[rel.i1]) % r
                };
                let l2 = if rel.s2 > 0 {
                    logs[rel.i2]
                } else {
                    (r - logs[rel.i2]) % r
                };
                let d_hat = ((l1 + l2) % r + r - (t % r)) % r;
                if curve.scalar_mul(d_hat, g, &mut descent_ops) == q {
                    recovered = true;
                    recovered_scalar = Some(d_hat);
                    break;
                }
            }
            cur_q = curve.add(cur_q, g, &mut descent_ops);
        }
    }

    let mut total_ops = OpCounter::default();
    total_ops.merge(&setup_ops);
    total_ops.merge(&rel_ops);
    total_ops.merge(&la_ops);
    total_ops.merge(&descent_ops);

    E2eArmResult {
        arm: arm_name,
        d,
        b,
        recovered,
        scalar: recovered_scalar,
        setup_ops,
        rel_ops,
        la_ops,
        descent_ops,
        total_ops,
        walk_trials,
        rels_collected: rows.len(),
    }
}

/// Wrapper for matched negation Pollard rho in the same E2eArmResult structure.
pub fn eval_point_matched_rho(
    curve: &Curve,
    g: Point,
    q: Point,
    seed_domain: &str,
) -> E2eArmResult {
    let (scalar, ops, steps) = negation_pollard_rho_solve(curve, g, q, seed_domain);
    E2eArmResult {
        arm: "matched-negation-rho".to_string(),
        d: 0,
        b: 0,
        recovered: scalar.is_some(),
        scalar,
        setup_ops: OpCounter::default(),
        rel_ops: ops,
        la_ops: OpCounter::default(),
        descent_ops: OpCounter::default(),
        total_ops: ops,
        walk_trials: steps,
        rels_collected: 0,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn rr_graph_miller_tree_certifies_to_d32() {
        let (curve, _) = Curve::find_ordinary_prime_order(1009, true);
        let mut rng = FrozenRng::from_domain("test/rr_graph_d32");
        let mut c = OpCounter::default();
        for d in [3, 5, 8, 16, 32] {
            let pts = select_zero_sum_factor_base(&curve, d, "small_x", &mut rng, &mut c);
            let gr = build_rr_rational_graph(&curve, pts, &mut c);
            assert!(certify_rr_graph(&curve, &gr), "certify failed at d={d}");
        }
    }

    #[test]
    fn rr_m2_exact_bijection_all4_and_same2() {
        let (curve, g) = Curve::find_ordinary_prime_order(131, true);
        let mut rng = FrozenRng::from_domain("test/rr_m2_bijection");
        let mut c = OpCounter::default();
        for d in [3, 5, 8] {
            let pts = select_zero_sum_factor_base(&curve, d, "small_x", &mut rng, &mut c);
            let gr = build_rr_rational_graph(&curve, pts, &mut c);
            assert!(certify_rr_graph(&curve, &gr));
            let xs: Vec<u64> = gr
                .points
                .iter()
                .map(|p| match *p {
                    Point::Affine(x, _) => x,
                    Point::Inf => 0,
                })
                .collect();
            let norm = Poly::from_roots(&xs, curve.fp, &mut c);
            for k in 1..40u64 {
                let target = curve.scalar_mul(k, g, &mut c);
                let gt_all4 = exhaustive_m2_ground_truth(&curve, &gr, target, false);
                let gt_same2 = exhaustive_m2_ground_truth(&curve, &gr, target, true);
                let got_all4 = rr_m2_decompose(&curve, &gr, target, true, &mut rng, &mut c);
                let got_same2 = rr_m2_decompose(&curve, &gr, target, false, &mut rng, &mut c);
                let got_norm = norm_m2_decompose(&curve, &gr, &norm, target, &mut rng, &mut c);
                let got_sub = batch_subtraction_m2_decompose(&curve, &gr, target, &mut c);
                assert_eq!(got_all4, gt_all4, "all4 mismatch at d={d}, k={k}");
                assert_eq!(got_same2, gt_same2, "same2 mismatch at d={d}, k={k}");
                assert_eq!(got_norm, gt_all4, "norm mismatch at d={d}, k={k}");
                assert_eq!(got_sub, gt_all4, "sub mismatch at d={d}, k={k}");
            }
        }
    }

    #[test]
    fn rr_m3_exact_bijection_same_sign() {
        let (curve, g) = Curve::find_ordinary_prime_order(131, true);
        let mut rng = FrozenRng::from_domain("test/rr_m3_bijection");
        let mut c = OpCounter::default();
        for d in [3, 4] {
            let pts = select_zero_sum_factor_base(&curve, d, "small_x", &mut rng, &mut c);
            let gr = build_rr_rational_graph(&curve, pts, &mut c);
            assert!(certify_rr_graph(&curve, &gr));
            for k in 1..15u64 {
                let target = curve.scalar_mul(k, g, &mut c);
                let gt = exhaustive_m3_same_sign_ground_truth(&curve, &gr, target);
                let got = rr_m3_same_sign_decompose(&curve, &gr, target, &mut rng, &mut c);
                assert_eq!(got, gt, "m3 same-sign mismatch at d={d}, k={k}");
            }
        }
    }

    #[test]
    fn rr_graph_mutation_controls_rejected() {
        let (curve, _) = Curve::find_ordinary_prime_order(1009, true);
        let mut rng = FrozenRng::from_domain("test/rr_mutation");
        let mut c = OpCounter::default();
        let pts = select_zero_sum_factor_base(&curve, 6, "small_x", &mut rng, &mut c);
        let mut gr = build_rr_rational_graph(&curve, pts, &mut c);
        assert!(certify_rr_graph(&curve, &gr));
        // Mutate constant term of h(x) by +1 -> MUST fail certification!
        gr.h.coeffs[0] = (gr.h.coeffs[0] + 1) % curve.fp.p;
        assert!(
            !certify_rr_graph(&curve, &gr),
            "corrupted h(x) must fail certification"
        );
    }
}
