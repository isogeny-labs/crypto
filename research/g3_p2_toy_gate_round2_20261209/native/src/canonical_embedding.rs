//! Canonical embedding of the Route-B trigonal output C' (Donagi-Livne §6).
//!
//! Each candidate pairing produces a genus-3 curve C' as the degree-4 cover
//! `F(t,Z) = 0` over the tower `F_{47^28}` (routeb_canonical.rs
//! `TrigonalModel.equation`, cleared to a primitive polynomial). The cover
//! does NOT homogenize to a plane quartic (recon: bidegree [48,48,48,0,48],
//! commit 1c0308430f), so the compatible-pairing discriminator needs the
//! genus-3 CANONICAL EMBEDDING of the cover:
//!
//!   1. holomorphic differentials  ω = P(t,Z)·dt / F_Z,  F_Z = ∂F/∂Z,
//!      a 3-dimensional space of numerators P (vanishing conditions at the
//!      8 finite branch points and over t=∞ / Z=∞);
//!   2. the canonical map  [ω1:ω2:ω3] = [P1:P2:P3]  (the dt/F_Z factor cancels
//!      projectively);
//!   3. elimination of (t,Z) to the image plane quartic G(X0,X1,X2)=0.
//!
//! The image plane quartic is then handed to model.rs::descend (Hilbert-90) and
//! count.rs::count_quartic_fibre; the compatible pairing is the unique one
//! whose descended quartic matches the frozen [41,2267,103469] / #Jac=90523
//! (equivalently BuiltX.g).
//!
//! Status: scaffolding. The holomorphic-differential linear system is the open
//! piece (see the module tests). All arithmetic is exact in the tower.

use crate::ff::Field;
use crate::model::Poly;
use crate::poly::{poly_eval, trim};
use crate::routeb_canonical::TrigonalModel;
use crate::tower::{El, Tower};
use std::collections::BTreeMap;

/// F_Z = ∂F/∂Z for the cleared cover equation. With equation = [c_0..c_4]
/// (coefficients of 1,Z,Z²,Z³,Z⁴, each a polynomial in t) and c_3 ≡ 0:
///   F_Z = c_1 + 2 c_2 Z + 4 c_4 Z^3.
/// Returned as a polynomial in Z whose coefficients are polynomials in t
/// (little-endian in Z: index j = coefficient of Z^j).
pub fn cover_f_z(equation: &[Vec<El>; 5], t: &Tower) -> [Vec<El>; 4] {
    let two = t.from_u64(2);
    let four = t.from_u64(4);
    let mut fz: [Vec<El>; 4] = [Vec::new(), Vec::new(), Vec::new(), Vec::new()];
    // Z^0 coefficient: c_1
    fz[0] = equation[1].clone();
    // Z^1 coefficient: 2 c_2
    fz[1] = equation[2]
        .iter()
        .map(|c| t.mul(c, &two))
        .collect::<Vec<El>>();
    trim(t, &mut fz[1]);
    // Z^2 coefficient: 3 c_3 = 0
    fz[2] = vec![t.zero()];
    // Z^3 coefficient: 4 c_4
    fz[3] = equation[4]
        .iter()
        .map(|c| t.mul(c, &four))
        .collect::<Vec<El>>();
    trim(t, &mut fz[3]);
    fz
}

/// Evaluate the F_Z polynomial (coefficients fz[j] = Z-coefficient, each a
/// polynomial in t) at a point (tv, zv): returns the F_Z value in the tower.
pub fn f_z_eval(t: &Tower, fz: &[Vec<El>; 4], tv: &El, zv: &El) -> El {
    let mut acc = t.zero();
    for j in (0..4).rev() {
        let cj = poly_eval(t, &fz[j], tv);
        acc = t.add(&t.mul(&acc, zv), &cj);
    }
    acc
}

/// A bivariate polynomial in (t, Z): map from (deg_t, deg_Z) -> coefficient.
pub type BiPoly = BTreeMap<(usize, usize), El>;

/// Multiply two bivariate polynomials.
fn bipoly_mul(t: &Tower, a: &BiPoly, b: &BiPoly) -> BiPoly {
    let mut out: BiPoly = BTreeMap::new();
    for ((ta, za), ca) in a {
        for ((tb, zb), cb) in b {
            let key = (*ta + *tb, *za + *zb);
            let entry = out.entry(key).or_insert_with(|| t.zero());
            *entry = t.add(entry, &t.mul(ca, cb));
            if t.is_zero(entry) {
                out.remove(&key);
            }
        }
    }
    out
}

/// Reduce a bivariate polynomial modulo the cover equation F(t,Z) (treating Z
/// as degree 4: Z^4 = -(c_3 Z^3 + c_2 Z^2 + c_1 Z + c_0)/c_4). This is a
/// placeholder helper for keeping numerators in a canonical Z-degree <= 3 form;
/// the leading coefficient c_4 must be invertible at the evaluation point.
#[allow(dead_code)]
fn bipoly_reduce_mod_f(t: &Tower, p: &BiPoly, equation: &[Vec<El>; 5]) -> BiPoly {
    let _ = (p, equation, t);
    BTreeMap::new()
}

/// Evaluate a bivariate polynomial at a point (tv, zv).
pub fn bipoly_eval(t: &Tower, p: &BiPoly, tv: &El, zv: &El) -> El {
    let mut acc = t.zero();
    for ((dt, dz), c) in p {
        let term = t.mul(c, &t.mul(&poly_eval(t, &t_pow_x(t, *dt), tv), &poly_eval(t, &t_pow_x(t, *dz), zv)));
        acc = t.add(&acc, &term);
    }
    acc
}

/// Helper: the monomial x^n as a polynomial in x (for bipoly_eval via poly_eval).
fn t_pow_x(t: &Tower, n: usize) -> Vec<El> {
    let mut v = vec![t.zero(); n + 1];
    v[n] = t.one();
    v
}

