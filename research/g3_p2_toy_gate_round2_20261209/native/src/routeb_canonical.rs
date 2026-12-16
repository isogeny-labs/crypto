//! Canonical models of the three-node genus-4 curves T' in Route B.
//!
//! On the elliptic normalization E=nu T', let the six section ramification
//! points be P_i=(u_i,z_i), and put R(u)=prod_i(u-u_i). Every function in
//! L(sum_i P_i) has the form (p(u)+q(u)z)/R(u), with deg p<=6, deg q<=4,
//! and p(u_i)-z_i*q(u_i)=0 (so the conjugate point is not a pole). The
//! dualizing space of T' is cut out by opposite residues at each glued pair.
//! Four canonical functions remain. Their numerators p+qz give the canonical
//! embedding, and the unique quadric is computed by exact coefficientwise
//! elimination using z^2=B(u).

use crate::ff::Field;
use crate::poly::{poly_eval, poly_gcd, poly_mul, trim};
use crate::routeb::{linear_roots_fp7, upoly_resultant, BigonalData};
use crate::tower::{El, Tower};

#[derive(Clone, Debug)]
pub struct CanonicalPoint {
    pub u: El,
    pub z: El,
}

/// The six points of nu T' over which nu T~' -> nu T' ramifies.
pub fn bigonal_ramification_points(t: &Tower, b: &BigonalData) -> Vec<CanonicalPoint> {
    let mut out = Vec::new();
    for u in linear_roots_fp7(t, &b.section_branch) {
        let z = t
            .sqrt(&poly_eval(t, &b.quotient_branch, &u))
            .expect("section branch value is not on nu T'");
        let constant = poly_eval(t, &b.section_constant, &u);
        let linear = poly_eval(t, &b.section_linear, &u);
        let evaluate = |z: &El| t.add(&constant, &t.mul(&t.from_u64(2), &t.mul(&linear, z)));
        let selected = if t.is_zero(&evaluate(&z)) {
            z
        } else {
            let other = t.neg(&z);
            assert!(t.is_zero(&evaluate(&other)));
            other
        };
        out.push(CanonicalPoint { u, z: selected });
    }
    assert_eq!(out.len(), 6);
    out
}

pub type Pairing = [[usize; 2]; 3];

/// All 15 unordered pairings of six labelled points, in deterministic order.
pub fn pairings6() -> Vec<Pairing> {
    fn recurse(remaining: &[usize], prefix: &mut Vec<[usize; 2]>, out: &mut Vec<Pairing>) {
        if remaining.is_empty() {
            out.push(prefix.clone().try_into().unwrap());
            return;
        }
        let first = remaining[0];
        for j in 1..remaining.len() {
            let second = remaining[j];
            let mut rest = remaining[1..].to_vec();
            rest.remove(j - 1);
            prefix.push([first, second]);
            recurse(&rest, prefix, out);
            prefix.pop();
        }
    }
    let mut out = Vec::new();
    recurse(&[0, 1, 2, 3, 4, 5], &mut Vec::new(), &mut out);
    assert_eq!(out.len(), 15);
    out
}

fn add(t: &Tower, a: &[El], b: &[El]) -> Vec<El> {
    let mut out = Vec::with_capacity(a.len().max(b.len()));
    for i in 0..a.len().max(b.len()) {
        out.push(t.add(a.get(i).unwrap_or(&t.zero()), b.get(i).unwrap_or(&t.zero())));
    }
    trim(t, &mut out);
    out
}

fn derivative(t: &Tower, a: &[El]) -> Vec<El> {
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

fn sub(t: &Tower, a: &[El], b: &[El]) -> Vec<El> {
    add(t, a, &scale(t, b, &t.neg(&t.one())))
}

fn scale(t: &Tower, a: &[El], c: &El) -> Vec<El> {
    let mut out: Vec<El> = a.iter().map(|x| t.mul(x, c)).collect();
    trim(t, &mut out);
    out
}

fn div_exact(t: &Tower, a: &[El], b: &[El]) -> Vec<El> {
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
        "polynomial division is not exact"
    );
    trim(t, &mut quotient);
    quotient
}

fn bi_add(t: &Tower, a: &[Vec<El>], b: &[Vec<El>]) -> Vec<Vec<El>> {
    let mut out: Vec<Vec<El>> = (0..a.len().max(b.len()))
        .map(|i| {
            let empty = vec![t.zero()];
            add(t, a.get(i).unwrap_or(&empty), b.get(i).unwrap_or(&empty))
        })
        .collect();
    while out.len() > 1 && out.last().unwrap().len() == 1 && t.is_zero(&out.last().unwrap()[0]) {
        out.pop();
    }
    out
}

fn bi_scale(t: &Tower, a: &[Vec<El>], c: &El) -> Vec<Vec<El>> {
    a.iter().map(|p| scale(t, p, c)).collect()
}

fn bi_sub(t: &Tower, a: &[Vec<El>], b: &[Vec<El>]) -> Vec<Vec<El>> {
    bi_add(t, a, &bi_scale(t, b, &t.neg(&t.one())))
}

fn bi_mul(t: &Tower, a: &[Vec<El>], b: &[Vec<El>]) -> Vec<Vec<El>> {
    let mut out = vec![vec![t.zero()]; a.len() + b.len() - 1];
    for (i, ai) in a.iter().enumerate() {
        for (j, bj) in b.iter().enumerate() {
            out[i + j] = add(t, &out[i + j], &poly_mul(t, ai, bj));
        }
    }
    out
}

fn bi_constant(a: &[El]) -> Vec<Vec<El>> {
    a.iter().map(|c| vec![c.clone()]).collect()
}

/// Exact reduced row-echelon nullspace over the tower.
fn nullspace(t: &Tower, rows: &[Vec<El>], variables: usize) -> Vec<Vec<El>> {
    let mut a = rows.to_vec();
    assert!(a.iter().all(|row| row.len() == variables));
    let mut pivot_columns = Vec::new();
    let mut pivot_row = 0;
    for col in 0..variables {
        let Some(selected) = (pivot_row..a.len()).find(|&i| !t.is_zero(&a[i][col])) else {
            continue;
        };
        a.swap(pivot_row, selected);
        let inv = t.inv(&a[pivot_row][col]);
        for j in col..variables {
            a[pivot_row][j] = t.mul(&a[pivot_row][j], &inv);
        }
        for i in 0..a.len() {
            if i == pivot_row || t.is_zero(&a[i][col]) {
                continue;
            }
            let factor = a[i][col].clone();
            for j in col..variables {
                a[i][j] = t.sub(&a[i][j], &t.mul(&factor, &a[pivot_row][j]));
            }
        }
        pivot_columns.push(col);
        pivot_row += 1;
        if pivot_row == a.len() {
            break;
        }
    }
    let mut free = Vec::new();
    for col in 0..variables {
        if !pivot_columns.contains(&col) {
            free.push(col);
        }
    }
    free.iter()
        .map(|&free_col| {
            let mut v = vec![t.zero(); variables];
            v[free_col] = t.one();
            for (i, &pivot_col) in pivot_columns.iter().enumerate() {
                v[pivot_col] = t.neg(&a[i][free_col]);
            }
            v
        })
        .collect()
}

#[derive(Clone, Debug)]
pub struct CanonicalFunction {
    /// p(u), with at most seven coefficients.
    pub p: Vec<El>,
    /// q(u), with at most five coefficients; the function numerator is p+qz.
    pub q: Vec<El>,
}

impl CanonicalFunction {
    pub fn evaluate(&self, t: &Tower, point: &CanonicalPoint) -> El {
        t.add(
            &poly_eval(t, &self.p, &point.u),
            &t.mul(&poly_eval(t, &self.q, &point.u), &point.z),
        )
    }
}

#[derive(Clone, Debug)]
pub struct CanonicalModel {
    pub pairing: Pairing,
    pub functions: [CanonicalFunction; 4],
    /// Symmetric coefficients q_{jk}, j<=k, in row-major triangular order.
    pub quadric: [El; 10],
    pub quadric_matrix: [[El; 4]; 4],
    pub quadric_determinant: El,
}

