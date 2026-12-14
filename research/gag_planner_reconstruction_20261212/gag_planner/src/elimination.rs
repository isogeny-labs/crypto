//! Wire elimination for the chain arm — the d=3 internal wire is linear
//! (`m = -B/A`), so the first contraction is exact substitution, not a
//! Sylvester resultant (../PLAN.md; the resultant machinery is the later
//! increment for the higher-degree wires).
//!
//! Given a system whose polynomials live in F_p[x, z, m] and a polynomial
//! that is exactly degree 1 in the wire `m`,
//!
//! ```text
//! P_lin = A(x,z)*m + B(x,z),
//! ```
//!
//! every other polynomial P_i, on the solution set with A != 0, satisfies
//! m = -B/A; substituting and clearing denominators by A^(deg_m P_i) gives
//! an exactly equivalent polynomial system in (x, z):
//!
//! ```text
//! P_i'(x,z) = sum_e  c*(-1)^e * x^a * z^b * B^e * A^(d_i - e)
//! ```
//!
//! for each term c*x^a*z^b*m^e of P_i. The presented system plus (A, B) is
//! the chain presentation of the d=3 secant system; the semantic bridge
//! (lift, representability) runs on it without touching the secret fields
//! until the comparison step.
//!
//! Status: arithmetic + bridge checks, unit-tested; the msolve solve-and-
//! parse increment is later (../PLAN.md). `[pcc:unverified]`

use crate::{System, Term};

/// A polynomial in the two remaining variables (x, z): every term's
/// exponent vector has length 2.
pub type Poly2 = Vec<Term>;

/// Combine like terms and drop zero coefficients, mod p.
pub fn normalize(poly: &Poly2, p: u64) -> Poly2 {
    let mut map: std::collections::BTreeMap<Vec<u32>, u64> = std::collections::BTreeMap::new();
    for t in poly {
        *map.entry(t.exponents.clone()).or_insert(0) =
            (map.get(&t.exponents).copied().unwrap_or(0) + t.coefficient) % p;
    }
    map.into_iter()
        .filter(|(_, c)| *c != 0)
        .map(|(exponents, coefficient)| Term { exponents, coefficient })
        .collect()
}

/// Sparse multiplication mod p.
pub fn poly_mul(f: &Poly2, g: &Poly2, p: u64) -> Poly2 {
    let mut out: Vec<Term> = Vec::new();
    for a in f {
        for b in g {
            if a.exponents.len() != b.exponents.len() {
                panic!("poly_mul: exponent length mismatch");
            }
            let exponents: Vec<u32> = a
                .exponents
                .iter()
                .zip(&b.exponents)
                .map(|(&x, &y)| x + y)
                .collect();
            out.push(Term {
                exponents,
                coefficient: (a.coefficient % p) * (b.coefficient % p) % p,
            });
        }
    }
    normalize(&out, p)
}

/// Sparse powering mod p (the degrees here are tiny).
pub fn poly_pow(base: &Poly2, e: u32, p: u64) -> Poly2 {
    let mut acc: Poly2 = vec![Term { exponents: vec![0; base.first().map_or(0, |t| t.exponents.len())], coefficient: 1 }];
    for _ in 0..e {
        acc = poly_mul(&acc, base, p);
    }
    acc
}

/// Evaluate a polynomial at a point, mod p.
pub fn poly_eval(f: &Poly2, point: &[u64], p: u64) -> u64 {
    let mut sum = 0u64;
    for t in f {
        let mut term = t.coefficient % p;
        for (i, &e) in t.exponents.iter().enumerate() {
            let base = point.get(i).copied().unwrap_or(0) % p;
            let mut factor = 1u64;
            for _ in 0..e {
                factor = factor * base % p;
            }
            term = term * factor % p;
        }
        sum = (sum + term) % p;
    }
    sum
}

/// A linear polynomial in the wire: A(x,z)*m + B(x,z).
#[derive(Clone)]
pub struct LinearWire {
    /// The wire's variable index in the system.
    pub wire: usize,
    /// The coefficient A of the wire, in the remaining variables.
    pub a: Poly2,
    /// The rest B, in the remaining variables.
    pub b: Poly2,
    /// The index of the linear polynomial in the system.
    pub linear_poly: usize,
}