/// The holomorphic-differential numerators for one candidate cover. Returns
/// the space of bivariate P(t,Z) such that ω = P·dt/F_Z is holomorphic, as a
/// list of basis numerators (each a BiPoly).
///
/// Valuation analysis (T-167): with F = D'·G the cleared equation (D' =
/// equation[4] ∝ Q² = f^24), G the true monic quartic Z^4 + pZ^2 + qZ + r
/// (p = -2 S2, q = -8 S3, r = S2² - 4 S1 S3):
///   - over the 4 unramified Z=inf places above each root of f (Z ~ (t-t0)^-6,
///     v(F_Z) = 6, v(dt) = 0): each term Z^k·a_k needs v >= 6(k+1), i.e.
///     f^{6(k+1)} | a_k — built into the ansatz
///     P = f^6 b_0 + Z f^12 b_1 + Z² f^18 b_2 (the Z³ term is empty: deg
///     bound -2 from t=inf), with deg b_0 <= 34, deg b_1 <= 22, deg b_2 <= 10
///     from the t=inf valuations (v(F_Z) = -48, v(ω) = v(P) + 46 >= 0);
///   - at ramified collision points (e >= 2) the condition is automatic
///     (v(dt) = e-1 cancels v(F_Z) = 1);
///   - at UNRAMIFIED collisions — singular points of the affine curve,
///     V(G, G_Z, G_t) — the condition is P(t0, alpha) = 0, encoded as
///     gcd(Dsf(Z), F_t(t0,Z)) | P(t0,·) with Dsf the odd squarefree part of
///     gcd_Z(G(t0,·), G_Z(t0,·)).
/// Imposed at every tower root of the true discriminant numerator N.
pub fn holomorphic_numerators(
    t: &Tower,
    equation: &[Vec<El>; 5],
    trig: &TrigonalModel,
) -> Vec<BiPoly> {
    use crate::routeb_canonical::{
        odd_squarefree_part, squarefree_decomposition, trigonal_true_discriminant, RationalPoly,
    };

    // f: the mult-12 factor of Q = s2.den (deg 2).
    let q = &trig.s2.den;
    let yun = squarefree_decomposition(t, q);
    let f = &yun[11];
    assert_eq!(f.len() - 1, 2, "mult-12 factor of Q is not deg 2");
    let f2 = crate::poly::poly_mul(t, f, f);
    let f4 = crate::poly::poly_mul(t, &f2, &f2);
    let f6 = crate::poly::poly_mul(t, &f4, &f2);
    let f12 = crate::poly::poly_mul(t, &f6, &f6);
    let f18 = crate::poly::poly_mul(t, &f12, &f6);

    // True discriminant numerator N and its roots in the tower.
    let td = trigonal_true_discriminant(t, trig);
    let n = &td.num;
    let mut xpn = vec![t.zero(), t.one()];
    for _ in 0..28 {
        xpn = powmod_poly_limbs(t, &xpn, &[47], n);
    }
    let mut xm1 = xpn.clone();
    xm1[1] = t.sub(&xm1[1], &t.one());
    trim(t, &mut xm1);
    let n_low = crate::poly::poly_gcd(t, n, &xm1);
    let roots = tower_split_roots(t, &n_low);

    // Degree bounds from the t=inf analysis.
    let d0 = 34usize;
    let d1 = 22usize;
    let d2 = 10usize;
    let n0 = d0 + 1;
    let n1 = d1 + 1;
    let n2 = d2 + 1;
    let ncols = n0 + n1 + n2;

    // Condition rows over T: one block of deg(Dsf_sing) rows per tower root.
    let mut rows: Vec<Vec<El>> = Vec::new();
    let two = t.from_u64(2);
    let four = t.from_u64(4);
    let eight = t.from_u64(8);
    let rat = |rp: &RationalPoly, tv: &El| -> El {
        let n0v = crate::poly::poly_eval(t, &rp.num, tv);
        let d0v = crate::poly::poly_eval(t, &rp.den, tv);
        t.mul(&n0v, &t.inv(&d0v))
    };
    // Derivatives of the cleared equation's Z-coefficients (for F_t).
    let deriv_eq: Vec<Vec<El>> = (0..5)
        .map(|k| {
            let c = &equation[k];
            if c.len() <= 1 {
                return vec![t.zero()];
            }
            let mut out: Vec<El> = c
                .iter()
                .enumerate()
                .skip(1)
                .map(|(i, cv)| t.mul(cv, &t.from_u64(i as u64)))
                .collect();
            trim(t, &mut out);
            out
        })
        .collect();

    for tv in &roots {
        if t.is_zero(&crate::poly::poly_eval(t, q, tv)) {
            continue; // Q-root: degenerate fibre, no affine collisions.
        }
        // Fibre G(t0,.) = [r, q, p, 0, 1] and G_Z = [q, 2p, 0, 4].
        let s1v = rat(&trig.s1, tv);
        let s2v = rat(&trig.s2, tv);
        let s3v = rat(&trig.s3, tv);
        let pv = t.neg(&t.mul(&s2v, &two));
        let qv = t.neg(&t.mul(&s3v, &eight));
        let rv = t.sub(&t.mul(&s2v, &s2v), &t.mul(&t.mul(&s1v, &s3v), &four));
        let gz: Vec<El> = vec![qv.clone(), t.mul(&pv, &two), t.zero(), four.clone()];
        let g: Vec<El> = vec![rv, qv, pv, t.zero(), t.one()];
        let mut gm = g.clone();
        trim(t, &mut gm);
        let mut gzm = gz.clone();
        trim(t, &mut gzm);
        let d = crate::poly::poly_gcd(t, &gm, &gzm);
        let dsf = odd_squarefree_part(t, &d);
        let mut dsfm = dsf.clone();
        trim(t, &mut dsfm);
        let e = dsfm.len().saturating_sub(1);
        if e == 0 {
            continue; // no repeated fibre roots.
        }
        // F_t(t0, Z): the t-derivative of the cleared equation at t0.
        let ft: Vec<El> = (0..5)
            .map(|k| crate::poly::poly_eval(t, &deriv_eq[k], tv))
            .collect();
        let mut ftm = ft.clone();
        trim(t, &mut ftm);
        let dsf_sing = crate::poly::poly_gcd(t, &dsfm, &ftm);
        let mut dsm = dsf_sing.clone();
        trim(t, &mut dsm);
        let es = dsm.len().saturating_sub(1);
        if es == 0 {
            continue; // no singular repeated roots (all ramified: automatic).
        }
        // Rows: reduce each ansatz monomial at (t0, .) mod Dsf_sing.
        // Evaluate f-powers and t-powers at t0.
        let f6v = crate::poly::poly_eval(t, &f6, tv);
        let f12v = crate::poly::poly_eval(t, &f12, tv);
        let f18v = crate::poly::poly_eval(t, &f18, tv);
        let mut tv_powers: Vec<El> = Vec::with_capacity(n0 + n1 + n2);
        let mut curp = t.one();
        for _ in 0..n0 {
            tv_powers.push(curp.clone());
            curp = t.mul(&curp, tv);
        }
        let mut curp = t.one();
        for _ in 0..n1 {
            tv_powers.push(curp.clone());
            curp = t.mul(&curp, tv);
        }
        let mut curp = t.one();
        for _ in 0..n2 {
            tv_powers.push(curp.clone());
            curp = t.mul(&curp, tv);
        }
        // For each monomial, the remainder coefficients of Z^k * const mod
        // Dsf_sing: rows [ri][col] for ri < es.
        let mut block: Vec<Vec<El>> = vec![vec![t.zero(); ncols]; es];
        let mut col = 0usize;
        for k in 0..3usize {
            let (fpow, nb) = match k {
                0 => (&f6v, n0),
                1 => (&f12v, n1),
                _ => (&f18v, n2),
            };
            // Z^k mod Dsf_sing.
            let mut zk = vec![t.zero(); k];
            zk.push(t.one());
            let zkm = crate::poly::poly_mod(t, &zk, &dsfm);
            for i in 0..nb {
                let c = t.mul(fpow, &tv_powers[col]);
                for ri in 0..es {
                    let zc = zkm.get(ri).cloned().unwrap_or_else(|| t.zero());
                    block[ri][col] = t.mul(&c, &zc);
                }
                col += 1;
            }
        }
        rows.extend(block);
    }

    // The true holomorphic space has F_{47^7}-rational numerators (C' is
    // defined over F_{47^7}), so restrict the unknowns to F_{47^7}: a
    // T-valued condition r.c = 0 with F_{47^7}-coefficients c is equivalent
    // to the F_{47^7}-linear system sum_j c_j Tr_{T/F_{47^7}}(r_j s) = 0 for
    // s in an F_{47^7}-basis of T (the trace pairing is nondegenerate).
    // {1, x, x^2, x^3} is such a basis (x generates T over F_{47^7}).
    let e47_7 = 47u64.pow(7);
    let trace = |a: &El| -> El {
        let mut b = a.clone();
        let mut acc = a.clone();
        for _ in 0..3 {
            b = t.pow(&b, e47_7);
            acc = t.add(&acc, &b);
        }
        acc
    };
    let mut s_basis: Vec<El> = Vec::new();
    for k in 0..4 {
        let mut s = vec![0u64; 28];
        s[k] = 1;
        s_basis.push(s);
    }
    let mut rows_f7: Vec<Vec<El>> = Vec::new();
    for r in &rows {
        for s in &s_basis {
            let row: Vec<El> = r.iter().map(|rj| trace(&t.mul(rj, s))).collect();
            rows_f7.push(row);
        }
    }
    // Nullspace over F_{47^7} (the elimination stays in the subfield).
    let basis = nullspace_t(t, &rows_f7, ncols);
    // Assemble the BiPoly numerators.
    basis
        .into_iter()
        .map(|x| {
            let mut p: BiPoly = BTreeMap::new();
            let mut col = 0usize;
            for k in 0..3usize {
                let fpow = match k {
                    0 => f6.clone(),
                    1 => f12.clone(),
                    _ => f18.clone(),
                };
                let nb = match k {
                    0 => n0,
                    1 => n1,
                    _ => n2,
                };
                for i in 0..nb {
                    let c = &x[col];
                    if !t.is_zero(c) {
                        // monomial t^i * f^{6(k+1)} * Z^k: coefficient c.
                        let ft_pow: Vec<El> = {
                            let mut v = vec![t.zero(); i + 1];
                            v[i] = t.one();
                            v
                        };
                        let coef_poly = crate::poly::poly_mul(t, &fpow, &ft_pow);
                        let key = (0, k);
                        // accumulate into the bivariate map: t^i term.
                        for (ti, cv) in coef_poly.iter().enumerate() {
                            let cval = t.mul(cv, c);
                            if !t.is_zero(&cval) {
                                let entry = p.entry((ti, k)).or_insert_with(|| t.zero());
                                *entry = t.add(entry, &cval);
                            }
                        }
                    }
                    col += 1;
                }
            }
            // Remove zero coefficients.
            let mut out: BiPoly = BTreeMap::new();
            for (k, v) in p {
                if !t.is_zero(&v) {
                    out.insert(k, v);
                }
            }
            out
        })
        .collect()
}