fn monomial_index(j: usize, k: usize) -> usize {
    assert!(j <= k && k < 4);
    match (j, k) {
        (0, 0) => 0,
        (0, 1) => 1,
        (0, 2) => 2,
        (0, 3) => 3,
        (1, 1) => 4,
        (1, 2) => 5,
        (1, 3) => 6,
        (2, 2) => 7,
        (2, 3) => 8,
        (3, 3) => 9,
        _ => unreachable!(),
    }
}

fn projective_equal(t: &Tower, a: &[El; 4], b: &[El; 4]) -> bool {
    (0..4).all(|i| (0..4).all(|j| t.mul(&a[i], &b[j]) == t.mul(&a[j], &b[i])))
}

fn determinant4(t: &Tower, mut a: [[El; 4]; 4]) -> El {
    let mut det = t.one();
    for col in 0..4 {
        let Some(pivot) = (col..4).find(|&i| !t.is_zero(&a[i][col])) else {
            return t.zero();
        };
        if pivot != col {
            a.swap(pivot, col);
            det = t.neg(&det);
        }
        let pivot_value = a[col][col].clone();
        det = t.mul(&det, &pivot_value);
        let inv = t.inv(&pivot_value);
        for i in col + 1..4 {
            let factor = t.mul(&a[i][col], &inv);
            for j in col + 1..4 {
                a[i][j] = t.sub(&a[i][j], &t.mul(&factor, &a[col][j]));
            }
        }
    }
    det
}

/// Construct the canonical embedding and its unique quadric for one pairing.
pub fn canonical_construct(
    t: &Tower,
    b: &BigonalData,
    points: &[CanonicalPoint],
    pairing: Pairing,
) -> CanonicalModel {
    assert_eq!(points.len(), 6);
    let mut r = vec![t.one()];
    for point in points {
        r = poly_mul(t, &r, &[t.neg(&point.u), t.one()]);
    }
    let dr = derivative(t, &r);
    let mut rows = Vec::new();
    // No pole at the conjugate (u_i,-z_i): p(u_i)-z_i*q(u_i)=0.
    for point in points {
        let mut row = vec![t.zero(); 12];
        let mut upow = t.one();
        for j in 0..7 {
            row[j] = upow.clone();
            if j < 5 {
                row[7 + j] = t.neg(&t.mul(&point.z, &upow));
            }
            upow = t.mul(&upow, &point.u);
        }
        rows.push(row);
    }
    // Opposite residues at each glued pair. At P_i the residue is
    // (p+zq)/(z*R'), since du/z is the regular differential on E.
    for [i, j] in pairing {
        let mut row = vec![t.zero(); 12];
        for (index, sign) in [(i, t.one()), (j, t.one())] {
            let point = &points[index];
            let denominator = t.mul(&point.z, &poly_eval(t, &dr, &point.u));
            let inv = t.inv(&denominator);
            let mut upow = t.one();
            for degree in 0..7 {
                let contribution = t.mul(&upow, &inv);
                row[degree] = t.add(&row[degree], &t.mul(&sign, &contribution));
                if degree < 5 {
                    let qcontribution = t.mul(&point.z, &contribution);
                    row[7 + degree] = t.add(&row[7 + degree], &t.mul(&sign, &qcontribution));
                }
                upow = t.mul(&upow, &point.u);
            }
        }
        rows.push(row);
    }
    let basis = nullspace(t, &rows, 12);
    assert_eq!(basis.len(), 4, "canonical space is not four-dimensional");
    let functions: [CanonicalFunction; 4] = basis
        .into_iter()
        .map(|v| CanonicalFunction {
            p: v[..7].to_vec(),
            q: v[7..].to_vec(),
        })
        .collect::<Vec<_>>()
        .try_into()
        .unwrap();

    // The canonical map must identify the two preimages of every node.
    for [i, j] in pairing {
        let a: [El; 4] = std::array::from_fn(|k| functions[k].evaluate(t, &points[i]));
        let b: [El; 4] = std::array::from_fn(|k| functions[k].evaluate(t, &points[j]));
        assert!(a.iter().any(|c| !t.is_zero(c)) && b.iter().any(|c| !t.is_zero(c)));
        assert!(
            projective_equal(t, &a, &b),
            "canonical map does not descend at a node"
        );
    }

    // For F_j=p_j+q_j*z, F_j*F_k=(p_j*p_k+q_j*q_k*B)
    // +(p_j*q_k+p_k*q_j)*z. Every coefficient of both parts gives one linear
    // equation for the ten symmetric quadric coefficients.
    let mut products = Vec::new();
    for j in 0..4 {
        for k in j..4 {
            let fj = &functions[j];
            let fk = &functions[k];
            let constant = add(
                t,
                &poly_mul(t, &fj.p, &fk.p),
                &poly_mul(t, &poly_mul(t, &fj.q, &fk.q), &b.quotient_branch),
            );
            let linear = add(t, &poly_mul(t, &fj.p, &fk.q), &poly_mul(t, &fk.p, &fj.q));
            products.push((constant, linear));
        }
    }
    let mut quadric_rows = Vec::new();
    for degree in 0..13 {
        let mut row = vec![t.zero(); 10];
        for (index, (constant, _)) in products.iter().enumerate() {
            row[index] = constant.get(degree).cloned().unwrap_or_else(|| t.zero());
        }
        quadric_rows.push(row);
    }
    for degree in 0..11 {
        let mut row = vec![t.zero(); 10];
        for (index, (_, linear)) in products.iter().enumerate() {
            row[index] = linear.get(degree).cloned().unwrap_or_else(|| t.zero());
        }
        quadric_rows.push(row);
    }
    let quadric_basis = nullspace(t, &quadric_rows, 10);
    assert_eq!(quadric_basis.len(), 1, "canonical quadric is not unique");
    let quadric: [El; 10] = quadric_basis[0].clone().try_into().unwrap();
    assert!(quadric.iter().any(|c| !t.is_zero(c)));
    let inv2 = t.inv(&t.from_u64(2));
    let mut matrix: [[El; 4]; 4] = std::array::from_fn(|_| std::array::from_fn(|_| t.zero()));
    for j in 0..4 {
        for k in j..4 {
            let coefficient = quadric[monomial_index(j, k)].clone();
            if j == k {
                matrix[j][j] = coefficient;
            } else {
                let off = t.mul(&coefficient, &inv2);
                matrix[j][k] = off.clone();
                matrix[k][j] = off;
            }
        }
    }
    let determinant = determinant4(t, matrix.clone());
    assert!(!t.is_zero(&determinant), "canonical quadric is singular");
    CanonicalModel {
        pairing,
        functions,
        quadric,
        quadric_matrix: matrix,
        quadric_determinant: determinant,
    }
}

/// Evaluate the quadric in the four canonical numerator coordinates.
pub fn quadric_evaluate(t: &Tower, model: &CanonicalModel, x: &[El; 4]) -> El {
    let mut out = t.zero();
    for j in 0..4 {
        for k in j..4 {
            out = t.add(
                &out,
                &t.mul(&model.quadric[monomial_index(j, k)], &t.mul(&x[j], &x[k])),
            );
        }
    }
    out
}

fn polar(t: &Tower, model: &CanonicalModel, a: &[El; 4], b: &[El; 4]) -> El {
    let mut out = t.zero();
    for i in 0..4 {
        for j in 0..4 {
            out = t.add(
                &out,
                &t.mul(&a[i], &t.mul(&model.quadric_matrix[i][j], &b[j])),
            );
        }
    }
    out
}

fn linear_evaluate(t: &Tower, form: &[El; 4], x: &[El; 4]) -> El {
    (0..4).fold(t.zero(), |acc, i| t.add(&acc, &t.mul(&form[i], &x[i])))
}

/// One ruling map [H1(X):H2(X)]. The two forms vanish on the ruling line
/// span(point,direction), so their pencil is the pencil of planes through it.
#[derive(Clone, Debug)]
pub struct RulingData {
    pub point: [El; 4],
    pub direction: [El; 4],
    pub plane_forms: [[El; 4]; 2],
}

