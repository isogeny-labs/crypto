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
use crate::model::{Mat3, Poly};
use crate::poly::{poly_eval, trim};
use crate::routeb_canonical::{RationalPoly, TrigonalModel};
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

/// Coefficient-wise Frobenius (47th power) of a bivariate polynomial over the
/// tower: sigma sends each tower coefficient c to c^47 and fixes the variables
/// (t, Z). This is the semilinear Frobenius acting on the numerator space.
fn sigma_bipoly(t: &Tower, p: &BiPoly) -> BiPoly {
    p.iter().map(|(m, c)| (*m, t.pow(c, 47))).collect()
}

/// Express `target` in the k-span of `basis` (each a BiPoly over the tower).
/// Returns the coefficient vector c (length = basis.len()) with
/// target = sum_j c_j * basis_j, or None when the system is inconsistent
/// (target not in the span). Gauss-Jordan over the tower on the monomial
/// coefficients; free variables are set to zero for the particular solution.
fn express_in_span(t: &Tower, basis: &[BiPoly], target: &BiPoly) -> Option<Vec<El>> {
    let ncols = basis.len();
    // Every monomial appearing in the basis or the target gives one equation.
    let mut mono_set: std::collections::BTreeSet<(usize, usize)> =
        std::collections::BTreeSet::new();
    for b in basis {
        for &m in b.keys() {
            mono_set.insert(m);
        }
    }
    for &m in target.keys() {
        mono_set.insert(m);
    }
    let monos: Vec<(usize, usize)> = mono_set.into_iter().collect();
    // Augmented system: row per monomial, columns = [basis coeffs | target].
    let mut a: Vec<Vec<El>> = monos
        .iter()
        .map(|&m| {
            let mut row: Vec<El> = Vec::with_capacity(ncols + 1);
            for b in basis {
                row.push(b.get(&m).cloned().unwrap_or_else(|| t.zero()));
            }
            row.push(target.get(&m).cloned().unwrap_or_else(|| t.zero()));
            row
        })
        .collect();
    // Gauss-Jordan on the coefficient columns 0..ncols.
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
        for c in 0..=ncols {
            a[row_ptr][c] = t.mul(&a[row_ptr][c], &inv);
        }
        for r in 0..a.len() {
            if r != row_ptr && !t.is_zero(&a[r][col]) {
                let factor = a[r][col].clone();
                for c in 0..=ncols {
                    a[r][c] = t.sub(&a[r][c], &t.mul(&factor, &a[row_ptr][c]));
                }
            }
        }
        pivot_cols.push(col);
        row_ptr += 1;
    }
    // Consistency: a zero coefficient row with nonzero target is a contradiction.
    for r in row_ptr..a.len() {
        let mut all_zero = true;
        for c in 0..ncols {
            if !t.is_zero(&a[r][c]) {
                all_zero = false;
                break;
            }
        }
        if all_zero && !t.is_zero(&a[r][ncols]) {
            return None;
        }
    }
    // Particular solution: pivot variable = its row's target, free vars = 0.
    let mut x = vec![t.zero(); ncols];
    for (i, &pc) in pivot_cols.iter().enumerate() {
        x[pc] = a[i][ncols].clone();
    }
    Some(x)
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

/// Stage-1 M over k = F_47^7: M = gcd(true-discriminant numerator,
/// Res_Z(G, G_t)) — the t-coordinates of the singular affine collision
/// points. The distinct-degree profile is computed separately by
/// `ddf_profile`: `holomorphic_numerators` runs it on rad(M) (where the
/// deg = j invariant holds), the g_2 / squarefree diagnostics on M itself.
fn stage1_m(
    t: &Tower,
    equation: &[Vec<El>; 5],
    trig: &TrigonalModel,
) -> Vec<El> {
    use crate::routeb_canonical::trigonal_true_discriminant;
    // True discriminant numerator N and its roots in the tower.
    // M(t) = gcd(N, Res_Z(G, G_t)): the t-coordinates of the singular affine
    // collision points V(G, G_Z, G_t). With F = D'·G, D' = equation[4]:
    // G = F/D', G_t = (F_t D' - F D'_t)/D'^2, so Res_Z(G, G_t) is
    // proportional to Res_Z(F D', F_t D' - F D'_t) up to D'^16, whose roots
    // (the Q-roots) carry no affine collisions.
    let dprime = &equation[4];
    let deriv_of = |c: &Vec<El>| -> Vec<El> {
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
    };
    let deriv: Vec<Vec<El>> = equation.iter().map(|c| deriv_of(c)).collect();
    let dprime_t = deriv_of(dprime);
    let fd: Vec<Vec<El>> = equation
        .iter()
        .map(|c| crate::poly::poly_mul(t, c, dprime))
        .collect();
    let hd: Vec<Vec<El>> = (0..5)
        .map(|k| {
            let a = crate::poly::poly_mul(t, &deriv[k], dprime);
            let b = crate::poly::poly_mul(t, &equation[k], &dprime_t);
            poly_sub(t, &a, &b)
        })
        .collect();
    let res_num = {
        let t0 = std::time::Instant::now();
        let r = crate::routeb::upoly_resultant(t, &fd, &hd);
        eprintln!("timing: resultant {:.1}s", t0.elapsed().as_secs_f64());
        r
    };
    let td = trigonal_true_discriminant(t, &trig);
    let mut m = crate::poly::poly_gcd(t, &td.num, &res_num);
    trim(t, &mut m);
    eprintln!("timing: M deg {}", m.len() - 1);

    m
}