/// Convert a plane quartic given in the tower (exponent triples -> coefficients)
/// into the model.rs Poly type. (model::Poly is pub, so this is an identity in
/// disguise; kept for clarity at the call site.)
pub fn to_poly(g: BTreeMap<(usize, usize, usize), El>) -> Poly {
    g
}

// ---------------------------------------------------------------- tower roots

/// Little-endian u64-limb big-integer helpers for tower exponents
/// ((47^28 - 1)/2 does not fit in u64).
fn limbs_mul_small(a: &[u64], m: u64) -> Vec<u64> {
    let mut out = Vec::with_capacity(a.len() + 1);
    let mut carry = 0u128;
    for &x in a {
        let v = (x as u128) * (m as u128) + carry;
        out.push(v as u64);
        carry = v >> 64;
    }
    if carry != 0 {
        out.push(carry as u64);
    }
    out
}

/// (47^28 - 1) / 2 as little-endian u64 limbs: the Euler-criterion exponent
/// for the quadratic-character split of F_{47^28}.
fn euler_exponent_q28() -> Vec<u64> {
    let mut q: Vec<u64> = vec![1];
    for _ in 0..28 {
        q = limbs_mul_small(&q, 47);
    }
    // q - 1 (little-endian borrow): subtract 1 from limb 0, propagating the
    // borrow while it underflows.
    let mut q1 = q.clone();
    let mut borrow = true;
    for limb in q1.iter_mut() {
        if !borrow {
            break;
        }
        let (v, b) = limb.overflowing_sub(1);
        *limb = v;
        borrow = b;
    }
    // divide by 2: shift right one bit across limbs.
    let mut half = vec![0u64; q1.len()];
    let mut carry = 0u64;
    for i in (0..q1.len()).rev() {
        half[i] = (q1[i] >> 1) | (carry << 63);
        carry = q1[i] & 1;
    }
    while half.len() > 1 && *half.last().unwrap() == 0 {
        half.pop();
    }
    half
}