impl RulingData {
    pub fn evaluate(&self, t: &Tower, x: &[El; 4]) -> [El; 2] {
        [
            linear_evaluate(t, &self.plane_forms[0], x),
            linear_evaluate(t, &self.plane_forms[1], x),
        ]
    }
}

/// Factor the tangent-plane section at the first node image and return both
/// rulings of the smooth quadric.
pub fn rulings_construct(
    t: &Tower,
    model: &CanonicalModel,
    points: &[CanonicalPoint],
) -> [RulingData; 2] {
    let node = model.pairing[0][0];
    let p: [El; 4] = std::array::from_fn(|j| model.functions[j].evaluate(t, &points[node]));
    assert!(p.iter().any(|c| !t.is_zero(c)));
    assert!(t.is_zero(&quadric_evaluate(t, model, &p)));
    let tangent: Vec<El> = (0..4)
        .map(|j| {
            (0..4).fold(t.zero(), |acc, i| {
                t.add(&acc, &t.mul(&p[i], &model.quadric_matrix[i][j]))
            })
        })
        .collect();
    let tangent_basis = nullspace(t, &[tangent], 4);
    assert_eq!(tangent_basis.len(), 3);

    let mut selected = None;
    for i in 0..3 {
        for j in i + 1..3 {
            let e1: [El; 4] = tangent_basis[i].clone().try_into().unwrap();
            let e2: [El; 4] = tangent_basis[j].clone().try_into().unwrap();
            let independence = nullspace(t, &[p.to_vec(), e1.to_vec(), e2.to_vec()], 4);
            if independence.len() != 1 || t.is_zero(&quadric_evaluate(t, model, &e1)) {
                continue;
            }
            selected = Some((e1, e2));
            break;
        }
        if selected.is_some() {
            break;
        }
    }
    let (e1, e2) = selected.expect("no suitable tangent-plane basis");
    let a = quadric_evaluate(t, model, &e1);
    let b = t.mul(&t.from_u64(2), &polar(t, model, &e1, &e2));
    let c = quadric_evaluate(t, model, &e2);
    let disc = t.sub(&t.mul(&b, &b), &t.mul(&t.from_u64(4), &t.mul(&a, &c)));
    let sqrt = t
        .sqrt(&disc)
        .expect("tangent conic does not split over the tower");
    assert!(
        !t.is_zero(&sqrt),
        "tangent section is not two distinct lines"
    );
    let inv2a = t.inv(&t.mul(&t.from_u64(2), &a));
    let r1 = t.mul(&t.add(&t.neg(&b), &sqrt), &inv2a);
    let r2 = t.mul(&t.sub(&t.neg(&b), &sqrt), &inv2a);

    [r1, r2].map(|root| {
        let direction: [El; 4] = std::array::from_fn(|j| t.add(&t.mul(&root, &e1[j]), &e2[j]));
        assert!(t.is_zero(&quadric_evaluate(t, model, &direction)));
        assert!(t.is_zero(&polar(t, model, &p, &direction)));
        let forms = nullspace(t, &[p.to_vec(), direction.to_vec()], 4);
        assert_eq!(forms.len(), 2);
        RulingData {
            point: p.clone(),
            direction,
            plane_forms: [
                forms[0].clone().try_into().unwrap(),
                forms[1].clone().try_into().unwrap(),
            ],
        }
    })
}

#[derive(Clone, Debug)]
pub struct RationalPoly {
    pub num: Vec<El>,
    pub den: Vec<El>,
}

fn rational(t: &Tower, num: Vec<El>, den: Vec<El>) -> RationalPoly {
    assert!(den.iter().any(|c| !t.is_zero(c)));
    if num.len() == 1 && t.is_zero(&num[0]) {
        return RationalPoly {
            num: vec![t.zero()],
            den: vec![t.one()],
        };
    }
    let gcd = poly_gcd(t, &num, &den);
    let mut num = div_exact(t, &num, &gcd);
    let mut den = div_exact(t, &den, &gcd);
    let inv = t.inv(den.last().unwrap());
    for c in num.iter_mut().chain(den.iter_mut()) {
        *c = t.mul(c, &inv);
    }
    RationalPoly { num, den }
}

fn rational_eval(t: &Tower, a: &RationalPoly, x: &El) -> El {
    t.mul(&poly_eval(t, &a.num, x), &t.inv(&poly_eval(t, &a.den, x)))
}

fn rational_mul(t: &Tower, a: &RationalPoly, b: &RationalPoly) -> RationalPoly {
    rational(t, poly_mul(t, &a.num, &b.num), poly_mul(t, &a.den, &b.den))
}

fn rational_add(t: &Tower, a: &RationalPoly, b: &RationalPoly) -> RationalPoly {
    rational(
        t,
        add(
            t,
            &poly_mul(t, &a.num, &b.den),
            &poly_mul(t, &b.num, &a.den),
        ),
        poly_mul(t, &a.den, &b.den),
    )
}

fn rational_scale(t: &Tower, a: &RationalPoly, c: &El) -> RationalPoly {
    rational(t, scale(t, &a.num, c), a.den.clone())
}

fn rational_pow(t: &Tower, base: &[El], exponent: i32) -> RationalPoly {
    if exponent >= 0 {
        let mut out = vec![t.one()];
        for _ in 0..exponent {
            out = poly_mul(t, &out, base);
        }
        rational(t, out, vec![t.one()])
    } else {
        let mut out = vec![t.one()];
        for _ in 0..-exponent {
            out = poly_mul(t, &out, base);
        }
        rational(t, vec![t.one()], out)
    }
}

/// Product over a cubic ruling fibre of (delta_i-lambda), where
/// delta_i=E(u_i)/B(u_i). The resultant identity is
/// Res(F,E-lambda*B)/Res(F,B) * lead(F)^(deg B-deg(E-lambda*B)).
fn fibre_product_minus_lambda(
    t: &Tower,
    fibre: &[Vec<El>],
    e: &[Vec<El>],
    b: &[Vec<El>],
    lambda: &El,
) -> RationalPoly {
    let e_lambda = bi_sub(t, e, &bi_scale(t, b, lambda));
    let numerator = upoly_resultant(t, fibre, &e_lambda);
    let denominator = upoly_resultant(t, fibre, b);
    let exponent = b.len() as i32 - e_lambda.len() as i32;
    let factor = rational_pow(t, fibre.last().unwrap(), exponent);
    rational_mul(t, &rational(t, numerator, denominator), &factor)
}

/// Exact degree-4 model of the trigonal output C'.
#[derive(Clone, Debug)]
pub struct TrigonalModel {
    /// Cubic ruling fibre in u; each coefficient is a polynomial in t.
    pub fibre: [Vec<El>; 4],
    pub s1: RationalPoly,
    pub s2: RationalPoly,
    pub s3: RationalPoly,
    /// Coefficients of 1,Z,Z^2,Z^3,Z^4, each a polynomial in t:
    /// (Z^2-S2)^2-4*S3*(S1+2*Z)=0, cleared to primitive polynomials.
    pub equation: [Vec<El>; 5],
    /// Degree-9 base locus removed from the degree-12 ruling eliminant.
    pub base_locus: Vec<El>,
    /// The ruling fibre has z=-z_numerator/z_denominator.
    pub z_numerator: Vec<Vec<El>>,
    pub z_denominator: Vec<Vec<El>>,
}

/// Restrict a linear form on P^3 (constant coefficient vector) to the
/// canonical curve on E: the form evaluated at the canonical functions
/// F_j = p_j(u) + q_j(u) z gives (a(u), b(u)) with form|_E = a(u) + b(u) z.
pub(crate) fn form_on_canonical(
    t: &Tower,
    model: &CanonicalModel,
    form: &[El; 4],
) -> (Vec<El>, Vec<El>) {
    let mut a = vec![t.zero()];
    let mut b = vec![t.zero()];
    for j in 0..4 {
        a = add(t, &a, &scale(t, &model.functions[j].p, &form[j]));
        b = add(t, &b, &scale(t, &model.functions[j].q, &form[j]));
    }
    (a, b)
}