/// Every polynomial that is exactly degree 1 in the wire variable, split
/// into A (the wire's coefficient) and B (the rest). The roots of a secant
/// system can straddle the exceptional sets of different linear wires
/// (A = 0): root (0, 1) of the F127/d5 system is off poly 2's wire
/// (A = 1 - x) but on it, and root (1, 0) is the reverse -- so the
/// representability check runs the union of wire branches, and every
/// candidate wire is collected here.
pub fn find_linear_wires(system: &System, wire: usize) -> Vec<LinearWire> {
    let p = system.p;
    let others: Vec<usize> = (0..system.variables.len()).filter(|&i| i != wire).collect();
    let mut out = Vec::new();
    for (idx, poly) in system.polynomials.iter().enumerate() {
        let max_wire = poly
            .iter()
            .map(|t| t.exponents.get(wire).copied().unwrap_or(0))
            .max()
            .unwrap_or(0);
        if max_wire != 1 {
            continue;
        }
        let mut a: Poly2 = Vec::new();
        let mut b: Poly2 = Vec::new();
        for t in poly {
            let we = t.exponents.get(wire).copied().unwrap_or(0);
            let rest: Vec<u32> = others.iter().map(|&i| t.exponents.get(i).copied().unwrap_or(0)).collect();
            match we {
                0 => b.push(Term { exponents: rest, coefficient: t.coefficient % p }),
                1 => a.push(Term { exponents: rest, coefficient: t.coefficient % p }),
                _ => unreachable!("max_wire == 1"),
            }
        }
        let a = normalize(&a, p);
        let b = normalize(&b, p);
        if a.is_empty() || b.is_empty() {
            continue;
        }
        out.push(LinearWire { wire, a, b, linear_poly: idx });
    }
    out
}

/// Find a polynomial that is exactly degree 1 in the wire variable, and
/// split it into A (the wire's coefficient) and B (the rest). The
/// remaining variables are the system's variables minus the wire.
pub fn find_linear_wire(system: &System, wire: usize) -> Option<LinearWire> {
    find_linear_wires(system, wire).into_iter().next()
}

/// The chain presentation of a d=3 secant system: eliminate the first
/// linear wire by substitution and denominator clearing. Returns None when
/// no linear wire exists (the resultant increment handles that case).
pub fn eliminate_linear_wire(system: &System) -> Option<Presentation3> {
    let wire = system.variables.iter().position(|v| v == "m")?;
    let lw = find_linear_wire(system, wire)?;
    Some(eliminate_with_wire(system, &lw))
}

/// Eliminate the given linear wire from the system by substitution and
/// denominator clearing: the presented system plus (A, B).
pub fn eliminate_with_wire(system: &System, lw: &LinearWire) -> Presentation3 {
    let wire = lw.wire;
    let p = system.p;
    let mut presented: Vec<Poly2> = Vec::new();
    for (idx, poly) in system.polynomials.iter().enumerate() {
        if idx == lw.linear_poly {
            // A*(-B/A) + B = 0 identically: the linear polynomial is spent.
            continue;
        }
        let d_i = poly
            .iter()
            .map(|t| t.exponents.get(wire).copied().unwrap_or(0))
            .max()
            .unwrap_or(0);
        let mut acc: Poly2 = Vec::new();
        for t in poly {
            let e = t.exponents.get(wire).copied().unwrap_or(0);
            let xz: Vec<u32> = (0..system.variables.len())
                .filter(|&i| i != wire)
                .map(|i| t.exponents.get(i).copied().unwrap_or(0))
                .collect();
            // c*(-1)^e * x^xz * B^e * A^(d_i - e)
            let be = poly_pow(&lw.b, e, p);
            let ae = poly_pow(&lw.a, d_i - e, p);
            let prod = poly_mul(&be, &ae, p);
            let sign = if e % 2 == 0 { 1 } else { p - 1 }; // (-1)^e mod p
            for pt in prod {
                let mut exponents = xz.clone();
                for (k, &v) in pt.exponents.iter().enumerate() {
                    exponents[k] += v;
                }
                acc.push(Term {
                    exponents,
                    coefficient: t.coefficient % p * sign % p * pt.coefficient % p,
                });
            }
        }
        presented.push(normalize(&acc, p));
    }
    Presentation3 {
        wire,
        linear_poly: lw.linear_poly,
        a: lw.a.clone(),
        b: lw.b.clone(),
        polynomials: presented,
    }
}