/// a^exp mod m for a limb exponent exp (little-endian), m monic nonconstant;
/// left-to-right square-and-multiply on the accumulator (every bit position
/// squares the accumulator, so leading zero bits are accounted for).
fn powmod_poly_limbs(t: &Tower, a: &[El], exp: &[u64], m: &[El]) -> Vec<El> {
    let mut r = vec![t.one()];
    let mut b = crate::poly::poly_mod(t, a, m);
    for &limb in exp.iter().rev() {
        for bit in (0..64).rev() {
            r = crate::poly::poly_mod(t, &crate::poly::poly_mul(t, &r, &r), m);
            if (limb >> bit) & 1 != 0 {
                r = crate::poly::poly_mod(t, &crate::poly::poly_mul(t, &r, &b), m);
            }
        }
    }
    r
}

/// Exact polynomial division a / b (asserts zero remainder), little-endian.
fn div_poly_exact(t: &Tower, a: &[El], b: &[El]) -> Vec<El> {
    assert!(!t.is_zero(b.last().unwrap()));
    if a.len() < b.len() {
        // a is zero or too short: quotient zero (only valid if a is zero).
        assert!(a.iter().all(|c| t.is_zero(c)), "division not exact");
        return vec![t.zero()];
    }
    let mut rem = a.to_vec();
    let mut quotient = vec![t.zero(); a.len().saturating_sub(b.len() - 1)];
    let inv = t.inv(b.last().unwrap());
    while rem.len() >= b.len() && !(rem.len() == 1 && t.is_zero(&rem[0])) {
        let shift = rem.len() - b.len();
        let c = t.mul(rem.last().unwrap(), &inv);
        quotient[shift] = c.clone();
        for j in 0..b.len() {
            rem[shift + j] = t.sub(&rem[shift + j], &t.mul(&c, &b[j]));
        }
        trim(t, &mut rem);
    }
    assert!(
        rem.len() == 1 && t.is_zero(&rem[0]),
        "division is not exact"
    );
    trim(t, &mut quotient);
    quotient
}

/// Split a squarefree polynomial that splits completely over the tower into
/// linear factors and return its roots: equal-degree (Cantor-Zassenhaus)
/// splitting over F_{47^28} with deterministic `r` candidates. The gcd
/// gcd(p(Z), (Z+r)^E - 1) collects the roots Z=alpha with alpha+r a square
/// (Euler criterion); both halves are split recursively.
pub fn tower_split_roots(t: &Tower, poly: &[El]) -> Vec<El> {
    let mut p = poly.to_vec();
    trim(t, &mut p);
    split_recursive(t, &p)
}

fn split_recursive(t: &Tower, p: &[El]) -> Vec<El> {
    let mut p = p.to_vec();
    trim(t, &mut p);
    let deg = p.len().saturating_sub(1);
    if deg == 0 {
        return Vec::new();
    }
    if deg == 1 {
        // root of p[0] + p[1] Z: Z = -p[0]/p[1].
        return vec![t.mul(&t.neg(&p[0]), &t.inv(&p[1]))];
    }
    let e = euler_exponent_q28();
    for attempt in 0u32..64 {
        // Deterministic pseudo-random tower element r.
        let r: El = (0..28).map(|j| ((attempt * 31 + j * 7 + 3) % 47) as u64).collect();
        // (Z + r)^E mod p, then minus 1.
        let zpr: Vec<El> = vec![r, t.one()];
        let zp = powmod_poly_limbs(t, &zpr, &e, &p);
        let mut zp1 = zp;
        zp1[0] = t.sub(&zp1[0], &t.one());
        trim(t, &mut zp1);
        let mut g = crate::poly::poly_gcd(t, &p, &zp1);
        trim(t, &mut g);
        let gd = g.len().saturating_sub(1);
        if gd == 0 || gd == deg {
            continue; // trivial split: retry with a different r
        }
        let cof = div_poly_exact(t, &p, &g);
        let mut roots = split_recursive(t, &g);
        roots.extend(split_recursive(t, &cof));
        return roots;
    }
    panic!("tower_split_roots: no nontrivial split found in 64 attempts");
}

/// Nullspace of a homogeneous matrix over the tower (rows given as T-valued
/// linear functionals on T^ncols). Returns a basis of solution vectors.
fn nullspace_t(t: &Tower, rows: &[Vec<El>], ncols: usize) -> Vec<Vec<El>> {
    let mut a: Vec<Vec<El>> = rows.to_vec();
    for row in a.iter_mut() {
        row.resize(ncols, t.zero());
    }
    let mut pivot_cols: Vec<usize> = Vec::new();
    let mut row_ptr = 0usize;
    for col in 0..ncols {
        let mut piv: Option<usize> = None;
        for r in row_ptr..a.len() {
            if !t.is_zero(&a[r][col]) {
                piv = Some(r);
                break;
            }
        }
        let Some(p) = piv else { continue };
        a.swap(p, row_ptr);
        let inv = t.inv(&a[row_ptr][col]);
        for c in 0..ncols {
            a[row_ptr][c] = t.mul(&a[row_ptr][c], &inv);
        }
        for r in 0..a.len() {
            if r != row_ptr && !t.is_zero(&a[r][col]) {
                let factor = a[r][col].clone();
                for c in 0..ncols {
                    let v = t.sub(&a[r][c], &t.mul(&factor, &a[row_ptr][c]));
                    a[r][c] = v;
                }
            }
        }
        pivot_cols.push(col);
        row_ptr += 1;
    }
    let mut basis: Vec<Vec<El>> = Vec::new();
    for f in 0..ncols {
        if pivot_cols.contains(&f) {
            continue;
        }
        let mut x = vec![t.zero(); ncols];
        x[f] = t.one();
        for (i, &pc) in pivot_cols.iter().enumerate() {
            x[pc] = t.neg(&a[i][f]);
        }
        basis.push(x);
    }
    basis
}