fn ruling_fibre_data(
    t: &Tower,
    b: &BigonalData,
    model: &CanonicalModel,
    ruling: &RulingData,
) -> (
    [Vec<El>; 4],
    Vec<El>,
    Vec<Vec<El>>,
    Vec<Vec<El>>,
    Vec<Vec<El>>,
) {
    ruling_fibre_data_full(t, b, model, ruling).0
}

/// Full ruling-fibre eliminant pieces for diagnostics: the three degree-12
/// eliminant coefficients c0,c1,c2 (before base-locus removal), the base
/// locus, and the fibre cubic.
pub fn ruling_fibre_data_full(
    t: &Tower,
    b: &BigonalData,
    model: &CanonicalModel,
    ruling: &RulingData,
) -> (
    ([Vec<El>; 4], Vec<El>, Vec<Vec<El>>, Vec<Vec<El>>, Vec<Vec<El>>),
    [Vec<El>; 3],
) {
    let (a0, b0) = form_on_canonical(t, model, &ruling.plane_forms[0]);
    let (a1, b1) = form_on_canonical(t, model, &ruling.plane_forms[1]);
    let u = &b.quotient_branch;
    let c0 = sub(
        t,
        &poly_mul(t, &a0, &a0),
        &poly_mul(t, &poly_mul(t, &b0, &b0), u),
    );
    let c2 = sub(
        t,
        &poly_mul(t, &a1, &a1),
        &poly_mul(t, &poly_mul(t, &b1, &b1), u),
    );
    let cross = sub(
        t,
        &poly_mul(t, &a0, &a1),
        &poly_mul(t, &poly_mul(t, &b0, &b1), u),
    );
    let c1 = scale(t, &cross, &t.neg(&t.from_u64(2)));
    let base = poly_gcd(t, &poly_gcd(t, &c0, &c1), &c2);
    assert_eq!(base.len(), 10, "ruling base locus is not degree 9");
    let n0 = div_exact(t, &c0, &base);
    let n1 = div_exact(t, &c1, &base);
    let n2 = div_exact(t, &c2, &base);
    assert!(n0.len() <= 4 && n1.len() <= 4 && n2.len() <= 4);
    let fibre: [Vec<El>; 4] = std::array::from_fn(|i| {
        let mut coeff = vec![
            n0.get(i).cloned().unwrap_or_else(|| t.zero()),
            n1.get(i).cloned().unwrap_or_else(|| t.zero()),
            n2.get(i).cloned().unwrap_or_else(|| t.zero()),
        ];
        trim(t, &mut coeff);
        coeff
    });
    assert!(fibre[3].iter().any(|c| !t.is_zero(c)));

    let at: Vec<Vec<El>> = (0..a0.len().max(a1.len()))
        .map(|i| {
            let mut c = vec![
                a0.get(i).cloned().unwrap_or_else(|| t.zero()),
                t.neg(&a1.get(i).cloned().unwrap_or_else(|| t.zero())),
            ];
            trim(t, &mut c);
            c
        })
        .collect();
    let bt: Vec<Vec<El>> = (0..b0.len().max(b1.len()))
        .map(|i| {
            let mut c = vec![
                b0.get(i).cloned().unwrap_or_else(|| t.zero()),
                t.neg(&b1.get(i).cloned().unwrap_or_else(|| t.zero())),
            ];
            trim(t, &mut c);
            c
        })
        .collect();
    let c = bi_constant(&b.section_constant);
    let d = bi_constant(&scale(t, &b.section_linear, &t.from_u64(2)));
    let e = bi_sub(t, &bi_mul(t, &c, &bt), &bi_mul(t, &d, &at));
    (
        (fibre, base, e, bt, at),
        [c0.clone(), c1.clone(), c2.clone()],
    )
}

/// The corrected ruling-ratio fibration (canonical-model audit, 2026-12-16).
///
/// The audit (commit 3cb5422462) showed the [F_j]-representation ruling-ratio
/// map is indeterminate at the six conjugates (u_i,-z_i): the six vanishing
/// constraints force every canonical numerator F_j to vanish there, so both
/// ruling-plane forms H_k vanish at the conjugates and the ruling-pencil base
/// locus gcd(c0,c1,c2) (degree 9) carries the six ramification u-coordinates
/// as ARTIFACT roots plus the genuine X cap L (3 points: node preimages +
/// transverse). Dividing the resultant c0+c1t+c2t^2 by that gcd also strips
/// the genuine transverse base u_* and distorts the fibre cubic (9 genuine
/// repeated-root values vs DL's 6).
///
/// This function divides the SAME resultant by the conjugate-artifact factor
/// R(u) = prod_i (u - u_i) (the six ramification u-coordinates of ctx.points,
/// the G_j = F_j/R denominator of the du/z trivialization) instead of by the
/// gcd. R(u) divides each c_i exactly (c_i(u_i) = 0 because H_k(u_i,-z_i) = 0
/// at the conjugates), and the quotient fibre' = (c0/R) + (c1/R)t + (c2/R)t^2
/// is degree 6 in u: resultant = R * (u-u_0)(u-u_2)(u-u_*) * F, so
/// resultant/R = (u-u_0)(u-u_2)(u-u_*) * F keeps the genuine base factors.
///
/// Returns (fibre', R, [c0,c1,c2]) where fibre' is [Vec<El>; 7] (degree 6 in
/// u, each coefficient a polynomial in the ruling coordinate t).
pub fn gprime_fibre_data(
    t: &Tower,
    b: &BigonalData,
    model: &CanonicalModel,
    ruling: &RulingData,
    points: &[CanonicalPoint],
) -> ([Vec<El>; 7], Vec<El>, [Vec<El>; 3]) {
    assert_eq!(points.len(), 6);
    let (a0, b0) = form_on_canonical(t, model, &ruling.plane_forms[0]);
    let (a1, b1) = form_on_canonical(t, model, &ruling.plane_forms[1]);
    let u = &b.quotient_branch;
    let c0 = sub(
        t,
        &poly_mul(t, &a0, &a0),
        &poly_mul(t, &poly_mul(t, &b0, &b0), u),
    );
    let c2 = sub(
        t,
        &poly_mul(t, &a1, &a1),
        &poly_mul(t, &poly_mul(t, &b1, &b1), u),
    );
    let cross = sub(
        t,
        &poly_mul(t, &a0, &a1),
        &poly_mul(t, &poly_mul(t, &b0, &b1), u),
    );
    let c1 = scale(t, &cross, &t.neg(&t.from_u64(2)));
    // R(u) = prod_i (u - u_i): the conjugate-artifact factor.
    let mut r_poly = vec![t.one()];
    for point in points {
        r_poly = poly_mul(t, &r_poly, &[t.neg(&point.u), t.one()]);
    }
    assert_eq!(r_poly.len(), 7, "R(u) is not degree 6");
    // R(u) must divide each c_i exactly (c_i(u_i) = 0 at the conjugates).
    let n0 = div_exact(t, &c0, &r_poly);
    let n1 = div_exact(t, &c1, &r_poly);
    let n2 = div_exact(t, &c2, &r_poly);
    // fibre' = (c0/R) + (c1/R)t + (c2/R)t^2: degree 6 in u.
    let deg = n0.len().max(n1.len()).max(n2.len());
    assert!(deg <= 7, "fibre' exceeds degree 6 in u");
    let mut fibre = Vec::new();
    for i in 0..deg {
        let mut coeff = vec![
            n0.get(i).cloned().unwrap_or_else(|| t.zero()),
            n1.get(i).cloned().unwrap_or_else(|| t.zero()),
            n2.get(i).cloned().unwrap_or_else(|| t.zero()),
        ];
        trim(t, &mut coeff);
        fibre.push(coeff);
    }
    while fibre.len() > 1 && fibre.last().unwrap().len() == 1 && t.is_zero(&fibre.last().unwrap()[0]) {
        fibre.pop();
    }
    let fibre: [Vec<El>; 7] = std::array::from_fn(|i| {
        fibre
            .get(i)
            .cloned()
            .unwrap_or_else(|| vec![t.zero()])
    });
    (fibre, r_poly, [c0, c1, c2])
}