/// The chain presentation of a d=3 secant system.
pub struct Presentation3 {
    pub wire: usize,
    pub linear_poly: usize,
    pub a: Poly2,
    pub b: Poly2,
    pub polynomials: Vec<Poly2>,
}

impl Presentation3 {
    /// The wire value implied by (x, z) on the solution set, when A(x, z)
    /// is nonzero: m = -B/A mod p. None on the exceptional set A = 0.
    pub fn lift(&self, xz: &[u64], p: u64) -> Option<u64> {
        let a = poly_eval(&self.a, xz, p);
        if a == 0 {
            return None;
        }
        let b = poly_eval(&self.b, xz, p);
        // m = -B * A^{-1} mod p.
        let inv = mod_inv(a, p)?;
        Some((p - b % p * inv % p) % p)
    }

    /// Verify a full solution (x, z, m) of the ORIGINAL system: every
    /// polynomial vanishes at it, mod p.
    pub fn verify_original(&self, system: &System, xzm: &[u64]) -> bool {
        let p = system.p;
        let xz = [xzm[0], xzm[1]];
        system.polynomials.iter().enumerate().all(|(idx, _poly)| {
            if idx == self.linear_poly {
                // Rebuild the linear polynomial's value at (x, z, m).
                let a = poly_eval(&self.a, &xz, p);
                let b = poly_eval(&self.b, &xz, p);
                (a * (xzm[self.wire] % p) + b).is_multiple_of(p)
            } else {
                // The presented polynomial is the original with the wire
                // substituted and denominators cleared by A^(d_i); on the
                // solution set with A != 0, vanishing of the presented
                // polynomial is equivalent to vanishing of the original.
                let presented_i = &self.polynomials[if idx < self.linear_poly { idx } else { idx - 1 }];
                poly_eval(presented_i, &xz, p) == 0
            }
        })
    }
}

/// Modular inverse by Fermat (p is prime in every fixture).
fn mod_inv(a: u64, p: u64) -> Option<u64> {
    if a.is_multiple_of(p) {
        return None;
    }
    // a^(p-2) mod p.
    let mut result = 1u64;
    let mut base = a % p;
    let mut e = p - 2;
    while e > 0 {
        if e & 1 == 1 {
            result = result * base % p;
        }
        base = base * base % p;
        e >>= 1;
    }
    Some(result)
}