#[cfg(test)]
mod tests {
    use super::*;

    /// a - b for univariate polynomials (little-endian).
    fn poly_sub_local(t: &Tower, a: &[El], b: &[El]) -> Vec<El> {
        let n = a.len().max(b.len());
        let mut out: Vec<El> = (0..n)
            .map(|i| {
                let x = a.get(i).cloned().unwrap_or_else(|| t.zero());
                let y = b.get(i).cloned().unwrap_or_else(|| t.zero());
                t.sub(&x, &y)
            })
            .collect();
        trim(t, &mut out);
        out
    }

    /// Exact division a / b (asserts zero remainder), little-endian.
    fn div_exact_local(t: &Tower, a: &[El], b: &[El]) -> Vec<El> {
        assert!(b.iter().any(|c| !t.is_zero(c)));
        if a.len() == 1 && t.is_zero(&a[0]) {
            return vec![t.zero()];
        }
        let mut rem = a.to_vec();
        let mut quotient = vec![t.zero(); a.len().saturating_sub(b.len() - 1)];
        let inv = t.inv(b.last().unwrap());
        while rem.len() >= b.len() && !(rem.len() == 1 && t.is_zero(&rem[0])) {
            let shift = rem.len() - b.len();
            let c = t.mul(rem.last().unwrap(), &inv);
            quotient[shift] = c.clone();
            for j in 0..b.len() {
                rem[shift + j] = t.sub(&rem[shift + j], &t.mul(&c, &b[j]));
            }
            trim(t, &mut rem);
        }
        assert!(
            rem.len() == 1 && t.is_zero(&rem[0]),
            "division is not exact"
        );
        trim(t, &mut quotient);
        quotient
    }

    /// Branch-structure recon (T-167, part 2) for candidate 5: the clearing
    /// quadratic f (Q = f^12), the F_47-rational roots of the true
    /// discriminant numerator N, and the fibre structure over each (repeated
    /// roots of G(t0,.), cubic-fibre roots). Pins down which N-roots are
    /// genuine ramification vs analytic collisions, for the numerator-space
    /// valuation conditions.
    #[test]
    #[ignore]
    fn cprime_branch_structure_recon() {
        use crate::pairing_dictionary::build_context_with;
        use crate::routeb_canonical::{
            canonical_construct, odd_squarefree_part, pairings6, rulings_construct,
            squarefree_decomposition, trigonal_construct, trigonal_true_discriminant,
            RationalPoly,
        };
        let ctx = build_context_with(&[0usize, 1, 2, 4]);
        let t = &ctx.t;
        let index = 5usize;
        let pairing = pairings6()[index];
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let rulings = rulings_construct(t, &model, &ctx.points);
        let trig = trigonal_construct(t, &ctx.b, &model, &rulings[0]);
        println!("candidate {index}: {pairing:?}");

        // f: Q = f^12 with Q = S2.den: the mult-12 Yun factor of Q.
        let q = &trig.s2.den;
        let yun_q = squarefree_decomposition(t, q);
        let f = &yun_q[11]; // mult-12 factor
        println!("f = mult-12 factor of Q: deg {} (expect 2)", f.len() - 1);
        // Verify Q == f^12 up to scalar.
        let mut f12 = vec![t.one()];
        for _ in 0..12 {
            f12 = crate::poly::poly_mul(t, &f12, f);
        }
        let fl = f12.last().unwrap();
        let ql = q.last().unwrap();
        let same = f12.len() == q.len()
            && (0..f12.len())
                .all(|i| t.mul(&f12[i], ql) == t.mul(&q[i], fl));
        println!("Q == f^12 (up to scalar): {same}");

        let td = trigonal_true_discriminant(t, &trig);
        let n = &td.num;
        println!("deg N = {}, deg D = {}", n.len() - 1, td.den.len() - 1);

        // F_47-rational roots of N: evaluate N at 0..46 in the tower.
        let mut roots_f47: Vec<u64> = Vec::new();
        for n0 in 0..47u64 {
            let tv = t.from_u64(n0);
            if t.is_zero(&crate::poly::poly_eval(t, n, &tv)) {
                roots_f47.push(n0);
            }
        }
        println!("F_47-rational roots of N: {roots_f47:?}");

        // Roots of N lying in the tower F_47^28: gcd(N, t^{47^28} - t), then
        // equal-degree splitting over the tower into the explicit roots.
        let xpn = frob_iterated(t, n, 28);
        let mut xm1 = xpn.clone();
        xm1[1] = t.sub(&xm1[1], &t.one());
        crate::poly::trim(t, &mut xm1);
        let n_low = crate::poly::poly_gcd(t, n, &xm1);
        println!(
            "N factors with roots in the tower: gcd(N, t^(47^28)-t) deg {} (of N deg {})",
            n_low.len() - 1,
            n.len() - 1
        );

        // The true quartic G = equation / D', where D' = equation[4]: the
        // cleared equation is G scaled by the clearing denominator (G is
        // monic, so equation[4] IS D'). Record whether D' is proportional
        // to Q^2 = f^24 for the notes.
        let dprime = &trig.equation[4];
        println!("deg D' (= equation[4]) = {}", dprime.len() - 1);
        let q2 = crate::poly::poly_mul(t, q, q);
        let dprop = dprime.len() == q2.len()
            && (0..dprime.len())
                .all(|i| t.mul(&dprime[i], q2.last().unwrap()) == t.mul(&q2[i], dprime.last().unwrap()));
        println!("D' proportional to Q^2: {dprop}");

        let nlow_roots = tower_split_roots(t, &n_low);
        println!("tower roots of N extracted: {}", nlow_roots.len());
        let mut total_conditions = 0usize;
        let two = t.from_u64(2);
        let four = t.from_u64(4);
        let eight = t.from_u64(8);
        for (ri, tv) in nlow_roots.iter().enumerate() {
            // Sanity: N(t0) = 0.
            assert!(
                t.is_zero(&crate::poly::poly_eval(t, n, tv)),
                "split root {} is not an N-root",
                ri
            );
            let is_f_root = t.is_zero(&crate::poly::poly_eval(t, f, tv));
            let q0 = crate::poly::poly_eval(t, q, tv);
            if t.is_zero(&q0) {
                println!(
                    "t0[{ri:2}]: f-root={is_f_root}, Q-root: degenerate fibre (Z=inf places only)"
                );
                continue;
            }
            // True quartic fibre G(t0,.): G = Z^4 + p Z^2 + q Z + r with
            // p = -2 S2, q = -8 S3, r = S2^2 - 4 S1 S3, evaluated from the
            // rational S_i (regular at t0 since Q(t0) != 0).
            let rat = |rp: &RationalPoly| -> El {
                let n0 = crate::poly::poly_eval(t, &rp.num, tv);
                let d0 = crate::poly::poly_eval(t, &rp.den, tv);
                t.mul(&n0, &t.inv(&d0))
            };
            let s1v = rat(&trig.s1);
            let s2v = rat(&trig.s2);
            let s3v = rat(&trig.s3);
            let pv = t.neg(&t.mul(&s2v, &two));
            let qv = t.neg(&t.mul(&s3v, &eight));
            let rv = t.sub(&t.mul(&s2v, &s2v), &t.mul(&t.mul(&s1v, &s3v), &four));
            // G_Z = q + 2p Z + 4 Z^3 (zero Z^3 coefficient in G).
            let gz: Vec<El> = vec![qv.clone(), t.mul(&pv, &two), t.zero(), four.clone()];
            let g: Vec<El> = vec![rv, qv, pv, t.zero(), t.one()];
            let mut gm = g.clone();
            crate::poly::trim(t, &mut gm);
            let mut gzm = gz.clone();
            crate::poly::trim(t, &mut gzm);
            let d = crate::poly::poly_gcd(t, &gm, &gzm);
            let mut dm = d.clone();
            crate::poly::trim(t, &mut dm);
            let odd = odd_squarefree_part(t, &dm);
            let mut oddm = odd.clone();
            crate::poly::trim(t, &mut oddm);
            let odd_deg = oddm.len().saturating_sub(1);
            total_conditions += odd_deg;
            println!(
                "t0[{ri:2}]: f-root={is_f_root}, fibre deg {}, gcd(G,G_Z) deg {}, distinct repeated roots {} (Dsf conditions {})",
                gm.len() - 1,
                dm.len() - 1,
                odd_deg,
                odd_deg
            );
        }
        println!("total Dsf divisibility conditions over the tower roots: {total_conditions}");
    }