/// Construct C' from one ruling by exact symmetric-function resultants.
pub fn trigonal_construct(
    t: &Tower,
    b: &BigonalData,
    model: &CanonicalModel,
    ruling: &RulingData,
) -> TrigonalModel {
    let (fibre, base_locus, e, denominator, z_numerator) = ruling_fibre_data(t, b, model, ruling);
    let s3 = fibre_product_minus_lambda(t, &fibre, &e, &denominator, &t.zero());
    let r1 = fibre_product_minus_lambda(t, &fibre, &e, &denominator, &t.one());
    let r2 = fibre_product_minus_lambda(t, &fibre, &e, &denominator, &t.from_u64(2));
    // R(lambda)=S3-S2*lambda+S1*lambda^2-lambda^3.
    let two_r1 = rational_scale(t, &r1, &t.from_u64(2));
    let s1 = rational_scale(
        t,
        &rational_add(
            t,
            &rational_add(t, &r2, &rational_scale(t, &two_r1, &t.neg(&t.one()))),
            &rational_add(t, &s3, &rational(t, vec![t.from_u64(6)], vec![t.one()])),
        ),
        &t.inv(&t.from_u64(2)),
    );
    let s2 = rational_add(
        t,
        &rational_add(t, &s3, &s1),
        &rational_scale(
            t,
            &rational_add(t, &r1, &rational(t, vec![t.one()], vec![t.one()])),
            &t.neg(&t.one()),
        ),
    );
    let c2 = rational_scale(t, &s2, &t.neg(&t.from_u64(2)));
    let c1 = rational_scale(t, &s3, &t.neg(&t.from_u64(8)));
    let c0 = rational_add(
        t,
        &rational_mul(t, &s2, &s2),
        &rational_scale(t, &rational_mul(t, &s3, &s1), &t.neg(&t.from_u64(4))),
    );
    let coefficients = [
        c0,
        c1,
        c2,
        rational(t, vec![t.zero()], vec![t.one()]),
        rational(t, vec![t.one()], vec![t.one()]),
    ];
    let mut common = vec![t.one()];
    for coefficient in &coefficients {
        let gcd = poly_gcd(t, &common, &coefficient.den);
        common = div_exact(t, &poly_mul(t, &common, &coefficient.den), &gcd);
    }
    let mut equation: [Vec<El>; 5] = std::array::from_fn(|_| vec![t.zero()]);
    for (i, coefficient) in coefficients.iter().enumerate() {
        let multiplier = div_exact(t, &common, &coefficient.den);
        equation[i] = poly_mul(t, &coefficient.num, &multiplier);
    }
    let mut content = equation[0].clone();
    for coefficient in equation.iter().skip(1) {
        content = poly_gcd(t, &content, coefficient);
    }
    if content.len() > 1 {
        for coefficient in equation.iter_mut() {
            *coefficient = div_exact(t, coefficient, &content);
        }
    }
    TrigonalModel {
        fibre,
        s1,
        s2,
        s3,
        equation,
        base_locus,
        z_numerator,
        z_denominator: denominator,
    }
}

/// Product of the factors having odd multiplicity in f, computed by exact
/// Yun squarefree factorization (characteristic zero-style loop; all
/// multiplicities here are below 47).
pub fn odd_squarefree_part(t: &Tower, f: &[El]) -> Vec<El> {
    let df = derivative(t, f);
    let gcd = poly_gcd(t, f, &df);
    let mut w = div_exact(t, f, &gcd);
    let c = div_exact(t, &df, &gcd);
    let mut d = sub(t, &c, &derivative(t, &w));
    let mut odd = vec![t.one()];
    let mut multiplicity = 1usize;
    while !(d.len() == 1 && t.is_zero(&d[0])) {
        let a = poly_gcd(t, &w, &d);
        if multiplicity % 2 == 1 {
            odd = poly_mul(t, &odd, &a);
        }
        w = div_exact(t, &w, &a);
        d = sub(t, &div_exact(t, &d, &a), &derivative(t, &w));
        multiplicity += 1;
        assert!(
            multiplicity < 47,
            "multiplicity reaches the field characteristic"
        );
    }
    if multiplicity % 2 == 1 {
        odd = poly_mul(t, &odd, &w);
    }
    let inv = t.inv(odd.last().unwrap());
    scale(t, &odd, &inv)
}

/// Complete squarefree (Yun) decomposition: returns [a_1, a_2, ...] where
/// a_m is the product of the irreducible factors of f having multiplicity
/// exactly m, so f = a_1 * a_2^2 * a_3^3 * ... up to a constant. Same loop
/// as odd_squarefree_part, collecting every multiplicity instead of only the
/// odd ones. All multiplicities here are below 47.
pub fn squarefree_decomposition(t: &Tower, f: &[El]) -> Vec<Vec<El>> {
    let df = derivative(t, f);
    let gcd = poly_gcd(t, f, &df);
    let mut w = div_exact(t, f, &gcd);
    let c = div_exact(t, &df, &gcd);
    let mut d = sub(t, &c, &derivative(t, &w));
    let mut out: Vec<Vec<El>> = Vec::new();
    let mut multiplicity = 1usize;
    while !(d.len() == 1 && t.is_zero(&d[0])) {
        let a = poly_gcd(t, &w, &d);
        let w_next = div_exact(t, &w, &a);
        let d_next = div_exact(t, &d, &a);
        w = w_next;
        d = sub(t, &d_next, &derivative(t, &w));
        out.push(a);
        multiplicity += 1;
        assert!(
            multiplicity < 47,
            "multiplicity reaches the field characteristic"
        );
    }
    // A nonconstant leftover would be the factor of this multiplicity.
    if w.len() > 1 {
        out.push(w);
    }
    out
}

/// Discriminant of the ORIGINAL (uncleared) C' equation
/// G_orig = (Z^2 - S2)^2 - 4*S3*(S1 + 2Z) = Z^4 + p Z^2 + q Z + r with
/// p = -2 S2, q = -8 S3, r = S2^2 - 4 S1 S3, as a reduced rational function
/// of the ruling coordinate t. Uses the depressed-quartic discriminant
/// (verified on x^4 - 1: Delta = -256):
///   Delta = 16 p^4 r - 4 p^3 q^2 - 128 p^2 r^2 + 144 p q^2 r - 27 q^4 +
///           256 r^3.
/// This is the clearing-free branch discriminator: the finite branch values
/// of the true t-map C' -> P^1 are the roots of `.num`, while the cleared
/// discriminant trigonal_discriminant mixes in the c_4 clearing artifacts.
pub fn trigonal_true_discriminant(t: &Tower, m: &TrigonalModel) -> RationalPoly {
    let two = t.from_u64(2);
    let four = t.from_u64(4);
    let eight = t.from_u64(8);
    // p = -2 S2, q = -8 S3, r = S2^2 - 4 S1 S3.
    let p = rational_scale(t, &m.s2, &t.neg(&two));
    let q = rational_scale(t, &m.s3, &t.neg(&eight));
    let r = rational_add(
        t,
        &rational_mul(t, &m.s2, &m.s2),
        &rational_scale(t, &rational_mul(t, &m.s1, &m.s3), &t.neg(&four)),
    );
    let p2 = rational_mul(t, &p, &p);
    let p3 = rational_mul(t, &p2, &p);
    let p4 = rational_mul(t, &p3, &p);
    let q2 = rational_mul(t, &q, &q);
    let q4 = rational_mul(t, &q2, &q2);
    let r2 = rational_mul(t, &r, &r);
    let r3 = rational_mul(t, &r2, &r);
    let term1 = rational_scale(t, &rational_mul(t, &p4, &r), &t.from_u64(16));
    let term2 = rational_scale(t, &rational_mul(t, &p3, &q2), &t.neg(&four));
    let term3 = rational_scale(
        t,
        &rational_mul(t, &p2, &r2),
        &t.neg(&t.from_u64(128)),
    );
    let term4 = rational_scale(
        t,
        &rational_mul(t, &rational_mul(t, &p, &q2), &r),
        &t.from_u64(144),
    );
    let term5 = rational_scale(t, &q4, &t.neg(&t.from_u64(27)));
    let term6 = rational_scale(t, &r3, &t.from_u64(256));
    rational_add(
        t,
        &rational_add(
            t,
            &rational_add(t, &term1, &term2),
            &rational_add(t, &term3, &term4),
        ),
        &rational_add(t, &term5, &term6),
    )
}