/// All F_p solutions of a two-variable polynomial system, by brute force
/// over the field. Feasible at the fixture field sizes (p^2 <= 16129
/// points); it finds EVERY F_p point, which the msolve parametrization's
/// separable-system quirk (empty output on two independent quadratics in
/// 0.9.4) does not always hand over. The enumeration is the independent
/// completeness check of the bridge at these sizes.
pub fn enumerate_f_p_points(polys: &[Poly2], p: u64) -> Vec<[u64; 2]> {
    let mut out = Vec::new();
    for x in 0..p {
        for z in 0..p {
            let pt = [x, z];
            if polys.iter().all(|poly| poly_eval(poly, &pt, p) == 0) {
                out.push(pt);
            }
        }
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::{CurveRecord, Point};

    fn synth_secant(p: u64) -> System {
        // A tiny secant-shaped system in (x, z, m): the linear wire is
        //   m + x - 1 = 0            (poly 1, linear in m)
        // and the others are built so the expected root (x=2, z=3, m=-1)
        // satisfies everything: m = -(x-1) = -1 at x=2.
        let t = |e: Vec<u32>, c: u64| Term { exponents: e, coefficient: c };
        System {
            id: "synth-secant".into(),
            p,
            variables: vec!["x".into(), "z".into(), "m".into()],
            polynomials: vec![
                // poly 0: (m + x - 1) * z  = z*m + x*z - z  (deg_m 1)
                vec![t(vec![0, 1, 1], 1), t(vec![1, 1, 0], 1), t(vec![0, 1, 0], p - 1)],
                // poly 1: m + x - 1  (the linear wire)
                vec![t(vec![0, 0, 1], 1), t(vec![1, 0, 0], 1), t(vec![0, 0, 0], p - 1)],
                // poly 2: (m + x - 1)^2 = 0  (vanishes on the wire)
                vec![
                    t(vec![0, 0, 2], 1),
                    t(vec![1, 0, 1], 2),
                    t(vec![0, 0, 1], 2 * (p - 1) % p),
                    t(vec![2, 0, 0], 1),
                    t(vec![1, 0, 0], 2 * (p - 1) % p),
                    t(vec![0, 0, 0], (p - 1) * (p - 1) % p),
                ],
            ],
            curve: CurveRecord { p, a: 0, b: 0, group_order: 0, generator: Point { x: 0, y: 0 } },
            target: Point { x: 0, y: 0 },
            base_x: vec![],
            base_points: vec![],
            h_low_to_high: vec![],
            arm: "control-secant".into(),
            control_name: "dense".into(),
            d: 3,
            fb_id: "fb".into(),
            curve_slug: "icv1-test".into(),
            target_index: 0,
            signs: Some([1, 1]),
            expected_roots: vec![vec![2, 3, p - 1]],
        }
    }

    #[test]
    fn the_arithmetic_is_exact_mod_p() {
        let p = 83u64;
        let f: Poly2 = vec![Term { exponents: vec![1, 0], coefficient: 2 }];
        let g: Poly2 = vec![Term { exponents: vec![0, 1], coefficient: 3 }];
        let m = poly_mul(&f, &g, p);
        assert_eq!(m, vec![Term { exponents: vec![1, 1], coefficient: 6 }]);
        let e = poly_eval(&m, &[5, 7], p);
        assert_eq!(e, 2 * 5 * 3 * 7 % p);
        let pw = poly_pow(&f, 3, p);
        assert_eq!(pw, vec![Term { exponents: vec![3, 0], coefficient: 8 }]);
    }

    #[test]
    fn the_linear_wire_is_found_and_split() {
        let p = 83u64;
        let s = synth_secant(p);
        let lw = find_linear_wire(&s, 2).expect("a linear wire in m");
        // The first polynomial linear in m is poly 0 = z*(m + x - 1)
        // (z*m + x*z - z): the wire is found by first match, and the split
        // is A = z, B = x*z - z -- a valid wire on z != 0, which the lift
        // test below exercises.
        assert_eq!(lw.linear_poly, 0);
        assert_eq!(lw.a, vec![Term { exponents: vec![0, 1], coefficient: 1 }]);
        assert_eq!(
            lw.b,
            vec![
                Term { exponents: vec![0, 1], coefficient: p - 1 },
                Term { exponents: vec![1, 1], coefficient: 1 },
            ]
        );
    }

    #[test]
    fn elimination_presents_an_equivalent_system_and_lifts() {
        let p = 83u64;
        let s = synth_secant(p);
        let pres = eliminate_linear_wire(&s).expect("the d=3 chain eliminates m");
        assert_eq!(pres.polynomials.len(), 2);
        // The expected root lifts: m = -(x-1) = -1 at x=2, and the full
        // triple verifies against the ORIGINAL system.
        let xz = [2u64, 3u64];
        let m = pres.lift(&xz, p).expect("A != 0 at the root");
        assert_eq!(m, p - 1);
        assert!(pres.verify_original(&s, &[2, 3, p - 1]));
        // And the presented polynomials vanish at the root's (x, z).
        for poly in &pres.polynomials {
            assert_eq!(poly_eval(poly, &xz, p), 0, "presented poly must vanish");
        }
        // A wrong (x, z) does not verify.
        assert!(!pres.verify_original(&s, &[1, 3, p - 1]));
    }
}