    /// Self-test of the tower root splitter on a known-split polynomial:
    /// a Frobenius orbit product, split into its linear factors.
    #[test]
    #[ignore]
    fn tower_split_roots_selftest() {
        let t = &Tower::new();
        // Find an alpha whose 4-term Frobenius orbit is distinct (so the
        // product is squarefree); perturb deterministically if needed.
        let mut alpha: El = (0..28).map(|j| ((j * 13 + 5) % 47) as u64).collect();
        let mut orbit: Vec<El> = Vec::new();
        let mut a = alpha.clone();
        for _ in 0..4 {
            orbit.push(a.clone());
            a = t.pow(&a, 47);
        }
        let distinct = {
            let mut sorted = orbit.clone();
            sorted.sort();
            sorted.windows(2).all(|w| w[0] != w[1])
        };
        if !distinct {
            alpha = (0..28).map(|j| ((j * 17 + 9) % 47) as u64).collect();
            orbit.clear();
            let mut a = alpha.clone();
            for _ in 0..4 {
                orbit.push(a.clone());
                a = t.pow(&a, 47);
            }
        }
        let mut p: Vec<El> = vec![t.one()];
        for a in &orbit {
            p = crate::poly::poly_mul(t, &p, &[t.neg(a), t.one()]);
        }
        // Verify E = (47^28-1)/2 by a second construction (2E+1 = 47^28).
        let e = euler_exponent_q28();
        let mut q: Vec<u64> = vec![1];
        for _ in 0..28 {
            q = limbs_mul_small(&q, 47);
        }
        let mut sh: Vec<u64> = vec![0; e.len() + 1];
        let mut c2 = 0u64;
        for i in 0..e.len() {
            let v = (e[i] << 1) | c2;
            sh[i] = v;
            c2 = e[i] >> 63;
        }
        sh[e.len()] = c2;
        let mut q2e1 = sh.clone();
        let mut b1 = 1u64;
        for limb in q2e1.iter_mut() {
            let (v, ov) = limb.overflowing_add(b1);
            *limb = v;
            b1 = if ov { 1 } else { 0 };
            if b1 == 0 {
                break;
            }
        }
        let trim_z = |v: &Vec<u64>| -> Vec<u64> {
            let mut w = v.clone();
            while w.len() > 1 && *w.last().unwrap() == 0 {
                w.pop();
            }
            w
        };
        assert!(
            trim_z(&q2e1) == trim_z(&q),
            "euler_exponent_q28: 2E+1 != 47^28"
        );

        // powmod check with a non-palindromic small exponent (6 = 0b110):
        // catches leading-zero-bit accounting bugs that 5 = 0b101 hides.
        let r: El = (0..28).map(|j| ((0u32 * 31 + j * 7 + 3) % 47) as u64).collect();
        let zpr: Vec<El> = vec![r.clone(), t.one()];
        let zp6 = powmod_poly_limbs(t, &zpr, &[6u64], &p);
        let mut direct: Vec<El> = vec![t.one()];
        for _ in 0..6 {
            direct = crate::poly::poly_mul(t, &direct, &zpr);
        }
        let direct_mod = crate::poly::poly_mod(t, &direct, &p);
        assert_eq!(zp6, direct_mod, "(Z+r)^6 powmod != direct");

        // Euler criterion: (alpha+r)^E must be +-1 at every root.
        let zp = powmod_poly_limbs(t, &zpr, &e, &p);
        let one = t.one();
        let minus_one = t.neg(&one);
        for a in &orbit {
            let v = crate::poly::poly_eval(t, &zp, a);
            assert!(
                v == one || v == minus_one,
                "(alpha+r)^E not +-1 at a root"
            );
        }

        let roots = tower_split_roots(t, &p);
        assert_eq!(roots.len(), 4, "splitter found {} roots", roots.len());
        for r in &roots {
            assert!(
                t.is_zero(&crate::poly::poly_eval(t, &p, r)),
                "root fails p(root) = 0"
            );
        }
        // The orbit elements are the roots (as a set, up to order).
        let mut sorted_orbit = orbit.clone();
        sorted_orbit.sort();
        let mut sorted_roots = roots.clone();
        sorted_roots.sort();
        assert_eq!(sorted_orbit, sorted_roots, "roots != Frobenius orbit");
        println!("tower_split_roots_selftest: PASS");
    }