/// Discriminant of the C' fibre quartic, as a polynomial in the ruling
/// coordinate t.
pub fn trigonal_discriminant(t: &Tower, m: &TrigonalModel) -> Vec<El> {
    let derivative: Vec<Vec<El>> = (1..m.equation.len())
        .map(|i| scale(t, &m.equation[i], &t.from_u64(i as u64)))
        .collect();
    let resultant = upoly_resultant(t, &m.equation, &derivative);
    div_exact(t, &resultant, &m.equation[4])
}

/// Find and certify one explicit ruling fibre, using a known elliptic point
/// and the residual quadratic rather than assuming a split cubic over F_47^7.
pub fn trigonal_certify_explicit_fibre(
    t: &Tower,
    b: &BigonalData,
    model: &CanonicalModel,
    ruling: &RulingData,
    m: &TrigonalModel,
) -> bool {
    for base in crate::roots::orbit_roots(t) {
        for n in 0..crate::tower::P {
            let u = t.add(&base, &t.from_u64(n));
            let Some(z) = t.sqrt(&poly_eval(t, &b.quotient_branch, &u)) else {
                continue;
            };
            let point = CanonicalPoint { u, z };
            let x: [El; 4] = std::array::from_fn(|k| model.functions[k].evaluate(t, &point));
            let value = ruling.evaluate(t, &x);
            if t.is_zero(&value[0]) || t.is_zero(&value[1]) {
                continue;
            }
            let tv = t.mul(&value[0], &t.inv(&value[1]));
            let cubic: Vec<El> = m.fibre.iter().map(|c| poly_eval(t, c, &tv)).collect();
            if cubic.len() != 4 || t.is_zero(&cubic[3]) {
                continue;
            }
            if !t.is_zero(&poly_eval(t, &cubic, &point.u)) {
                return false;
            }
            let quadratic = div_exact(t, &cubic, &[t.neg(&point.u), t.one()]);
            if quadratic.len() != 3 {
                return false;
            }
            let discriminant = t.sub(
                &t.mul(&quadratic[1], &quadratic[1]),
                &t.mul(&t.from_u64(4), &t.mul(&quadratic[0], &quadratic[2])),
            );
            if t.is_zero(&discriminant) {
                continue;
            }
            let Some(sqrt) = t.sqrt(&discriminant) else {
                return false;
            };
            let inv2a = t.inv(&t.mul(&t.from_u64(2), &quadratic[2]));
            let r1 = t.mul(&t.add(&t.neg(&quadratic[1]), &sqrt), &inv2a);
            let r2 = t.mul(&t.sub(&t.neg(&quadratic[1]), &sqrt), &inv2a);
            return trigonal_check_fibre_roots(t, b, m, &tv, &[point.u, r1, r2]);
        }
    }
    false
}

/// Check one ruling fibre with three explicitly supplied roots and all eight
/// sign choices of the square roots against the exact C' equation.
pub fn trigonal_check_fibre_roots(
    t: &Tower,
    b: &BigonalData,
    m: &TrigonalModel,
    tv: &El,
    roots: &[El; 3],
) -> bool {
    let equation: Vec<El> = m.equation.iter().map(|c| poly_eval(t, c, tv)).collect();
    if [&m.s1, &m.s2, &m.s3]
        .iter()
        .any(|r| t.is_zero(&poly_eval(t, &r.den, tv)))
    {
        return false;
    }
    let za: Vec<El> = m.z_numerator.iter().map(|c| poly_eval(t, c, tv)).collect();
    let zb: Vec<El> = m
        .z_denominator
        .iter()
        .map(|c| poly_eval(t, c, tv))
        .collect();
    let mut deltas = Vec::new();
    for u in roots {
        let denominator = poly_eval(t, &zb, &u);
        if t.is_zero(&denominator) {
            return false;
        }
        let z = t.neg(&t.mul(&poly_eval(t, &za, &u), &t.inv(&denominator)));
        if t.mul(&z, &z) != poly_eval(t, &b.quotient_branch, &u) {
            return false;
        }
        let delta = t.add(
            &poly_eval(t, &b.section_constant, &u),
            &t.mul(
                &t.from_u64(2),
                &t.mul(&poly_eval(t, &b.section_linear, &u), &z),
            ),
        );
        deltas.push(delta);
    }
    let direct_s1 = deltas.iter().fold(t.zero(), |acc, d| t.add(&acc, d));
    let direct_s2 = t.add(
        &t.mul(&deltas[0], &deltas[1]),
        &t.add(
            &t.mul(&deltas[0], &deltas[2]),
            &t.mul(&deltas[1], &deltas[2]),
        ),
    );
    let direct_s3 = t.mul(&deltas[0], &t.mul(&deltas[1], &deltas[2]));
    if rational_eval(t, &m.s1, tv) != direct_s1
        || rational_eval(t, &m.s2, tv) != direct_s2
        || rational_eval(t, &m.s3, tv) != direct_s3
    {
        println!("trigonal fibre diagnostic: symmetric identity mismatch");
        return false;
    }
    let Some(v0) = t.sqrt(&deltas[0]) else {
        return false;
    };
    let Some(v1) = t.sqrt(&deltas[1]) else {
        return false;
    };
    let Some(v2) = t.sqrt(&deltas[2]) else {
        return false;
    };
    for mask in 0..8 {
        let v = [&v0, &v1, &v2];
        let signs: Vec<El> = (0..3)
            .map(|i| {
                if mask & (1 << i) == 0 {
                    v[i].clone()
                } else {
                    t.neg(v[i])
                }
            })
            .collect();
        let z = t.add(
            &t.mul(&signs[0], &signs[1]),
            &t.add(&t.mul(&signs[0], &signs[2]), &t.mul(&signs[1], &signs[2])),
        );
        if !t.is_zero(&poly_eval(t, &equation, &z)) {
            println!("trigonal fibre diagnostic: equation mismatch at mask {mask}");
            return false;
        }
    }
    true
}

/// Convenience wrapper for fibres already known to split over F_47^7.
pub fn trigonal_check_split_fibre(t: &Tower, b: &BigonalData, m: &TrigonalModel, tv: &El) -> bool {
    let cubic: Vec<El> = m.fibre.iter().map(|c| poly_eval(t, c, tv)).collect();
    let roots = linear_roots_fp7(t, &cubic);
    if roots.len() != 3 {
        return false;
    }
    let roots: [El; 3] = roots.try_into().unwrap();
    trigonal_check_fibre_roots(t, b, m, tv, &roots)
}

/// Affine F_47-point count of C' from the cleared trigonal equation: the
/// number of pairs (t, z) in F_47 x F_47 at which the quartic equation
/// vanishes and the z^4 leading coefficient is nonzero (t not a pole of the
/// rational model). The points over t = infinity and at the poles are not
/// included; the projective cover of the degree-4 map adds them back, so
/// this is a lower bound on #C'(F_47), not the full count.
pub fn trigonal_affine_count_f47(t: &Tower, m: &TrigonalModel) -> u64 {
    let mut total = 0u64;
    for n in 0..crate::tower::P {
        let tv = t.from_u64(n);
        let coeffs: Vec<El> = m.equation.iter().map(|c| poly_eval(t, c, &tv)).collect();
        if t.is_zero(&coeffs[4]) {
            continue;
        }
        for z in 0..crate::tower::P {
            let zv = t.from_u64(z);
            let mut acc = coeffs[4].clone();
            acc = t.add(&t.mul(&acc, &zv), &coeffs[3]);
            acc = t.add(&t.mul(&acc, &zv), &coeffs[2]);
            acc = t.add(&t.mul(&acc, &zv), &coeffs[1]);
            acc = t.add(&t.mul(&acc, &zv), &coeffs[0]);
            if t.is_zero(&acc) {
                total += 1;
            }
        }
    }
    total
}