/// Classical distinct-degree factor profile of a k-polynomial over
/// k = F_47^7: g_j = gcd(remaining, y^{q^j} - y), j = 1, 2, ..., every
/// nontrivial g_j pushed as (j, g_j). The Frobenius is x -> x^{47^7}. The
/// carried zpow is Z^{(47^7)^{j-1}} mod the previous `remaining`; when a
/// factor is removed, Z^{(47^7)^{j-1}} mod the new `remaining` is just the
/// carried zpow reduced mod the new `remaining` (remaining_old = gm *
/// remaining_new), so no from-scratch recomputation is needed — one
/// poly_mod plus one 47^7-power step per iteration.
///
/// INVARIANT: on SQUAREFREE input every pushed g_j is a product of distinct
/// k-irreducibles of degree exactly j (at step j, `remaining` holds no
/// factor of degree < j, so a factor whose degree divides j has degree j).
/// On non-squarefree input a multiplicity-e copy of a degree-d factor is
/// re-pushed at every multiple of d (steps d, 2d, 3d, ...), so pushed
/// factors can have degree != j: cprime_m_squarefree_diagnostic found
/// candidate 5's M = a_2^2 * a_4^4 (no simple factors), rad(M) deg 54 vs
/// deg M 132, and 8/13 raw pushes violating deg = j. Callers that need the
/// invariant must pass a squarefree polynomial (rad(M) = M / gcd(M, M')).
fn ddf_profile(t: &Tower, m: &[El]) -> Vec<(usize, Vec<El>)> {
    let e47_7 = 47u64.pow(7);
    let mut remaining = m.to_vec();
    let mut factors: Vec<(usize, Vec<El>)> = Vec::new();
    let mut zpow: Vec<El> = Vec::new();
    let mut j = 1usize;
    let dd_t0 = std::time::Instant::now();
    let mut last_report = 0u64;
    while {
        let mut r = remaining.clone();
        trim(t, &mut r);
        r.len() > 1
    } && j <= 64
    {
        let z: Vec<El> = if zpow.is_empty() {
            vec![t.zero(), t.one()]
        } else {
            crate::poly::poly_mod(t, &zpow, &remaining)
        };
        zpow = powmod_poly_limbs(t, &z, &[e47_7], &remaining);
        let mut zm = zpow.clone();
        // A linear `remaining` makes zpow constant; guard the index so the
        // loop degrades to a clean gcd instead of panicking (unreachable on
        // squarefree input, where linear factors are removed at step 1).
        if zm.len() < 2 {
            zm.resize(2, t.zero());
        }
        zm[1] = t.sub(&zm[1], &t.one());
        trim(t, &mut zm);
        let g = crate::poly::poly_gcd(t, &remaining, &zm);
        let mut gm = g;
        trim(t, &mut gm);
        if gm.len() > 1 {
            factors.push((j, gm.clone()));
            remaining = div_poly_exact(t, &remaining, &gm);
        }
        let el = dd_t0.elapsed().as_secs();
        if el - last_report >= 60 {
            last_report = el;
            eprintln!("timing: distinct-degree j={j} elapsed {el}s");
        }
        j += 1;
    }
    eprintln!(
        "timing: distinct-degree done, {} factors, {:.1}s",
        factors.len(),
        dd_t0.elapsed().as_secs_f64()
    );
    factors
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
///     V(G, G_Z, G_t) — the condition is P(t0, alpha) = 0.
/// Imposed at every singular collision point: their t-coordinates are the
/// roots of M(t) = gcd(N, Res_Z(G, G_t)) as a set, so the conditions are
/// imposed per k-irreducible factor of rad(M) = M / gcd(M, M') (DDF requires
/// squarefree input: multiplicity copies re-push at multiples of their
/// degree and break the deg = j invariant — candidate 5's M = a_2^2 * a_4^4),
/// factored over k = F_47^7 by distinct-degree; for each factor g_j the root t0 is taken as the class of
/// y in E_j = k[y]/(g_j) and D_sing(t0,.) = gcd(G(t0,.), G_Z(t0,.),
/// G_t(t0,.)) over E_j[Z] — the full multiplicity-aware modulus (H4,
/// T-167; use_h = true since the 2026-12-17 family-wide diagnostic
/// verdict: the odd-squarefree part h_odd drops one Z-derivative
/// condition per collision root of Z-multiplicity > 1, and every
/// candidate carries exactly 3 triple-root fibers, 63 + 3 = 66 rows at
/// rank 66 = the dim-3 checkpoint) — must divide P(t0,.), the remainder
/// expanded over the k-basis of E_j. Conditions at one root per
/// Frobenius orbit equal the conditions at the whole orbit for k-coefficient
/// P, so no explicit double roots are needed.
pub fn holomorphic_numerators(
    t: &Tower,
    equation: &[Vec<El>; 5],
    trig: &TrigonalModel,
) -> Vec<BiPoly> {
    use crate::routeb_canonical::squarefree_decomposition;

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

    let m = stage1_m(t, equation, trig);
    // The DDF deg = j invariant requires squarefree input (see ddf_profile):
    // a multiplicity-e copy of a degree-d factor is re-pushed at every
    // multiple of d, so raw-M pushes violate deg = j (candidate 5: M =
    // a_2^2 * a_4^4, rad(M) deg 54 vs deg M 132, 8/13 raw pushes violating
    // deg = j — cprime_m_squarefree_diagnostic). The singular collision
    // locus is V(M) as a set, so conditions are imposed per k-irreducible
    // factor of rad(M) = M / gcd(M, M').
    let rad = if m.len() > 1 {
        let deriv_m = poly_derivative(t, &m);
        let g = crate::poly::poly_gcd(t, &m, &deriv_m);
        let mut gm = g;
        trim(t, &mut gm);
        if gm.len() >= m.len() {
            // degenerate M' = 0 (M a 47th power): no radical available; DDF
            // on M pushes at multiples of 47 (j <= 64 cap) and stops cleanly.
            eprintln!("holomorphic_numerators: M' = 0; DDF on M as-is");
            m
        } else {
            div_poly_exact(t, &m, &gm)
        }
    } else {
        m
    };
    eprintln!("timing: rad(M) deg {}", rad.len() - 1);
    let factors = ddf_profile(t, &rad);

    // Degree bounds from the t=inf analysis.
    let d0 = 34usize;
    let d1 = 22usize;
    let d2 = 10usize;
    let n0 = d0 + 1;
    let n1 = d1 + 1;
    let n2 = d2 + 1;
    let ncols = n0 + n1 + n2;

    // Conditions per distinct-degree factor of rad(M) over k = F_47^7: the
    // root t0 is the class of y in E_j = k[y]/(g_j); the conditions are the
    // singular-collision divisibilities Dsf_sing(t0,.) | P(t0,.), k-linear.
    // A pushed g_j is generally a product ring (reducible g_j), where
    // zero divisors break the E_j helpers. Split g_j into its k-irreducible
    // components first (each of degree exactly j, by the DDF invariant on
    // the squarefree radical — cprime_m_squarefree_diagnostic) and evaluate
    // the conditions per component over the FIELD ring k[y]/(component):
    // zero-divisor failures cannot occur there, so any residual Err is a
    // genuine pole or obstruction at that component's t-coordinate, which is
    // skipped and reported.
    let mut rows: Vec<Vec<El>> = Vec::new();
    let mut failures: Vec<(usize, usize, Vec<(usize, &'static str)>)> = Vec::new();
    let cond_t0 = std::time::Instant::now();
    for (fi, &(j, ref gj)) in factors.iter().enumerate() {
        let f_t0 = std::time::Instant::now();
        let comps = match equal_degree_split(t, gj, j) {
            Ok(c) => c,
            Err(msg) => {
                eprintln!(
                    "timing: factor {fi} (deg {}, j = {j}) equal_degree_split failed: {msg}",
                    gj.len() - 1
                );
                // Sentinel component index usize::MAX: the failure is for the
                // whole pushed factor, not a single component.
                failures.push((fi, j, vec![(usize::MAX, msg)]));
                continue;
            }
        };
        let mut fail_sites: Vec<(usize, &'static str)> = Vec::new();
        for (ci, comp) in comps.iter().enumerate() {
            match factor_conditions_inner(
                t,
                comp,
                equation,
                trig,
                &f6,
                &f12,
                &f18,
                n0,
                n1,
                n2,
                // H4 (2026-12-17, cprime_multiplicity_diag): the
                // multiplicity-correct modulus. The squarefree h_odd
                // discards one Z-derivative condition per collision root
                // of Z-multiplicity > 1; every candidate carries exactly
                // 3 triple-root fibers (3 deg-1 components with e_odd 1
                // vs e_h 2), so h_odd yields 63 rows (rank 63, nullity 6)
                // while the full h = gcd(gcd(G, G_Z), G_t) yields 66
                // rows at rank 66 - the dim-3 checkpoint. Family-wide
                // verdict, frozen rule 2026-12-17 15:10Z.
                true,
            ) {
                Ok((rs, _profile)) => rows.extend(rs),
                Err(site) => {
                    if std::env::var_os("EJ_DIAG").is_some() {
                        eprintln!(
                            "factor_conditions: factor {fi} (deg {}, j = {j}) component {ci} (deg {}) failed at {site}",
                            gj.len() - 1,
                            comp.len() - 1
                        );
                    }
                    fail_sites.push((ci, site));
                }
            }
        }
        eprintln!(
            "timing: factor {fi} (deg {}, j = {j}) conditions {:.1}s, {} components, {} failures",
            gj.len() - 1,
            f_t0.elapsed().as_secs_f64(),
            comps.len(),
            fail_sites.len()
        );
        if !fail_sites.is_empty() {
            failures.push((fi, j, fail_sites));
        }
    }
    if !failures.is_empty() {
        eprintln!(
            "holomorphic_numerators: component failures over F_47^7 (genuine pole/obstruction): {failures:?}"
        );
    }
    // Nullspace over k = F_47^7 (the elimination stays in the subfield).
    let basis = nullspace_t(t, &rows, ncols);
    eprintln!(
        "timing: conditions {:.1}s, {} rows, nullspace dim {}",
        cond_t0.elapsed().as_secs_f64(),
        rows.len(),
        basis.len()
    );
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

// ---------------------------------------------------------------- bitangent
// enumeration (constructive G' ~ fbar route): bitangent covectors of a plane
// quartic over the tower, via three charts, the K1/K2 squareness invariants
// of the restricted binary quartic, and a y-elimination resultant.

/// Projective normalization of a covector: divide by the first nonzero
/// coordinate. Two covectors are the same projectively iff normalizations
/// are equal.
fn bt_norm(t: &Tower, w: &[El; 3]) -> [El; 3] {
    let pos = (0..3).find(|&s| !t.is_zero(&w[s])).unwrap_or(0);
    let inv = t.inv(&w[pos]);
    std::array::from_fn(|s| t.mul(&w[s], &inv))
}

/// True when covectors u, v are proportional (same projective covector).
fn bt_prop(t: &Tower, u: &[El; 3], v: &[El; 3]) -> bool {
    let Some(pos) = (0..3).find(|&s| !t.is_zero(&v[s])) else {
        return false;
    };
    let lam = t.mul(&u[pos], &t.inv(&v[pos]));
    !t.is_zero(&lam) && (0..3).all(|s| t.mul(&lam, &v[s]) == u[s])
}

/// Kernel basis (r, s) of a nonzero covector w: two independent vectors with
/// w.r = w.s = 0. Squareness of the restriction is basis-independent, so any
/// kernel basis serves for the bitangent test.
fn bt_kernel(t: &Tower, w: &[El; 3]) -> ([El; 3], [El; 3]) {
    let p = (0..3).find(|&s| !t.is_zero(&w[s])).unwrap();
    let wp = t.inv(&w[p]);
    let basis = |q: usize| -> [El; 3] {
        let coef = t.mul(&w[q], &wp);
        std::array::from_fn(|s| {
            let mut c = t.zero();
            if s == q {
                c = t.one();
            }
            if s == p {
                c = t.sub(&c, &coef);
            }
            c
        })
    };
    let others: Vec<usize> = (0..3).filter(|&s| s != p).collect();
    (basis(others[0]), basis(others[1]))
}

/// Restrict a plane quartic to the line spanned by (r, s): q[M] is the
/// coefficient of alpha^M * beta^(4-M) in f(alpha*r + beta*s).
fn bt_restrict(t: &Tower, f: &Poly, r: &[El; 3], s: &[El; 3]) -> [El; 5] {
    let mut acc: BTreeMap<(usize, usize), El> = BTreeMap::new();
    acc.insert((0, 0), t.one());
    for (e, c) in f {
        let mut term: BTreeMap<(usize, usize), El> = BTreeMap::new();
        term.insert((0, 0), c.clone());
        let exps = [e.0, e.1, e.2];
        for slot in 0..3 {
            // The monomial coefficient c is carried once by the initial
            // term; the slot factors are the bare basis components. (Baking
            // c into a/b here weighted every monomial by c^5 and broke the
            // square test on every line -- the 0-of-7 fbar control bug.)
            let a = r[slot].clone();
            let b = s[slot].clone();
            for _ in 0..exps[slot] {
                let mut next: BTreeMap<(usize, usize), El> = BTreeMap::new();
                for ((i, j), coef) in &term {
                    let ca = t.mul(coef, &a);
                    next.entry((*i + 1, *j))
                        .and_modify(|e2| *e2 = t.add(e2, &ca))
                        .or_insert(ca);
                    let cb = t.mul(coef, &b);
                    next.entry((*i, *j + 1))
                        .and_modify(|e2| *e2 = t.add(e2, &cb))
                        .or_insert(cb);
                }
                term = next;
            }
        }
        for ((i, j), coef) in term {
            acc.entry((i, j))
                .and_modify(|e2| *e2 = t.add(e2, &coef))
                .or_insert(coef);
        }
    }
    let mut q = std::array::from_fn(|_| t.zero());
    for m in 0..5 {
        q[m] = acc
            .get(&(m, 4 - m))
            .cloned()
            .unwrap_or_else(|| t.zero());
    }
    q
}

/// Constructive square test for a binary quartic q (q[M] = coeff of
/// alpha^M beta^(4-M)): q = (a*alpha^2 + b*alpha*beta + c*beta^2)^2 with
/// b^2 - 4ac != 0 (an honest bitangent: two distinct contact points).
fn bt_is_square(t: &Tower, q: &[El; 5]) -> bool {
    let two = t.from_u64(2);
    let four = t.from_u64(4);
    let sq = |v: &El| -> Option<El> {
        if !t.is_square(v) {
            return None;
        }
        t.sqrt(v)
    };
    if !t.is_zero(&q[0]) {
        let Some(a) = sq(&q[0]) else { return false };
        if t.is_zero(&a) {
            return false;
        }
        let twoa = t.mul(&two, &a);
        let b = t.mul(&q[1], &t.inv(&twoa));
        let bb = t.mul(&b, &b);
        let c = t.mul(&t.sub(&q[2], &bb), &t.inv(&twoa));
        let q3 = t.mul(&t.mul(&two, &b), &c);
        if q3 != q[3] || t.mul(&c, &c) != q[4] {
            return false;
        }
        let disc = t.sub(&bb, &t.mul(&t.mul(&four, &a), &c));
        return !t.is_zero(&disc);
    }
    if !t.is_zero(&q[4]) {
        let Some(c) = sq(&q[4]) else { return false };
        if t.is_zero(&c) {
            return false;
        }
        let twoc = t.mul(&two, &c);
        let b = t.mul(&q[3], &t.inv(&twoc));
        let bb = t.mul(&b, &b);
        let a = t.mul(&t.sub(&q[2], &bb), &t.inv(&twoc));
        let q1 = t.mul(&t.mul(&two, &a), &b);
        if q1 != q[1] || t.mul(&a, &a) != q[0] {
            return false;
        }
        let disc = t.sub(&bb, &t.mul(&t.mul(&four, &a), &c));
        return !t.is_zero(&disc);
    }
    // q0 = q4 = 0: q = q2 * alpha^2 * beta^2, square iff q1 = q3 = 0 and
    // q2 is a square.
    if !t.is_zero(&q[1]) || !t.is_zero(&q[3]) {
        return false;
    }
    t.is_square(&q[2])
}

/// Split a univariate polynomial over the tower into its roots that live in
/// F_{47^28}: squarefree-ify (repeated roots need no splitting), keep only
/// the part that splits over F_q via gcd(., x^q - x), then `tower_split_roots`
/// under `catch_unwind` (it panics after 64 deterministic attempts when a
/// degree >= 2 factor has no tower root; the pre-filter makes that rare, and
/// a skipped chunk is a conservative miss, never a wrong answer).
fn bt_roots(t: &Tower, poly: &[El]) -> Vec<El> {
    let mut p = poly.to_vec();
    crate::poly::trim(t, &mut p);
    if p.len() < 2 {
        return Vec::new();
    }
    // Squarefree-ify: g = p / gcd(p, p').
    let d = poly_derivative(t, &p);
    let g = crate::poly::poly_gcd(t, &p, &d);
    let mut squarefree = p.clone();
    if g.len() > 1 {
        let mut gg = g.clone();
        crate::poly::trim(t, &mut gg);
        if gg.len() > 1 {
            squarefree = div_poly_exact(t, &p, &gg);
        }
    }
    crate::poly::trim(t, &mut squarefree);
    // Keep the roots that live in F_q = F_{47^28}: gcd(p, x^q - x).
    let qpow = qpow_limbs(4); // 47^28
    // x^q mod p via the shared square-and-multiply, whose accumulator
    // starts at 1. The hand-rolled copy that used to sit here seeded the
    // accumulator at x itself, so every exponent bit doubled that seed
    // and the power came out x^(q + 2^(64*limbs)): the gcd then missed
    // every F_q root -- the 0-of-7 fbar control bug at the root-finding
    // stage (diagnostic of 17:2x PST: res(x0) = 0 at all 7 stored
    // covectors while bt_roots returned 0).
    let base = vec![t.zero(), t.one()];
    let mut acc = powmod_poly_limbs(t, &base, &qpow, &p);
    // x^q - x mod p (pad acc to length >= 2 first: the remainder can be a
    // constant).
    while acc.len() < 2 {
        acc.push(t.zero());
    }
    acc[0] = t.sub(&acc[0], &base[0]);
    acc[1] = t.sub(&acc[1], &base[1]);
    let mut rooted = crate::poly::poly_gcd(t, &squarefree, &acc);
    crate::poly::trim(t, &mut rooted);
    if rooted.len() < 2 {
        return Vec::new();
    }
    let res = std::panic::catch_unwind(std::panic::AssertUnwindSafe(|| {
        tower_split_roots(t, &rooted)
    }));
    res.unwrap_or_default()
}

/// Binomial C(n, k) for n <= 8 (Pascal's triangle, in-place rows).
fn bt_binom_u64(n: usize, k: usize) -> u64 {
    let mut c = vec![1u64];
    for i in 1..=n {
        c.resize(i + 1, 0);
        for j in (1..=i).rev() {
            c[j] += c[j - 1];
        }
    }
    c[k]
}

/// Chart Q_m grid: gamma[A][B] is the coefficient of x^A * y^B in the
/// restricted binary quartic's alpha^M beta^(4-M) coefficient Q_M, M = A + e_j
/// (e_j = the quartic's exponent in coordinate j), via
/// gamma[A][B] = C(A+B, B) * (-1)^(A+B) * f[(e_j = m-A, e_i = A+B, e_k = 4-m-B)]
/// with out-of-range exponents contributing zero. Chart i has w_i = 1,
/// x = w_j, y = w_k; the line is (alpha, beta) |-> alpha*(e_j - x*e_i) +
/// beta*(e_k - y*e_i), so coordinate i carries -x*alpha - y*beta.
fn bt_chart_q(t: &Tower, f: &Poly, i: usize, j: usize, k: usize, m: usize) -> Vec<Vec<El>> {
    let mut gamma: Vec<Vec<El>> = Vec::new();
    for _ in 0..=4 {
        gamma.push(vec![t.zero(); 5]);
    }
    for (e, c) in f {
        let ev = [e.0, e.1, e.2];
        for a in 0..=m {
            for b in 0..=(4 - m) {
                if ev[j] != m - a || ev[i] != a + b || ev[k] != 4 - m - b {
                    continue;
                }
                let mut v = t.mul(c, &t.from_u64(bt_binom_u64(a + b, b)));
                if (a + b) % 2 == 1 {
                    v = t.neg(&v);
                }
                gamma[a][b] = t.add(&gamma[a][b], &v);
            }
        }
    }
    gamma
}

/// Schoolbook product of two bivariate polynomials, grids indexed
/// [x-degree][y-degree].
fn bt_biv_mul(a: &[Vec<El>], b: &[Vec<El>], t: &Tower) -> Vec<Vec<El>> {
    let (na, da) = (a.len(), a[0].len());
    let (nb, db) = (b.len(), b[0].len());
    let mut out: Vec<Vec<El>> = Vec::new();
    for _ in 0..(na + nb - 1) {
        out.push(vec![t.zero(); da + db - 1]);
    }
    for (ia, row) in a.iter().enumerate() {
        for (ib, x) in row.iter().enumerate() {
            if t.is_zero(x) {
                continue;
            }
            for (ja, srow) in b.iter().enumerate() {
                for (jb, y) in srow.iter().enumerate() {
                    let prod = t.mul(x, y);
                    out[ia + ja][ib + jb] = t.add(&out[ia + ja][ib + jb], &prod);
                }
            }
        }
    }
    out
}

/// Element-wise scalar multiple of a bivariate grid.
fn bt_biv_scale(a: &[Vec<El>], s: &El, t: &Tower) -> Vec<Vec<El>> {
    a.iter()
        .map(|row| row.iter().map(|c| t.mul(c, s)).collect())
        .collect()
}

/// Element-wise difference of two bivariate grids (same dimensions).
fn bt_biv_sub(a: &[Vec<El>], b: &[Vec<El>], t: &Tower) -> Vec<Vec<El>> {
    a.iter()
        .zip(b.iter())
        .map(|(ra, rb)| {
            ra.iter()
                .zip(rb.iter())
                .map(|(ca, cb)| t.sub(ca, cb))
                .collect()
        })
        .collect()
}

/// True when every coefficient of a bivariate grid is zero.
fn bt_biv_is_zero(a: &[Vec<El>], t: &Tower) -> bool {
    a.iter().flatten().all(|c| t.is_zero(c))
}

/// Evaluate a bivariate grid at (x0, y0): sum grid[A][B] * x0^A * y0^B.
fn bt_biv_eval(a: &[Vec<El>], x0: &El, y0: &El, t: &Tower) -> El {
    let mut acc = t.zero();
    let mut xpw = t.one();
    for row in a {
        let mut ypw = t.one();
        for c in row {
            acc = t.add(&acc, &t.mul(&t.mul(c, &xpw), &ypw));
            ypw = t.mul(&ypw, y0);
        }
        xpw = t.mul(&xpw, x0);
    }
    acc
}

/// K1/K2 squareness invariants of the chart's restricted-binary-quartic
/// coefficient grids: K1 = Q1^2 Q4 - Q3^2 Q0,
/// K2 = (4 Q4 Q2 - Q3^2)^2 - 64 Q4^3 Q0. Extracted from bt_enumerate so the
/// diagnostic test runs the exact same construction (17:02 PST log decision).
fn bt_kernels(q: &[Vec<Vec<El>>], t: &Tower) -> (Vec<Vec<El>>, Vec<Vec<El>>) {
    // K1 = Q1^2 Q4 - Q3^2 Q0.
    let q1sq = bt_biv_mul(&q[1], &q[1], t);
    let q3sq = bt_biv_mul(&q[3], &q[3], t);
    let k1 = bt_biv_sub(
        &bt_biv_mul(&q1sq, &q[4], t),
        &bt_biv_mul(&q3sq, &q[0], t),
        t,
    );
    // K2 = (4 Q4 Q2 - Q3^2)^2 - 64 Q4^3 Q0.
    let inner = bt_biv_sub(
        &bt_biv_scale(&bt_biv_mul(&q[4], &q[2], t), &t.from_u64(4), t),
        &q3sq,
        t,
    );
    let q4cub = bt_biv_mul(&bt_biv_mul(&q[4], &q[4], t), &q[4], t);
    let k2 = bt_biv_sub(
        &bt_biv_mul(&inner, &inner, t),
        &bt_biv_scale(&bt_biv_mul(&q4cub, &q[0], t), &t.from_u64(64), t),
        t,
    );
    (k1, k2)
}

/// Strip trailing all-zero y-columns from a bivariate grid. The formal grid
/// width overestimates the true y-degree (Q_m has y-support B <= 4-m), and
/// a zero top column enters the Sylvester matrix of upoly_resultant as a
/// zero column: upoly_determinant then finds no pivot in it and returns
/// vec![zero], collapsing the resultant (the second fbar-control bug).
/// The caller must have checked the grid is not identically zero.
fn bt_biv_strip_y(a: &[Vec<El>], t: &Tower) -> Vec<Vec<El>> {
    let mut top = 0usize;
    for jy in (0..a[0].len()).rev() {
        if a.iter().any(|row| !t.is_zero(&row[jy])) {
            top = jy;
            break;
        }
    }
    a.iter().map(|row| row[..=top].to_vec()).collect()
}

/// Specialize a bivariate grid at x = x0: returns the univariate polynomial in
/// y, little-endian, coeff[dy] = sum_dx grid[dx][dy] * x0^dx.
fn bt_biv_specialize_x(a: &[Vec<El>], x0: &El, t: &Tower) -> Vec<El> {
    let mut out = vec![t.zero(); a[0].len()];
    let mut pw = t.one();
    for row in a.iter() {
        for (dy, c) in row.iter().enumerate() {
            out[dy] = t.add(&out[dy], &t.mul(c, &pw));
        }
        pw = t.mul(&pw, x0);
    }
    out
}

/// Enumerate the projective bitangent covectors of a plane quartic over the
/// tower. Three charts (w_i = 1, i = 0,1,2; x = w_j, y = w_k); per chart the
/// K1/K2 squareness invariants of the restricted binary quartic become
/// bivariate polynomials on the (A, B) grid, Res_y(K1, K2) eliminates y via
/// upoly_resultant, bt_roots splits the x-roots, K2 (or the gcd) is
/// specialized per x-root, and every candidate line is verified directly
/// (restrict + constructive square test). Results are deduplicated
/// projectively across charts.
fn bt_enumerate(t: &Tower, f: &Poly) -> Vec<[El; 3]> {
    let mut out: Vec<[El; 3]> = Vec::new();
    for i in 0..3 {
        let j = (i + 1) % 3;
        let k = (i + 2) % 3;
        let q: Vec<Vec<Vec<El>>> = (0..5)
            .map(|m| bt_chart_q(t, f, i, j, k, m))
            .collect();
        let (k1, k2) = bt_kernels(&q, t);
        if bt_biv_is_zero(&k1, t) || bt_biv_is_zero(&k2, t) {
            println!("  chart w{i}=1: K1 or K2 identically zero; chart skipped");
            continue;
        }
        // The grids are formally wider than the true y-degree (Q_m has
        // y-support B <= 4-m, so K1's is <= 6 of 12 and K2's <= 4 of 16);
        // the zero top columns would make the Sylvester matrix have an
        // all-zero column and collapse the resultant to zero.
        let k1 = bt_biv_strip_y(&k1, t);
        let k2 = bt_biv_strip_y(&k2, t);
        // Entry = y, index = x: q_col[jy][dx] = K[dx][jy], little-endian in x.
        let cols = |g: &[Vec<El>]| -> Vec<Vec<El>> {
            (0..g[0].len())
                .map(|jy| {
                    let mut col: Vec<El> = g.iter().map(|row| row[jy].clone()).collect();
                    crate::poly::trim(t, &mut col);
                    col
                })
                .collect()
        };
        let mut res = crate::routeb::upoly_resultant(t, &cols(&k1), &cols(&k2));
        let roots = bt_roots(t, &res);
        crate::poly::trim(t, &mut res);
        println!(
            "  chart w{i}=1: K1/K2 true y-deg {}, {}; resultant deg {}, F_q roots {}",
            k1[0].len().saturating_sub(1),
            k2[0].len().saturating_sub(1),
            res.len().saturating_sub(1),
            roots.len()
        );
        let mut found = 0usize;
        for x0 in roots {
            let k1y = bt_biv_specialize_x(&k1, &x0, t);
            let k2y = bt_biv_specialize_x(&k2, &x0, t);
            let k1z = k1y.iter().all(|c| t.is_zero(c));
            let k2z = k2y.iter().all(|c| t.is_zero(c));
            if k1z && k2z {
                println!("  chart w{i}=1: K1(x0,.) = K2(x0,.) = 0; root skipped");
                continue;
            }
            let ys: Vec<El> = if k1z {
                bt_roots(t, &k2y)
            } else {
                let g = crate::poly::poly_gcd(t, &k1y, &k2y);
                bt_roots(t, &g)
            };
            for y0 in ys {
                let mut w = [t.zero(), t.zero(), t.zero()];
                w[i] = t.one();
                w[j] = x0.clone();
                w[k] = y0;
                let (r, s) = bt_kernel(t, &w);
                let rq = bt_restrict(t, f, &r, &s);
                if !bt_is_square(t, &rq) {
                    continue;
                }
                found += 1;
                let nw = bt_norm(t, &w);
                if !out.iter().any(|o| bt_prop(t, o, &nw)) {
                    out.push(nw);
                }
            }
        }
        println!("  chart w{i}=1: square-test passes {found}");
    }
    println!("  bt_enumerate: {} unique bitangent covectors", out.len());
    out
}

/// Canonical membership table for projective covectors: the bt_norm
/// normalizations of a covector set, flattened to u64 keys. Two covectors are
/// proportional iff their normalizations are equal (bt_norm divides by the
/// first nonzero coordinate), so membership of a nonzero u in the set is one
/// bt_norm plus one hash lookup -- instead of bt_prop's per-candidate tower
/// inverse. The pairing solver scans ~2e6 images and checks ~3 extras per
/// candidate, so the per-check cost decides the runtime.
fn bt_mem_setup(t: &Tower, v: &[[El; 3]]) -> std::collections::HashSet<Vec<u64>> {
    v.iter()
        .map(|vk| {
            bt_norm(t, vk)
                .iter()
                .flatten()
                .copied()
                .collect::<Vec<u64>>()
        })
        .collect()
}

/// True when u is proportional to some covector of a bt_mem_setup table.
/// The zero covector is never proportional (bitangent images are nonzero).
fn bt_mem(t: &Tower, u: &[El; 3], table: &std::collections::HashSet<Vec<u64>>) -> bool {
    if (0..3).all(|s| t.is_zero(&u[s])) {
        return false;
    }
    table.contains(
        &bt_norm(t, u)
            .iter()
            .flatten()
            .copied()
            .collect::<Vec<u64>>(),
    )
}

/// Solve the pairing from the bitangent sets, in the general subset case
/// |V| >= |W| (this instance: V = the 28 G'-bitangent covectors enumerated
/// over F_47^28, W = the 7 stored fbar covectors, a Frobenius-stable
/// Aronhold subset of the 28). The relation is H^T w_j = sigma_j * v_{pi(j)}
/// with pi injective (H invertible); gauge sigma_3 = 1 (third scale fixed).
///
/// Search: fix the first independent W-triple (w0, w1, w2) as the frame --
/// W3^-1 computed once -- then search every ordered triple (v_a, v_b, v_c) of
/// V for the frame images, every extra covector w_e (e outside the frame),
/// and every image candidate v_p outside the frame images (H^T is injective,
/// so the images are distinct):
///   c = W3^-1 w_e;  M = [c0 v_a | c1 v_b | -v_p];  rhs = -c2 v_c;
///   solve3 gives (s1, s2, tau) with H^T w_e = tau v_p, and then
///   H^T = [v_a v_b v_c] diag(s1, s2, 1) W3^-1 is fully determined.
/// Before building H, the remaining extras are checked directly against the
/// membership table -- u_j = s1 c0_j v_a + s2 c1_j v_b + c2_j v_c must be in
/// V; a wrong candidate dies there (u_j is generic in (F_47^28)^3, so the
/// chance of landing on one of the |V| covectors is negligible). Survivors
/// get the full verification (every W covector maps into V) and the quartic
/// relation g_poly = mu * fbar(H.), and (H, mu) is returned.
///
/// Completeness: any independent frame determines H from its three images and
/// the two gauge scales, and the true images lie in the searched V^4, so a
/// true pairing is always reached -- except through an extra whose covector
/// lies in the frame span (c2 = 0, M singular for every v_p, skipped): an
/// Aronhold set is generic, so at least one extra lies outside any
/// 2-dimensional frame span and the solution is still reached through it.
/// Degenerate V-triples cannot produce a false positive: a singular
/// [v_a v_b v_c] makes H singular, fbar(H.) then vanishes at ker(H) and is
/// singular there, while g_poly is smooth -- the quartic check rejects it.
fn bt_pairing_solve(
    t: &Tower,
    v: &[[El; 3]],
    w: &[[El; 3]],
    fbar_poly: &Poly,
    g_poly: &Poly,
) -> Option<(Mat3, El)> {
    use crate::model::{inv3, matmul3, proportional, solve3, subst};
    use std::time::Instant;
    if w.len() < 4 || v.len() < 3 {
        println!(
            "  pairing solve: |W| = {} < 4 or |V| = {} < 3; NOT equivalent over F_47^28",
            w.len(),
            v.len()
        );
        return None;
    }
    let cols = |set: &[[El; 3]], idx: &[usize; 3]| -> Mat3 {
        std::array::from_fn(|r| std::array::from_fn(|c| set[idx[c]][r].clone()))
    };
    // Frame: first independent W-triple in lex order.
    let frame = (0..w.len())
        .flat_map(|a| (0..w.len()).map(move |b| (a, b)))
        .flat_map(|(a, b)| (0..w.len()).map(move |c| (a, b, c)))
        .filter(|&(a, b, c)| a != b && b != c && a != c)
        .find(|&(a, b, c)| inv3(&cols(w, &[a, b, c]), t).is_some())
        .map(|(a, b, c)| [a, b, c]);
    let Some(frame) = frame else {
        println!(
            "  pairing solve: no independent W-triple; W does not span; NOT equivalent"
        );
        return None;
    };
    let extras: Vec<usize> = (0..w.len()).filter(|j| !frame.contains(j)).collect();
    let w3 = cols(w, &frame);
    let w3inv = inv3(&w3, t).expect("frame chosen independent");
    // c_j = W3^-1 w_j for every j: the frame coordinates of w_j.
    let cj: Vec<[El; 3]> = (0..w.len())
        .map(|j| {
            std::array::from_fn(|r| {
                (0..3).fold(t.zero(), |acc, s| t.add(&acc, &t.mul(&w3inv[r][s], &w[j][s])))
            })
        })
        .collect();
    let table = bt_mem_setup(t, v);
    let start = Instant::now();
    let mut tried = 0u64;
    println!(
        "  pairing solve: frame {:?}, extras {:?}; {} V-triples x {} extras x {} image candidates",
        frame,
        extras,
        v.len() * (v.len() - 1) * (v.len() - 2),
        extras.len(),
        v.len() - 3
    );
    for vi0 in 0..v.len() {
        for vi1 in 0..v.len() {
            if vi1 == vi0 {
                continue;
            }
            for vi2 in 0..v.len() {
                if vi2 == vi0 || vi2 == vi1 {
                    continue;
                }
                let v3 = cols(v, &[vi0, vi1, vi2]);
                for &e in &extras {
                    let c = &cj[e];
                    if t.is_zero(&c[2]) {
                        // w_e in the frame span: M singular for every v_p.
                        continue;
                    }
                    for vp in 0..v.len() {
                        if vp == vi0 || vp == vi1 || vp == vi2 {
                            continue;
                        }
                        tried += 1;
                        // M (s1, s2, tau)^T = -c2 v_c, M = [c0 v_a | c1 v_b | -v_p].
                        let m: Mat3 = std::array::from_fn(|r| {
                            [
                                t.mul(&c[0], &v[vi0][r]),
                                t.mul(&c[1], &v[vi1][r]),
                                t.neg(&v[vp][r]),
                            ]
                        });
                        let rhs: Vec<Vec<El>> = (0..3)
                            .map(|r| vec![t.neg(&t.mul(&c[2], &v[vi2][r]))])
                            .collect();
                        let Some(x) = solve3(&m, &rhs, t) else {
                            continue;
                        };
                        let s1 = x[0][0].clone();
                        let s2 = x[1][0].clone();
                        if t.is_zero(&s1) || t.is_zero(&s2) {
                            continue;
                        }
                        // Direct check of the remaining extras before building
                        // H: H^T w_j = s1 c0_j v_a + s2 c1_j v_b + c2_j v_c must
                        // land in V (the frame images pass by construction and
                        // w_e is pinned by the solve; both verified below).
                        let mut ok = true;
                        for &j in &extras {
                            if j == e {
                                continue;
                            }
                            let cjw = &cj[j];
                            let u: [El; 3] = std::array::from_fn(|r| {
                                let a = t.mul(&t.mul(&s1, &cjw[0]), &v[vi0][r]);
                                let b = t.mul(&t.mul(&s2, &cjw[1]), &v[vi1][r]);
                                let cc = t.mul(&cjw[2], &v[vi2][r]);
                                t.add(&t.add(&a, &b), &cc)
                            });
                            if !bt_mem(t, &u, &table) {
                                ok = false;
                                break;
                            }
                        }
                        if !ok {
                            continue;
                        }
                        // H^T = [v_a v_b v_c] diag(s1, s2, 1) W3^-1; H = (H^T)^T.
                        let diag: Mat3 = std::array::from_fn(|r| {
                            std::array::from_fn(|c2| {
                                if r != c2 {
                                    t.zero()
                                } else if r == 2 {
                                    t.one()
                                } else {
                                    if r == 0 { s1.clone() } else { s2.clone() }
                                }
                            })
                        });
                        let ht = matmul3(&matmul3(&v3, &diag, t), &w3inv, t);
                        let h: Mat3 = std::array::from_fn(|r| {
                            std::array::from_fn(|c2| ht[c2][r].clone())
                        });
                        // Full verification: every W covector maps into V.
                        let mut ok = true;
                        for j in 0..w.len() {
                            let u: [El; 3] = std::array::from_fn(|r| {
                                (0..3).fold(t.zero(), |acc, s| {
                                    t.add(&acc, &t.mul(&ht[r][s], &w[j][s]))
                                })
                            });
                            if !bt_mem(t, &u, &table) {
                                ok = false;
                                break;
                            }
                        }
                        if !ok {
                            continue;
                        }
                        let Some(mu) = proportional(&subst(fbar_poly, &h, t), g_poly, t) else {
                            continue;
                        };
                        if t.is_zero(&mu) {
                            continue;
                        }
                        if !t.is_square(&mu) {
                            println!("  pairing solve: mu is not a square (sanity); rejecting");
                            continue;
                        }
                        println!(
                            "  pairing solve: H verified on all {} W-covectors into |V| = {}; mu extracted ({tried} candidates, {:.1}s)",
                            w.len(),
                            v.len(),
                            start.elapsed().as_secs_f64()
                        );
                        return Some((h, mu));
                    }
                }
            }
        }
    }
    println!(
        "  pairing solve: no candidate survived ({tried} tried, {:.1}s); NOT equivalent over F_47^28",
        start.elapsed().as_secs_f64()
    );
    None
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
    let b = crate::poly::poly_mod(t, a, m);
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

/// Formal derivative of a k-polynomial over k = F_47^7 (little-endian, tower
/// coefficients; coefficient index i is reduced mod 47 automatically).
fn poly_derivative(t: &Tower, a: &[El]) -> Vec<El> {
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

/// q^e = (47^7)^e = 47^(7e) as little-endian u64 limbs, for the subfield
/// Frobenius q = 47^7 of F_{47^28}.
fn qpow_limbs(e: usize) -> Vec<u64> {
    let mut q: Vec<u64> = vec![1];
    for _ in 0..(7 * e) {
        q = limbs_mul_small(&q, 47);
    }
    q
}

/// (q^e - 1) / 2 as little-endian u64 limbs, q = 47^7: the Euler-criterion
/// exponent for the quadratic-character equal-degree split over F_{q^e}
/// (same pattern as `euler_exponent_q28`, parameterised by e).
fn half_qpow_limbs(e: usize) -> Vec<u64> {
    let q = qpow_limbs(e);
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

/// Split a squarefree k-polynomial that is a product of `m >= 2` distinct
/// k-irreducible factors — each of degree exactly `e` — into those factors.
/// This is the equal-degree half of distinct-degree factorisation over
/// k = F_47^7, embedded in the tower: k[y]/(f) ≅ ∏ F_{q^e} with q = 47^7, so
/// the one-sided quadratic character s = r^{(q^e - 1)/2} mod f separates the
/// factors whose root makes r a nonzero square (char ≠ 2, so one side suffices).
/// `r = y - c`: c is first cycled through the prime subfield F_47 (one full
/// cycle), then through deterministic trace-projected samples of all of k
/// (phase 1 can fail systematically — see the retry comment below). A
/// nontrivial gcd(r, f) is split off first (only possible for e = 1).
/// Returns the degree-`e` irreducible components, or Err when the input
/// violates the type precondition (degree not a product of >= 2 degree-e
/// factors) or no nontrivial split was found in 47 F_47 + 200 k-samples.
/// Callers record the Err as a per-factor failure instead of panicking, so
/// one pathological factor cannot kill the whole sweep (recon4 fail-loop).
fn equal_degree_split(
    t: &Tower,
    f: &[El],
    e: usize,
) -> Result<Vec<Vec<El>>, &'static str> {
    let mut f = f.to_vec();
    trim(t, &mut f);
    let deg = f.len().saturating_sub(1);
    if deg == 0 {
        return Ok(Vec::new());
    }
    if deg == e {
        // A single degree-e factor is itself irreducible over k.
        return Ok(vec![f]);
    }
    if deg % e != 0 || deg < 2 * e {
        return Err("input degree is not a product of at least two degree-e factors");
    }
    let half = half_qpow_limbs(e);
    // Two-phase retry. Phase 1: c cycled through the prime subfield F_47
    // (one full cycle; the exponent and character depend only on c). Phase 2:
    // deterministic trace-projected samples c = Tr(x) in k = F_47^7,
    // Tr = x + x^q + x^{q^2} + x^{q^3} (Gal(F_47^28/k) = <q-Frobenius>,
    // order 4). Phase 1 can fail systematically: a monic k-quadratic is
    // determined by the (trace, norm) pair (tau, n) of its root alpha, and
    // the factor's character at c is legendre_q(n - c*tau + c^2); two
    // distinct factors can have equal character at every c in F_47 even
    // though not at every c in k (observed on candidate 5's g_2 subproducts,
    // T-706: g_2 itself splits over F_47, but a degree-4 subproduct does not).
    let q = 47u64.pow(7);
    for attempt in 0u32..(47 + 200) {
        // r = y - c: phase 1 cycles c through F_47, phase 2 through k.
        let c = if attempt < 47 {
            t.from_u64(attempt as u64)
        } else {
            let i = (attempt - 47) as u64;
            let x: El = (0..28)
                .map(|l| {
                    let h = i
                        .wrapping_mul(2654435761)
                        .wrapping_add((l as u64).wrapping_mul(0x9E3779B1));
                    (h >> 17) % 47
                })
                .collect();
            let x1 = t.pow(&x, q);
            let x2 = t.pow(&x1, q);
            let x3 = t.pow(&x2, q);
            let c = t.add(&t.add(&x, &x1), &t.add(&x2, &x3));
            if t.is_zero(&c) {
                continue;
            }
            c
        };
        let r: Vec<El> = vec![t.neg(&c), t.one()];
        // gcd(r, f) is nontrivial only for e = 1 (a root of a linear factor).
        let gr = crate::poly::poly_gcd(t, &r, &f);
        let mut grm = gr;
        trim(t, &mut grm);
        let grd = grm.len().saturating_sub(1);
        if grd > 0 && grd < deg {
            let cof = div_poly_exact(t, &f, &grm);
            let mut out = equal_degree_split(t, &grm, e)?;
            out.extend(equal_degree_split(t, &cof, e)?);
            return Ok(out);
        }
        // One-sided Legendre split: collect the factors whose root makes r a
        // nonzero square via gcd(f, s - 1); the rest form the cofactor.
        let s = powmod_poly_limbs(t, &r, &half, &f);
        let mut sm = s;
        sm[0] = t.sub(&sm[0], &t.one());
        trim(t, &mut sm);
        let g = crate::poly::poly_gcd(t, &f, &sm);
        let mut gm = g;
        trim(t, &mut gm);
        let gd = gm.len().saturating_sub(1);
        if gd == 0 || gd == deg {
            continue; // trivial split: retry with a different c
        }
        let cof = div_poly_exact(t, &f, &gm);
        let mut out = equal_degree_split(t, &gm, e)?;
        out.extend(equal_degree_split(t, &cof, e)?);
        return Ok(out);
    }
    Err("no nontrivial split in 47 F_47 + 200 k-sample attempts")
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

// ---------------------------------------------------------------- E_j helpers

/// Quotient and remainder of a / b over the tower (b with invertible leading
/// coefficient), little-endian.
fn poly_divmod(t: &Tower, a: &[El], b: &[El]) -> (Vec<El>, Vec<El>) {
    let mut rem = a.to_vec();
    let mut quotient = vec![t.zero(); a.len().saturating_sub(b.len().saturating_sub(1))];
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
    trim(t, &mut quotient);
    (quotient, rem)
}

/// a - b for univariate polynomials over the tower.
fn poly_sub(t: &Tower, a: &[El], b: &[El]) -> Vec<El> {
    let mut s = a.to_vec();
    for (i, bv) in b.iter().enumerate() {
        if i < s.len() {
            s[i] = t.sub(&s[i], bv);
        } else {
            s.push(t.neg(bv));
        }
    }
    trim(t, &mut s);
    s
}

// E_j = k[y]/(g_j): an element is a polynomial mod g_j over the base field
// (coefficients in k ⊂ T), represented little-endian as Vec<El>. Elements of
// E_j[Z] are Vec<Vec<El>> (Z-polynomials with E_j coefficients). All helper
// arithmetic stays in the base field.

fn ej_is_zero(t: &Tower, a: &[El]) -> bool {
    let mut am = a.to_vec();
    trim(t, &mut am);
    am.len() == 1 && t.is_zero(&am[0])
}

fn ej_mul(t: &Tower, g: &[El], a: &[El], b: &[El]) -> Vec<El> {
    crate::poly::poly_mod(t, &crate::poly::poly_mul(t, a, b), g)
}

fn ej_add(t: &Tower, g: &[El], a: &[El], b: &[El]) -> Vec<El> {
    let mut s = a.to_vec();
    for (i, bv) in b.iter().enumerate() {
        if i < s.len() {
            s[i] = t.add(&s[i], bv);
        } else {
            s.push(bv.clone());
        }
    }
    trim(t, &mut s);
    crate::poly::poly_mod(t, &s, g)
}

fn ej_sub(t: &Tower, g: &[El], a: &[El], b: &[El]) -> Vec<El> {
    let mut s = a.to_vec();
    for (i, bv) in b.iter().enumerate() {
        if i < s.len() {
            s[i] = t.sub(&s[i], bv);
        } else {
            s.push(t.neg(bv));
        }
    }
    trim(t, &mut s);
    crate::poly::poly_mod(t, &s, g)
}

/// Inverse of a mod g in k[y]/(g) via extended Euclid. None when a is a zero
/// divisor (gcd(a, g) nonconstant).
fn ej_inv(t: &Tower, g: &[El], a: &[El]) -> Option<Vec<El>> {
    let mut old_r = a.to_vec();
    trim(t, &mut old_r);
    let mut r = g.to_vec();
    trim(t, &mut r);
    let mut old_u = vec![t.one()];
    let mut u = vec![t.zero()];
    while !(r.len() == 1 && t.is_zero(&r[0])) {
        let (q, rest) = poly_divmod(t, &old_r, &r);
        old_r = r;
        r = rest;
        let qu = crate::poly::poly_mod(t, &crate::poly::poly_mul(t, &q, &u), g);
        let mut un = vec![t.zero(); old_u.len().max(qu.len())];
        for i in 0..old_u.len() {
            un[i] = old_u[i].clone();
        }
        for i in 0..qu.len() {
            un[i] = t.sub(&un[i], &qu[i]);
        }
        trim(t, &mut un);
        old_u = u;
        u = un;
    }
    if old_r.len() != 1 || t.is_zero(&old_r[0]) {
        return None;
    }
    // At exit r == 0, so u*a ≡ 0 (u is the annihilator) and the Bézout
    // coefficient of a is old_u: old_u*a ≡ old_r = c (mod g). Hence the
    // inverse is old_u / old_r[0]. Returning u here (an earlier version did)
    // yields the zero divisor of a, making divmod_ej's quotient term vanish
    // and its remainder loop never shrink rem.
    let c = t.inv(&old_r[0]);
    Some(old_u.iter().map(|ui| t.mul(ui, &c)).collect())
}

/// Division in Z over E_j: a, b are lists of Z-coefficients (each an E_j
/// element). None on zero-divisor inversion failure.
fn divmod_ej(
    t: &Tower,
    g: &[El],
    a: &[Vec<El>],
    b: &[Vec<El>],
) -> Option<(Vec<Vec<El>>, Vec<Vec<El>>)> {
    let mut rem: Vec<Vec<El>> = a.to_vec();
    let mut quotient: Vec<Vec<El>> =
        vec![vec![t.zero()]; a.len().saturating_sub(b.len().saturating_sub(1))];
    loop {
        while rem.len() > 1 && ej_is_zero(t, &rem[rem.len() - 1]) {
            rem.pop();
        }
        // Stop on a degree drop below the divisor OR on the zero remainder.
        // The zero case matters: a constant divisor [c] (the gcd chain's last
        // step when the gcd is a unit) makes rem shrink to [0], which has the
        // same length as b, so the length test alone would loop forever.
        if rem.len() < b.len() || (rem.len() == 1 && ej_is_zero(t, &rem[0])) {
            break;
        }
        let bl = b.last().unwrap().clone();
        let inv_bl = ej_inv(t, g, &bl)?;
        let shift = rem.len() - b.len();
        let c = ej_mul(t, g, rem.last().unwrap(), &inv_bl);
        quotient[shift] = c.clone();
        for j in 0..b.len() {
            let prod = ej_mul(t, g, &c, &b[j]);
            rem[shift + j] = ej_sub(t, g, &rem[shift + j], &prod);
        }
    }
    Some((quotient, rem))
}

/// gcd of two Z-polynomials over E_j (Euclidean). None on inversion failure.
fn gcd_ej(t: &Tower, g: &[El], a: &[Vec<El>], b: &[Vec<El>]) -> Option<Vec<Vec<El>>> {
    let mut x = a.to_vec();
    let mut y = b.to_vec();
    while y.len() > 1 && ej_is_zero(t, &y[y.len() - 1]) {
        y.pop();
    }
    while !(y.is_empty() || (y.len() == 1 && ej_is_zero(t, &y[0]))) {
        let (_q, rest) = divmod_ej(t, g, &x, &y)?;
        x = y;
        y = rest;
        while y.len() > 1 && ej_is_zero(t, &y[y.len() - 1]) {
            y.pop();
        }
    }
    Some(x)
}

/// Odd squarefree part of h in Z over E_j: h / gcd(h, h'). None on failure.
fn odd_squarefree_ej(t: &Tower, g: &[El], h: &[Vec<El>]) -> Option<Vec<Vec<El>>> {
    let mut hp: Vec<Vec<El>> = h
        .iter()
        .enumerate()
        .skip(1)
        .map(|(i, c)| ej_mul(t, g, c, &vec![t.from_u64(i as u64)]))
        .collect();
    while hp.len() > 1 && ej_is_zero(t, &hp[hp.len() - 1]) {
        hp.pop();
    }
    let g2 = gcd_ej(t, g, h, &hp)?;
    let (quot, rest) = divmod_ej(t, g, h, &g2)?;
    let mut rm = rest.clone();
    while rm.len() > 1 && ej_is_zero(t, &rm[rm.len() - 1]) {
        rm.pop();
    }
    if !(rm.len() <= 1 && (rm.is_empty() || ej_is_zero(t, &rm[0]))) {
        return None;
    }
    Some(quot)
}

/// (n/d)' as a rational function.
fn rat_deriv(t: &Tower, rp: &RationalPoly) -> RationalPoly {
    let deriv_of = |c: &Vec<El>| -> Vec<El> {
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
    };
    let nd = deriv_of(&rp.num);
    let dd = deriv_of(&rp.den);
    let a = crate::poly::poly_mul(t, &nd, &rp.den);
    let b = crate::poly::poly_mul(t, &rp.num, &dd);
    let num = poly_sub(t, &a, &b);
    let den = crate::poly::poly_mul(t, &rp.den, &rp.den);
    RationalPoly { num, den }
}

/// Evaluate a rational function at tv ∈ E_j (None on inversion failure).
fn rat_eval_ej(t: &Tower, g: &[El], rp: &RationalPoly, tv: &[El]) -> Option<Vec<El>> {
    let horner = |p: &[El]| -> Vec<El> {
        let mut acc: Vec<El> = vec![t.zero()];
        for c in p.iter().rev() {
            acc = ej_add(t, g, &ej_mul(t, g, &acc, tv), &vec![c.clone()]);
        }
        acc
    };
    let num_v = horner(&rp.num);
    let den_v = horner(&rp.den);
    let inv = ej_inv(t, g, &den_v)?;
    Some(ej_mul(t, g, &num_v, &inv))
}

/// Evaluate a polynomial over the base field at tv ∈ E_j.
fn poly_eval_ej(t: &Tower, g: &[El], p: &[El], tv: &[El]) -> Vec<El> {
    let mut acc: Vec<El> = vec![t.zero()];
    for c in p.iter().rev() {
        acc = ej_add(t, g, &ej_mul(t, g, &acc, tv), &vec![c.clone()]);
    }
    acc
}

/// The holomorphy conditions at the singular collision points over one
/// distinct-degree factor g_j of M. With t0 = the class of y in E_j =
/// k[y]/(g_j), the conditions are D(t0,.) | P(t0,.), where D is
/// gcd(G(t0,.), G_Z(t0,.), G_t(t0,.)) over E_j[Z] — its odd-squarefree
/// part for use_h = false (one condition per collision root; used only
/// by the multiplicity diagnostic), the full gcd for use_h = true
/// (multiplicity-aware: vanish to full Z-multiplicity; H4, T-167; the
/// main path since the 2026-12-17 family-wide verdict) — expanded over
/// the k-basis {1, y, ..., y^{deg gj - 1}}. Rows are k-linear in the 69
/// ansatz coefficients; the second component is (e_odd, e_h) = deg of
/// the two moduli. Err(site) on failure over E_j; over a field ring
/// (g_j irreducible) only genuine poles remain.
#[allow(clippy::too_many_arguments)]
fn factor_conditions_inner(
    t: &Tower,
    gj: &[El],
    equation: &[Vec<El>; 5],
    trig: &TrigonalModel,
    f6: &[El],
    f12: &[El],
    f18: &[El],
    n0: usize,
    n1: usize,
    n2: usize,
    use_h: bool,
) -> Result<(Vec<Vec<El>>, (usize, usize)), &'static str> {
    let _ = equation;
    let ncols = n0 + n1 + n2;
    let two = t.from_u64(2);
    let four = t.from_u64(4);
    let eight = t.from_u64(8);
    let two_c = vec![two.clone()];
    let four_c = vec![four.clone()];
    let neg_two_c = vec![t.neg(&two)];
    let neg_eight_c = vec![t.neg(&eight)];

    // t0 = the class of y in E_j.
    let tv = crate::poly::poly_mod(t, &[t.zero(), t.one()], gj);

    // p = -2 S2, q = -8 S3, r = S2^2 - 4 S1 S3 and t-derivatives at t0.
    let s1d = rat_deriv(t, &trig.s1);
    let s2d = rat_deriv(t, &trig.s2);
    let s3d = rat_deriv(t, &trig.s3);
    let s1v = rat_eval_ej(t, gj, &trig.s1, &tv).ok_or("S1 eval (pole at t0)")?;
    let s2v = rat_eval_ej(t, gj, &trig.s2, &tv).ok_or("S2 eval (pole at t0)")?;
    let s3v = rat_eval_ej(t, gj, &trig.s3, &tv).ok_or("S3 eval (pole at t0)")?;
    let s1dv = rat_eval_ej(t, gj, &s1d, &tv).ok_or("S1' eval (pole at t0)")?;
    let s2dv = rat_eval_ej(t, gj, &s2d, &tv).ok_or("S2' eval (pole at t0)")?;
    let s3dv = rat_eval_ej(t, gj, &s3d, &tv).ok_or("S3' eval (pole at t0)")?;
    let pv = ej_mul(t, gj, &s2v, &neg_two_c);
    let qv = ej_mul(t, gj, &s3v, &neg_eight_c);
    let rv = ej_sub(
        t, gj,
        &ej_mul(t, gj, &s2v, &s2v),
        &ej_mul(t, gj, &ej_mul(t, gj, &s1v, &s3v), &four_c),
    );
    let pdv = ej_mul(t, gj, &s2dv, &neg_two_c);
    let qdv = ej_mul(t, gj, &s3dv, &neg_eight_c);
    let rdv = ej_sub(
        t, gj,
        &ej_mul(t, gj, &ej_mul(t, gj, &s2v, &s2dv), &two_c),
        &ej_mul(
            t, gj,
            &ej_add(
                t, gj,
                &ej_mul(t, gj, &s1dv, &s3v),
                &ej_mul(t, gj, &s1v, &s3dv),
            ),
            &four_c,
        ),
    );

    // G(t0,.), G_Z(t0,.), G_t(t0,.) as Z-polynomials over E_j.
    let gf: Vec<Vec<El>> = vec![
        rv,
        qv.clone(),
        pv.clone(),
        vec![t.zero()],
        vec![t.one()],
    ];
    let gzp: Vec<Vec<El>> = vec![
        qv,
        ej_mul(t, gj, &pv, &two_c),
        vec![t.zero()],
        vec![four],
    ];
    let gtp: Vec<Vec<El>> = vec![rdv, qdv, pdv, vec![t.zero()]];
    let h1 = gcd_ej(t, gj, &gf, &gzp).ok_or("gcd(F, D'_t) in E_j[Z]")?;
    let h = gcd_ej(t, gj, &h1, &gtp).ok_or("gcd(F_t, G'_t) in E_j[Z]")?;
    let h_odd = odd_squarefree_ej(t, gj, &h).ok_or("odd_squarefree in E_j[Z]")?;
    let e_odd = h_odd.len().saturating_sub(1);
    let e_h = h.len().saturating_sub(1);
    // use_h (H4, T-167): multiplicity-aware modulus. The squarefree radical
    // h_odd discards one Z-derivative condition per collision root of
    // multiplicity > 1 (candidate 5: 3 triple-root fibers => 3 missing
    // rows, 63 + 3 = 66 = checkpoint). h_odd | h, so remainder mod h
    // ("vanish to full Z-multiplicity") implies remainder mod h_odd: the
    // h-system rows contain the h_odd rows, rank_h >= rank_odd.
    let (modulus, e) = if use_h {
        (h, e_h)
    } else {
        (h_odd, e_odd)
    };
    if e == 0 {
        return Ok((Vec::new(), (e_odd, e_h))); // no singular repeated roots over this factor.
    }

    // Z^k mod modulus over E_j[Z] for k = 0, 1, 2.
    let mut zpow: Vec<Vec<Vec<El>>> = Vec::new();
    for k in 0..3usize {
        let mut r: Vec<Vec<El>> = vec![vec![t.zero()]; k];
        r.push(vec![t.one()]);
        while r.len() - 1 >= e {
            let shift = r.len() - 1 - e;
            let lead = r.last().unwrap().clone();
            let inv_hl = ej_inv(t, gj, modulus.last().unwrap())
                .ok_or("modulus leading coefficient non-invertible in E_j")?;
            let c = ej_mul(t, gj, &lead, &inv_hl);
            for j in 0..=e {
                let idx = shift + j;
                if idx < r.len() {
                    let contrib = ej_mul(t, gj, &c, &modulus[j]);
                    r[idx] = ej_sub(t, gj, &r[idx], &contrib);
                }
            }
            while r.len() > 1 && ej_is_zero(t, &r[r.len() - 1]) {
                r.pop();
            }
        }
        zpow.push(r);
    }

    // Per monomial: the remainder of the monomial at (t0, .) mod modulus.
    let mut monomial_remainders: Vec<Vec<Vec<El>>> = Vec::with_capacity(ncols);
    for k in 0..3usize {
        let (fpow, nb) = match k {
            0 => (f6, n0),
            1 => (f12, n1),
            _ => (f18, n2),
        };
        let mut tv_i: Vec<El> = vec![t.one()];
        for _i in 0..nb {
            let fv = poly_eval_ej(t, gj, fpow, &tv);
            let c = ej_mul(t, gj, &fv, &tv_i);
            // remainder of c*Z^k mod modulus = c * (Z^k mod modulus).
            let rem_k: Vec<Vec<El>> = zpow[k]
                .iter()
                .map(|zk| ej_mul(t, gj, &c, zk))
                .collect();
            monomial_remainders.push(rem_k);
            tv_i = ej_mul(t, gj, &tv_i, &tv);
        }
    }

    // Rows: one per (remainder coefficient j, y-basis power l).
    let deg_gj = gj.len() - 1;
    let mut rows: Vec<Vec<El>> = Vec::new();
    for j in 0..e {
        for l in 0..deg_gj {
            let mut row = Vec::with_capacity(ncols);
            for m in 0..ncols {
                let cj = monomial_remainders[m]
                    .get(j)
                    .cloned()
                    .unwrap_or_else(|| vec![t.zero()]);
                row.push(cj.get(l).cloned().unwrap_or_else(|| t.zero()));
            }
            rows.push(row);
        }
    }
    Ok((rows, (e_odd, e_h)))
}
// ---------------------------------------------------------------- elimination

/// Rational function of t: num/den (den nonzero), little-endian.
struct Rat {
    num: Vec<El>,
    den: Vec<El>,
}

fn poly_add(t: &Tower, a: &[El], b: &[El]) -> Vec<El> {
    let mut s = a.to_vec();
    for (i, bv) in b.iter().enumerate() {
        if i < s.len() {
            s[i] = t.add(&s[i], bv);
        } else {
            s.push(bv.clone());
        }
    }
    trim(t, &mut s);
    s
}

fn rat_scale_c(t: &Tower, a: &Rat, c: &El) -> Rat {
    let mut num = a.num.clone();
    for x in num.iter_mut() {
        *x = t.mul(x, c);
    }
    trim(t, &mut num);
    Rat {
        num,
        den: a.den.clone(),
    }
}

fn rat_neg(t: &Tower, a: &Rat) -> Rat {
    rat_scale_c(t, a, &t.neg(&t.one()))
}

fn rat_mul(t: &Tower, a: &Rat, b: &Rat) -> Rat {
    let mut num = crate::poly::poly_mul(t, &a.num, &b.num);
    let mut den = crate::poly::poly_mul(t, &a.den, &b.den);
    trim(t, &mut num);
    trim(t, &mut den);
    Rat { num, den }
}

fn rat_add(t: &Tower, a: &Rat, b: &Rat) -> Rat {
    let an = crate::poly::poly_mul(t, &a.num, &b.den);
    let bn = crate::poly::poly_mul(t, &b.num, &a.den);
    let mut den = crate::poly::poly_mul(t, &a.den, &b.den);
    let num = poly_add(t, &an, &bn);
    trim(t, &mut den);
    Rat { num, den }
}

fn rat_is_zero(t: &Tower, a: &Rat) -> bool {
    let mut nm = a.num.clone();
    trim(t, &mut nm);
    nm.len() == 1 && t.is_zero(&nm[0])
}

/// Reduce a Z-polynomial over k(t) modulo the monic-in-Z true quartic
/// G = Z^4 + p Z^2 + q Z + r (Z^4 = -p Z^2 - q Z - r); returns the remainder
/// (Z-degree <= 3) with rational-function coefficients.
fn reduce_mod_true_quartic(t: &Tower, w: &[Vec<El>], p: &Rat, q: &Rat, r: &Rat) -> Vec<Rat> {
    let mut zc: Vec<Rat> = w
        .iter()
        .map(|c| Rat {
            num: c.clone(),
            den: vec![t.one()],
        })
        .collect();
    while zc.len() > 1 && rat_is_zero(t, zc.last().unwrap()) {
        zc.pop();
    }
    while zc.len() >= 5 {
        let d = zc.len() - 1; // degree of the popped leading term
        let lead = zc.pop().unwrap();
        let lq = rat_mul(t, &lead, q);
        let lp = rat_mul(t, &lead, p);
        let lr = rat_mul(t, &lead, r);
        // Z^d = Z^{d-4} * Z^4 = -p Z^{d-2} - q Z^{d-3} - r Z^{d-4}.
        zc[d - 2] = rat_add(t, &zc[d - 2], &rat_neg(t, &lp));
        zc[d - 3] = rat_add(t, &zc[d - 3], &rat_neg(t, &lq));
        zc[d - 4] = rat_add(t, &zc[d - 4], &rat_neg(t, &lr));
        while zc.len() > 1 && rat_is_zero(t, zc.last().unwrap()) {
            zc.pop();
        }
    }
    zc
}

/// Elimination of (t,Z) to the image plane quartic: given the basis
/// numerators P_0, P_1, P_2 of the holomorphic space, find the quartic
/// G'(X0,X1,X2) with G'(P_0,P_1,P_2) ≡ 0 mod G over k(t)[Z] — the image of
/// the canonical map [P_0:P_1:P_2]. Returns a basis of the kernel of the
/// 15-coefficient linear map (expected dim 1: the quartic G' itself).
pub fn eliminate_image_quartic(
    t: &Tower,
    p: &[BiPoly; 3],
    trig: &TrigonalModel,
) -> Vec<[El; 15]> {
    // G = Z^4 + p Z^2 + q Z + r: p = -2 S2, q = -8 S3, r = S2^2 - 4 S1 S3.
    let two = t.from_u64(2);
    let four = t.from_u64(4);
    let eight = t.from_u64(8);
    let neg_two = t.neg(&two);
    let neg_eight = t.neg(&eight);
    let scale = |poly: &Vec<El>, c: &El| -> Vec<El> {
        let mut v = poly.clone();
        for x in v.iter_mut() {
            *x = t.mul(x, c);
        }
        trim(t, &mut v);
        v
    };
    let p_rat = Rat {
        num: scale(&trig.s2.num, &neg_two),
        den: trig.s2.den.clone(),
    };
    let q_rat = Rat {
        num: scale(&trig.s3.num, &neg_eight),
        den: trig.s3.den.clone(),
    };
    let s2sq = Rat {
        num: crate::poly::poly_mul(t, &trig.s2.num, &trig.s2.num),
        den: crate::poly::poly_mul(t, &trig.s2.den, &trig.s2.den),
    };
    let s1s3 = Rat {
        num: crate::poly::poly_mul(t, &trig.s1.num, &trig.s3.num),
        den: crate::poly::poly_mul(t, &trig.s1.den, &trig.s3.den),
    };
    let r_rat = rat_add(t, &s2sq, &rat_neg(t, &rat_scale_c(t, &s1s3, &four)));

    // The 15 quartic monomials X0^a X1^b X2^c, a+b+c=4.
    let monos: Vec<(usize, usize, usize)> = (0..=4)
        .flat_map(|a| (0..=4 - a).map(move |b| (a, b, 4 - a - b)))
        .collect();
    assert_eq!(monos.len(), 15);

    // For each monomial: Q_m = P_0^a P_1^b P_2^c, reduced mod G.
    let mut remainders: Vec<Vec<Rat>> = Vec::with_capacity(15);
    for &(a, b, c) in &monos {
        let mut q: BiPoly = BTreeMap::new();
        q.insert((0, 0), t.one());
        for _ in 0..a {
            q = bipoly_mul(t, &q, &p[0]);
        }
        for _ in 0..b {
            q = bipoly_mul(t, &q, &p[1]);
        }
        for _ in 0..c {
            q = bipoly_mul(t, &q, &p[2]);
        }
        // As a Z-polynomial (Z-coefficients = polynomials in t).
        let max_z = q.keys().map(|k| k.1).max().unwrap_or(0);
        let max_t = q.keys().map(|k| k.0).max().unwrap_or(0);
        let mut zpoly: Vec<Vec<El>> = Vec::new();
        for j in 0..=max_z {
            let mut v = vec![t.zero(); max_t + 1];
            for (&(i, jj), cv) in &q {
                if jj == j {
                    v[i] = t.add(&v[i], cv);
                }
            }
            trim(t, &mut v);
            zpoly.push(v);
        }
        let rem = reduce_mod_true_quartic(t, &zpoly, &p_rat, &q_rat, &r_rat);
        remainders.push(rem);
    }

    // Rows: for each Z-degree j < 4 and t-power l, the cleared equation
    // sum_m a_m * num_m * (D_j / den_m) has zero t^l coefficient.
    let mut rows: Vec<Vec<El>> = Vec::new();
    for j in 0..4 {
        let mut dden: Vec<El> = vec![t.one()];
        for m in 0..15 {
            let d = remainders[m]
                .get(j)
                .map(|r| r.den.clone())
                .unwrap_or_else(|| vec![t.one()]);
            dden = crate::poly::poly_mul(t, &dden, &d);
        }
        let mut terms: Vec<Vec<El>> = Vec::with_capacity(15);
        for m in 0..15 {
            let (num_v, den_v) = match remainders[m].get(j) {
                Some(r) => (r.num.clone(), r.den.clone()),
                None => (vec![t.zero()], vec![t.one()]),
            };
            let dfrac = div_poly_exact(t, &dden, &den_v);
            let term = crate::poly::poly_mul(t, &num_v, &dfrac);
            terms.push(term);
        }
        let maxdeg = terms
            .iter()
            .map(|v| v.len().saturating_sub(1))
            .max()
            .unwrap_or(0);
        for l in 0..=maxdeg {
            let row: Vec<El> = terms
                .iter()
                .map(|v| v.get(l).cloned().unwrap_or_else(|| t.zero()))
                .collect();
            rows.push(row);
        }
    }
    let basis = nullspace_t(t, &rows, 15);
    basis
        .iter()
        .map(|x| {
            let mut arr: [El; 15] = std::array::from_fn(|_| t.zero());
            for i in 0..15 {
                arr[i] = x[i].clone();
            }
            arr
        })
        .collect()
}

/// Integer gcd, for the difference-lattice index diagnostic.
fn int_gcd(mut a: i64, mut b: i64) -> i64 {
    if a < 0 {
        a = -a;
    }
    if b < 0 {
        b = -b;
    }
    while b != 0 {
        let r = a % b;
        a = b;
        b = r;
    }
    a
}

/// Integer power of a tower element: nonnegative exponents via `pow`,
/// negative ones via `inv` of the positive power.
fn pow_el(t: &Tower, a: &El, e: i64) -> El {
    if e >= 0 {
        t.pow(a, e as u64)
    } else {
        t.inv(&t.pow(a, (-e) as u64))
    }
}

/// Diagonal monomial h-search for the stage-3 proportionality of an image
/// quartic (T-706). Convention (model.rs): `frob_proportional` returns the
/// ratio with G'^47(h.X) = ratio*G'(X), where `frob_poly` raises every
/// coefficient to the 47th power and `subst` maps X_s to the linear form in
/// row s of h. For h = diag(l0, l1, l2) the condition per monomial e of G'
/// is
///
///     c_e = c * c_e^47 * l0^e0 * l1^e1 * l2^e2      (one global scalar c),
///
/// equivalently, with u_e := c_e / c_e^47 and a pivot e0,
///
///     u_e / u_e0 = l^(e - e0),                      (c drops out).
///
/// Since every monomial of a homogeneous quartic has total degree 4, scaling
/// h by mu scales both sides uniformly by mu^4, so the solution set is
/// closed under scaling and l0 = 1 is WLOG for any invertible h (a singular
/// h dies at the stage-4 inverse anyway); for a non-homogeneous support
/// l0 = 1 is a restriction, not a normalization (diagnosed, not gated).
/// The (e1, e2) projection is injective on total-degree-4 monomials
/// (e0 = 4 - e1 - e2), so every difference e - e0 lives in Z^2 as a nonzero
/// vector. If two difference vectors form a unimodular basis (|det| = 1),
/// integer Cramer on the row system
///
///     [[db1, dc1], [db2, dc2]] * (log l1, log l2)^T = (log R1, log R2)^T
///
/// (D = db1*dc2 - dc1*db2 = +-1) yields
///
///     l1 = R1^(dc2/D) * R2^(-dc1/D),   l2 = R1^(-db2/D) * R2^(db1/D),
///
/// as integer powers (negative via `inv`) of the two ratios R_e = u_e/u_e0 --
/// no discrete log and no root extraction, whose exponents would involve
/// the unknown factorization of 47^28 - 1. Because the basis is unimodular
/// the two relations determine (l1, l2) uniquely, so verifying every
/// remaining relation exactly in F_{47^28} is conclusive: pass => a diagonal
/// solution exists and is found; fail => none exists in this ansatz.
/// Improper difference lattice (no unimodular pair): diagnostics only,
/// None -- a proper sublattice admits solution cosets differing by
/// Hom(Z^2/L, F*) and a two-relation construction would not be decisive.
pub fn diagonal_h_from_quartic(t: &Tower, g_poly: &Poly) -> Option<Mat3> {
    let support: Vec<((usize, usize, usize), El)> =
        g_poly.iter().map(|(e, c)| (*e, c.clone())).collect();
    if support.len() < 2 {
        println!(
            "  diag: support size {} < 2: no relation to solve",
            support.len()
        );
        return None;
    }
    let degrees: Vec<usize> = support.iter().map(|(e, _)| e.0 + e.1 + e.2).collect();
    let homogeneous = degrees.iter().all(|&d| d == degrees[0]);
    println!(
        "  diag: support = {:?}, total degrees = {:?}{}",
        support.iter().map(|(e, _)| *e).collect::<Vec<_>>(),
        degrees,
        if homogeneous {
            String::new()
        } else {
            " (NOT homogeneous: l0=1 is a restriction, not WLOG)".to_string()
        }
    );

    // u_e = c_e / c_e^47; pivot e0 = support[0] (BTreeMap order, so
    // deterministic); the global scalar is c = u_e0; R_e = u_e / u_e0.
    let u = |c: &El| t.mul(c, &t.inv(&t.pow(c, 47)));
    let e0 = support[0].0;
    let u0 = u(&support[0].1);
    let r: Vec<El> = support
        .iter()
        .map(|(_, c)| t.mul(&u(c), &t.inv(&u0)))
        .collect();
    // Difference vectors in (b, c) = (e1, e2) coordinates; all components
    // are in [-4, 4] for a total-degree-4 support.
    let d: Vec<(i64, i64)> = support
        .iter()
        .map(|(e, _)| {
            (
                e.1 as i64 - e0.1 as i64,
                e.2 as i64 - e0.2 as i64,
            )
        })
        .collect();

    // First unimodular pair of difference vectors. The pivot has d = 0 and
    // pairs with det 0, so pairs among indices 1.. are the only candidates.
    let mut pair: Option<(usize, usize)> = None;
    for i in 1..support.len() {
        for j in (i + 1)..support.len() {
            let det = d[i].0 * d[j].1 - d[j].0 * d[i].1;
            if det == 1 || det == -1 {
                pair = Some((i, j));
                break;
            }
        }
        if pair.is_some() {
            break;
        }
    }
    let Some((i1, i2)) = pair else {
        // Improper difference lattice: the gcd of the 2x2 minors is the
        // index of the lattice generated by the differences in Z^2.
        let mut g = 0i64;
        for i in 1..support.len() {
            for j in (i + 1)..support.len() {
                g = int_gcd(g, d[i].0 * d[j].1 - d[j].0 * d[i].1);
            }
        }
        println!(
            "  diag: no unimodular difference pair; differences = {:?}; lattice index (gcd of 2x2 minors) = {g}",
            &d[1..]
        );
        return None;
    };

    // Integer Cramer on the row system: A = [[db1, dc1], [db2, dc2]],
    // D = det A = +-1, A^{-1} = (1/D)[[dc2, -dc1], [-db2, db1]].
    let (db1, dc1) = d[i1];
    let (db2, dc2) = d[i2];
    let det = db1 * dc2 - dc1 * db2;
    let l1 = t.mul(
        &pow_el(t, &r[i1], dc2 / det),
        &pow_el(t, &r[i2], -dc1 / det),
    );
    let l2 = t.mul(
        &pow_el(t, &r[i1], -db2 / det),
        &pow_el(t, &r[i2], db1 / det),
    );
    if t.is_zero(&l1) || t.is_zero(&l2) {
        println!("  diag: solved l is zero - impossible, internal error");
        return None;
    }

    // Exact verification of every relation in F_{47^28} (conclusive: the
    // two unimodular relations determined (l1, l2) uniquely).
    for k in 0..support.len() {
        let lhs = t.mul(&pow_el(t, &l1, d[k].0), &pow_el(t, &l2, d[k].1));
        if lhs != r[k] {
            println!(
                "  diag: relation failed at monomial {:?} (difference {:?}); solved l = ({:?}, {:?})",
                support[k].0, d[k], l1, l2
            );
            return None;
        }
    }

    println!(
        "  diag: diagonal solution found (pivot {:?}; l1 = {:?}, l2 = {:?}; all {} relations verified)",
        e0, l1, l2, support.len()
    );
    let mut h: Mat3 = std::array::from_fn(|_| std::array::from_fn(|_| t.zero()));
    h[0][0] = t.one();
    h[1][1] = l1;
    h[2][2] = l2;
    Some(h)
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

    /// Full Route-B pipeline for one candidate (T-167): numerators with the
    /// dim-3 checkpoint, elimination to the image plane quartic, the
    /// Frobenius-proportionality check (h = identity when G'^47 ∝ G'), the
    /// Hilbert-90 descent (n = 7 first, else 28), and the frozen-count
    /// comparison [41, 2267, 103469] / #Jac = 90523. Prints every stage and
    /// returns a one-line verdict.
    fn run_count_pipeline(
        t: &Tower,
        ctx: &crate::pairing_dictionary::Ctx,
        index: usize,
    ) -> String {
        use crate::count::{count_quartic_fibre, QuarticTerms};
        use crate::ff::{PrimeField, SmallExt};
        use crate::instance::{EXPECTED_COUNTS, EXPECTED_J_ORDER};
        use crate::model::{descend_pub, frob_proportional, Poly, Mat3};
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, trigonal_construct,
        };
        use crate::zeta::zeta_from_counts;

        let pairing = pairings6()[index];
        println!("candidate {index}: {pairing:?}");
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let rulings = rulings_construct(t, &model, &ctx.points);
        let trig = trigonal_construct(t, &ctx.b, &model, &rulings[0]);

        // Stage 1: holomorphic numerators (dim-3 checkpoint).
        let numerators = holomorphic_numerators(t, &trig.equation, &trig);
        println!("  stage 1: numerator dim = {}", numerators.len());
        if numerators.len() != 3 {
            return format!("candidate {index}: STOP numerator dim {}", numerators.len());
        }
        let p: [BiPoly; 3] = [
            numerators[0].clone(),
            numerators[1].clone(),
            numerators[2].clone(),
        ];

        // Stage 2: elimination to the image plane quartic.
        let kernel = eliminate_image_quartic(t, &p, &trig);
        println!("  stage 2: elimination kernel dim = {}", kernel.len());
        if kernel.is_empty() {
            return format!("candidate {index}: STOP empty elimination kernel");
        }
        let monos: Vec<(usize, usize, usize)> = (0..=4)
            .flat_map(|a| (0..=4 - a).map(move |b| (a, b, 4 - a - b)))
            .collect();
        let mut g_poly: Poly = Poly::new();
        for (m, coef) in kernel[0].iter().enumerate() {
            if !t.is_zero(coef) {
                g_poly.insert(monos[m], coef.clone());
            }
        }
        let max_deg = g_poly.keys().map(|e| e.0 + e.1 + e.2).max().unwrap_or(0);
        println!("  stage 2: image quartic degree = {max_deg}");
        if max_deg != 4 {
            return format!("candidate {index}: STOP image degree {max_deg}");
        }

        // Stage 3: Frobenius proportionality with h = identity.
        let h_ident: Mat3 = std::array::from_fn(|i| {
            std::array::from_fn(|j| {
                if i == j {
                    t.one()
                } else {
                    t.zero()
                }
            })
        });
        match frob_proportional(t, &g_poly, &h_ident) {
            Some(ratio) if !t.is_zero(&ratio) => {
                println!("  stage 3: G'^47 proportional to G' (h = identity works)");
            }
            _ => {
                return format!(
                    "candidate {index}: STOP G'^47 not proportional to G' with h = identity"
                );
            }
        }

        // Stage 4: Hilbert-90 descent (n = 7 first, else 28).
        let mut descended: Option<std::collections::BTreeMap<(usize, usize, usize), u64>> = None;
        for n in [7usize, 28] {
            match descend_pub(t, &g_poly, &h_ident, n) {
                Some((g0, _pm)) => {
                    println!("  stage 4: descent succeeded with n = {n}");
                    descended = Some(g0);
                    break;
                }
                None => println!("  stage 4: descent failed with n = {n}"),
            }
        }
        let Some(g0) = descended else {
            return format!("candidate {index}: STOP descent failed");
        };

        // Stage 5: counts over F_47^k and the Jacobian order.
        let terms: QuarticTerms = g0
            .iter()
            .map(|(e, c)| ((e.0 as u64, e.1 as u64, e.2 as u64), *c))
            .collect();
        let pf = PrimeField::new(47);
        let mut counts = [0u64; 3];
        for k in 1..=3 {
            let fld = SmallExt::new(&pf, k);
            counts[k - 1] = count_quartic_fibre(&fld, &terms);
        }
        let z = zeta_from_counts(
            47,
            [counts[0] as i128, counts[1] as i128, counts[2] as i128],
        );
        let match_counts = counts == EXPECTED_COUNTS;
        let match_j = z.order == EXPECTED_J_ORDER;
        println!(
            "  stage 5: counts = {counts:?}, frozen = {EXPECTED_COUNTS:?}; #Jac = {}, frozen {EXPECTED_J_ORDER}",
            z.order
        );
        if match_counts && match_j {
            format!("candidate {index}: MATCH counts and #Jac — pi* candidate")
        } else {
            format!(
                "candidate {index}: no match (counts {} , #Jac {})",
                match_counts, match_j
            )
        }
    }

    /// Single-candidate pipeline (stage-by-stage output). The candidate index
    /// comes from the CPRIME_INDEX env var (default 5), so six candidates can
    /// run as parallel processes.
    #[test]
    #[ignore]
    fn cprime_count_pipeline_recon() {
        use crate::pairing_dictionary::build_context_with;
        let ctx = build_context_with(&[0usize, 1, 2, 4]);
        let index: usize = std::env::var("CPRIME_INDEX")
            .ok()
            .and_then(|s| s.parse().ok())
            .unwrap_or(5);
        let verdict = run_count_pipeline(&ctx.t, &ctx, index);
        println!("{verdict}");
    }

    /// The six corrected-alpha candidates {5,7,9,11,12,13}: name pi* by the
    /// frozen-count discriminator.
    #[test]
    #[ignore]
    fn cprime_count_all_six_recon() {
        use crate::pairing_dictionary::build_context_with;
        let ctx = build_context_with(&[0usize, 1, 2, 4]);
        let mut verdicts = Vec::new();
        for &index in &[5usize, 7, 9, 11, 12, 13] {
            let v = run_count_pipeline(&ctx.t, &ctx, index);
            println!("{v}");
            verdicts.push(v);
        }
        println!("=== six-candidate verdicts ===");
        for v in &verdicts {
            println!("{v}");
        }
    }

    /// Sigma-stability diagnostic (Frobenius-matrix search, T-706): test
    /// whether the 47th-power Frobenius on the tower acts on the 3-dim
    /// numerator space by a linear transition matrix h. If the polynomial
    /// identity sigma(P_i) = sum_j h_ij P_j holds over the tower, h is the
    /// descent candidate for stage 3 (`frob_proportional`) and stage 4
    /// (`descend_pub`); the round-trip reconstruction guards the solver.
    /// The candidate index comes from the CPRIME_INDEX env var (default 5).
    #[test]
    #[ignore]
    fn cprime_sigma_stability_recon() {
        use crate::count::{count_quartic_fibre, QuarticTerms};
        use crate::ff::{PrimeField, SmallExt};
        use crate::instance::{EXPECTED_COUNTS, EXPECTED_J_ORDER};
        use crate::model::{descend_pub, frob_proportional, Poly, Mat3};
        use crate::pairing_dictionary::build_context_with;
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, trigonal_construct,
        };
        use crate::zeta::zeta_from_counts;

        let ctx = build_context_with(&[0usize, 1, 2, 4]);
        let t = &ctx.t;
        let index: usize = std::env::var("CPRIME_INDEX")
            .ok()
            .and_then(|s| s.parse().ok())
            .unwrap_or(5);
        let pairing = pairings6()[index];
        println!("candidate {index}: {pairing:?}");
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let rulings = rulings_construct(t, &model, &ctx.points);
        let trig = trigonal_construct(t, &ctx.b, &model, &rulings[0]);

        // Stage 1: holomorphic numerators (dim-3 checkpoint).
        let numerators = holomorphic_numerators(t, &trig.equation, &trig);
        println!("  stage 1: numerator dim = {}", numerators.len());
        if numerators.len() != 3 {
            println!(
                "verdict: candidate {index}: STOP numerator dim {}",
                numerators.len()
            );
            return;
        }
        let p: [BiPoly; 3] = [
            numerators[0].clone(),
            numerators[1].clone(),
            numerators[2].clone(),
        ];

        // Sigma-stability: solve sigma(P_i) = sum_j h_ij P_j over the tower.
        let mut h: Mat3 = std::array::from_fn(|_| std::array::from_fn(|_| t.zero()));
        let mut stable = true;
        for i in 0..3 {
            let sp = sigma_bipoly(t, &p[i]);
            let coeffs = match express_in_span(t, &p, &sp) {
                Some(c) => c,
                None => {
                    println!(
                        "  sigma-stability: sigma(P{i}) NOT in the numerator span over the tower"
                    );
                    stable = false;
                    break;
                }
            };
            for j in 0..3 {
                h[i][j] = coeffs[j].clone();
            }
            // Round-trip: rebuild sum_j h_ij P_j and compare monomial-wise.
            let mut recon: BiPoly = BTreeMap::new();
            for j in 0..3 {
                for (m, c) in &p[j] {
                    let e = recon.entry(*m).or_insert_with(|| t.zero());
                    *e = t.add(e, &t.mul(&h[i][j], c));
                    if t.is_zero(e) {
                        recon.remove(m);
                    }
                }
            }
            if recon != sp {
                println!("  sigma-stability: round-trip mismatch for sigma(P{i}) (solver bug?)");
                stable = false;
                break;
            }
        }
        if !stable {
            println!(
                "verdict: candidate {index}: sigma-stability FAILS (identity ansatz already 0-for-6)"
            );
            println!("next fallback: direct proportionality solve, then monomial-subgroup search");
            return;
        }
        println!("  sigma-stability: all three numerators sigma-stable; h extracted");
        let mut fp_entries = 0usize;
        for i in 0..3 {
            for j in 0..3 {
                if t.pow(&h[i][j], 47) == h[i][j] {
                    fp_entries += 1;
                }
            }
        }
        println!("  h: {fp_entries}/9 entries already F_47-rational");

        // Stage 2: elimination to the image quartic (as run_count_pipeline).
        let kernel = eliminate_image_quartic(t, &p, &trig);
        println!("  stage 2: elimination kernel dim = {}", kernel.len());
        if kernel.is_empty() {
            println!("verdict: candidate {index}: STOP empty elimination kernel");
            return;
        }
        let monos: Vec<(usize, usize, usize)> = (0..=4)
            .flat_map(|a| (0..=4 - a).map(move |b| (a, b, 4 - a - b)))
            .collect();
        let mut g_poly: Poly = Poly::new();
        for (m, coef) in kernel[0].iter().enumerate() {
            if !t.is_zero(coef) {
                g_poly.insert(monos[m], coef.clone());
            }
        }
        let max_deg = g_poly.keys().map(|e| e.0 + e.1 + e.2).max().unwrap_or(0);
        println!("  stage 2: image quartic degree = {max_deg}");
        if max_deg != 4 {
            println!("verdict: candidate {index}: STOP image degree {max_deg}");
            return;
        }

        // Stage 3: proportionality with the sigma-transition h (h transposed
        // as the cheap convention fallback).
        let h_t: Mat3 = std::array::from_fn(|i| std::array::from_fn(|j| h[j][i].clone()));
        let h_use: Mat3 = if frob_proportional(t, &g_poly, &h).is_some() {
            println!("  stage 3: G'^47 proportional to G' with h = sigma-transition matrix");
            h
        } else if frob_proportional(t, &g_poly, &h_t).is_some() {
            println!("  stage 3: G'^47 proportional to G' with h transposed (convention fallback)");
            h_t
        } else {
            println!("  stage 3: STOP sigma-stable h still not proportional (both conventions)");
            println!("verdict: candidate {index}: STOP sigma-stability passes, proportionality fails");
            return;
        };

        // Stage 4: Hilbert-90 descent (n = 7 first, else 28).
        let mut descended: Option<std::collections::BTreeMap<(usize, usize, usize), u64>> = None;
        for n in [7usize, 28] {
            match descend_pub(t, &g_poly, &h_use, n) {
                Some((g0, _pm)) => {
                    println!("  stage 4: descent succeeded with n = {n}");
                    descended = Some(g0);
                    break;
                }
                None => println!("  stage 4: descent failed with n = {n}"),
            }
        }
        let Some(g0) = descended else {
            println!("verdict: candidate {index}: STOP descent failed");
            return;
        };

        // Stage 5: counts over F_47^k and the Jacobian order.
        let terms: QuarticTerms = g0
            .iter()
            .map(|(e, c)| ((e.0 as u64, e.1 as u64, e.2 as u64), *c))
            .collect();
        let pf = PrimeField::new(47);
        let mut counts = [0u64; 3];
        for k in 1..=3 {
            let fld = SmallExt::new(&pf, k);
            counts[k - 1] = count_quartic_fibre(&fld, &terms);
        }
        let z = zeta_from_counts(
            47,
            [counts[0] as i128, counts[1] as i128, counts[2] as i128],
        );
        let match_counts = counts == EXPECTED_COUNTS;
        let match_j = z.order == EXPECTED_J_ORDER;
        println!(
            "  stage 5: counts = {counts:?}, frozen = {EXPECTED_COUNTS:?}; #Jac = {}, frozen {EXPECTED_J_ORDER}",
            z.order
        );
        if match_counts && match_j {
            println!("verdict: candidate {index}: MATCH counts and #Jac - pi* candidate (sigma-stable h)");
        } else {
            println!(
                "verdict: candidate {index}: no match (counts {match_counts}, #Jac {match_j})"
            );
        }
    }

    /// Direct structural search for the transition matrix h in the descent
    /// contract G'^47(h.X) = lambda*G'(X) (T-706): after the identity ansatz
    /// (recon7) and strict sigma-stability both failed 0-for-6 family-wide,
    /// search the cheapest family first — permutation matrices
    /// h[s] = Y^{pi(s)}, which have ZERO unknowns to solve:
    /// frob_proportional checks the coefficient equations directly for each
    /// of the 6 permutations pi. On success, run the rest of the descent
    /// chain: descend_pub for n = 7/28, then the frozen stage-5 counts
    /// [41, 2267, 103469] and #Jac 90523.
    ///
    /// Ignored; run one candidate at a time with CPRIME_INDEX via exp compute
    /// on the build-out binary (see cprime_sigma_stability_recon for the
    /// invocation pattern).
    #[test]
    #[ignore]
    fn cprime_h_perm_search_recon() {
        use crate::count::{count_quartic_fibre, QuarticTerms};
        use crate::ff::{PrimeField, SmallExt};
        use crate::instance::{EXPECTED_COUNTS, EXPECTED_J_ORDER};
        use crate::model::{descend_pub, frob_proportional, Poly, Mat3};
        use crate::pairing_dictionary::build_context_with;
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, trigonal_construct,
        };
        use crate::zeta::zeta_from_counts;

        let ctx = build_context_with(&[0usize, 1, 2, 4]);
        let t = &ctx.t;
        let index: usize = std::env::var("CPRIME_INDEX")
            .ok()
            .and_then(|s| s.parse().ok())
            .unwrap_or(5);
        let pairing = pairings6()[index];
        println!("candidate {index}: {pairing:?}");
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let rulings = rulings_construct(t, &model, &ctx.points);
        let trig = trigonal_construct(t, &ctx.b, &model, &rulings[0]);

        // Stage 1: holomorphic numerators (dim-3 checkpoint).
        let numerators = holomorphic_numerators(t, &trig.equation, &trig);
        println!("  stage 1: numerator dim = {}", numerators.len());
        if numerators.len() != 3 {
            println!(
                "verdict: candidate {index}: STOP numerator dim {}",
                numerators.len()
            );
            return;
        }
        let p: [BiPoly; 3] = [
            numerators[0].clone(),
            numerators[1].clone(),
            numerators[2].clone(),
        ];

        // Stage 2: elimination to the image plane quartic.
        let kernel = eliminate_image_quartic(t, &p, &trig);
        println!("  stage 2: elimination kernel dim = {}", kernel.len());
        if kernel.is_empty() {
            println!("verdict: candidate {index}: STOP empty elimination kernel");
            return;
        }
        let monos: Vec<(usize, usize, usize)> = (0..=4)
            .flat_map(|a| (0..=4 - a).map(move |b| (a, b, 4 - a - b)))
            .collect();
        let mut g_poly: Poly = Poly::new();
        for (m, coef) in kernel[0].iter().enumerate() {
            if !t.is_zero(coef) {
                g_poly.insert(monos[m], coef.clone());
            }
        }
        let max_deg = g_poly.keys().map(|e| e.0 + e.1 + e.2).max().unwrap_or(0);
        println!("  stage 2: image quartic degree = {max_deg}");
        if max_deg != 4 {
            println!("verdict: candidate {index}: STOP image degree {max_deg}");
            return;
        }

        // Stage 3: permutation-matrix search for h. Convention: subst maps
        // X_s to the linear form in row s of h, so h[s][pi(s)] = 1 gives
        // X_s |-> Y_{pi(s)}.
        let perms: [[usize; 3]; 6] = [
            [0, 1, 2],
            [0, 2, 1],
            [1, 0, 2],
            [1, 2, 0],
            [2, 0, 1],
            [2, 1, 0],
        ];
        let mut h_found: Option<Mat3> = None;
        for perm in perms {
            let h: Mat3 = std::array::from_fn(|s| {
                std::array::from_fn(|j| {
                    if perm[s] == j {
                        t.one()
                    } else {
                        t.zero()
                    }
                })
            });
            let label = format!("{perm:?}");
            match frob_proportional(t, &g_poly, &h) {
                Some(ratio) if !t.is_zero(&ratio) => {
                    println!("  stage 3: h = permutation {label} works (ratio nonzero)");
                    h_found = Some(h);
                    break;
                }
                Some(_) => println!("  stage 3: permutation {label}: ratio is zero (skip)"),
                None => println!("  stage 3: permutation {label}: not proportional"),
            }
        }
        let Some(h_use) = h_found else {
            println!(
                "verdict: candidate {index}: STOP permutation h 0-for-6; next: diagonal monomial solve, then Track B (Frobenius-orbit label action)"
            );
            return;
        };

        // Stage 4: Hilbert-90 descent (n = 7 first, else 28).
        let mut descended: Option<std::collections::BTreeMap<(usize, usize, usize), u64>> = None;
        for n in [7usize, 28] {
            match descend_pub(t, &g_poly, &h_use, n) {
                Some((g0, _pm)) => {
                    println!("  stage 4: descent succeeded with n = {n}");
                    descended = Some(g0);
                    break;
                }
                None => println!("  stage 4: descent failed with n = {n}"),
            }
        }
        let Some(g0) = descended else {
            println!("verdict: candidate {index}: STOP descent failed");
            return;
        };

        // Stage 5: counts over F_47^k and the Jacobian order.
        let terms: QuarticTerms = g0
            .iter()
            .map(|(e, c)| ((e.0 as u64, e.1 as u64, e.2 as u64), *c))
            .collect();
        let pf = PrimeField::new(47);
        let mut counts = [0u64; 3];
        for k in 1..=3 {
            let fld = SmallExt::new(&pf, k);
            counts[k - 1] = count_quartic_fibre(&fld, &terms);
        }
        let z = zeta_from_counts(
            47,
            [counts[0] as i128, counts[1] as i128, counts[2] as i128],
        );
        let match_counts = counts == EXPECTED_COUNTS;
        let match_j = z.order == EXPECTED_J_ORDER;
        println!(
            "  stage 5: counts = {counts:?}, frozen = {EXPECTED_COUNTS:?}; #Jac = {}, frozen {EXPECTED_J_ORDER}",
            z.order
        );
        if match_counts && match_j {
            println!("verdict: candidate {index}: MATCH counts and #Jac - pi* candidate (permutation h)");
        } else {
            println!(
                "verdict: candidate {index}: no match (counts {match_counts}, #Jac {match_j})"
            );
        }
    }

    /// Known-answer self-test of `diagonal_h_from_quartic`. Positive case:
    /// support {(4,0,0), (2,1,1), (1,1,2)} with deterministic nonzero
    /// coefficients. With pivot (1,1,2) (the smallest BTreeMap key) the
    /// (b,c)-difference vectors are (0,-1) and (-1,-2), det -1, so the
    /// unimodular-Cramer path must fire; (l1, l2) is derived independently
    /// by division (l2 = 1/R1, l1 = R1^2/R2 with R1 = u(2,1,1)/u(1,1,2),
    /// R2 = u(4,0,0)/u(1,1,2)) and the solver must recover exactly that h,
    /// confirmed by `frob_proportional` (independent code path). Negative
    /// case: monomial (3,1,0) has difference (0,-2) from the pivot, so
    /// consistency would require r3 = l2^-2; with a coefficient whose
    /// relation is inconsistent the solver must return None and
    /// `frob_proportional` must reject as well.
    #[test]
    fn diagonal_h_solver_selftest() {
        let t = &Tower::new();
        let ce = |j: u64| -> El {
            (0..28)
                .map(|k| ((k as u64 * 13 + 5 * j + 7) % 47) as u64)
                .collect()
        };
        let mut poly: Poly = Poly::new();
        poly.insert((4, 0, 0), ce(1));
        poly.insert((2, 1, 1), ce(2));
        poly.insert((1, 1, 2), ce(3));

        // Independent derivation of (l1, l2) from the two relations.
        let u = |c: &El| t.mul(c, &t.inv(&t.pow(c, 47)));
        let u0 = u(&poly[&(1, 1, 2)]);
        let r1 = t.mul(&u(&poly[&(2, 1, 1)]), &t.inv(&u0)); // = l2^-1
        let r2 = t.mul(&u(&poly[&(4, 0, 0)]), &t.inv(&u0)); // = l1^-1 l2^-2
        let l2 = t.inv(&r1);
        let l1 = t.mul(&t.mul(&r1, &r1), &t.inv(&r2));

        let h = diagonal_h_from_quartic(t, &poly)
            .unwrap_or_else(|| panic!("solver rejected the known-answer positive case"));
        assert!(h[0][0] == t.one(), "h00 != 1");
        assert!(h[1][1] == l1, "l1 mismatch");
        assert!(h[2][2] == l2, "l2 mismatch");
        for (s, row) in h.iter().enumerate() {
            for (j, x) in row.iter().enumerate() {
                if s != j {
                    assert!(t.is_zero(x), "off-diagonal ({s},{j}) nonzero");
                }
            }
        }
        assert!(
            crate::model::frob_proportional(t, &poly, &h).is_some(),
            "frob_proportional rejects the recovered h"
        );

        // Negative case: assert the fixture is inconsistent, then the
        // solver and frob_proportional must both reject.
        let c4 = t.from_u64(5);
        let u4 = t.mul(&c4, &t.inv(&t.pow(&c4, 47)));
        let r3 = t.mul(&u4, &t.inv(&u0));
        let l2_inv_sq = t.inv(&t.mul(&l2, &l2));
        assert!(
            r3 != l2_inv_sq,
            "negative-case fixture accidentally consistent (c=5, monomial (3,1,0))"
        );
        poly.insert((3, 1, 0), c4);
        assert!(
            diagonal_h_from_quartic(t, &poly).is_none(),
            "solver accepted an inconsistent fourth monomial"
        );
        assert!(
            crate::model::frob_proportional(t, &poly, &h).is_none(),
            "frob_proportional accepts the inconsistent fourth monomial"
        );
    }

    /// Diagonal monomial h-search recon (T-706): candidate CPRIME_INDEX,
    /// stage-3 proportionality G'^47(h.X) = ratio*G'(X) with h = diag(1,
    /// l1, l2) solved by integer Cramer on the (b,c)-difference lattice of
    /// the image quartic (no discrete log, no root extraction; see
    /// diagonal_h_from_quartic). Identity ansatz was 0-for-6 (recon7) and
    /// permutation 0-for-6 for candidate 5; the diagonal family is the next
    /// cheapest. On stage-3 success the run continues through descend_pub
    /// (n in [7,28]) and the frozen counts [41, 2267, 103469] / #Jac 90523.
    /// Launch on the build-out binary:
    ///   exp compute -- env CPRIME_INDEX=<i> <binary> \
    ///     canonical_embedding::tests::cprime_h_diagonal_search_recon \
    ///     --exact --ignored --nocapture
    #[test]
    #[ignore]
    fn cprime_h_diagonal_search_recon() {
        use crate::count::{count_quartic_fibre, QuarticTerms};
        use crate::ff::{PrimeField, SmallExt};
        use crate::instance::{EXPECTED_COUNTS, EXPECTED_J_ORDER};
        use crate::model::{descend_pub, frob_proportional, Poly};
        use crate::pairing_dictionary::build_context_with;
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, trigonal_construct,
        };
        use crate::zeta::zeta_from_counts;

        let ctx = build_context_with(&[0usize, 1, 2, 4]);
        let t = &ctx.t;
        let index: usize = std::env::var("CPRIME_INDEX")
            .ok()
            .and_then(|s| s.parse().ok())
            .unwrap_or(5);
        let pairing = pairings6()[index];
        println!("candidate {index}: {pairing:?}");
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let rulings = rulings_construct(t, &model, &ctx.points);
        let trig = trigonal_construct(t, &ctx.b, &model, &rulings[0]);

        // Stage 1: holomorphic numerators (dim-3 checkpoint).
        let numerators = holomorphic_numerators(t, &trig.equation, &trig);
        println!("  stage 1: numerator dim = {}", numerators.len());
        if numerators.len() != 3 {
            println!(
                "verdict: candidate {index}: STOP numerator dim {}",
                numerators.len()
            );
            return;
        }
        let p: [BiPoly; 3] = [
            numerators[0].clone(),
            numerators[1].clone(),
            numerators[2].clone(),
        ];

        // Stage 2: elimination to the image plane quartic.
        let kernel = eliminate_image_quartic(t, &p, &trig);
        println!("  stage 2: elimination kernel dim = {}", kernel.len());
        if kernel.is_empty() {
            println!(
                "verdict: candidate {index}: STOP empty elimination kernel"
            );
            return;
        }
        let monos: Vec<(usize, usize, usize)> = (0..=4)
            .flat_map(|a| (0..=4 - a).map(move |b| (a, b, 4 - a - b)))
            .collect();
        let mut g_poly: Poly = Poly::new();
        for (m, coef) in kernel[0].iter().enumerate() {
            if !t.is_zero(coef) {
                g_poly.insert(monos[m], coef.clone());
            }
        }
        let max_deg = g_poly.keys().map(|e| e.0 + e.1 + e.2).max().unwrap_or(0);
        println!("  stage 2: image quartic degree = {max_deg}");
        if max_deg != 4 {
            println!(
                "verdict: candidate {index}: STOP image degree {max_deg}"
            );
            return;
        }

        // Stage 3: diagonal monomial h-search (l0 = 1 WLOG for a
        // homogeneous quartic). The solver verifies every relation exactly
        // and prints support / lattice diagnostics.
        let h_found = diagonal_h_from_quartic(t, &g_poly);
        let Some(h_use) = h_found else {
            println!(
                "verdict: candidate {index}: STOP diagonal h (l0=1 ansatz) no solution; next: Track B (Frobenius-orbit label action + sigma(I)=I diagnostic)"
            );
            return;
        };
        // Independent gate: re-run the stage-3 proportionality through
        // model.rs itself (the solver's verification is per-monomial).
        match frob_proportional(t, &g_poly, &h_use) {
            Some(ratio) if !t.is_zero(&ratio) => {
                println!("  stage 3: diagonal h confirmed by frob_proportional")
            }
            _ => {
                println!(
                    "verdict: candidate {index}: STOP diagonal h failed independent proportionality gate"
                );
                return;
            }
        }

        // Stage 4: Hilbert-90 descent (n = 7 first, else 28).
        let mut descended: Option<std::collections::BTreeMap<(usize, usize, usize), u64>> = None;
        for n in [7usize, 28] {
            match descend_pub(t, &g_poly, &h_use, n) {
                Some((g0, _pm)) => {
                    println!("  stage 4: descent succeeded with n = {n}");
                    descended = Some(g0);
                    break;
                }
                None => println!("  stage 4: descent failed with n = {n}"),
            }
        }
        let Some(g0) = descended else {
            println!("verdict: candidate {index}: STOP descent failed");
            return;
        };

        // Stage 5: counts over F_47^k and the Jacobian order.
        let terms: QuarticTerms = g0
            .iter()
            .map(|(e, c)| ((e.0 as u64, e.1 as u64, e.2 as u64), *c))
            .collect();
        let pf = PrimeField::new(47);
        let mut counts = [0u64; 3];
        for k in 1..=3 {
            let fld = SmallExt::new(&pf, k);
            counts[k - 1] = count_quartic_fibre(&fld, &terms);
        }
        let z = zeta_from_counts(
            47,
            [counts[0] as i128, counts[1] as i128, counts[2] as i128],
        );
        let match_counts = counts == EXPECTED_COUNTS;
        let match_j = z.order == EXPECTED_J_ORDER;
        println!(
            "  stage 5: counts = {counts:?}, frozen = {EXPECTED_COUNTS:?}; #Jac = {}, frozen {EXPECTED_J_ORDER}",
            z.order
        );
        if match_counts && match_j {
            println!(
                "verdict: candidate {index}: MATCH counts and #Jac - pi* candidate (diagonal h)"
            );
        } else {
            println!(
                "verdict: candidate {index}: no match (counts {match_counts}, #Jac {match_j})"
            );
        }
    }

    /// D1 coefficient-profile diagnostic (first step of the constructive
    /// route): for the image plane quartic G' (stage 2), whose coefficients
    /// live in F_{47^28}, test per nonzero coefficient (a) F_47-rationality
    /// (c^47 = c), (b) F_{47^7}-rationality (c^(47^7) = c) and (c) the
    /// Frobenius ratio c^47 / c. If G' lives in a smaller subfield, the
    /// h-search space shrinks accordingly; if the ratios are pairwise
    /// distinct (expected, since the identity ansatz failed) the
    /// non-rationality is genuinely coordinate-mixing and the constructive
    /// projective-equivalence solve must run over the full F_{47^28}.
    /// Informational only - no stage verdict.
    #[test]
    #[ignore]
    fn cprime_d1_coefficient_profile_recon() {
        use crate::pairing_dictionary::build_context_with;
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, trigonal_construct,
        };

        let ctx = build_context_with(&[0usize, 1, 2, 4]);
        let t = &ctx.t;
        let index: usize = std::env::var("CPRIME_INDEX")
            .ok()
            .and_then(|s| s.parse().ok())
            .unwrap_or(5);
        let pairing = pairings6()[index];
        println!("D1 coefficient profile, candidate {index}: {pairing:?}");
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let rulings = rulings_construct(t, &model, &ctx.points);
        let trig = trigonal_construct(t, &ctx.b, &model, &rulings[0]);

        // Stage 1: holomorphic numerators (dim-3 checkpoint).
        let numerators = holomorphic_numerators(t, &trig.equation, &trig);
        println!("  stage 1: numerator dim = {}", numerators.len());
        if numerators.len() != 3 {
            println!(
                "verdict: candidate {index}: D1 not applicable - numerator dim {}",
                numerators.len()
            );
            return;
        }
        let p: [BiPoly; 3] = [
            numerators[0].clone(),
            numerators[1].clone(),
            numerators[2].clone(),
        ];

        // Stage 2: elimination to the image plane quartic.
        let kernel = eliminate_image_quartic(t, &p, &trig);
        println!("  stage 2: elimination kernel dim = {}", kernel.len());
        if kernel.is_empty() {
            println!(
                "verdict: candidate {index}: D1 not applicable - empty elimination kernel"
            );
            return;
        }
        let monos: Vec<(usize, usize, usize)> = (0..=4)
            .flat_map(|a| (0..=4 - a).map(move |b| (a, b, 4 - a - b)))
            .collect();
        let mut g_poly: Poly = Poly::new();
        for (m, coef) in kernel[0].iter().enumerate() {
            if !t.is_zero(coef) {
                g_poly.insert(monos[m], coef.clone());
            }
        }
        let max_deg = g_poly.keys().map(|e| e.0 + e.1 + e.2).max().unwrap_or(0);
        println!(
            "  stage 2: image quartic degree = {max_deg}, nonzero coefficients = {}",
            g_poly.len()
        );
        if max_deg != 4 {
            println!(
                "verdict: candidate {index}: D1 not applicable - image degree {max_deg}"
            );
            return;
        }

        // D1: per-coefficient subfield profile.
        let e47 = 47u64;
        let e47_7 = 47u64.pow(7); // 506623120463
        let mut n_f47 = 0usize;
        let mut n_f47_7 = 0usize;
        let mut n_ratio_one = 0usize;
        let mut ratio_pattern: Option<El> = None;
        let mut ratios_agree = true;
        for (mono, c) in g_poly.iter() {
            let c47 = t.pow(c, e47);
            let f47 = t.is_zero(&t.sub(&c47, c));
            let c47_7 = t.pow(c, e47_7);
            let f47_7 = t.is_zero(&t.sub(&c47_7, c));
            let r = t.mul(&c47, &t.inv(c));
            let r_one = t.is_zero(&t.sub(&r, &t.one()));
            match &ratio_pattern {
                None => ratio_pattern = Some(r.clone()),
                Some(r0) => {
                    if !t.is_zero(&t.sub(&r, r0)) {
                        ratios_agree = false;
                    }
                }
            }
            if f47 {
                n_f47 += 1;
            }
            if f47_7 {
                n_f47_7 += 1;
            }
            if r_one {
                n_ratio_one += 1;
            }
            println!(
                "  coef {:?}: c[0..4] = {:?} | F47: {f47} | F47^7: {f47_7} | ratio==1: {r_one} | r[0..4] = {:?}",
                mono,
                &c[..4],
                &r[..4],
            );
        }
        let n = g_poly.len();
        println!(
            "  D1 summary: F47-rational {n_f47}/{n}; F47^7-rational {n_f47_7}/{n}; ratio==1 {n_ratio_one}/{n}; all ratios equal: {ratios_agree}"
        );
        if n_f47 == n {
            println!(
                "verdict: candidate {index}: G' is F47-rational - h-search reduces to PGL_3(F47)"
            );
        } else if n_f47_7 == n {
            println!(
                "verdict: candidate {index}: G' lives in F47^7 - h-search space shrinks to F47^7-linear maps"
            );
        } else {
            println!(
                "verdict: candidate {index}: no subfield shrink - constructive G' ~ f-bar solve over full F47^28"
            );
        }
    }

    /// Track B diagnostics (T-706): two structural probes for when the
    /// h-ansatz families (identity, permutation, diagonal monomial) are
    /// exhausted. Informational only - no stage verdict is produced.
    ///
    /// Part A - the sigma(I) = I check. The trigonal equation
    /// `Q(t, Z) = sum_i equation[i](t) * Z^i` (each `equation[i]` a
    /// polynomial in t with tower coefficients) generates the ideal I.
    /// sigma raises every tower coefficient to the 47th power and fixes
    /// (t, Z). sigma(I) = I iff sigma(Q) = A*Q for a unit A. Q is monic
    /// in Z (degree 4), so deg_Z(sigma(Q)) = 4 = deg_Z(A) + 4 forces
    /// deg_Z(A) = 0; sigma preserves t-degrees, so deg_t(A) = 0 too: A
    /// is a tower constant. It is pinned by any nonzero coefficient of
    /// `equation[4]` and verified coefficient-wise (sigma preserves
    /// equality, so congruence mod I is equality). Failure means the
    /// obstruction is structural: no transition matrix h can descend
    /// the model in the current coordinates.
    ///
    /// Part B - Frobenius-orbit structure: (1) the label action on the
    /// 36 even characteristics recovered from the theta tables (cycle
    /// structure of the index permutation, and the permutation induced
    /// on the unique stable Aronhold set - the pattern `build_x` uses);
    /// (2) Frobenius u -> u^47 on the six canonical points'
    /// u-coordinates: orbits inside the six-element set and
    /// F_47-rationality.
    #[test]
    #[ignore]
    fn cprime_trackb_diagnostics_recon() {
        use crate::model::all_aronhold_sets;
        use crate::pairing_dictionary::build_context_with;
        use crate::roots::es_values;
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, trigonal_construct,
        };
        use crate::tables::{formulas_dir, load};
        use crate::theta::{frobenius_label_action, theta_squares, Char};
        use std::sync::OnceLock;

        fn cycle_lengths(perm: &[usize]) -> Vec<usize> {
            let n = perm.len();
            let mut seen = vec![false; n];
            let mut out = Vec::new();
            for s in 0..n {
                if seen[s] {
                    continue;
                }
                let mut len = 0;
                let mut x = s;
                while !seen[x] {
                    seen[x] = true;
                    x = perm[x];
                    len += 1;
                }
                out.push(len);
            }
            out.sort_unstable();
            out
        }

        let ctx = build_context_with(&[0usize, 1, 2, 4]);
        let t = &ctx.t;
        let index: usize = std::env::var("CPRIME_INDEX")
            .ok()
            .and_then(|s| s.parse().ok())
            .unwrap_or(5);
        let pairing = pairings6()[index];
        println!("trackb diagnostics, candidate {index}: {pairing:?}");
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let rulings = rulings_construct(t, &model, &ctx.points);
        let trig = trigonal_construct(t, &ctx.b, &model, &rulings[0]);

        // ---- Part A: sigma(I) = I on trig.equation ----
        let frob = |el: &El| t.pow(el, 47);
        let mut a_pin: Option<El> = None;
        let mut ratios_agree = true;
        for coef in &trig.equation[4] {
            if t.is_zero(coef) {
                continue;
            }
            let ratio = t.mul(&frob(coef), &t.inv(coef));
            match &a_pin {
                None => a_pin = Some(ratio),
                Some(a) => {
                    if !t.is_zero(&t.sub(&ratio, a)) {
                        ratios_agree = false;
                    }
                }
            }
        }
        match a_pin {
            None => println!(
                "  part A: equation[4] vanishes - Q not monic in Z, criterion not applicable"
            ),
            Some(a) => {
                let a_is_one = t.is_zero(&t.sub(&a, &t.one()));
                let mut first_fail: Option<(usize, usize)> = None;
                for (i, eq) in trig.equation.iter().enumerate() {
                    for (j, coef) in eq.iter().enumerate() {
                        if !t.is_zero(&t.sub(&frob(coef), &t.mul(&a, coef))) {
                            if first_fail.is_none() {
                                first_fail = Some((i, j));
                            }
                        }
                    }
                }
                println!(
                    "  part A: sigma(eq4)/eq4 ratios agree = {ratios_agree}; A = 1: {a_is_one}"
                );
                match first_fail {
                    None => println!("  part A: sigma(I) = I PASSES coefficient-wise"),
                    Some((i, j)) => println!(
                        "  part A: sigma(I) = I FAILS at (Z^degree {i}, t^degree {j})"
                    ),
                }
            }
        }

        // ---- Part B1: Frobenius label action on theta characteristics ----
        static TB: OnceLock<(crate::tables::ThetaTables, Vec<El>)> = OnceLock::new();
        let (tables, es) = TB.get_or_init(|| {
            let tb = load(&formulas_dir()).expect("load theta tables");
            let es = es_values(t, 4);
            (tb, es)
        });
        let sq = theta_squares(t, tables, es);
        let act = frobenius_label_action(t, &sq).expect("label action not unique");
        println!(
            "  part B1: label-action g cycle lengths on 36 even characteristics: {:?}",
            cycle_lengths(&act.g)
        );
        let stable: Vec<[Char; 7]> = all_aronhold_sets()
            .iter()
            .filter(|m| {
                let img: std::collections::BTreeSet<Char> =
                    m.iter().map(|c| act.apply(c)).collect();
                let orig: std::collections::BTreeSet<Char> = m.iter().copied().collect();
                img == orig
            })
            .cloned()
            .collect();
        if stable.len() == 1 {
            let m = stable[0];
            let pi: Vec<usize> = m
                .iter()
                .map(|x| {
                    let gx = act.apply(x);
                    m.iter().position(|y| *y == gx).expect("g maps m to m")
                })
                .collect();
            println!(
                "  part B1: stable Aronhold set unique; induced pi cycle lengths: {:?}",
                cycle_lengths(&pi)
            );
        } else {
            println!(
                "  part B1: stable Aronhold sets = {} (build_x expects 1)",
                stable.len()
            );
        }

        // ---- Part B2: Frobenius on the six canonical u-coordinates ----
        let mut image: Vec<Option<usize>> = Vec::new();
        for pt in &ctx.points {
            let u47 = t.pow(&pt.u, 47);
            image.push(
                ctx.points
                    .iter()
                    .position(|q| t.is_zero(&t.sub(&u47, &q.u))),
            );
        }
        println!("  part B2: u -> u^47 lands at index {image:?} (None = outside the six)");
        let mut seen = vec![false; ctx.points.len()];
        let mut orbits: Vec<usize> = Vec::new();
        for s in 0..ctx.points.len() {
            if seen[s] {
                continue;
            }
            let mut len = 0;
            let mut x = s;
            while !seen[x] {
                seen[x] = true;
                len += 1;
                match image[x] {
                    Some(y) => x = y,
                    None => break,
                }
            }
            orbits.push(len);
        }
        orbits.sort_unstable();
        let fixed = image
            .iter()
            .zip(0..ctx.points.len())
            .filter(|(img, i)| img.as_ref() == Some(&i))
            .count();
        println!(
            "  part B2: Frobenius orbit lengths on the six points: {orbits:?}; F_47-fixed u's: {fixed}/6"
        );
    }

    /// fbar-only debug probe for the bitangent enumeration pipeline
    /// (bt_enumerate): skips stages 1-2 of the full recon, builds the
    /// theta-built X (fbar, F_47-rational, count-verified), enumerates its
    /// bitangent covectors over the tower, and demands (a) recovery of all
    /// seven stored BuiltX.bitangents and (b) exactly 28 enumerated
    /// covectors -- the A/A control of cprime_constructive_equivalence_recon
    /// in isolation. A smooth plane quartic has 28 bitangents over the
    /// splitting field; built.bitangents is a Frobenius-stable Aronhold
    /// subset of 7, so the old "7 == 7" count assertion was wrong (17:19
    /// PST log entry). Prints per-chart intermediates (resultant degree,
    /// F_q root count, square-test passes). Debug target for the 17:20
    /// bt_restrict fix and the bt_roots powmod fix.
    ///   exp compute -- env <binary> \
    ///     canonical_embedding::tests::bt_enumerate_fbar_control \
    ///     --exact --ignored --nocapture
    #[test]
    #[ignore]
    fn bt_enumerate_fbar_control() {
        use crate::model::{build_x, Poly};
        use crate::pairing_dictionary::build_context_with;
        use crate::tables::{formulas_dir, load};

        let ctx = build_context_with(&[0usize, 1, 2, 4]);
        let t = &ctx.t;
        let tables = load(&formulas_dir()).expect("load theta tables");
        let built = build_x(t, &tables).expect("build_x on the frozen instance");
        let fbar_poly: Poly = built
            .g
            .iter()
            .map(|(e, c)| (*e, t.from_u64(*c)))
            .collect();
        println!(
            "fbar-only control: {} monomials, {} stored bitangent covectors",
            fbar_poly.len(),
            built.bitangents.len()
        );

        let v = bt_enumerate(t, &fbar_poly);
        let mut missing = 0usize;
        for w in &built.bitangents {
            let nw = bt_norm(t, w);
            if !v.iter().any(|e| bt_prop(t, &nw, e)) {
                missing += 1;
                println!("  stored covector not recovered: {nw:?}");
            }
        }
        let verdict_ok = missing == 0 && v.len() == 28;
        println!(
            "verdict: enumerated {} (want 28); {} stored; missing {}; A/A control {}",
            v.len(),
            built.bitangents.len(),
            missing,
            if verdict_ok { "PASS" } else { "FAIL" }
        );
        assert!(verdict_ok, "bt_enumerate failed the fbar A/A control");
    }

    /// Solver self-test (17:50 PST log entry): run bt_pairing_solve on the
    /// A/A case -- V = the 28 enumerated fbar covectors, W = the 7 stored,
    /// fbar against fbar. The true pairing is the identity (H = I, mu = 1;
    /// the gauge sigma_3 = 1 pins the scale), so the solver must return
    /// Some. This discriminates "candidate 5's 17:47 STOP is a real
    /// negative" from "the solver has a false-negative bug".
    ///   exp compute -- env <binary> \
    ///     canonical_embedding::tests::bt_pairing_solve_selftest_fbar \
    ///     --exact --ignored --nocapture
    #[test]
    #[ignore]
    fn bt_pairing_solve_selftest_fbar() {
        use crate::model::{build_x, proportional, subst, Poly};
        use crate::pairing_dictionary::build_context_with;
        use crate::tables::{formulas_dir, load};

        let ctx = build_context_with(&[0usize, 1, 2, 4]);
        let t = &ctx.t;
        let tables = load(&formulas_dir()).expect("load theta tables");
        let built = build_x(t, &tables).expect("build_x on the frozen instance");
        let fbar_poly: Poly = built
            .g
            .iter()
            .map(|(e, c)| (*e, t.from_u64(*c)))
            .collect();
        let v = bt_enumerate(t, &fbar_poly);
        assert_eq!(v.len(), 28, "fbar enumeration is the verified 28");
        let Some((h, mu)) =
            bt_pairing_solve(t, &v, &built.bitangents, &fbar_poly, &fbar_poly)
        else {
            panic!(
                "bt_pairing_solve found no H on the A/A case: solver bug, not a real negative"
            );
        };
        let one = t.one();
        let zero = t.zero();
        println!(
            "  selftest: mu == 1: {}",
            t.is_zero(&t.sub(&mu, &one))
        );
        for r in 0..3 {
            let row: Vec<bool> = (0..3)
                .map(|c| {
                    let want = if r == c { &one } else { &zero };
                    t.is_zero(&t.sub(&h[r][c], want))
                })
                .collect();
            println!("  selftest: h row {r} equals identity: {row:?}");
        }
        // The quartic relation must hold exactly (proportional already ran
        // inside the solver; re-check here so the self-test is self-contained).
        assert!(
            proportional(&subst(&fbar_poly, &h, t), &fbar_poly, t).is_some(),
            "quartic relation fails on the self-test H"
        );
        println!("verdict: selftest PASS - solver recovers a pairing on the A/A case");
    }

    /// Decisive split experiment for the fbar control (17:02 PST log entry):
    /// for each stored covector, compare (a) the grid-built K1/K2 evaluated
    /// at the covector's chart coordinates, (b) the same invariants computed
    /// directly from bt_kernel + bt_restrict, (c) per-m Q_m grid values vs
    /// the direct restriction coefficients, (d) the chart's Res_y(K1,K2)
    /// evaluated at x0, plus the direct constructive square test. Verdict
    /// table: square test failing => f/lift or the stored covectors are not
    /// bitangents of this quartic; (a) nonzero with (b) zero => grid/K
    /// construction bug; (a)=(b)=0 with res(x0) nonzero => resultant stage;
    /// all vanishing with roots still 0 => root-finding stage.
    #[test]
    #[ignore]
    fn bt_grid_invariant_diagnostic() {
        use crate::model::{build_x, Poly};
        use crate::pairing_dictionary::build_context_with;
        use crate::tables::{formulas_dir, load};

        let ctx = build_context_with(&[0usize, 1, 2, 4]);
        let t = &ctx.t;
        let tables = load(&formulas_dir()).expect("load theta tables");
        let built = build_x(t, &tables).expect("build_x on the frozen instance");
        let f: Poly = built
            .g
            .iter()
            .map(|(e, c)| (*e, t.from_u64(*c)))
            .collect();
        println!(
            "grid diagnostic: {} monomials, {} stored covectors",
            f.len(),
            built.bitangents.len()
        );

        // Per-chart resultants, built exactly as bt_enumerate does.
        let mut res_by_chart: Vec<Vec<El>> = Vec::new();
        for i in 0..3 {
            let j = (i + 1) % 3;
            let k = (i + 2) % 3;
            let q: Vec<Vec<Vec<El>>> = (0..5)
                .map(|m| bt_chart_q(t, &f, i, j, k, m))
                .collect();
            let (k1, k2) = bt_kernels(&q, t);
            let k1s = bt_biv_strip_y(&k1, t);
            let k2s = bt_biv_strip_y(&k2, t);
            let cols = |g: &[Vec<El>]| -> Vec<Vec<El>> {
                (0..g[0].len())
                    .map(|jy| {
                        let mut col: Vec<El> = g.iter().map(|row| row[jy].clone()).collect();
                        crate::poly::trim(t, &mut col);
                        col
                    })
                    .collect()
            };
            let res = crate::routeb::upoly_resultant(t, &cols(&k1s), &cols(&k2s));
            let res_deg = res.len().saturating_sub(1);
            res_by_chart.push(res);
            println!(
                "  chart w{i}=1: K1/K2 true y-deg {}, {}; resultant deg {}",
                k1s[0].len().saturating_sub(1),
                k2s[0].len().saturating_sub(1),
                res_deg
            );
        }

        let four = t.from_u64(4);
        let sixtfour = t.from_u64(64);
        let mut sq_ok = 0usize;
        let mut grid_zero = 0usize;
        let mut direct_zero = 0usize;
        let mut res_zero = 0usize;
        let mut mismatch_total = 0usize;
        for (wi, w) in built.bitangents.iter().enumerate() {
            let i = (0..3)
                .find(|&s| !t.is_zero(&w[s]))
                .expect("zero stored covector");
            let j = (i + 1) % 3;
            let k = (i + 2) % 3;
            // Chart coordinates of the normalized covector (w_i = 1).
            let wi_inv = t.inv(&w[i]);
            let x0 = t.mul(&w[j], &wi_inv);
            let y0 = t.mul(&w[k], &wi_inv);
            // (a) grid K1/K2 at (x0, y0).
            let q: Vec<Vec<Vec<El>>> = (0..5)
                .map(|m| bt_chart_q(t, &f, i, j, k, m))
                .collect();
            let (k1, k2) = bt_kernels(&q, t);
            let k1v = bt_biv_eval(&k1, &x0, &y0, t);
            let k2v = bt_biv_eval(&k2, &x0, &y0, t);
            // (b) direct restriction invariants.
            let (r, s) = bt_kernel(t, w);
            let qd = bt_restrict(t, &f, &r, &s);
            let k1d = t.sub(
                &t.mul(&t.mul(&qd[1], &qd[1]), &qd[4]),
                &t.mul(&t.mul(&qd[3], &qd[3]), &qd[0]),
            );
            let inner_d = t.sub(
                &t.mul(&t.mul(&four, &qd[4]), &qd[2]),
                &t.mul(&qd[3], &qd[3]),
            );
            let k2d = t.sub(
                &t.mul(&inner_d, &inner_d),
                &t.mul(&t.mul(&t.mul(&qd[4], &qd[4]), &qd[4]), &t.mul(&sixtfour, &qd[0])),
            );
            // (c) per-m grid vs direct restriction coefficients.
            let mut mismatch = 0usize;
            for m in 0..5 {
                if bt_biv_eval(&q[m], &x0, &y0, t) != qd[m] {
                    mismatch += 1;
                }
            }
            mismatch_total += mismatch;
            // (d) resultant at x0.
            let res = &res_by_chart[i];
            let mut acc = t.zero();
            let mut pw = t.one();
            for c in res {
                acc = t.add(&acc, &t.mul(c, &pw));
                pw = t.mul(&pw, &x0);
            }
            let gz = t.is_zero(&k1v) && t.is_zero(&k2v);
            let dz = t.is_zero(&k1d) && t.is_zero(&k2d);
            let rz = t.is_zero(&acc);
            let sq = bt_is_square(t, &qd);
            if sq {
                sq_ok += 1;
            }
            if gz {
                grid_zero += 1;
            }
            if dz {
                direct_zero += 1;
            }
            if rz {
                res_zero += 1;
            }
            println!(
                "  covector {wi} (chart {i}): square {} | gridK1 {} gridK2 {} | directK1 {} directK2 {} | Q_m mismatches {mismatch}/5 | res(x0) {}",
                if sq { "ok" } else { "FAIL" },
                if t.is_zero(&k1v) { "0" } else { "NZ" },
                if t.is_zero(&k2v) { "0" } else { "NZ" },
                if t.is_zero(&k1d) { "0" } else { "NZ" },
                if t.is_zero(&k2d) { "0" } else { "NZ" },
                if rz { "0" } else { "NZ" },
            );
        }
        let n = built.bitangents.len();
        println!(
            "verdict: square {sq_ok}/{n}, grid-zero {grid_zero}/{n}, direct-zero {direct_zero}/{n}, res-zero {res_zero}/{n}, Q_m mismatches {mismatch_total}"
        );
        let verdict = if sq_ok < n {
            "stored covectors are NOT bitangents of this f: check the lift / build_x"
        } else if grid_zero < n {
            "grid/K construction bug (bt_chart_q or the K1/K2 formulas)"
        } else if res_zero < n {
            "resultant stage (cols ordering or upoly_resultant)"
        } else {
            "all invariants and resultants vanish at the stored covectors: root-finding stage (bt_roots)"
        };
        println!("diagnostic verdict: {verdict}");
    }

    /// Constructive G' ~ fbar recon (T-706, the decisive experiment of the
    /// 2026-12-17 09:58 decision): candidate CPRIME_INDEX. Stages 1-2 build
    /// the image quartic G' over F_{47^28} (tower coefficients). The
    /// theta-built X (fbar, F_47-rational, count-verified) is loaded from
    /// the theta tables via build_x, and both bitangent sets are enumerated
    /// over the tower (bt_enumerate: three charts, K1/K2 squareness
    /// invariants, Res_y elimination, direct restrict+square verification).
    /// The A/A control demands that the fbar enumeration recover all seven
    /// stored BuiltX.bitangents (projectively deduplicated) and enumerate
    /// exactly 28 covectors in total (the Aronhold set is a Frobenius-stable
    /// subset of the 28) before the G' enumeration is trusted. The pairing
    /// solve (bt_pairing_solve, subset case |V| >= |W|) extracts
    /// H with H^T w_j = sigma_j * v_{pi(j)} (gauge sigma_3 = 1), verified on
    /// all correspondences and by the quartic relation G' = mu * fbar(H.),
    /// then continues: stage 3 independent gate frob_proportional with
    /// h = (H^sigma)^-1 * H (expect mu^46), stage 4 descend_pub (n = 7,
    /// then 28), stage 5 frozen counts [41, 2267, 103469] / #Jac 90523.
    /// Launch on the build-out binary:
    ///   exp compute -- env CPRIME_INDEX=<i> <binary> \
    ///     canonical_embedding::tests::cprime_constructive_equivalence_recon \
    ///     --exact --ignored --nocapture
    #[test]
    #[ignore]
    fn cprime_constructive_equivalence_recon() {
        use crate::count::{count_quartic_fibre, QuarticTerms};
        use crate::ff::{PrimeField, SmallExt};
        use crate::instance::{EXPECTED_COUNTS, EXPECTED_J_ORDER};
        use crate::model::{
            build_x, descend_pub, frob_proportional, inv3, matmul3, Mat3, Poly,
        };
        use crate::pairing_dictionary::build_context_with;
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, trigonal_construct,
        };
        use crate::tables::{formulas_dir, load};
        use crate::zeta::zeta_from_counts;

        let ctx = build_context_with(&[0usize, 1, 2, 4]);
        let t = &ctx.t;
        let index: usize = std::env::var("CPRIME_INDEX")
            .ok()
            .and_then(|s| s.parse().ok())
            .unwrap_or(5);
        let pairing = pairings6()[index];
        println!("constructive equivalence, candidate {index}: {pairing:?}");
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let rulings = rulings_construct(t, &model, &ctx.points);
        let trig = trigonal_construct(t, &ctx.b, &model, &rulings[0]);

        // Stage 1: holomorphic numerators (dim-3 checkpoint).
        let numerators = holomorphic_numerators(t, &trig.equation, &trig);
        println!("  stage 1: numerator dim = {}", numerators.len());
        if numerators.len() != 3 {
            println!(
                "verdict: candidate {index}: STOP numerator dim {}",
                numerators.len()
            );
            return;
        }
        let p: [BiPoly; 3] = [
            numerators[0].clone(),
            numerators[1].clone(),
            numerators[2].clone(),
        ];

        // Stage 2: elimination to the image plane quartic G'.
        let kernel = eliminate_image_quartic(t, &p, &trig);
        println!("  stage 2: elimination kernel dim = {}", kernel.len());
        if kernel.is_empty() {
            println!(
                "verdict: candidate {index}: STOP empty elimination kernel"
            );
            return;
        }
        let monos: Vec<(usize, usize, usize)> = (0..=4)
            .flat_map(|a| (0..=4 - a).map(move |b| (a, b, 4 - a - b)))
            .collect();
        let mut g_poly: Poly = Poly::new();
        for (m, coef) in kernel[0].iter().enumerate() {
            if !t.is_zero(coef) {
                g_poly.insert(monos[m], coef.clone());
            }
        }
        let max_deg = g_poly.keys().map(|e| e.0 + e.1 + e.2).max().unwrap_or(0);
        println!("  stage 2: image quartic degree = {max_deg}");
        if max_deg != 4 {
            println!(
                "verdict: candidate {index}: STOP image degree {max_deg}"
            );
            return;
        }

        // The theta-built X (fbar): its descended quartic and the seven
        // stored Aronhold bitangent covectors.
        let tables = load(&formulas_dir()).expect("load theta tables");
        let built = build_x(t, &tables).expect("build_x on the frozen instance");
        let fbar_poly: Poly = built
            .g
            .iter()
            .map(|(e, c)| (*e, t.from_u64(*c)))
            .collect();
        println!(
            "  fbar: {} monomials, {} stored bitangent covectors",
            fbar_poly.len(),
            built.bitangents.len()
        );

        // A/A control: the enumeration pipeline must recover all seven
        // stored fbar bitangents (projectively deduplicated) and enumerate
        // exactly 28 in total (a smooth plane quartic has 28 bitangents over
        // the splitting field; built.bitangents is a Frobenius-stable
        // Aronhold subset of 7) before the G' enumeration is trusted.
        let v_ctrl = bt_enumerate(t, &fbar_poly);
        let mut ctrl_missing = 0usize;
        for w in &built.bitangents {
            let nw = bt_norm(t, w);
            if !v_ctrl.iter().any(|e| bt_prop(t, &nw, e)) {
                ctrl_missing += 1;
            }
        }
        let ctrl_ok = ctrl_missing == 0 && v_ctrl.len() == 28;
        println!(
            "  A/A control: enumerated {} fbar bitangents (want 28), {} stored, missing {ctrl_missing}; match = {ctrl_ok}",
            v_ctrl.len(),
            built.bitangents.len()
        );
        if !ctrl_ok {
            println!(
                "verdict: candidate {index}: STOP enumeration pipeline failed the A/A control on fbar"
            );
            return;
        }

        // G' bitangent covectors. W = the 7 stored Aronhold covectors; V =
        // the enumerated G' covectors over the tower. If the equivalence
        // exists, G' = mu * fbar(H.) with H over F_47^28 forces |V| = 28
        // exactly (asserted in the fbar control, not here); the solver only
        // needs |V| >= 4 (frame images + one extra). A smaller |V| still
        // lets the solver run to its verdict; report the count either way.
        let v_set = bt_enumerate(t, &g_poly);
        println!("  G' bitangents enumerated: {}", v_set.len());
        if v_set.len() < 4 {
            println!(
                "verdict: candidate {index}: |V| = {} < 4; NOT equivalent over F_47^28 (pairing solver needs a frame plus extras)",
                v_set.len()
            );
            return;
        }

        // Pairing solve (subset case |V| >= |W|): H with H^T w_j =
        // sigma_j * v_{pi(j)}, pi injective (gauge sigma_3 = 1), verified on
        // all W covectors and by the quartic relation G' = mu * fbar(H.).
        let Some((h, mu)) =
            bt_pairing_solve(t, &v_set, &built.bitangents, &fbar_poly, &g_poly)
        else {
            println!(
                "verdict: candidate {index}: STOP pairing solve - no H verified; G' and fbar not equivalent over F_47^28"
            );
            return;
        };
        println!("  pairing solve: H and mu extracted (mu verified square)");

        // Stage 3: independent gate. h = (H^sigma)^-1 * H must satisfy
        // G'^47(h.X) = mu^46 * G'(X) through model.rs's own
        // frob_proportional (frobenius of the coefficients, then compose).
        let h_sigma: Mat3 =
            std::array::from_fn(|i| std::array::from_fn(|j| t.pow(&h[i][j], 47)));
        let Some(h_sigma_inv) = inv3(&h_sigma, t) else {
            println!(
                "verdict: candidate {index}: STOP H^sigma singular (H singular?)"
            );
            return;
        };
        let h_use = matmul3(&h_sigma_inv, &h, t);
        match frob_proportional(t, &g_poly, &h_use) {
            Some(ratio) if !t.is_zero(&ratio) => {
                let mu46 = t.pow(&mu, 46);
                if ratio == mu46 {
                    println!("  stage 3: frob_proportional confirms h with ratio = mu^46");
                } else {
                    println!(
                        "  stage 3: WARNING ratio != mu^46 (gauge mismatch?); continuing to descent"
                    );
                }
            }
            _ => {
                println!(
                    "verdict: candidate {index}: STOP stage 3 - frob_proportional rejects h = (H^sigma)^-1 * H"
                );
                return;
            }
        }

        // Stage 4: Hilbert-90 descent (n = 7 first, else 28).
        let mut descended: Option<std::collections::BTreeMap<(usize, usize, usize), u64>> =
            None;
        for n in [7usize, 28] {
            match descend_pub(t, &g_poly, &h_use, n) {
                Some((g0, _pm)) => {
                    println!("  stage 4: descent succeeded with n = {n}");
                    descended = Some(g0);
                    break;
                }
                None => println!("  stage 4: descent failed with n = {n}"),
            }
        }
        let Some(g0) = descended else {
            println!("verdict: candidate {index}: STOP descent failed");
            return;
        };

        // Stage 5: counts over F_47^k and the Jacobian order.
        let terms: QuarticTerms = g0
            .iter()
            .map(|(e, c)| ((e.0 as u64, e.1 as u64, e.2 as u64), *c))
            .collect();
        let pf = PrimeField::new(47);
        let mut counts = [0u64; 3];
        for k in 1..=3 {
            let fld = SmallExt::new(&pf, k);
            counts[k - 1] = count_quartic_fibre(&fld, &terms);
        }
        let z = zeta_from_counts(
            47,
            [counts[0] as i128, counts[1] as i128, counts[2] as i128],
        );
        let match_counts = counts == EXPECTED_COUNTS;
        let match_j = z.order == EXPECTED_J_ORDER;
        println!(
            "  stage 5: counts = {counts:?}, frozen = {EXPECTED_COUNTS:?}; #Jac = {}, frozen {EXPECTED_J_ORDER}",
            z.order
        );
        if match_counts && match_j {
            println!(
                "verdict: candidate {index}: MATCH counts and #Jac - pi* candidate (constructive equivalence)"
            );
        } else {
            println!(
                "verdict: candidate {index}: no match (counts {match_counts}, #Jac {match_j})"
            );
        }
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

    /// H4 multiplicity diagnostic (T-167): per rad(M) component of each of
    /// the six corrected-alpha candidates, the squarefree collision-modulus
    /// degree e_odd versus the full Z-multiplicity degree e_h of
    /// h = gcd(gcd(G, G_Z), G_t), and the ranks of the 69-column condition
    /// system with modulus h_odd (current family) versus h
    /// (multiplicity-aware). Frozen decision rule (session log
    /// 2026-12-17 15:10Z): nullity_h == 3 => H4 confirmed, switch the main
    /// path to the h-modulus; rank_h == rank_odd => H4 dead, dim 6 is a
    /// genuine obstruction => problems/ record. h_odd | h, so
    /// rank_h >= rank_odd always.
    #[test]
    #[ignore]
    fn cprime_multiplicity_diag() {
        use crate::pairing_dictionary::build_context_with;
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, squarefree_decomposition,
            trigonal_construct,
        };
        let ctx = build_context_with(&[0usize, 1, 2, 4]);
        let t = &ctx.t;
        // Degree bounds from the t=inf analysis (as in holomorphic_numerators).
        let n0 = 34usize + 1;
        let n1 = 22usize + 1;
        let n2 = 10usize + 1;
        let ncols = n0 + n1 + n2; // 69
        for &index in &[5usize, 7, 9, 11, 12, 13] {
            let pairing = pairings6()[index];
            let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
            let rulings = rulings_construct(t, &model, &ctx.points);
            let trig = trigonal_construct(t, &ctx.b, &model, &rulings[0]);

            // f: the mult-12 factor of Q = s2.den (deg 2); f6/f12/f18 powers.
            let q = &trig.s2.den;
            let yun = squarefree_decomposition(t, q);
            let f = &yun[11];
            assert_eq!(f.len() - 1, 2, "mult-12 factor of Q is not deg 2");
            let f2 = crate::poly::poly_mul(t, f, f);
            let f4 = crate::poly::poly_mul(t, &f2, &f2);
            let f6 = crate::poly::poly_mul(t, &f4, &f2);
            let f12 = crate::poly::poly_mul(t, &f6, &f6);
            let f18 = crate::poly::poly_mul(t, &f12, &f6);

            // M and its squarefree radical, DDF over k = F_47^7.
            let m = stage1_m(t, &trig.equation, &trig);
            let m_deg = m.len() - 1;
            let rad = if m.len() > 1 {
                let deriv_m = poly_derivative(t, &m);
                let g = crate::poly::poly_gcd(t, &m, &deriv_m);
                let mut gm = g;
                trim(t, &mut gm);
                if gm.len() >= m.len() {
                    m
                } else {
                    div_poly_exact(t, &m, &gm)
                }
            } else {
                m
            };
            let factors = ddf_profile(t, &rad);
            eprintln!(
                "candidate {index}: M deg {m_deg}, rad(M) deg {}, {} DDF factors",
                rad.len() - 1,
                factors.len()
            );

            let mut rows_odd: Vec<Vec<El>> = Vec::new();
            let mut rows_h: Vec<Vec<El>> = Vec::new();
            let mut sum_extra = 0i64;
            let mut ncomp = 0usize;
            for &(j, ref gj) in factors.iter() {
                let comps = equal_degree_split(t, gj, j)
                    .unwrap_or_else(|e| panic!("candidate {index}: equal_degree_split failed: {e}"));
                for comp in comps.iter() {
                    ncomp += 1;
                    let deg_c = comp.len() - 1;
                    let r_odd = factor_conditions_inner(
                        t,
                        comp,
                        &trig.equation,
                        &trig,
                        &f6,
                        &f12,
                        &f18,
                        n0,
                        n1,
                        n2,
                        false,
                    );
                    let r_h = factor_conditions_inner(
                        t,
                        comp,
                        &trig.equation,
                        &trig,
                        &f6,
                        &f12,
                        &f18,
                        n0,
                        n1,
                        n2,
                        true,
                    );
                    match (r_odd, r_h) {
                        (Ok((ro, (eo, eh))), Ok((rh, _))) => {
                            rows_odd.extend(ro);
                            rows_h.extend(rh);
                            let extra = ((eh - eo) * deg_c) as i64;
                            sum_extra += extra;
                            eprintln!(
                                "  comp deg {deg_c} (j = {j}): e_odd {eo}, e_h {eh}, extra rows {extra}"
                            );
                        }
                        (Err(a), _) => {
                            eprintln!("  comp deg {deg_c} (j = {j}): odd-system failure {a}")
                        }
                        (_, Err(b)) => {
                            eprintln!("  comp deg {deg_c} (j = {j}): h-system failure {b}")
                        }
                    }
                }
            }
            let rank_odd = ncols - nullspace_t(t, &rows_odd, ncols).len();
            let rank_h = ncols - nullspace_t(t, &rows_h, ncols).len();
            let nullity_h = ncols - rank_h;
            let verdict = if nullity_h == 3 {
                "H4 CONFIRMED: nullity_h == 3 -> switch main path to h-modulus"
            } else if rank_h == rank_odd {
                "H4 DEAD: rank_h == rank_odd -> dim 6 genuine obstruction"
            } else {
                "MIXED: rank changed but not to checkpoint -> diagnose"
            };
            eprintln!(
                "candidate {index}: {ncomp} components, rows_odd {}, rows_h {}, rank_odd {rank_odd}, rank_h {rank_h}, nullity_h {nullity_h}, sum (e_h - e_odd) deg_c {sum_extra} => {verdict}",
                rows_odd.len(),
                rows_h.len(),
            );
        }
    }

    /// Singular-locus recon (T-167): M(t) = gcd(N, Res_Z(G, G_t)) carries the
    /// t-coordinates of the singular affine collision points (G = G_Z = G_t =
    /// 0). Report deg M, its distinct-degree factor profile over k = F_47^7
    /// (the degrees of its irreducible factors), and whether any M-root is a
    /// Q-root (degenerate fibre, skipped later).
    #[test]
    #[ignore]
    fn cprime_singular_locus_recon() {
        use crate::pairing_dictionary::build_context_with;
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, trigonal_construct,
            trigonal_true_discriminant,
        };
        use crate::routeb::upoly_resultant;
        let ctx = build_context_with(&[0usize, 1, 2, 4]);
        let t = &ctx.t;
        let index = 5usize;
        let pairing = pairings6()[index];
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let rulings = rulings_construct(t, &model, &ctx.points);
        let trig = trigonal_construct(t, &ctx.b, &model, &rulings[0]);

        // F = D'*G with D' = equation[4]. G_t = (F_t D' - F D'_t)/D'^2, so
        // Res_Z(G, G_t) is proportional to Res_Z(F D', F_t D' - F D'_t).
        let dprime = &trig.equation[4];
        let deriv: Vec<Vec<El>> = trig
            .equation
            .iter()
            .map(|c| {
                if c.len() <= 1 {
                    return vec![t.zero()];
                }
                let mut out: Vec<El> = c
                    .iter()
                    .enumerate()
                    .skip(1)
                    .map(|(i, cv)| t.mul(cv, &t.from_u64(i as u64)))
                    .collect();
                crate::poly::trim(t, &mut out);
                out
            })
            .collect();
        let dprime_t: Vec<El> = {
            let c = dprime;
            if c.len() <= 1 {
                vec![t.zero()]
            } else {
                let mut out: Vec<El> = c
                    .iter()
                    .enumerate()
                    .skip(1)
                    .map(|(i, cv)| t.mul(cv, &t.from_u64(i as u64)))
                    .collect();
                crate::poly::trim(t, &mut out);
                out
            }
        };
        // FD' and HD' = F_t D' - F D'_t, componentwise (Z-coefficients are
        // polynomials in t).
        let fd: Vec<Vec<El>> = trig
            .equation
            .iter()
            .map(|c| crate::poly::poly_mul(t, c, dprime))
            .collect();
        let hd: Vec<Vec<El>> = (0..5)
            .map(|k| {
                let a = crate::poly::poly_mul(t, &deriv[k], dprime);
                let b = crate::poly::poly_mul(t, &trig.equation[k], &dprime_t);
                let mut s = a;
                for (i, bv) in b.iter().enumerate() {
                    if i < s.len() {
                        s[i] = t.sub(&s[i], bv);
                    } else {
                        s.push(t.neg(bv));
                    }
                }
                crate::poly::trim(t, &mut s);
                s
            })
            .collect();
        let res_num = upoly_resultant(t, &fd, &hd);
        println!("deg Res_Z(F D', F_t D' - F D'_t) = {}", res_num.len() - 1);

        let td = trigonal_true_discriminant(t, &trig);
        let n = &td.num;
        let m = crate::poly::poly_gcd(t, n, &res_num);
        let mut mm = m.clone();
        crate::poly::trim(t, &mut mm);
        println!("deg M = gcd(N, Res) = {}", mm.len() - 1);

        // Q-roots in M?
        let q = &trig.s2.den;
        let gq = crate::poly::poly_gcd(t, &mm, q);
        let mut gqm = gq.clone();
        crate::poly::trim(t, &mut gqm);
        println!("deg gcd(M, Q) = {}", gqm.len() - 1);

        // Distinct-degree factor profile over k = F_47^7: the roots of M in
        // F_{47^{7j}} are the roots of gcd(M, Z^{(47^7)^j} - Z). Iterate j,
        // removing found factors.
        let e47_7 = 47u64.pow(7);
        let mut remaining = mm.clone();
        let mut profile: Vec<usize> = Vec::new();
        let mut j = 1usize;
        while {
            let mut r = remaining.clone();
            crate::poly::trim(t, &mut r);
            r.len() > 1
        } && j <= 64 {
            // Z^{(47^7)^j} mod remaining, by j nested 47^7-power steps.
            let mut zpow = vec![t.zero(), t.one()];
            for _ in 0..j {
                zpow = powmod_poly_local(t, &zpow, e47_7, &remaining);
            }
            let mut zm = zpow;
            zm[1] = t.sub(&zm[1], &t.one());
            crate::poly::trim(t, &mut zm);
            let g = crate::poly::poly_gcd(t, &remaining, &zm);
            let mut gm = g.clone();
            crate::poly::trim(t, &mut gm);
            let gd = gm.len().saturating_sub(1);
            if gd > 0 {
                profile.push(gd);
                // remaining /= g (exact).
                let cof = div_poly_exact(t, &remaining, &gm);
                remaining = cof;
            } else {
                // no factor of degree j: still must advance; the remaining
                // part has all degrees > j.
                println!("  j = {j}: no factor of degree {j}");
            }
            j += 1;
        }
        println!("distinct-degree profile over F_47^7 (degrees found, in j order): {profile:?}");
        let mut r = remaining.clone();
        crate::poly::trim(t, &mut r);
        println!("remaining after profile: deg {}", r.len().saturating_sub(1));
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

    /// Regression for the divmod_ej infinite loop that froze the
    /// six-candidate sweep: with a constant divisor [c] (the gcd chain's
    /// last step when the gcd is a unit) the remainder shrinks to [0],
    /// which has the same length as the divisor, so the old length-only
    /// break never fired and the division re-inverted c forever. The tower
    /// version poly_divmod has the zero-remainder guard; divmod_ej lacked
    /// it. Each division runs in a thread with a timeout so a reintroduced
    /// hang fails the suite instead of freezing it.
    #[test]
    fn divmod_ej_constant_divisor_terminates() {
        let t = Tower::new();
        // g = y - 1 (monic, degree 1): E_j = k[y]/(g) = k.
        let g = vec![t.from_u64(46), t.one()];
        // Direct inverse check pinning the ej_inv old_u/u bug: the returned
        // inverse must satisfy a * inv == 1 mod g. The buggy version returned
        // u (the annihilator, u*a == 0 mod g), which for unit a is zero.
        let inv_two = ej_inv(&t, &g, &[t.from_u64(2)]).expect("2 is invertible");
        let prod = ej_mul(&t, &g, &[t.from_u64(2)], &inv_two);
        assert!(
            prod.len() == 1 && t.is_zero(&t.sub(&prod[0], &t.one())),
            "2 * inv(2) must be 1 mod (y-1), got {:?}",
            prod
        );
        let inv_y = ej_inv(&t, &g, &[t.zero(), t.one()]).expect("y is invertible");
        let prod_y = ej_mul(&t, &g, &[t.zero(), t.one()], &inv_y);
        assert!(
            prod_y.len() == 1 && t.is_zero(&t.sub(&prod_y[0], &t.one())),
            "y * inv(y) must be 1 mod (y-1), got {:?}",
            prod_y
        );
        // a = 5 + 2Z + 3Z^2 divided by the constant b = 2.
        let a: Vec<Vec<El>> = vec![
            vec![t.from_u64(5)],
            vec![t.from_u64(2)],
            vec![t.from_u64(3)],
        ];
        let b: Vec<Vec<El>> = vec![vec![t.from_u64(2)]];
        let want_q: Vec<Vec<El>> = vec![
            vec![t.from_u64(26)],
            vec![t.one()],
            vec![t.from_u64(25)],
        ];
        let (tx, rx) = std::sync::mpsc::channel();
        let (g1, a1, b1) = (g.clone(), a.clone(), b.clone());
        std::thread::spawn(move || {
            let t = Tower::new();
            tx.send(divmod_ej(&t, &g1, &a1, &b1)).unwrap();
        });
        let res = rx
            .recv_timeout(std::time::Duration::from_secs(30))
            .expect("divmod_ej with a constant divisor must terminate");
        let (q, r) = res.expect("2 is invertible mod 47");
        assert!(
            r.len() == 1 && ej_is_zero(&t, &r[0]),
            "remainder must be zero"
        );
        // a / 2 = 26 + Z + 25Z^2: 26*2 = 52 = 5, 25*2 = 50 = 3 (mod 47).
        assert_eq!(q, want_q);

        // The actual hang site in factor_conditions: a unit-gcd Euclidean
        // chain must terminate. gcd(Z, 1) over E_j is a unit.
        let z: Vec<Vec<El>> = vec![vec![t.zero()], vec![t.one()]];
        let one_c: Vec<Vec<El>> = vec![vec![t.one()]];
        let (g2, z2, one2) = (g.clone(), z.clone(), one_c.clone());
        let (tx2, rx2) = std::sync::mpsc::channel();
        std::thread::spawn(move || {
            let t = Tower::new();
            tx2.send(gcd_ej(&t, &g2, &z2, &one2)).unwrap();
        });
        let h = rx2
            .recv_timeout(std::time::Duration::from_secs(30))
            .expect("gcd_ej with a unit gcd must terminate")
            .expect("gcd of coprime polys");
        assert_eq!(h, one_c);
    }

    /// T-706 diagnostic: resolve the DDF-loop contradiction (at-most-3 pushes
    /// predicted vs 13 observed) and the gcd-site zero-divisor question for
    /// candidate 5. All output is "DIAG:"-prefixed for grepping.
    #[test]
    #[ignore]
    fn cprime_ddf_subfield_diagnostic() {
        use crate::pairing_dictionary::build_context_with;
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, trigonal_construct,
            trigonal_true_discriminant,
        };

        fn in_k(t: &Tower, c: &El) -> bool {
            let fc = t.pow(c, 47u64.pow(7));
            t.is_zero(&t.sub(&fc, c))
        }

        let ctx = build_context_with(&[0usize, 1, 2, 4]);
        let t = &ctx.t;
        let e47_7 = 47u64.pow(7);

        // (d) Tower sanity: F_47^28 is a field.
        let a = t.pow(&t.from_u64(3), 7);
        let ainv = t.inv(&a);
        assert!(
            t.is_zero(&t.sub(&t.mul(&a, &ainv), &t.one())),
            "a * a^-1 == 1"
        );
        let b = t.pow(&t.from_u64(5), 11);
        let lhs = t.pow(&t.add(&a, &b), 47);
        let rhs = t.add(&t.pow(&a, 47), &t.pow(&b, 47));
        assert!(t.is_zero(&t.sub(&lhs, &rhs)), "(a+b)^47 == a^47 + b^47");
        // a^{47^28} == a: four Tower::pow with exponent 47^7.
        let mut x = a.clone();
        for _ in 0..4 {
            x = t.pow(&x, e47_7);
        }
        assert!(t.is_zero(&t.sub(&x, &a)), "a^(47^28) == a");
        let y7 = t.pow(&a, e47_7);
        println!(
            "DIAG: a^(47^7) == a? {} (expected false: F_47^7 is a proper subfield)",
            t.is_zero(&t.sub(&y7, &a))
        );

        // Build candidate 5's model and trigonal.
        let index = 5usize;
        let pairing = pairings6()[index];
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let rulings = rulings_construct(t, &model, &ctx.points);
        let trig = trigonal_construct(t, &ctx.b, &model, &rulings[0]);

        // (a) Control: subfield membership of trig coefficients.
        let eq_count: usize = trig
            .equation
            .iter()
            .flat_map(|c| c.iter())
            .filter(|c| in_k(t, c))
            .count();
        let eq_total: usize = trig.equation.iter().map(|c| c.len()).sum();
        println!("DIAG: trig.equation coeffs in F_47^7: {eq_count} of {eq_total}");
        for (name, rp) in [("s1", &trig.s1), ("s2", &trig.s2), ("s3", &trig.s3)] {
            let cnt = rp.num.iter().chain(rp.den.iter()).filter(|c| in_k(t, c)).count();
            let tot = rp.num.len() + rp.den.len();
            println!("DIAG: trig.{name} coeffs in F_47^7: {cnt} of {tot}");
        }

        // Build M (mirror holomorphic_numerators L160-202).
        let equation = &trig.equation;
        let dprime = &equation[4];
        let deriv_of = |c: &Vec<El>| -> Vec<El> {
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
        };
        let deriv: Vec<Vec<El>> = equation.iter().map(|c| deriv_of(c)).collect();
        let dprime_t = deriv_of(dprime);
        let fd: Vec<Vec<El>> = equation
            .iter()
            .map(|c| crate::poly::poly_mul(t, c, dprime))
            .collect();
        let hd: Vec<Vec<El>> = (0..5)
            .map(|k| {
                let a = crate::poly::poly_mul(t, &deriv[k], dprime);
                let b = crate::poly::poly_mul(t, &equation[k], &dprime_t);
                poly_sub(t, &a, &b)
            })
            .collect();
        let res_num = crate::routeb::upoly_resultant(t, &fd, &hd);
        let td = trigonal_true_discriminant(t, &trig);
        let mut m = crate::poly::poly_gcd(t, &td.num, &res_num);
        trim(t, &mut m);
        println!("DIAG: M degree = {}", m.len() - 1);

        // (a) Subfield membership of M's coefficients.
        let m_in_k = m.iter().filter(|c| in_k(t, c)).count();
        println!("DIAG: M coeffs in F_47^7: {m_in_k} of {}", m.len());
        if m_in_k < m.len() {
            let idx = m.iter().position(|c| !in_k(t, c)).unwrap();
            println!("DIAG: first M coeff outside F_47^7 at index {idx}");
        }

        // (b) DDF loop mirror with push recording.
        let mut remaining = m.clone();
        let mut factors: Vec<Vec<El>> = Vec::new();
        let mut zpow: Vec<El> = Vec::new();
        let mut j = 1usize;
        let dd_t0 = std::time::Instant::now();
        while {
            let mut r = remaining.clone();
            trim(t, &mut r);
            r.len() > 1
        } && j <= 64
        {
            let z: Vec<El> = if zpow.is_empty() {
                vec![t.zero(), t.one()]
            } else {
                crate::poly::poly_mod(t, &zpow, &remaining)
            };
            zpow = powmod_poly_limbs(t, &z, &[e47_7], &remaining);
            let mut zm = zpow.clone();
            zm[1] = t.sub(&zm[1], &t.one());
            trim(t, &mut zm);
            let g = crate::poly::poly_gcd(t, &remaining, &zm);
            let mut gm = g;
            trim(t, &mut gm);
            if gm.len() > 1 {
                println!("DIAG: push j={j} deg={}", gm.len() - 1);
                factors.push(gm.clone());
                remaining = div_poly_exact(t, &remaining, &gm);
            }
            j += 1;
        }
        println!(
            "DIAG: DDF loop done: {} factors, {:.1}s",
            factors.len(),
            dd_t0.elapsed().as_secs_f64()
        );
        let degs: Vec<usize> = factors.iter().map(|f| f.len() - 1).collect();
        println!("DIAG: factor degrees: {degs:?}");

        // Per pushed factor: F_47^7-root count via gcd(g, Z^{47^7} - Z).
        for (i, f) in factors.iter().enumerate() {
            let z7 = powmod_poly_limbs(t, &[t.zero(), t.one()], &[e47_7], f);
            let mut zm7 = z7.clone();
            zm7[1] = t.sub(&zm7[1], &t.one());
            trim(t, &mut zm7);
            let g7 = crate::poly::poly_gcd(t, f, &zm7);
            let mut g7m = g7;
            trim(t, &mut g7m);
            let rc = if g7m.len() > 1 { g7m.len() - 1 } else { 0 };
            println!("DIAG: factor {i} (deg {}): F_47^7-roots = {rc}", f.len() - 1);
        }

        // (c) Discriminator on factors[0]: does it split over F_47^28?
        if let Some(gj) = factors.first() {
            println!("DIAG: discriminator on factors[0] (deg {})", gj.len() - 1);
            // Z^{47^28} mod gj: four powmods with exponent 47^7.
            let mut z28 = vec![t.zero(), t.one()];
            for _ in 0..4 {
                z28 = powmod_poly_limbs(t, &z28, &[e47_7], gj);
            }
            let mut zm28 = z28.clone();
            zm28[1] = t.sub(&zm28[1], &t.one());
            trim(t, &mut zm28);
            let g28 = crate::poly::poly_gcd(t, gj, &zm28);
            let mut g28m = g28;
            trim(t, &mut g28m);
            let sc = if g28m.len() > 1 { g28m.len() - 1 } else { 0 };
            println!(
                "DIAG: factors[0] F_47^28-roots = {sc} of {}",
                gj.len() - 1
            );
            if sc == gj.len() - 1 {
                println!("DIAG: factors[0] splits completely over F_47^28 => E_j is a product ring => zero divisors => data-level gcd_ej failure");
            } else {
                println!("DIAG: factors[0] does NOT split completely => E_j has field factors => helper bug suspect");
            }
        }
    }

    /// g_2 split diagnostic (T-706): rebuild the j = 2 distinct-degree factor
    /// g_2 of M for candidate 5 and report
    ///   - deg g_2 and squarefreeness (gcd(g_2, g_2'));
    ///   - deg gcd(g_2, s - 1) for the Legendre character
    ///     s = r^{(q^2-1)/2}, r = y - c, c cycled through F_47 (the current
    ///     retry set of equal_degree_split);
    ///   - whether deterministic trace-projected samples c = Tr(x) in
    ///     k = F_47^7 (Tr = x + x^q + x^{q^2} + x^{q^3}; Gal(F_47^28/k) is
    ///     generated by the q-Frobenius, order 4) give a nontrivial split.
    /// Background: a monic k-quadratic is determined by its (trace, norm)
    /// pair (tau, n), and for c in F_q the character of the quadratic factor
    /// with root alpha is legendre_q(n - c*tau + c^2); over the 47 points of
    /// F_47 this can be constant across distinct factors even though it is
    /// not constant over all of k.
    #[test]
    #[ignore]
    fn cprime_g2_split_diagnostic() {
        use crate::pairing_dictionary::build_context_with;
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, trigonal_construct,
        };
        let ctx = build_context_with(&[0usize, 1, 2, 4]);
        let t = &ctx.t;
        let index = 5usize;
        let pairing = pairings6()[index];
        println!("candidate {index}: {pairing:?}");
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let rulings = rulings_construct(t, &model, &ctx.points);
        let trig = trigonal_construct(t, &ctx.b, &model, &rulings[0]);
        let m = stage1_m(t, &trig.equation, &trig);
        let factors = ddf_profile(t, &m);
        println!("M deg {}", m.len() - 1);
        let &(_, ref g2) = factors
            .iter()
            .find(|&&(j, _)| j == 2)
            .expect("no j = 2 DDF factor");
        let deg2 = g2.len() - 1;
        println!("g_2 deg {deg2}");
        assert_eq!(deg2 % 2, 0, "g_2 degree must be even (product of quadratics)");

        // Squarefree check.
        let d2: Vec<El> = g2
            .iter()
            .enumerate()
            .skip(1)
            .map(|(i, c)| t.mul(c, &t.from_u64(i as u64)))
            .collect();
        let mut d2m = d2;
        trim(t, &mut d2m);
        let gprime = crate::poly::poly_gcd(t, &g2, &d2m);
        let mut gm = gprime;
        trim(t, &mut gm);
        println!("gcd(g_2, g_2') deg {}", gm.len().saturating_sub(1));

        // Legendre character split with c cycled through F_47 (current set).
        let half = half_qpow_limbs(2);
        let mut trivial = 0usize;
        for c47 in 0..47u64 {
            let c = t.from_u64(c47);
            let r: Vec<El> = vec![t.neg(&c), t.one()];
            let s = powmod_poly_limbs(t, &r, &half, &g2);
            let mut sm = s;
            sm[0] = t.sub(&sm[0], &t.one());
            trim(t, &mut sm);
            let g = crate::poly::poly_gcd(t, &g2, &sm);
            let mut gmm = g;
            trim(t, &mut gmm);
            let gd = gmm.len().saturating_sub(1);
            if gd == 0 || gd == deg2 {
                trivial += 1;
            }
        }
        println!("F_47 sweep: {trivial}/47 trivial splits");

        // Trace-projected k-samples: c = Tr(x) for deterministic x.
        let q = 47u64.pow(7);
        let mut found = None;
        for i in 0..200u64 {
            let x: El = (0..28)
                .map(|l| {
                    let h = i
                        .wrapping_mul(2654435761)
                        .wrapping_add((l as u64).wrapping_mul(0x9E3779B1));
                    (h >> 17) % 47
                })
                .collect();
            let x1 = t.pow(&x, q);
            let x2 = t.pow(&x1, q);
            let x3 = t.pow(&x2, q);
            let c = t.add(&t.add(&x, &x1), &t.add(&x2, &x3));
            if t.is_zero(&c) || t.pow(&c, q) != c {
                continue;
            }
            let r: Vec<El> = vec![t.neg(&c), t.one()];
            let s = powmod_poly_limbs(t, &r, &half, &g2);
            let mut sm = s;
            sm[0] = t.sub(&sm[0], &t.one());
            trim(t, &mut sm);
            let g = crate::poly::poly_gcd(t, &g2, &sm);
            let mut gmm = g;
            trim(t, &mut gmm);
            let gd = gmm.len().saturating_sub(1);
            if i % 50 == 0 {
                println!("  sample {i}: deg gcd(g_2, s-1) = {gd}");
            }
            if gd > 0 && gd < deg2 {
                found = Some((i, gd));
                break;
            }
        }
        match found {
            Some((i, gd)) => println!(
                "k-sampling SPLIT at sample {i} (deg {gd}): retry set must extend beyond F_47"
            ),
            None => {
                println!("k-sampling: NO nontrivial split in 200 samples => deeper obstruction")
            }
        }

        // --- Recursion reproduction: what the pipeline actually does. ---
        // Phase 1 on g_2 with c cycled through F_47 in order; the FIRST
        // nontrivial gd is the split equal_degree_split takes.
        let mut p1_c: Option<(u64, usize)> = None;
        for c47 in 0..47u64 {
            let c = t.from_u64(c47);
            let r: Vec<El> = vec![t.neg(&c), t.one()];
            let s = powmod_poly_limbs(t, &r, &half, &g2);
            let mut sm = s;
            sm[0] = t.sub(&sm[0], &t.one());
            trim(t, &mut sm);
            let g = crate::poly::poly_gcd(t, &g2, &sm);
            let mut gmm = g;
            trim(t, &mut gmm);
            let gd = gmm.len().saturating_sub(1);
            if gd > 0 && gd < deg2 {
                p1_c = Some((c47, gd));
                break;
            }
        }
        let (c47, gd) = match p1_c {
            Some(x) => x,
            None => {
                println!("recursion repro: phase 1 found NO split of g_2 at all");
                return;
            }
        };
        println!("phase 1 first split of g_2: c = {c47}, gd = {gd}");
        let c = t.from_u64(c47);
        let r: Vec<El> = vec![t.neg(&c), t.one()];
        let s = powmod_poly_limbs(t, &r, &half, &g2);
        let mut sm = s;
        sm[0] = t.sub(&sm[0], &t.one());
        trim(t, &mut sm);
        let gm = {
            let g = crate::poly::poly_gcd(t, &g2, &sm);
            let mut gmm = g;
            trim(t, &mut gmm);
            gmm
        };
        let cof = div_poly_exact(t, &g2, &gm);
        let (p4, p4_src) = if gm.len() - 1 == 4 {
            (gm, "gcd side")
        } else {
            (cof, "cofactor side")
        };
        let deg4 = p4.len() - 1;
        println!("degree-4 part ({p4_src}) deg {deg4}");
        assert_eq!(deg4, 4, "expected a degree-4 subproduct");
        // Squarefree check on the subproduct.
        let d4: Vec<El> = p4
            .iter()
            .enumerate()
            .skip(1)
            .map(|(i, cv)| t.mul(cv, &t.from_u64(i as u64)))
            .collect();
        let mut d4m = d4;
        trim(t, &mut d4m);
        let g4p = crate::poly::poly_gcd(t, &p4, &d4m);
        let mut g4pm = g4p;
        trim(t, &mut g4pm);
        println!("gcd(P4, P4') deg {}", g4pm.len().saturating_sub(1));

        // Phase 1 on P4: gd per c.
        let mut hist4: [usize; 5] = [0; 5];
        for c47 in 0..47u64 {
            let c = t.from_u64(c47);
            let r: Vec<El> = vec![t.neg(&c), t.one()];
            let s = powmod_poly_limbs(t, &r, &half, &p4);
            let mut sm = s;
            sm[0] = t.sub(&sm[0], &t.one());
            trim(t, &mut sm);
            let g = crate::poly::poly_gcd(t, &p4, &sm);
            let mut gmm = g;
            trim(t, &mut gmm);
            hist4[gmm.len().saturating_sub(1)] += 1;
        }
        println!("phase 1 on P4: gd histogram {hist4:?}");

        // Phase 2 on P4: verify c in k, distinctness, gd per sample.
        let mut hist2: [usize; 5] = [0; 5];
        let mut not_in_k = 0usize;
        let mut cs: Vec<El> = Vec::new();
        for i in 0..200u64 {
            let x: El = (0..28)
                .map(|l| {
                    let h = i
                        .wrapping_mul(2654435761)
                        .wrapping_add((l as u64).wrapping_mul(0x9E3779B1));
                    (h >> 17) % 47
                })
                .collect();
            let x1 = t.pow(&x, q);
            let x2 = t.pow(&x1, q);
            let x3 = t.pow(&x2, q);
            let c = t.add(&t.add(&x, &x1), &t.add(&x2, &x3));
            if t.pow(&c, q) != c {
                not_in_k += 1;
                continue;
            }
            cs.push(c.clone());
            let r: Vec<El> = vec![t.neg(&c), t.one()];
            let s = powmod_poly_limbs(t, &r, &half, &p4);
            let mut sm = s;
            sm[0] = t.sub(&sm[0], &t.one());
            trim(t, &mut sm);
            let g = crate::poly::poly_gcd(t, &p4, &sm);
            let mut gmm = g;
            trim(t, &mut gmm);
            hist2[gmm.len().saturating_sub(1)] += 1;
        }
        let distinct = {
            let mut sorted = cs.clone();
            sorted.sort();
            let mut d = 0usize;
            for i in 1..sorted.len() {
                if sorted[i] != sorted[i - 1] {
                    d += 1;
                }
            }
            d + 1
        };
        println!(
            "phase 2 on P4: gd histogram {hist2:?}, not-in-k {not_in_k}, distinct c {distinct}/{}",
            cs.len()
        );

        // Field-of-definition checks: are the coefficients q-fixed (in k)?
        let qfix = |poly: &Vec<El>| -> (usize, usize) {
            let mut qf = 0usize;
            let mut tot = 0usize;
            for c in poly.iter().skip(1) {
                tot += 1;
                if t.pow(c, q) == *c {
                    qf += 1;
                }
            }
            (qf, tot)
        };
        let (a, b) = qfix(&m);
        println!("M coefficients q-fixed: {a}/{b}");
        let (a, b) = qfix(&g2);
        println!("g_2 coefficients q-fixed: {a}/{b}");
        let (a, b) = qfix(&p4);
        println!("P4 coefficients q-fixed: {a}/{b}");

        // Direct legendre_q(P4(c)) for the first few samples (the gd=4
        // claim says it must be +1 each time). (q-1)/2 fits u64: q = 47^7.
        let half_q1 = (47u64.pow(7) - 1) / 2;
        for i in 0..3u64 {
            let x: El = (0..28)
                .map(|l| {
                    let h = i
                        .wrapping_mul(2654435761)
                        .wrapping_add((l as u64).wrapping_mul(0x9E3779B1));
                    (h >> 17) % 47
                })
                .collect();
            let x1 = t.pow(&x, q);
            let x2 = t.pow(&x1, q);
            let x3 = t.pow(&x2, q);
            let c = t.add(&t.add(&x, &x1), &t.add(&x2, &x3));
            // Evaluate P4 at c (Horner).
            let mut v = t.zero();
            for j in (1..p4.len()).rev() {
                v = t.add(&t.mul(&v, &c), &p4[j]);
            }
            // legendre_q(v) = v^{(q-1)/2} (v should be a k-element).
            let lv = t.pow(&v, half_q1);
            println!(
                "sample {i}: legendre_q(P4(c)) = {}",
                if t.is_zero(&lv) {
                    "0 (c is a root of P4)"
                } else if lv == t.one() {
                    "+1"
                } else {
                    "-1"
                }
            );
        }

        // --- Exponent and powmod verification (the gd=4 vs legendre=-1
        // contradiction points here). ---
        // (1) half_qpow_limbs(2) must equal (47^14 - 1)/2 exactly.
        let exp14 = 47u128.pow(14);
        let want = (exp14 - 1) / 2;
        let want_l0 = (want & 0xFFFF_FFFF_FFFF_FFFF) as u64;
        let want_l1 = (want >> 64) as u64;
        let got = &half;
        let got_l0 = *got.get(0).unwrap_or(&0);
        let got_l1 = *got.get(1).unwrap_or(&0);
        println!(
            "half_qpow_limbs(2): want [{want_l0}, {want_l1}], got [{got_l0}, {got_l1}] (len {})",
            got.len()
        );

        // (2) For sample 2 (legendre_q(P4(c)) = -1): compute s two ways.
        //     Way A: the machinery, powmod_poly_limbs(t, &r, &half, &p4).
        //     Way B: (47^14-1)/2 = 47^7 * (47^7-1)/2 + (47^7-1)/2, so
        //            s = (r^{47^7})^{(47^7-1)/2} * r^{(47^7-1)/2} mod p4,
        //            with both u64 exponents (< 47^7) via tower pow.
        {
            let i = 2u64;
            let x: El = (0..28)
                .map(|l| {
                    let h = i
                        .wrapping_mul(2654435761)
                        .wrapping_add((l as u64).wrapping_mul(0x9E3779B1));
                    (h >> 17) % 47
                })
                .collect();
            let x1 = t.pow(&x, q);
            let x2 = t.pow(&x1, q);
            let x3 = t.pow(&x2, q);
            let c = t.add(&t.add(&x, &x1), &t.add(&x2, &x3));
            let r: Vec<El> = vec![t.neg(&c), t.one()];
            // Way A.
            let sA = powmod_poly_limbs(t, &r, &half, &p4);
            // Way B. r is a polynomial and t.pow acts on El, so verify the
            // exponent identity on tower elements instead:
            // w^{(47^14-1)/2} vs (w^{47^7})^{(47^7-1)/2} * w^{(47^7-1)/2}.
            let q7 = 47u64.pow(7);
            let h7 = (q7 - 1) / 2;
            let z: El = vec![0u64; 28]
                .into_iter()
                .enumerate()
                .map(|(l, _)| if l == 1 { 1 } else { 0 })
                .collect();
            // z = tower generator (limb 1 = 1)? Confirm via the modulus...
            // Simpler: use any nonzero tower element w and check the identity
            // w^{(47^14-1)/2} == (w^{47^7})^{(47^7-1)/2} * w^{(47^7-1)/2}.
            // Local left-to-right square-and-multiply over tower El, exp as
            // little-endian u64 limbs (replaces the undefined helper).
            let powmod_elem_limbs = |a: &El, exp: &[u64]| -> El {
                let mut res = t.one();
                let mut started = false;
                for &limb in exp.iter().rev() {
                    for bit in (0..64).rev() {
                        if started {
                            res = t.mul(&res, &res);
                        }
                        if (limb >> bit) & 1 == 1 {
                            if started {
                                res = t.mul(&res, a);
                            } else {
                                res = a.clone();
                                started = true;
                            }
                        }
                    }
                }
                res
            };
            let w: El = t.from_u64(3);
            let e14 = &half; // (47^14-1)/2 as limbs
            let lhs = powmod_elem_limbs(&w, e14);
            let wq = t.pow(&w, q7);
            let r1 = powmod_elem_limbs(&wq, &[h7]);
            let r2 = powmod_elem_limbs(&w, &[h7]);
            let rhs = t.mul(&r1, &r2);
            println!(
                "exponent identity on w=3: lhs == rhs ? {}",
                lhs == rhs
            );
            // And the machinery's s for sample 2: is s^2 == 1 mod p4?
            // s^2 == 1 mod P4 holds iff every irreducible factor of P4 has
            // degree <= 2 over k (a degree-4 irreducible factor has roots
            // outside F_{q^2}, so s^2 != 1 there).
            let mut s2 = crate::poly::poly_mod(
                t,
                &crate::poly::poly_mul(t, &sA, &sA),
                &p4,
            );
            trim(t, &mut s2);
            println!(
                "sample 2: s^2 mod p4 == 1 ? {} (s == 1 everywhere ? {})",
                s2 == vec![t.one()],
                sA == {
                    let mut o = p4.clone();
                    trim(t, &mut o);
                    o
                }
            );
        }
    }

    /// T-706 H3 discrimination: is M squarefree over k? If not, the DDF
    /// profile's degree violations are explained by residual multiplicity
    /// copies re-pushed at multiples of their true degree, and equal_degree_split's
    /// "product of degree-e factors" premise is false on the j = 2 factor.
    /// VERDICT (2026-12-17, cprime-sqfree-diag2, 164s): H3 CONFIRMED —
    /// M = a_2^2 * a_4^4 (no simple factors), rad(M) deg 54 vs deg M 132,
    /// 8/13 raw pushes violate deg = j; rad(M) DDF profile is clean
    /// [(1,4),(2,2),(3,3),(4,4),(8,8),(13,13),(20,20)], total 54; g_2 has
    /// a degree-4 k-linear part. Fix v2: DDF on rad(M) in
    /// holomorphic_numerators. This test is #[ignore]d (one-shot, 165s);
    /// re-run explicitly with the full test path.
    /// Verdict rules:
    ///   - deg rad(M) < deg M: multiplicity copies exist => H3 confirmed;
    ///   - any push (j, g) with deg g % j != 0: DDF invariant violated on the
    ///     raw (non-squarefree) input;
    ///   - deg gcd(g_2, Z^q - Z) > 0: residual k-linear copies in g_2 (linear
    ///     factors never split under the e = 2 character: for x in F_q^*,
    ///     x^{(q^2-1)/2} = +1 always).
    #[test]
    #[ignore]
    fn cprime_m_squarefree_diagnostic() {
        use crate::pairing_dictionary::build_context_with;
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, squarefree_decomposition,
            trigonal_construct,
        };
        let ctx = build_context_with(&[0usize, 1, 2, 4]);
        let t = &ctx.t;
        let index = 5usize;
        let pairing = pairings6()[index];
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let rulings = rulings_construct(t, &model, &ctx.points);
        let trig = trigonal_construct(t, &ctx.b, &model, &rulings[0]);
        let m = stage1_m(t, &trig.equation, &trig);
        let factors = ddf_profile(t, &m);
        let deg_m = m.len() - 1;
        println!("M deg {deg_m}; DDF pushes recorded: {}", factors.len());

        // (a) Multiplicity structure (Yun): a_i = product of the irreducible
        // factors of M of multiplicity exactly i+1.
        let yun = squarefree_decomposition(t, &m);
        let mut rad: Vec<El> = vec![t.one()];
        let mut rad_deg = 0usize;
        for (i, a) in yun.iter().enumerate() {
            let mut am = a.to_vec();
            trim(t, &mut am);
            let d = am.len().saturating_sub(1);
            if d > 0 {
                println!("multiplicity exactly {}: deg {d}", i + 1);
                rad = crate::poly::poly_mul(t, &rad, &am);
                rad_deg += d;
            }
        }
        println!("rad(M) deg {rad_deg} vs M deg {deg_m}");

        // (b) Audit of the recorded pushes: the DDF invariant forces
        // deg(g_j) % j == 0 on a squarefree input.
        let mut violations = 0usize;
        for &(j, ref g) in factors.iter() {
            let d = g.len() - 1;
            if d % j != 0 {
                violations += 1;
                println!("VIOLATION: push j = {j}, deg {d}");
            }
        }
        println!("push audit: {violations}/{} violations", factors.len());

        // (c) DDF on rad(M): the true distinct-degree profile (same carried-
        // zpow loop as ddf_profile, starting from the radical).
        let mut remaining = rad;
        trim(t, &mut remaining);
        let e47_7 = 47u64.pow(7);
        let mut zpow: Vec<El> = Vec::new();
        let mut j = 1usize;
        let mut rad_factors: Vec<(usize, usize)> = Vec::new();
        while {
            let mut r = remaining.clone();
            trim(t, &mut r);
            r.len() > 1
        } && j <= 64 {
            let z: Vec<El> = if zpow.is_empty() {
                vec![t.zero(), t.one()]
            } else {
                crate::poly::poly_mod(t, &zpow, &remaining)
            };
            zpow = powmod_poly_limbs(t, &z, &[e47_7], &remaining);
            while zpow.len() < 2 {
                zpow.push(t.zero());
            }
            let mut zm = zpow.clone();
            zm[1] = t.sub(&zm[1], &t.one());
            trim(t, &mut zm);
            let g = crate::poly::poly_gcd(t, &remaining, &zm);
            let mut gm = g;
            trim(t, &mut gm);
            if gm.len() > 1 {
                rad_factors.push((j, gm.len() - 1));
                remaining = div_poly_exact(t, &remaining, &gm);
            }
            j += 1;
        }
        let total: usize = rad_factors.iter().map(|&(_, d)| d).sum();
        println!("rad(M) DDF profile (j, deg): {rad_factors:?}");
        println!(
            "rad(M) DDF total degree {total} vs deg rad {rad_deg}{}{}",
            if total != rad_deg { " (TRUNCATED or incomplete)" } else { "" },
            if j > 64 { " (hit j <= 64 bound)" } else { "" }
        );
        for &(jj, d) in rad_factors.iter() {
            assert_eq!(d % jj, 0, "radical DDF invariant broken at j = {jj}");
        }

        // (d) k-linearity deciders on g_2: the degree of gcd(g_2, Z^{q^j} - Z)
        // is the degree of the part of g_2 whose factors have degree dividing j.
        let &(_, ref g2) = factors
            .iter()
            .find(|&&(j, _)| j == 2)
            .expect("no j = 2 push");
        let zpoly: Vec<El> = vec![t.zero(), t.one()];
        for e in [1usize, 2] {
            let zg = powmod_poly_limbs(t, &zpoly, &qpow_limbs(e), g2);
            let mut zgm = zg;
            while zgm.len() < 2 {
                zgm.push(t.zero());
            }
            let mut zm = zgm;
            zm[1] = t.sub(&zm[1], &t.one());
            trim(t, &mut zm);
            let g = crate::poly::poly_gcd(t, g2, &zm);
            let mut gm = g;
            trim(t, &mut gm);
            let d = gm.len().saturating_sub(1);
            if e == 1 {
                println!(
                    "deg gcd(g_2, Z^q - Z) = {d} (k-linear part; > 0 => residual copies)"
                );
            } else {
                println!("deg gcd(g_2, Z^q^2 - Z) = {d} (degree-<=2 part of g_2)");
            }
        }
    }

    /// T-706 root-cause fix: the equal-degree splitter over k = F_47^7,
    /// embedded in the tower F_47^28 (q = 47^7; k-elements are the q-fixed
    /// points, [F_47^28 : k] = 4). Three cases:
    /// (a) e = 1 on a product of four distinct F_47-linear factors;
    /// (b) the base case: an irreducible quartic over k (the minimal
    ///     polynomial of the tower generator z over k) is returned as-is;
    /// (c) e = 2 on a product of two distinct irreducible k-quadratics,
    ///     built as minimal polynomials of trace elements w + w^{q^2} ∈
    ///     F_{47^14} \ k for two tower basis elements.
    #[test]
    fn equal_degree_split_over_k() {
        let t = Tower::new();
        let q = 47u64.pow(7);

        // (a) e = 1: f = y (y-1) (y-2) (y-3) over F_47.
        let mut f = vec![t.one()];
        for c in 0..4u64 {
            let lin = vec![t.neg(&t.from_u64(c)), t.one()];
            f = crate::poly::poly_mul(&t, &f, &lin);
        }
        let comps = equal_degree_split(&t, &f, 1).expect("e=1 split of four linear factors");
        assert_eq!(comps.len(), 4, "e=1: four linear components expected");
        let mut prod = vec![t.one()];
        for c in &comps {
            assert_eq!(c.len(), 2, "e=1: every component must be linear");
            assert!(
                !t.is_zero(c.last().unwrap()),
                "e=1: component must be monic (nonzero leading coeff)"
            );
            prod = crate::poly::poly_mul(&t, &prod, c);
        }
        trim(&t, &mut prod);
        assert_eq!(prod, f, "e=1: component product must reconstruct f");

        // (b) base case: the minimal polynomial of z (tower generator) over
        //     k is irreducible of degree 4 = [k(z) : k].
        let z: El = {
            let mut e = vec![0u64; 28];
            e[1] = 1;
            e
        };
        let mut orbit = vec![z.clone()];
        for _ in 1..4 {
            let nxt = t.pow(orbit.last().unwrap(), q);
            assert!(
                !orbit.contains(&nxt),
                "z orbit must have length 4 over k (generator check)"
            );
            orbit.push(nxt);
        }
        let mut m = vec![t.one()];
        for w in &orbit {
            let lin = vec![t.neg(w), t.one()];
            m = crate::poly::poly_mul(&t, &m, &lin);
        }
        trim(&t, &mut m);
        assert_eq!(m.len(), 5, "minimal polynomial of z over k has degree 4");
        let comps = equal_degree_split(&t, &m, 4).expect("e=4 split");
        assert_eq!(comps.len(), 1, "irreducible quartic: single component");
        assert_eq!(comps[0], m, "base case returns the factor as-is");

        // (c) e = 2: two distinct irreducible k-quadratics from trace
        //     elements a = w + w^{q^2} ∈ F_{47^14} \ k (a^{q^2} = w^{q^2} +
        //     w^{q^4} = w^{q^2} + w = a, since w^{q^4} = w^{47^28} = w for
        //     every tower element; F_{47^14} is the fixed field of
        //     Frobenius^{14} = (Frobenius^7)^2).
        let mut f2 = vec![t.one()];
        for base in [&z, &{
            let mut e = vec![0u64; 28];
            e[2] = 1;
            e
        }] {
            // w^{q^2} = (w^q)^q: q^2 = 47^14 does NOT fit u64, so apply the
            // q-Frobenius twice instead of one pow with the overflowed exponent.
            let aq2 = t.pow(&t.pow(base, q), q);
            let a = t.add(base, &aq2);
            let aq = t.pow(&a, q);
            // m_a(y) = (y - a)(y - a^q) = y^2 - (a + a^q) y + a^{q+1}
            let tr = t.add(&a, &aq);
            let nm = t.mul(&a, &aq);
            let quad = vec![nm, t.neg(&tr), t.one()];
            f2 = crate::poly::poly_mul(&t, &f2, &quad);
        }
        trim(&t, &mut f2);
        assert_eq!(f2.len(), 5, "product of two k-quadratics has degree 4");
        let comps = equal_degree_split(&t, &f2, 2).expect("e=2 split of two quadratics");
        assert_eq!(comps.len(), 2, "e=2: two quadratic components expected");
        let mut prod = vec![t.one()];
        for c in &comps {
            assert_eq!(c.len(), 3, "e=2: every component must be quadratic");
            // Irreducibility certificate: a quadratic over k has a root in k
            // iff its discriminant is a square in k (char != 2). disc = b^2
            // - 4ac; check disc^{(q-1)/2} != 1 (disc != 0 by construction).
            let a0 = c[0].clone();
            let b = c[1].clone();
            let disc = t.sub(&t.mul(&b, &b), &t.mul(&t.from_u64(4), &a0));
            let d2 = t.pow(&disc, (q - 1) / 2);
            assert!(
                !t.is_zero(&disc) && d2 != t.one(),
                "e=2: component must be irreducible over k (nonsquare disc)"
            );
            prod = crate::poly::poly_mul(&t, &prod, c);
        }
        trim(&t, &mut prod);
        assert_eq!(prod, f2, "e=2: component product must reconstruct f2");
    }

    /// Regression for the reduction index in `reduce_mod_true_quartic`: from
    /// G = Z^4 + p Z^2 + q Z + r, Z^d = -p Z^{d-2} - q Z^{d-3} - r Z^{d-4},
    /// so the q-term lands at d-3. The pre-fix code wrote it at d-1, which
    /// is invisible at d = 4 but wrong for every d >= 5; found as kernel dim
    /// 0 in recon6 (candidate 5) on the first stage-2 exercise, although the
    /// 15 monomials span h^0(4K) of dim 10 and >= 5 relations are expected.
    #[test]
    fn reduce_mod_true_quartic_d5_plus() {
        let t = Tower::new();
        let p = t.from_u64(2);
        let q = t.from_u64(3);
        let r = t.from_u64(5);
        // G = Z^4 + 2 Z^2 + 3 Z + 5, all coefficients F_47-constant.
        let cst = |e: &El| Rat {
            num: vec![e.clone()],
            den: vec![t.one()],
        };
        let p_rat = cst(&p);
        let q_rat = cst(&q);
        let r_rat = cst(&r);

        // w = Z^5: remainder must be -p Z^3 - q Z^2 - r Z.
        let w5: Vec<Vec<El>> = vec![
            vec![t.zero()],
            vec![t.zero()],
            vec![t.zero()],
            vec![t.zero()],
            vec![t.zero()],
            vec![t.one()],
        ];
        let rem5 = reduce_mod_true_quartic(&t, &w5, &p_rat, &q_rat, &r_rat);
        let want5: Vec<Rat> = vec![
            cst(&t.zero()),
            cst(&t.neg(&r)),
            cst(&t.neg(&q)),
            cst(&t.neg(&p)),
        ];
        assert_eq!(rem5.len(), want5.len(), "Z^5 remainder degree");
        for (got, want) in rem5.iter().zip(&want5) {
            assert_eq!(got.num, want.num);
            assert_eq!(got.den, want.den);
        }

        // w = Z^6: Z^6 = Z^2 * Z^4 = Z^2(-p Z^2 - q Z - r)
        //   = -p Z^4 - q Z^3 - r Z^2 = -p(-p Z^2 - q Z - r) - q Z^3 - r Z^2
        //   = -q Z^3 + (p^2 - r) Z^2 + pq Z + pr
        //   = -3 Z^3 - Z^2 + 6 Z + 10  (mod 47, p=2, q=3, r=5).
        let w6: Vec<Vec<El>> = vec![
            vec![t.zero()],
            vec![t.zero()],
            vec![t.zero()],
            vec![t.zero()],
            vec![t.zero()],
            vec![t.zero()],
            vec![t.one()],
        ];
        let rem6 = reduce_mod_true_quartic(&t, &w6, &p_rat, &q_rat, &r_rat);
        let want6: Vec<Rat> = vec![
            cst(&t.from_u64(10)),
            cst(&t.from_u64(6)),
            cst(&t.neg(&t.one())),
            cst(&t.neg(&t.from_u64(3))),
        ];
        assert_eq!(rem6.len(), want6.len(), "Z^6 remainder degree");
        for (got, want) in rem6.iter().zip(&want6) {
            assert_eq!(got.num, want.num);
            assert_eq!(got.den, want.den);
        }

        // Divisibility certificate: w6 - rem6 = (Z^2 - 2) * G exactly.
        let g: Vec<El> = vec![r.clone(), q.clone(), p.clone(), t.zero(), t.one()];
        let quotient: Vec<El> = vec![t.neg(&t.from_u64(2)), t.zero(), t.one()];
        let rhs = crate::poly::poly_mul(&t, &g, &quotient);
        let mut lhs: Vec<El> = Vec::new();
        for j in 0..w6.len() {
            let base = w6[j][0].clone();
            let sub = rem6
                .get(j)
                .map(|r| r.num[0].clone())
                .unwrap_or_else(|| t.zero());
            lhs.push(t.sub(&base, &sub));
        }
        assert_eq!(lhs.len(), rhs.len(), "certificate polynomial degree");
        for (a, b) in lhs.iter().zip(&rhs) {
            assert_eq!(a, b, "Z^6 certificate: w6 - rem must equal (Z^2-2)*G");
        }
    }
}