    /// Numerators recon (T-167): the dimension of the holomorphic-numerator
    /// space imposed at the tower-root singular collisions for candidate 5,
    /// plus the F_47^7-rationality profile of the returned basis.
    #[test]
    #[ignore]
    fn cprime_numerators_recon() {
        use crate::pairing_dictionary::build_context_with;
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, trigonal_construct,
        };
        let ctx = build_context_with(&[0usize, 1, 2, 4]);
        let t = &ctx.t;
        let index = 5usize;
        let pairing = pairings6()[index];
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let rulings = rulings_construct(t, &model, &ctx.points);
        let trig = trigonal_construct(t, &ctx.b, &model, &rulings[0]);
        let numerators = holomorphic_numerators(t, &trig.equation, &trig);
        println!(
            "candidate {index}: holomorphic numerators returned: {}",
            numerators.len()
        );
        for (i, p) in numerators.iter().enumerate() {
            let max_t = p.keys().map(|k| k.0).max().unwrap_or(0);
            let max_z = p.keys().map(|k| k.1).max().unwrap_or(0);
            println!("  P[{i}]: deg_t {max_t}, deg_Z {max_z}, terms {}", p.len());
            // F_{47^7}-rationality of the coefficients: a^{47^7} == a.
            let mut f7_rational = true;
            for c in p.values() {
                let mut x = c.clone();
                for _ in 0..7 {
                    x = t.pow(&x, 47);
                }
                if x != *c {
                    f7_rational = false;
                    break;
                }
            }
            println!("  P[{i}] coefficients in F_47^7: {f7_rational}");
        }
    }

    fn derivative_local(t: &Tower, a: &[El]) -> Vec<El> {
        if a.len() <= 1 {
            return vec![t.zero()];
        }
        let mut out: Vec<El> = a
            .iter()
            .enumerate()
            .skip(1)
            .map(|(i, c)| t.mul(c, &t.from_u64(i as u64)))
            .collect();
        trim(t, &mut out);
        out
    }

    /// Polynomial power mod m over the tower (m monic), little-endian.
    fn powmod_poly_local(t: &Tower, a: &[El], e: u64, m: &[El]) -> Vec<El> {
        let mut r = vec![t.one()];
        let mut b = crate::poly::poly_mod(t, a, m);
        let mut e = e;
        while e > 0 {
            if e & 1 == 1 {
                r = crate::poly::poly_mod(t, &crate::poly::poly_mul(t, &r, &b), m);
            }
            b = crate::poly::poly_mod(t, &crate::poly::poly_mul(t, &b, &b), m);
            e >>= 1;
        }
        r
    }

    /// x^(47^k) mod poly, by k nested 47th-power steps.
    fn frob_iterated(t: &Tower, poly: &[El], k: usize) -> Vec<El> {
        let mut x = vec![t.zero(), t.one()];
        for _ in 0..k {
            x = powmod_poly_local(t, &x, 47, poly);
        }
        x
    }

    /// Local-structure recon for the C' count (T-167): for one candidate
    /// pairing under the corrected alpha [0,1,2,4], pin down the clearing
    /// polynomial Q, the true branch locus, and the fibre structure over the
    /// Q-roots, so the holomorphic-differential valuation conditions can be
    /// designed. Everything is reported, nothing asserted beyond the profile.
    #[test]
    #[ignore]
    fn cprime_local_structure_recon() {
        use crate::pairing_dictionary::build_context_with;
        use crate::poly::poly_gcd;
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, squarefree_decomposition,
            trigonal_construct, trigonal_true_discriminant,
        };
        let ctx = build_context_with(&[0usize, 1, 2, 4]);
        let t = &ctx.t;
        let index = 5usize;
        let pairing = pairings6()[index];
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let rulings = rulings_construct(t, &model, &ctx.points);
        let trig = trigonal_construct(t, &ctx.b, &model, &rulings[0]);
        println!("candidate {index}: {pairing:?}");

        // 1. Clearing structure: c_4 = equation[4] should be Q^2.
        let c4 = &trig.equation[4];
        let yun_c4 = squarefree_decomposition(t, c4);
        let c4_muls: Vec<usize> = yun_c4.iter().map(|a| a.len() - 1).collect();
        println!("c_4 = eq[4]: deg {} (t), Yun mult-degrees {c4_muls:?}", c4.len() - 1);

        // 2. Q from the S_i denominators.
        for (name, s) in [("S1", &trig.s1), ("S2", &trig.s2), ("S3", &trig.s3)] {
            println!(
                "{name}: num deg {}, den deg {}",
                s.num.len() - 1,
                s.den.len() - 1
            );
        }
        let q = &trig.s2.den;
        let yun_q = squarefree_decomposition(t, q);
        let q_muls: Vec<usize> = yun_q.iter().map(|a| a.len() - 1).collect();
        println!("Q = S2.den: deg {}, Yun mult-degrees {q_muls:?}", q.len() - 1);
        // gcd(Q, n_i): the part of Q cancelled by the numerators.
        for (name, s) in [("S1", &trig.s1), ("S2", &trig.s2), ("S3", &trig.s3)] {
            let g = poly_gcd(t, q, &s.num);
            println!("  gcd(Q, {name}.num): deg {}", g.len() - 1);
        }
        // r = S2^2 - 4 S1 S3: numerator/denominator structure (unreduced).
        let s2sq = crate::poly::poly_mul(t, &trig.s2.num, &trig.s2.num);
        let four = t.from_u64(4);
        let s1s3 = crate::poly::poly_mul(
            t,
            &crate::poly::poly_mul(t, &trig.s1.num, &trig.s3.num),
            &[four],
        );
        let r_num = {
            let d2 = crate::poly::poly_mul(t, &trig.s2.den, &trig.s2.den);
            let d13 = crate::poly::poly_mul(t, &trig.s1.den, &trig.s3.den);
            // s2sq/d2 - 4 s1 s3/d13: common denominator d2*d13 (no reduction yet).
            let a = crate::poly::poly_mul(t, &s2sq, &d13);
            let b = crate::poly::poly_mul(t, &s1s3, &d2);
            poly_sub_local(t, &a, &b)
        };
        let g_r = poly_gcd(t, q, &r_num);
        println!(
            "r = S2^2-4S1S3 (unreduced): num deg {}, gcd(Q, r.num) deg {}",
            r_num.len() - 1,
            g_r.len() - 1
        );

        // 3. True discriminant: N/D, gcds with Q and D, Yun structures.
        let td = trigonal_true_discriminant(t, &trig);
        let n = &td.num;
        let d = &td.den;
        println!("true disc: deg N {}, deg D {}", n.len() - 1, d.len() - 1);
        let gnq = poly_gcd(t, n, q);
        let gnd = poly_gcd(t, n, d);
        println!(
            "  gcd(N, Q) deg {}, gcd(N, D) deg {}",
            gnq.len() - 1,
            gnd.len() - 1
        );
        let yun_n = squarefree_decomposition(t, n);
        let yun_nd: Vec<usize> = yun_n.iter().map(|a| a.len() - 1).collect();
        println!("  Yun(N) mult-degrees {yun_nd:?}");
        // Reduced candidate: strip gcd(N, D) first, then Q-artifacts.
        let nred = {
            let g = poly_gcd(t, n, d);
            div_exact_local(t, n, &g)
        };
        let yun_nr = squarefree_decomposition(t, &nred);
        let yun_nrd: Vec<usize> = yun_nr.iter().map(|a| a.len() - 1).collect();
        println!("  Yun(N/gcd(N,D)) mult-degrees {yun_nrd:?}");
        // mult<=3 part of N/gcd(N,D): candidate genuine branch locus.
        let mut bl = vec![t.one()];
        for a in yun_nr.iter().take(3) {
            bl = crate::poly::poly_mul(t, &bl, a);
        }
        println!("  mult<=3 part of N/gcd(N,D): deg {}", bl.len() - 1);
        // gcd of the genuine candidate with Q (should be small if disjoint).
        let gbl = poly_gcd(t, &bl, q);
        println!("  gcd(mult<=3 part, Q) deg {}", gbl.len() - 1);

        // 4. Infinity: fibre G(0,Z) from the leading t-coefficients.
        let leads: Vec<El> = (0..5)
            .map(|k| trig.equation[k].last().cloned().unwrap_or_else(|| t.zero()))
            .collect();
        let mut gz: Vec<El> = vec![t.zero(); 5];
        for k in 0..5 {
            gz[k] = leads[k].clone();
        }
        trim(t, &mut gz);
        let gz_odd = crate::routeb_canonical::odd_squarefree_part(t, &gz);
        println!(
            "fibre at t=inf: leading-form deg {}, odd-part deg {}",
            gz.len() - 1,
            gz_odd.len() - 1
        );
    }

    #[test]
    fn f_z_matches_partial_derivative() {
        // F_Z = c_1 + 2 c_2 Z + 4 c_4 Z^3 (c_3 == 0). Sanity-check the slot
        // layout on a tiny synthetic equation over a fresh tower.
        let t = Tower::new();
        let one = t.one();
        let two = t.from_u64(2);
        let three = t.from_u64(3);
        // equation: c_0 = 1, c_1 = 2, c_2 = 3, c_3 = 0, c_4 = 1 (constant polys).
        let equation: [Vec<El>; 5] = [
            vec![one.clone()],
            vec![two.clone()],
            vec![three.clone()],
            vec![t.zero()],
            vec![one.clone()],
        ];
        let fz = cover_f_z(&equation, &t);
        // fz[0] = c_1 = 2, fz[1] = 2 c_2 = 6, fz[2] = 0, fz[3] = 4 c_4 = 4.
        assert_eq!(poly_eval(&t, &fz[0], &one), two);
        assert_eq!(poly_eval(&t, &fz[1], &one), t.mul(&two, &three));
        assert!(t.is_zero(&poly_eval(&t, &fz[2], &one)));
        assert_eq!(poly_eval(&t, &fz[3], &one), t.mul(&t.from_u64(4), &one));
    }

    #[test]
    fn bipoly_eval_matches_monomial_expansion() {
        // P(t,Z) = 2*t*Z^2 + 3 evaluated at (t,z) = (2,3) is 2*2*9 + 3 = 39.
        // Exercises t_pow_x (the monomial builder) through bipoly_eval.
        let t = Tower::new();
        let mut p: BiPoly = BTreeMap::new();
        p.insert((1, 2), t.from_u64(2));
        p.insert((0, 0), t.from_u64(3));
        let tv = t.from_u64(2);
        let zv = t.from_u64(3);
        let got = bipoly_eval(&t, &p, &tv, &zv);
        let want = t.add(&t.mul(&t.from_u64(2), &t.mul(&tv, &t.mul(&zv, &zv))), &t.from_u64(3));
        assert_eq!(got, want);
        // Monomial x^n builder: poly_eval(t_pow_x(n), x0) == x0^n.
        let x0 = t.from_u64(5);
        for n in 0..6usize {
            assert_eq!(poly_eval(&t, &t_pow_x(&t, n), &x0), t.pow(&x0, n as u64));
        }
    }
}