/// Subfield-membership profile of one pairing's cleared C' equation: how many
/// of its coefficients lie in the prime field F_47 and in the septic-root
/// subfield F_47^7, plus the highest nonzero tower index. An element z of the
/// F_47^28 tower is in F_47^7 exactly when z^(p^7) = z (the fixed field of
/// Frobenius^7, since 7 | 28), and in F_47 when all non-constant tower
/// coordinates vanish. This locates the field of definition of C' for each
/// pairing: a pairing whose C' is already F_47-rational can be counted against
/// the frozen #X(F_47^k) directly, while one confined to F_47^7 \ F_47 needs
/// the Hilbert-90 descent (or an explicit isomorphism) before counting.
pub fn trigonal_subfield_profile(t: &Tower, m: &TrigonalModel) -> (usize, usize, usize) {
    let in_f47 = |e: &El| e.iter().skip(1).all(|&x| x == 0);
    let p7 = crate::tower::P.pow(7);
    let mut f47 = 0usize;
    let mut f47_7 = 0usize;
    let mut total = 0usize;
    for coefficient in &m.equation {
        for c in coefficient {
            total += 1;
            if in_f47(c) {
                f47 += 1;
            }
            if t.pow(c, p7) == *c {
                f47_7 += 1;
            }
        }
    }
    (f47, f47_7, total)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::kernel::compute_sigma_l0;
    use crate::roots::orbit_roots;
    use crate::routeb::{
        bigonal_construct, canonical_hyperelliptic_construct, generic_fx_construct,
        trigonal_t_construct,
    };

    fn context() -> (Tower, BigonalData, Vec<CanonicalPoint>) {
        let t = Tower::new();
        let orbit = orbit_roots(&t);
        let sigma = compute_sigma_l0();
        let slot_x = |j: usize| orbit[sigma[j]].clone();
        let e_alpha = vec![slot_x(0), slot_x(1), slot_x(2), slot_x(4)];
        let fx = generic_fx_construct(&t, &e_alpha, &orbit).unwrap();
        let tt = trigonal_t_construct(&t, &fx);
        let h = canonical_hyperelliptic_construct(&t, &fx, &tt);
        let b = bigonal_construct(&t, &fx, &h);
        let points = bigonal_ramification_points(&t, &b);
        (t, b, points)
    }

    #[test]
    fn odd_squarefree_part_respects_multiplicities() {
        let t = Tower::new();
        let factor = |r: u64| vec![t.neg(&t.from_u64(r)), t.one()];
        let power = |f: Vec<El>, n: usize| {
            let mut out = vec![t.one()];
            for _ in 0..n {
                out = poly_mul(&t, &out, &f);
            }
            out
        };
        let f = poly_mul(
            &t,
            &poly_mul(&t, &power(factor(1), 2), &power(factor(2), 3)),
            &power(factor(3), 4),
        );
        assert_eq!(odd_squarefree_part(&t, &f), factor(2));
        let f = poly_mul(&t, &factor(1), &power(factor(2), 2));
        assert_eq!(odd_squarefree_part(&t, &f), factor(1));
    }

    #[test]
    #[ignore]
    fn canonical_all_pairings_diagnostic() {
        let (t, b, points) = context();
        for (index, pairing) in pairings6().into_iter().enumerate() {
            let model = canonical_construct(&t, &b, &points, pairing);
            for point in &points {
                let x: [El; 4] = std::array::from_fn(|j| model.functions[j].evaluate(&t, point));
                assert!(t.is_zero(&quadric_evaluate(&t, &model, &x)));
            }
            let rulings = rulings_construct(&t, &model, &points);
            for ruling in rulings {
                for form in &ruling.plane_forms {
                    assert!(t.is_zero(&linear_evaluate(&t, form, &ruling.point)));
                    assert!(t.is_zero(&linear_evaluate(&t, form, &ruling.direction)));
                }
            }
            println!("canonical pairing {index}: {pairing:?}, quadric nonsingular, two rulings");
        }
    }

    #[test]
    #[ignore]
    fn trigonal_first_pairing_diagnostic() {
        let (t, b, points) = context();
        let model = canonical_construct(&t, &b, &points, pairings6()[0]);
        let ruling = &rulings_construct(&t, &model, &points)[0];
        let trigonal = trigonal_construct(&t, &b, &model, ruling);
        println!(
            "trigonal C': equation degrees {}/{}/{}/{}/{}",
            trigonal.equation[0].len() - 1,
            trigonal.equation[1].len() - 1,
            trigonal.equation[2].len() - 1,
            trigonal.equation[3].len() - 1,
            trigonal.equation[4].len() - 1
        );
        println!(
            "trigonal S degrees: S1 {}/{}, S2 {}/{}, S3 {}/{}",
            trigonal.s1.num.len() - 1,
            trigonal.s1.den.len() - 1,
            trigonal.s2.num.len() - 1,
            trigonal.s2.den.len() - 1,
            trigonal.s3.num.len() - 1,
            trigonal.s3.den.len() - 1
        );
        let discriminant = trigonal_discriminant(&t, &trigonal);
        let odd_discriminant = odd_squarefree_part(&t, &discriminant);
        println!(
            "trigonal C': discriminant degree {}, repeated-factor degree {}, odd-part degree {}, odd-part rational roots {}",
            discriminant.len() - 1,
            poly_gcd(&t, &discriminant, &derivative(&t, &discriminant)).len() - 1,
            odd_discriminant.len() - 1,
            linear_roots_fp7(&t, &odd_discriminant).len()
        );
        for [i, j] in model.pairing {
            let x: [El; 4] = std::array::from_fn(|k| model.functions[k].evaluate(&t, &points[i]));
            let value = ruling.evaluate(&t, &x);
            if t.is_zero(&value[0]) && t.is_zero(&value[1]) {
                println!("trigonal ruling control: node pair {i},{j} is a pencil base point");
                continue;
            }
            let cubic: Vec<El> = if t.is_zero(&value[1]) {
                trigonal
                    .fibre
                    .iter()
                    .map(|c| c.get(2).cloned().unwrap_or_else(|| t.zero()))
                    .collect()
            } else {
                let tv = t.mul(&value[0], &t.inv(&value[1]));
                trigonal
                    .fibre
                    .iter()
                    .map(|c| poly_eval(&t, c, &tv))
                    .collect()
            };
            let roots = linear_roots_fp7(&t, &cubic);
            assert!(roots.contains(&points[i].u) && roots.contains(&points[j].u));
            println!(
                "trigonal ruling control: node pair {i},{j} is in its cubic fibre ({} rational roots)",
                roots.len()
            );
            if !t.is_zero(&value[1]) && roots.len() == 3 {
                let tv = t.mul(&value[0], &t.inv(&value[1]));
                let certificate = trigonal_check_split_fibre(&t, &b, &trigonal, &tv);
                println!("trigonal ruling control: node fibre certificate = {certificate}");
            }
        }
        assert!(trigonal_certify_explicit_fibre(
            &t, &b, &model, ruling, &trigonal
        ));
        println!("trigonal C': explicit cubic roots, all eight sign choices checked");
    }

    #[test]
    #[ignore]
    fn trigonal_all_pairings_diagnostic() {
        let (t, b, points) = context();
        for (index, pairing) in pairings6().into_iter().enumerate() {
            let model = canonical_construct(&t, &b, &points, pairing);
            let ruling = &rulings_construct(&t, &model, &points)[0];
            let trigonal = trigonal_construct(&t, &b, &model, ruling);
            let discriminant = odd_squarefree_part(&t, &trigonal_discriminant(&t, &trigonal));
            assert!(trigonal_certify_explicit_fibre(
                &t, &b, &model, ruling, &trigonal
            ));
            println!(
                "trigonal pairing {index}: {pairing:?}, odd discriminant degree {}, certificate PASS",
                discriminant.len() - 1
            );
        }
    }

    /// Field-of-definition diagnostic for C': are the cleared equation
    /// coefficients already in the prime field F_47 (so that #C'(F_47^k) can
    /// be compared with the frozen #X(F_47^k)), or do they genuinely live in
    /// the degree-28 tower?
    #[test]
    #[ignore]
    fn trigonal_field_diagnostic() {
        let (t, b, points) = context();
        let in_f47 = |e: &El| e.iter().skip(1).all(|&x| x == 0);
        let pt_f47 = points
            .iter()
            .filter(|p| in_f47(&p.u) && in_f47(&p.z))
            .count();
        println!(
            "ramification points with u,z in F_47: {pt_f47}/{}",
            points.len()
        );
        for pairing_index in [0usize, 1] {
            let model = canonical_construct(&t, &b, &points, pairings6()[pairing_index]);
            let ruling = &rulings_construct(&t, &model, &points)[0];
            let trigonal = trigonal_construct(&t, &b, &model, ruling);
            let total: usize = trigonal.equation.iter().map(|p| p.len()).sum();
            let f47 = trigonal
                .equation
                .iter()
                .flat_map(|p| p.iter())
                .filter(|c| in_f47(c))
                .count();
            let max_idx = trigonal
                .equation
                .iter()
                .flat_map(|p| p.iter())
                .flat_map(|c| {
                    c.iter()
                        .enumerate()
                        .filter(|&(_, &x)| x != 0)
                        .map(|(i, _)| i)
                })
                .max();
            println!(
                "pairing {pairing_index}: equation coefficients in F_47 {f47}/{total}; \
                 max nonzero tower index {max_idx:?}; t-degrees {:?}",
                trigonal
                    .equation
                    .iter()
                    .map(|p| p.len() - 1)
                    .collect::<Vec<_>>()
            );
        }
    }

    /// Affine F_47-point counts of C' for the first few pairings, against the
    /// frozen #X(F_47) = 41. A lower bound (points over t = infinity excluded).
    #[test]
    #[ignore]
    fn trigonal_affine_count_diagnostic() {
        let (t, b, points) = context();
        for pairing_index in 0..3 {
            let model = canonical_construct(&t, &b, &points, pairings6()[pairing_index]);
            let ruling = &rulings_construct(&t, &model, &points)[0];
            let trigonal = trigonal_construct(&t, &b, &model, ruling);
            // How many base points have a nonzero z^4 leading coefficient?
            let nonzero_lead = (0..crate::tower::P)
                .filter(|&n| {
                    let tv = t.from_u64(n);
                    let lead: Vec<El> = trigonal
                        .equation
                        .iter()
                        .map(|c| poly_eval(&t, c, &tv))
                        .collect();
                    !t.is_zero(&lead[4])
                })
                .count();
            let count = trigonal_affine_count_f47(&t, &trigonal);
            println!(
                "pairing {pairing_index}: nonzero leading-coefficient base points {nonzero_lead}/47; \
                 affine F_47 count = {count} (frozen #X(F_47) = 41)"
            );
        }
    }

    /// Subfield-membership profile of the cleared C' equation for every one of
    /// the 15 pairings. Decides whether a pairing's C' is already F_47-rational
    /// (countable against the frozen #X(F_47^k) directly) or confined to
    /// F_47^7 \ F_47 (needing the Hilbert-90 descent / explicit isomorphism
    /// before #C'(F_47^k) can be compared). Selection signal for the compatible
    /// pairing under Donagi-Livne Theorem 5.
    #[test]
    #[ignore]
    fn trigonal_subfield_profile_diagnostic() {
        let (t, b, points) = context();
        for (index, pairing) in pairings6().into_iter().enumerate() {
            let model = canonical_construct(&t, &b, &points, pairing);
            let ruling = &rulings_construct(&t, &model, &points)[0];
            let trigonal = trigonal_construct(&t, &b, &model, ruling);
            let (f47, f47_7, total) = trigonal_subfield_profile(&t, &trigonal);
            println!(
                "pairing {index}: {pairing:?}, C' equation coefficients in F_47 {f47}/{total}, \
                 in F_47^7 {f47_7}/{total}"
            );
        }
    }

    /// Context rebuilt with the INTENDED alpha convention: e_alpha is taken
    /// directly from the ACTUAL Weierstrass x-coordinates orbit[0], orbit[1],
    /// orbit[2], orbit[4] (routeb.rs fx_construction_diagnostic's alpha =
    /// [0,1,2,4]), bypassing the committed slots->sigma relabelling
    /// (`slot_x(j) = orbit[sigma[j]]` lands on actual {0,1,2,6}, not in K).
    /// alpha flows into fx, t, h, b and points, so C' and its subfield
    /// profile depend on it; this re-derives the count-feasibility candidate
    /// set under the corrected alpha. Does NOT modify `context()`.
    fn context_alpha_0124() -> (Tower, BigonalData, Vec<CanonicalPoint>) {
        let t = Tower::new();
        let orbit = orbit_roots(&t);
        let e_alpha = vec![
            orbit[0].clone(),
            orbit[1].clone(),
            orbit[2].clone(),
            orbit[4].clone(),
        ];
        let fx = generic_fx_construct(&t, &e_alpha, &orbit).unwrap();
        let tt = trigonal_t_construct(&t, &fx);
        let h = canonical_hyperelliptic_construct(&t, &fx, &tt);
        let b = bigonal_construct(&t, &fx, &h);
        let points = bigonal_ramification_points(&t, &b);
        (t, b, points)
    }

    /// Subfield-membership profile of the cleared C' equation for all 15
    /// pairings under the corrected alpha (actual indices {0,1,2,4}), mirroring
    /// trigonal_subfield_profile_diagnostic exactly except for the context.
    /// Decides whether the committed-construction count-feasibility candidate
    /// set {1,4,5,7,8,9,10,11,12,14} drifts under the alpha fix.
    #[test]
    #[ignore]
    fn trigonal_subfield_profile_alpha_fix_diagnostic() {
        let (t, b, points) = context_alpha_0124();
        for (index, pairing) in pairings6().into_iter().enumerate() {
            let model = canonical_construct(&t, &b, &points, pairing);
            let ruling = &rulings_construct(&t, &model, &points)[0];
            let trigonal = trigonal_construct(&t, &b, &model, ruling);
            let (f47, f47_7, total) = trigonal_subfield_profile(&t, &trigonal);
            println!(
                "alpha-fix pairing {index}: {pairing:?}, C' equation coefficients in F_47 {f47}/{total}, \
                 in F_47^7 {f47_7}/{total}"
            );
        }
    }

    /// Genus-puzzle resolution (subagent hypothesis B): is the true discriminant
    /// already reduced, and is the true branch locus the mult<=3 part of
    /// N/gcd(N,Q^6)? Prints the reduction check, the Yun mult structure, the
    /// mult-4 <-> base_locus link, and the candidate branch locus degree.
    #[test]
    #[ignore]
    fn genus_puzzle_reduction_and_branch_locus() {
        let (t, b, points) = context();
        let model = canonical_construct(&t, &b, &points, pairings6()[0]);
        let ruling = &rulings_construct(&t, &model, &points)[0];
        let trigonal = trigonal_construct(&t, &b, &model, ruling);
        let delta = trigonal_true_discriminant(&t, &trigonal);
        let n = &delta.num;
        let den = &delta.den;
        println!("Delta: num deg {}, den deg {}", n.len() - 1, den.len() - 1);
        let g = poly_gcd(&t, n, den);
        println!("gcd(num,den) deg {} (>0 => NOT reduced)", g.len() - 1);
        let yun = squarefree_decomposition(&t, n);
        for (m, a) in yun.iter().enumerate() {
            println!("  N multiplicity {}: deg {}", m + 1, a.len() - 1);
        }
        if yun.len() >= 4 {
            let gbl = poly_gcd(&t, &yun[3], &trigonal.base_locus);
            println!("gcd(a_4, base_locus) deg {}", gbl.len() - 1);
        }
        // Candidate true branch locus: mult<=3 part of N/gcd(N,den).
        let nred = div_exact(&t, n, &g);
        let yunr = squarefree_decomposition(&t, &nred);
        let mut bl = vec![t.one()];
        for a in yunr.iter().take(3) {
            bl = poly_mul(&t, &bl, a);
        }
        println!("mult<=3 part of N/gcd(N,den): deg {}", bl.len() - 1);
    }
}
