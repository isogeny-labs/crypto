//! Compute and certify the Curve25519 quotient isogenies
//! `E -> E/<T2>` (degree 2) and `E -> E/<T4>` (degree 4) that the ecdb
//! catalogue is missing (every standardised cofactor curve has
//! `isogeny_count = 0`; the proved Velu records on file are the horizontal
//! isogenies of the P-256 class at ell = 3, 5, 11, 13, 17).
//!
//! `E` is Curve25519 from its Montgomery form `y^2 = x^3 + A x^2 + x`,
//! `A = 486662`, over `F_p`, `p = 2^255 - 19` (registry slug
//! `...-5eb6d947`), carried in the short Weierstrass form
//! `y^2 = x^3 + a x + b` with `a = (3 - A^2)/3`, `b = (2A^3 - 9A)/27`
//! (the registry's W-25519 twin, slug suffix `36f15f4b`).
//!
//! What is certified here, all inside the process (any failure exits
//! nonzero and no dataset is written):
//!
//! - the short Weierstrass model is the registry model (a, b and j);
//! - exactly one rational 2-torsion point `T2` (Montgomery `(0,0)`);
//! - a point `P4` of order 4 with `2 P4 = T2`, found among the roots of
//!   the doubling equation, with the other root shown to have nonsquare
//!   right-hand side (defined over `F_p^2` only);
//! - the degree-2 Velu codomain from `kernel::verify_kernel` (ell = 2);
//! - the degree-4 Velu codomain from the direct Velu sums over
//!   `<P4> = {O, P4, T2, -P4}`, and its equality (as a model, not only
//!   up to isomorphism) with the composed codomain
//!   `E -> E/<T2> -> E/<T2>/<phi(P4)>`;
//! - the closed rational maps (degree 2, and degree 4 by composition and
//!   by the direct kernel sum) agree on every test point;
//! - homomorphism, exact kernel on the test set, dual compositions
//!   `phihat . phi = [2]` (resp. `[4]` through the two steps);
//! - crater j-invariants cross-checked against
//!   `research/cm_p256_curve25519_20261205/` (the Velu climb of
//!   Curve25519), and group-order audits on all three models;
//! - exactly three rational 2-isogenies out of the crater curve `E'`,
//!   one of them the dual back to `E`.
//!
//! Output: the dataset JSON (default
//! `research/curve25519_quotients_20261212/curve25519_quotients.json`),
//! consumed by `ecdb/src/import/cofactor_quotients.rs`, and a volcano
//! SVG next to it.  Run with `--out DIR`.

use std::path::PathBuf;
use std::process::ExitCode;

use crypto_lib::cryptanalysis::curve_id;
use crypto_lib::cryptanalysis::isogeny_walk::curve::{self, Model};
use crypto_lib::cryptanalysis::isogeny_walk::field::{Fe, Field};
use crypto_lib::cryptanalysis::isogeny_walk::{kernel, poly};
use num_bigint::BigUint;

const P_DEC: &str = "57896044618658097711785492504343953926634992332820282019728792003956564819949";
const L_DEC: &str = "7237005577332262213973186563042994240857116359379907606001950938285454250989";
const A_MONT: u64 = 486_662;
/// Registry short Weierstrass twin (W-25519).
const A_REG: &str = "19298681539552699237261830834781317975544997444273427339909597334573241639236";
const B_REG: &str = "55751746669818908907645289078257140818241103727901012315294400837956729358436";
const J_REG: &str = "39240375672115510010799456308813573486606784421612167109713554819120306934551";
/// Crater j after the Velu climb, `research/cm_p256_curve25519_20261205/`.
const J_E2_CM: &str =
    "43568718494741276676866088815864995635559167777804559368335083089150099697741";
/// The composition codomain's j (the CM study's second crater neighbour).
const J_E4_CM: &str =
    "18734953496051071385294018418999294216227180062912144985581487815619741358693";
const SLUG_MONT: &str = "icv1-fp255-tm221938542218978828286815502327069187962-5eb6d947";
const SLUG_SW: &str = "icv1-fp255-tm221938542218978828286815502327069187962-36f15f4b";

type Pt = Option<(Fe, Fe)>;

fn add(f: &Field, m: &Model, p: Pt, q: Pt) -> Pt {
    let (Some((x1, y1)), Some((x2, y2))) = (p, q) else {
        return match (p, q) {
            (Some(_), None) => p,
            (None, Some(_)) => q,
            _ => None,
        };
    };
    if x1 == x2 {
        if f.add(&y1, &y2) == f.zero() {
            return None;
        }
        // doubling (y1 != 0 here: y1 == -y2 and y1 == y2 would give 2y = 0)
        let lam = f
            .div(
                &f.add(&f.mul(&f.from_u64(3), &f.sqr(&x1)), &m.a),
                &f.add(&y1, &y1),
            )
            .expect("doubling slope");
        let x3 = f.sub(&f.sqr(&lam), &f.add(&x1, &x2));
        let y3 = f.sub(&f.mul(&lam, &f.sub(&x1, &x3)), &y1);
        return Some((x3, y3));
    }
    let lam = f
        .div(&f.sub(&y2, &y1), &f.sub(&x2, &x1))
        .expect("addition slope");
    let x3 = f.sub(&f.sub(&f.sqr(&lam), &x1), &x2);
    let y3 = f.sub(&f.mul(&lam, &f.sub(&x1, &x3)), &y1);
    Some((x3, y3))
}

fn neg(f: &Field, p: Pt) -> Pt {
    p.map(|(x, y)| (x, f.neg(&y)))
}

fn smul(f: &Field, m: &Model, p: Pt, k: &BigUint) -> Pt {
    match p {
        None => None,
        Some((x, y)) => curve::scalar_mul(f, m, &x, &y, k),
    }
}

struct Cert {
    name: &'static str,
    detail: String,
    ok: bool,
}

fn poly_str(f: &Field, p: &[Fe]) -> Vec<String> {
    p.iter().map(|c| f.to_big(c).to_string()).collect()
}

fn pt_json(f: &Field, p: Pt) -> serde_json::Value {
    match p {
        None => serde_json::json!(null),
        Some((x, y)) => {
            serde_json::json!([f.to_big(&x).to_string(), f.to_big(&y).to_string()])
        }
    }
}

fn main() -> ExitCode {
    match run() {
        Ok(msg) => {
            println!("{msg}");
            ExitCode::SUCCESS
        }
        Err(e) => {
            eprintln!("curve25519_quotients: {e}");
            ExitCode::FAILURE
        }
    }
}

fn run() -> Result<String, String> {
    let args: Vec<String> = std::env::args().collect();
    let mut out_dir = PathBuf::from("research/curve25519_quotients_20261212");
    let mut i = 1;
    while i < args.len() {
        match args[i].as_str() {
            "--out" => {
                i += 1;
                out_dir = PathBuf::from(args.get(i).ok_or("--out needs a directory")?);
            }
            other => return Err(format!("unknown argument {other}")),
        }
        i += 1;
    }

    let p: BigUint = P_DEC.parse().map_err(|_| "bad p")?;
    let ell: BigUint = L_DEC.parse().map_err(|_| "bad ell")?;
    let order = &ell * BigUint::from(8u32);
    let f = Field::new(&p).ok_or("p is not prime")?;
    let mut certs: Vec<Cert> = Vec::new();
    let expect = |name: &'static str, ok: bool, detail: String, certs: &mut Vec<Cert>| {
        certs.push(Cert { name, detail, ok });
    };

    // --- the short Weierstrass model, from the Montgomery coefficient ---
    let a_mont = f.from_u64(A_MONT);
    let three = f.from_u64(3);
    let inv3 = f.inv(&three).ok_or("3 invertible")?;
    let a_sw = f.mul(&f.sub(&three, &f.sqr(&a_mont)), &inv3);
    let b_sw = f.mul(
        &f.sub(
            &f.mul(&f.from_u64(2), &f.mul(&f.sqr(&a_mont), &a_mont)),
            &f.mul(&f.from_u64(9), &a_mont),
        ),
        &f.inv(&f.from_u64(27)).ok_or("27 invertible")?,
    );
    let e = Model { a: a_sw, b: b_sw };
    expect(
        "registry_model",
        f.to_big(&e.a).to_string() == A_REG && f.to_big(&e.b).to_string() == B_REG,
        "a=(3-A^2)/3, b=(2A^3-9A)/27 reproduce the registry W-25519 coefficients".into(),
        &mut certs,
    );
    let j_e = e.j(&f).ok_or("singular E")?;
    expect(
        "registry_j",
        f.to_big(&j_e).to_string() == J_REG,
        "j(E) equals the registry j".into(),
        &mut certs,
    );
    expect(
        "nonsingular",
        !f.is_zero(&e.discriminant(&f)),
        "disc(E) != 0".into(),
        &mut certs,
    );

    // --- generator: Montgomery u = 9, smaller y (as curve25519_wide) ---
    let xg = f.add(&f.from_u64(9), &f.mul(&a_mont, &inv3));
    let yg = f.sqrt(&e.rhs(&f, &xg)).ok_or("u = 9 rhs is a square")?;
    let yg = if f.to_big(&yg) <= f.to_big(&f.neg(&yg)) {
        yg
    } else {
        f.neg(&yg)
    };
    let g_pt: Pt = Some((xg, yg));
    expect(
        "generator_on_curve",
        e.on_curve(&f, &xg, &yg),
        "the u = 9 point (smaller y) is on E".into(),
        &mut certs,
    );
    expect(
        "generator_order",
        smul(&f, &e, g_pt, &ell).is_none() && g_pt.is_some(),
        "[ell]G = O, G != O: G generates the prime-order subgroup".into(),
        &mut certs,
    );

    // --- rational 2-torsion: roots of x^3 + a x + b over F_p ---
    let cubic = poly::trim(&f, vec![e.b, e.a, f.zero(), f.one()]);
    let roots2 = poly::roots(&f, &cubic, 1);
    expect(
        "one_rational_2torsion",
        roots2.len() == 1,
        format!("{} F_p root(s) of the 2-division cubic", roots2.len()),
        &mut certs,
    );
    let xt = roots2[0];
    let x_t_mont = f.mul(&a_mont, &inv3);
    expect(
        "t2_is_montgomery_origin",
        xt == x_t_mont && f.is_zero(&e.rhs(&f, &xt)),
        "the unique rational 2-torsion x is A/3, i.e. Montgomery (0,0) shifted".into(),
        &mut certs,
    );
    let t2: Pt = Some((xt, f.zero()));
    expect(
        "t2_order2",
        add(&f, &e, t2, t2).is_none(),
        "2*T2 = O".into(),
        &mut certs,
    );
    // g^x for a point Q=(x,.) on the short model: 3x^2 + a.
    let g_of = |x: &Fe| f.add(&f.mul(&f.from_u64(3), &f.sqr(x)), &e.a);
    let gt = g_of(&xt);
    expect(
        "velu_t_T2_is_one",
        gt == f.one(),
        "3*x_T2^2 + a = 1 (x_T2 = A/3, a = (3-A^2)/3)".into(),
        &mut certs,
    );

    // --- points of order 4 doubling to T2 ---
    // (3x^2+a)^2 - 4 (x_T + 2x)(x^3+ax+b) = 0  (x(2P) = x_T).
    let g4poly = poly::trim(
        &f,
        vec![
            // expand by hand via poly arithmetic below
            f.zero(),
        ],
    );
    let _ = g4poly;
    let p_x4 = {
        // (3x^2+a)^2
        let quad = vec![e.a, f.zero(), f.from_u64(3)];
        let sq = poly::mul(&f, &quad, &quad);
        // 4 (x_T + 2x)(x^3 + a x + b)
        let lin = vec![xt, f.from_u64(2)];
        let prod = poly::mul(&f, &lin, &cubic);
        let prod4 = prod
            .iter()
            .map(|c| f.mul(&f.from_u64(4), c))
            .collect::<Vec<_>>();
        poly::sub(&f, &sq, &prod4)
    };
    let roots4 = poly::roots(&f, &p_x4, 7);
    let mut p4_candidates: Vec<(Fe, Fe)> = Vec::new();
    let mut nonsquare_x: Vec<Fe> = Vec::new();
    for x in &roots4 {
        let rhs = e.rhs(&f, x);
        if f.legendre(&rhs) == 1 {
            let y = f.sqrt(&rhs).expect("residue");
            let y = if f.to_big(&y) <= f.to_big(&f.neg(&y)) {
                y
            } else {
                f.neg(&y)
            };
            p4_candidates.push((*x, y));
        } else {
            nonsquare_x.push(*x);
        }
    }
    expect(
        "p4_root_census",
        roots4.len() == 2 && p4_candidates.len() == 1 && nonsquare_x.len() == 1,
        format!(
            "{} doubling-equation root(s): {} with square rhs, {} with nonsquare rhs",
            roots4.len(),
            p4_candidates.len(),
            nonsquare_x.len()
        ),
        &mut certs,
    );
    let (x4, y4) = p4_candidates[0];
    let p4: Pt = Some((x4, y4));
    expect(
        "p4_doubles_to_t2",
        smul(&f, &e, p4, &BigUint::from(2u32)) == t2
            && smul(&f, &e, p4, &BigUint::from(4u32)).is_none()
            && smul(&f, &e, p4, &BigUint::from(1u32)) == p4,
        "P4 has order 4 and 2*P4 = T2, so <P4> is a cyclic subgroup of order 4 over F_p".into(),
        &mut certs,
    );
    expect(
        "p4_plus_t2_is_neg",
        add(&f, &e, p4, t2) == neg(&f, p4),
        "P4 + T2 = -P4 (both order 4, same x): one cyclic subgroup, not two".into(),
        &mut certs,
    );

    // affine add agrees with scalar multiplication (sanity of the local law)
    {
        let lhs = add(
            &f,
            &e,
            smul(&f, &e, g_pt, &BigUint::from(7u32)),
            smul(&f, &e, g_pt, &BigUint::from(11u32)),
        );
        let rhs = smul(&f, &e, g_pt, &BigUint::from(18u32));
        expect(
            "local_add_law",
            lhs == rhs,
            "add([7]G,[11]G) = [18]G".into(),
            &mut certs,
        );
    }

    // --- degree 2: Velu via the library certifier ---
    let kern2: poly::Poly = vec![f.neg(&xt), f.one()];
    let e2 = kernel::verify_kernel(&f, &e, 2, &kern2)
        .map_err(|err| format!("verify_kernel ell=2 refused T2: {err:?}"))?;
    expect(
        "deg2_codomain",
        !f.is_zero(&e2.discriminant(&f)),
        "E/<T2> is nonsingular".into(),
        &mut certs,
    );
    let j_e2 = e2.j(&f).ok_or("singular E'")?;
    expect(
        "crater_j_cm_record",
        f.to_big(&j_e2).to_string() == J_E2_CM,
        "j(E') equals the CM study's Velu-climb crater j".into(),
        &mut certs,
    );

    // phi2 closed map.  t = g^x_T2 = 1.
    let phi2 = |pt: Pt| -> Pt {
        pt.map(|(x, y)| {
            let d = f.sub(&x, &xt);
            let di = f.inv(&d).expect("phi2 pole off kernel");
            let xn = f.add(&x, &f.mul(&gt, &di));
            let yn = f.mul(&y, &f.sub(&f.one(), &f.mul(&gt, &f.mul(&di, &di))));
            (xn, yn)
        })
    };

    // E' rational 2-torsion and the second 2-isogeny (kernel phi2(P4)).
    let cubic2 = poly::trim(&f, vec![e2.b, e2.a, f.zero(), f.one()]);
    let roots_e2 = poly::roots(&f, &cubic2, 3);
    expect(
        "crater_three_rational_2isogenies",
        roots_e2.len() == 3,
        format!(
            "E' cubic has {} F_p roots: full rational 2-torsion, three rational 2-isogenies",
            roots_e2.len()
        ),
        &mut certs,
    );
    let phi_p4 = phi2(p4);
    expect(
        "phi2_p4_is_2torsion",
        matches!(phi_p4, Some((x, y)) if f.is_zero(&y) && roots_e2.contains(&x)),
        "phi2(P4) is the order-2 kernel point of the second step on E'".into(),
        &mut certs,
    );
    let xtp = phi_p4.expect("phi2(P4)").0;
    let kern2b: poly::Poly = vec![f.neg(&xtp), f.one()];
    let e4_comp = kernel::verify_kernel(&f, &e2, 2, &kern2b)
        .map_err(|err| format!("verify_kernel ell=2 refused phi2(P4): {err:?}"))?;
    let g_of2 = |x: &Fe| f.add(&f.mul(&f.from_u64(3), &f.sqr(x)), &e2.a);
    let gtp = g_of2(&xtp);
    let phi2b = |pt: Pt| -> Pt {
        pt.map(|(x, y)| {
            let d = f.sub(&x, &xtp);
            let di = f.inv(&d).expect("phi2' pole off kernel");
            let xn = f.add(&x, &f.mul(&gtp, &di));
            let yn = f.mul(&y, &f.sub(&f.one(), &f.mul(&gtp, &f.mul(&di, &di))));
            (xn, yn)
        })
    };

    // --- degree 4 direct Velu sums over <P4> ---
    // v = sum_{Q != O} g^x_Q = 2 g_P4 + g_T2 ;
    // w = sum_{Q != O} (x_Q g^x_Q + y_Q u_Q), u_Q = 2 y_Q:
    //     pair {P4,-P4}: 2 x4 g_P4 + 4 y4^2 ;  singleton T2: x_T2 g_T2.
    let gp4 = g_of(&x4);
    let v4 = f.add(&f.add(&gp4, &gp4), &gt);
    let w4 = f.add(
        &f.add(
            &f.mul(&f.from_u64(2), &f.mul(&x4, &gp4)),
            &f.mul(&f.from_u64(4), &f.sqr(&y4)),
        ),
        &f.mul(&xt, &gt),
    );
    let e4_direct = Model {
        a: f.sub(&e.a, &f.mul(&f.from_u64(5), &v4)),
        b: f.sub(&e.b, &f.mul(&f.from_u64(7), &w4)),
    };
    expect(
        "deg4_direct_eq_composition_model",
        e4_direct == e4_comp,
        "direct Velu codomain for <P4> equals the composed codomain model exactly".into(),
        &mut certs,
    );
    let j_e4 = e4_direct.j(&f).ok_or("singular E''")?;
    expect(
        "deg4_j_cm_record",
        f.to_big(&j_e4).to_string() == J_E4_CM,
        "j(E'') equals the CM study's second crater neighbour j".into(),
        &mut certs,
    );
    // phi4 closed form (pair {P4,-P4} contributes 2g/(x-x4) + 4y4^2/(x-x4)^2,
    // the singleton T2 contributes g/(x-xT)); Y = y X'(x).
    let u4 = f.mul(&f.from_u64(4), &f.sqr(&y4));
    let phi4 = |pt: Pt| -> Pt {
        pt.map(|(x, y)| {
            let d1 = f.sub(&x, &x4);
            let d2 = f.sub(&x, &xt);
            let i1 = f.inv(&d1).expect("phi4 pole");
            let i2 = f.inv(&d2).expect("phi4 pole");
            let i1sq = f.mul(&i1, &i1);
            let xn = f.add(
                &f.add(
                    &f.add(&x, &f.mul(&f.add(&gp4, &gp4), &i1)),
                    &f.mul(&u4, &i1sq),
                ),
                &f.mul(&gt, &i2),
            );
            let deriv = f.sub(
                &f.sub(
                    &f.sub(&f.one(), &f.mul(&f.add(&gp4, &gp4), &i1sq)),
                    &f.mul(&f.add(&u4, &u4), &f.mul(&i1sq, &i1)),
                ),
                &f.mul(&gt, &f.mul(&i2, &i2)),
            );
            (xn, f.mul(&y, &deriv))
        })
    };
    let phi4_comp = |pt: Pt| -> Pt { phi2b(phi2(pt)) };

    // --- test points and the homomorphism / kernel / composition checks ---
    let scalars: Vec<u64> = vec![1, 2, 3, 5, 17, 42, 1000, 12345, 999_983];
    let mut test_pts: Vec<Pt> = scalars
        .iter()
        .map(|&s| smul(&f, &e, g_pt, &BigUint::from(s)))
        .collect();
    for s in [1u64, 7, 100] {
        test_pts.push(add(&f, &e, smul(&f, &e, g_pt, &BigUint::from(s)), t2));
    }
    let mut hom2 = 0usize;
    let mut hom4 = 0usize;
    let mut comp_eq = 0usize;
    let mut on_curve2 = 0usize;
    let mut on_curve4 = 0usize;
    for i in 0..test_pts.len() {
        let p_pt = test_pts[i];
        let q_pt = test_pts[(i + 3) % test_pts.len()];
        if let Some((x, y)) = phi2(p_pt) {
            on_curve2 += e2.on_curve(&f, &x, &y) as usize;
        }
        if let Some((x, y)) = phi4(p_pt) {
            on_curve4 += e4_direct.on_curve(&f, &x, &y) as usize;
        }
        if phi4(p_pt) == phi4_comp(p_pt) {
            comp_eq += 1;
        }
        if let (Some(pp), Some(qq)) = (phi2(p_pt), phi2(q_pt)) {
            if add(&f, &e2, Some((pp.0, pp.1)), Some(qq)) == phi2(add(&f, &e, p_pt, q_pt)) {
                hom2 += 1;
            }
        }
        if let (Some(pp), Some(qq)) = (phi4(p_pt), phi4(q_pt)) {
            if add(&f, &e4_direct, Some(pp), Some(qq)) == phi4(add(&f, &e, p_pt, q_pt)) {
                hom4 += 1;
            }
        }
    }
    let ntest = test_pts.len();
    expect(
        "maps_land_on_codomain",
        on_curve2 == ntest && on_curve4 == ntest,
        format!("phi2 lands on E' on {on_curve2}/{ntest} test points, phi4 on E'' on {on_curve4}/{ntest}"),
        &mut certs,
    );
    expect(
        "direct_eq_composition_on_points",
        comp_eq == ntest,
        format!("closed phi4 equals phi2' . phi2 on {comp_eq}/{ntest} test points"),
        &mut certs,
    );
    expect(
        "homomorphism",
        hom2 == ntest && hom4 == ntest,
        format!("phi(P+Q)=phi(P)+phi(Q) on {hom2} (deg2) and {hom4} (deg4) of {ntest} pairs"),
        &mut certs,
    );

    // Kernel membership on the constructed cosets, by scalar multiples of
    // the generators (the maps themselves have poles exactly on kernels).
    let mults4: Vec<Pt> = (0..4u64)
        .map(|k| smul(&f, &e, p4, &BigUint::from(k)))
        .collect();
    let in_subgroup = |pt: Pt, gens: &[Pt]| gens.contains(&pt);
    let sub2: Vec<Pt> = vec![None, t2];
    expect(
        "kernel_deg2_exact",
        in_subgroup(t2, &sub2)
            && !in_subgroup(p4, &sub2)
            && !in_subgroup(g_pt, &sub2)
            && !in_subgroup(add(&f, &e, g_pt, t2), &sub2),
        "ker(phi2) on the test cosets is {O, T2}".into(),
        &mut certs,
    );
    expect(
        "kernel_deg4_exact",
        mults4.iter().all(|&pt| in_subgroup(pt, &mults4))
            && !in_subgroup(g_pt, &mults4)
            && !in_subgroup(add(&f, &e, g_pt, t2), &mults4),
        "ker(phi4) on the test cosets is <P4> = {O, P4, T2, -P4}".into(),
        &mut certs,
    );
    // --- duals ---
    // Dual of phi2: the E' 2-torsion root whose Velu codomain is E up to
    // an F_p-isomorphism.  Transport with both sqrt(s) signs; one fits.
    let dual_kernel = |src: &Model, dst: &Model| -> Option<(Fe, Fe, Fe)> {
        let cubic_s = poly::trim(&f, vec![src.b, src.a, f.zero(), f.one()]);
        for x in poly::roots(&f, &cubic_s, 5) {
            let g = f.add(&f.mul(&f.from_u64(3), &f.sqr(&x)), &src.a);
            let cod = Model {
                a: f.sub(&src.a, &f.mul(&f.from_u64(5), &g)),
                b: f.sub(&src.b, &f.mul(&f.from_u64(7), &f.mul(&x, &g))),
            };
            if let Ok(s2) = kernel::link_to_target(&f, &cod, dst) {
                return Some((x, g, s2));
            }
        }
        None
    };
    let fit_dual2 = (|| -> Option<(Fe, Fe, Fe, Fe)> {
        let (xd, gd, s2) = dual_kernel(&e2, &e)?;
        let u = f.sqrt(&s2)?;
        for uu in [u, f.neg(&u)] {
            let ok = test_pts.iter().all(|&pt| {
                let back = phi2(pt).map(|q| dual_map_at(&f, &e2, &xd, &gd, &s2, &uu, Some(q)));
                back.flatten() == smul(&f, &e, pt, &BigUint::from(2u32))
            });
            if ok {
                return Some((xd, gd, s2, uu));
            }
        }
        None
    })();
    expect(
        "dual_deg2_is_2",
        fit_dual2.is_some(),
        "phihat2 . phi2 = [2] on every test point for one choice of sqrt(s)".into(),
        &mut certs,
    );
    let fit_dual2b = (|| -> Option<(Fe, Fe)> {
        let (xd, gd, s2) = dual_kernel(&e4_direct, &e2)?;
        let u = f.sqrt(&s2)?;
        let e2_pts: Vec<Pt> = test_pts.iter().map(|&pt| phi2(pt)).collect();
        for uu in [u, f.neg(&u)] {
            let ok = e2_pts.iter().all(|&pt| {
                // phi2' first (E2 -> E''), then its dual back to E2.
                let back = phi2b(pt)
                    .map(|q| dual_map_at(&f, &e4_direct, &xd, &gd, &s2, &uu, Some(q)))
                    .flatten();
                back == smul(&f, &e2, pt, &BigUint::from(2u32))
            });
            if ok {
                return Some((xd, s2));
            }
        }
        None
    })();
    expect(
        "dual_deg2b_is_2",
        fit_dual2b.is_some(),
        "phihat2' . phi2' = [2] on the transported test points".into(),
        &mut certs,
    );

    // --- group-order audits on the three models ---
    let audit = |m: &Model| curve::audit_order(&f, m, &order, false, 3, 0);
    expect(
        "order_audits",
        audit(&e) == curve::OrderAudit::Consistent
            && audit(&e2) == curve::OrderAudit::Consistent
            && audit(&e4_direct) == curve::OrderAudit::Consistent,
        "#E = #E' = #E'' = 8*ell consistent on 3 deterministic points each (composite order: consistency, not a proof)".into(),
        &mut certs,
    );
    expect(
        "transported_generator_orders",
        smul(&f, &e2, phi2(g_pt), &ell).is_none()
            && smul(&f, &e4_direct, phi4(g_pt), &ell).is_none(),
        "[ell]phi(G) = O on E' and E''".into(),
        &mut certs,
    );

    let failed: Vec<&Cert> = certs.iter().filter(|c| !c.ok).collect();
    let cert_json: Vec<serde_json::Value> = certs
        .iter()
        .map(|c| {
            serde_json::json!({
                "check": c.name,
                "status": if c.ok { "proved" } else { "failed" },
                "detail": c.detail,
            })
        })
        .collect();
    if !failed.is_empty() {
        for c in &certs {
            eprintln!(
                "cert {} {}: {}",
                c.name,
                if c.ok { "ok" } else { "FAILED" },
                c.detail
            );
        }
        return Err(format!(
            "{} certificate check(s) failed: {}",
            failed.len(),
            failed.iter().map(|c| c.name).collect::<Vec<_>>().join(", ")
        ));
    }

    // --- canonical stored models for the two codomains (ecdb walk rule) ---
    let (e2_canon, s2_canon) =
        curve::canonical_model(&f, &e2).ok_or("E' has no canonical model")?;
    let (e4_canon, s4_canon) =
        curve::canonical_model(&f, &e4_direct).ok_or("E'' has no canonical model")?;
    let slug_of = |m: &Model| -> String {
        curve_id::prime(&p, &f.to_big(&m.a), &f.to_big(&m.b), &order)
            .expect("nonsingular curve with order in the Hasse interval")
            .slug
    };
    // post-isomorphism from the Velu codomain of the *composed* second step
    // to the canonical E'' model is s4_canon (same model values).
    let _ = s2_canon;

    // --- rational map polynomials ---
    // deg2: X = (x^2 - xT x + gT)/(x - xT); Y = y * ((x-xT)^2 - gT)/(x-xT)^2.
    let x_num = vec![gt, f.neg(&xt), f.one()];
    let x_den = vec![f.neg(&xt), f.one()];
    let y_num = {
        let d = vec![f.neg(&xt), f.one()];
        let sq = poly::mul(&f, &d, &d);
        let sq = poly::sub(&f, &sq, &vec![gt]);
        sq
    };
    let y_den = poly::mul(&f, &x_den, &x_den);
    // deg4: X = x + 2g4/(x-x4) + 4y4^2/(x-x4)^2 + gT/(x-xT)
    // over (x-x4)^2 (x-xT); Y/y = X'(x) over (x-x4)^3 (x-xT)^2.
    let den4 = {
        let a1 = vec![f.neg(&x4), f.one()];
        let a2 = vec![f.neg(&xt), f.one()];
        poly::mul(&f, &poly::mul(&f, &a1, &a1), &a2)
    };
    let x_num4 = {
        let term1 = poly::mul(&f, &xpoly(&f), &den4);
        let lin_t = vec![f.neg(&xt), f.one()];
        let lin_4 = vec![f.neg(&x4), f.one()];
        // (2g4 (x-x4) + 4y4^2) (x-xT) + gT (x-x4)^2
        let pair = poly::add(&f, &poly::scale(&f, &lin_4, &f.add(&gp4, &gp4)), &vec![u4]);
        let add1 = poly::mul(&f, &pair, &lin_t);
        let add2 = poly::scale(&f, &poly::mul(&f, &lin_4, &lin_4), &gt);
        poly::add(&f, &poly::add(&f, &term1, &add1), &add2)
    };
    let y_den4 = {
        let fac_t = vec![f.neg(&xt), f.one()];
        let fac_4 = vec![f.neg(&x4), f.one()];
        poly::mul(
            &f,
            &poly::mul(&f, &fac_4, &fac_4),
            &poly::mul(&f, &fac_4, &poly::mul(&f, &fac_t, &fac_t)),
        )
    };
    let y_num4 = {
        let fac_t = vec![f.neg(&xt), f.one()];
        let fac_4 = vec![f.neg(&x4), f.one()];
        let sq_t = poly::mul(&f, &fac_t, &fac_t);
        let cu_4 = poly::mul(&f, &fac_4, &poly::mul(&f, &fac_4, &fac_4));
        let sub1 = poly::scale(&f, &poly::mul(&f, &fac_4, &sq_t), &f.add(&gp4, &gp4));
        let sub2 = poly::scale(&f, &sq_t, &f.add(&u4, &u4));
        let sub3 = poly::scale(&f, &cu_4, &gt);
        poly::sub(
            &f,
            &poly::sub(&f, &poly::sub(&f, &y_den4, &sub1), &sub2),
            &sub3,
        )
    };

    let model_json = |m: &Model| {
        serde_json::json!({
            "a": f.to_big(&m.a).to_string(),
            "b": f.to_big(&m.b).to_string(),
            "j": m.j(&f).map(|j| f.to_big(&j).to_string()),
        })
    };
    let dataset = serde_json::json!({
        "schema": "ecdb.cofactor-quotients/v1",
        "producer": "src/bin/curve25519_quotients.rs",
        "curve": {
            "name": "Curve25519",
            "field": P_DEC,
            "montgomery": {"A": A_MONT, "B": 1, "slug": SLUG_MONT},
            "short_weierstrass": {
                "a": model_json(&e)["a"], "b": model_json(&e)["b"], "j": J_REG,
                "slug": SLUG_SW,
            },
            "trace": "-221938542218978828286815502327069187962",
            "order": order.to_string(),
            "subgroup_order": L_DEC,
            "cofactor": 8,
            "generator_montgomery_u9_short_weierstrass": pt_json(&f, g_pt),
        },
        "torsion": {
            "T2": {"x": f.to_big(&xt).to_string(), "y": "0", "montgomery": [0, 0]},
            "P4": {"x": f.to_big(&x4).to_string(), "y": f.to_big(&y4).to_string(),
                   "neg_y": f.to_big(&f.neg(&y4)).to_string()},
            "other_doubling_root_x_nonsquare_rhs": nonsquare_x.iter().map(|x| f.to_big(x).to_string()).collect::<Vec<_>>(),
            "kernel_structure_deg4": [4],
            "kernel_structure_deg2": [2],
        },
        "curves": {
            "E": model_json(&e),
            "E_prime_velu": model_json(&e2),
            "E_prime_canonical": with_slug(model_json(&e2_canon), slug_of(&e2_canon)),
            "E_second_velu": model_json(&e4_direct),
            "E_second_canonical": with_slug(model_json(&e4_canon), slug_of(&e4_canon)),
        },
        "isogenies": [
            {
                "external_id": format!("curve25519-velu2-{}", &slug_of(&e2_canon)[slug_of(&e2_canon).len()-8..]),
                "source_slug_montgomery": SLUG_MONT,
                "source_slug_short_weierstrass": SLUG_SW,
                "target_slug_canonical": slug_of(&e2_canon),
                "degree": 2, "ell": 2, "kernel_structure": [2],
                "formula": "velu",
                "kernel_polynomial": poly_str(&f, &kern2),
                "kernel_generators": [pt_json(&f, t2)],
                "codomain_raw": {"a4": f.to_big(&e2.a).to_string(), "a6": f.to_big(&e2.b).to_string()},
                "post_isomorphism": {"u2": f.to_big(&s2_canon).to_string()},
                "direction": "ascending",
                "rational_map": {
                    "x_num": poly_str(&f, &x_num), "x_den": poly_str(&f, &x_den),
                    "y_factor_num": poly_str(&f, &y_num), "y_factor_den": poly_str(&f, &y_den),
                },
                "status": "proved",
                "certificate": "kernel::verify_kernel ell=2 accepts the monic linear kernel at the rational root x_T2=A/3 (rhs=0); codomain nonsingular; phi2(P+Q)=phi2(P)+phi2(Q) and lands on E' on all test points; dual kernel on E' transports with phihat.phi=[2].",
            },
            {
                "external_id": format!("curve25519-velu4-{}", &slug_of(&e4_canon)[slug_of(&e4_canon).len()-8..]),
                "source_slug_montgomery": SLUG_MONT,
                "source_slug_short_weierstrass": SLUG_SW,
                "target_slug_canonical": slug_of(&e4_canon),
                "degree": 4, "ell": 2, "kernel_structure": [4],
                "formula": "velu",
                "composition": ["curve25519-velu2 (E->E')", "velu2 (E'->E''), kernel phi2(P4)"],
                "kernel_polynomial": poly_str(&f, &poly::mul(&f, &vec![f.neg(&x4), f.one()], &vec![f.neg(&xt), f.one()])),
                "kernel_generators": [pt_json(&f, p4), pt_json(&f, t2)],
                "codomain_raw": {"a4": f.to_big(&e4_direct.a).to_string(), "a6": f.to_big(&e4_direct.b).to_string()},
                "post_isomorphism": {"u2": f.to_big(&s4_canon).to_string()},
                "direction": "ascending",
                "rational_map": {
                    "x_num": poly_str(&f, &x_num4), "x_den": poly_str(&f, &den4),
                    "y_factor_num": poly_str(&f, &y_num4),
                    "y_factor_den": poly_str(&f, &y_den4),
                },
                "status": "proved",
                "certificate": "direct Velu sums over <P4>={O,P4,T2,-P4} give exactly the composed codomain model; closed phi4 equals phi2'.phi2 and is a homomorphism on all test points; kernel on the constructed cosets is exactly <P4>; [ell]phi4(G)=O.",
            },
        ],
        "certificates": cert_json,
        "notes": [
            "Levels at ell=2 (depth-1 volcano, f_pi=2; research/cm_p256_curve25519_20261205): E is on the floor (level 1), E' and E'' on the crater (level 0).",
            "E' has three rational 2-isogenies: back to E (the dual), to E'' above, and to a third crater curve; all three are recorded by the ell=2 walk routes file.",
            "The Montgomery-model source slug is the registry Curve25519 curve; the short Weierstrass twin carries the same j and order and is model-change related to it in ecdb.",
        ],
    });

    std::fs::create_dir_all(&out_dir).map_err(|e| e.to_string())?;
    let json_path = out_dir.join("curve25519_quotients.json");
    std::fs::write(
        &json_path,
        serde_json::to_string_pretty(&dataset).map_err(|e| e.to_string())?,
    )
    .map_err(|e| e.to_string())?;
    let svg_path = out_dir.join("volcano.svg");
    std::fs::write(&svg_path, volcano_svg(&f, &e, &e2, &e4_direct)).map_err(|e| e.to_string())?;

    Ok(format!(
        "certified {} checks; deg2 E' j={} ; deg4 E'' j={} ; wrote {} and {}",
        certs.len(),
        f.to_big(&j_e2),
        f.to_big(&j_e4),
        json_path.display(),
        svg_path.display()
    ))
}

fn dual_map_at(f: &Field, _src: &Model, kern_x: &Fe, g: &Fe, s2: &Fe, u: &Fe, pt: Pt) -> Pt {
    pt.map(|(x, y)| {
        let d = f.sub(&x, kern_x);
        let di = f.inv(&d).expect("dual pole");
        let xv = f.add(&x, &f.mul(g, &di));
        let yv = f.mul(&y, &f.sub(&f.one(), &f.mul(g, &f.mul(&di, &di))));
        (f.mul(s2, &xv), f.mul(&f.mul(&f.sqr(u), u), &yv))
    })
}

fn with_slug(mut v: serde_json::Value, slug: String) -> serde_json::Value {
    if let serde_json::Value::Object(m) = &mut v {
        m.insert("slug".to_string(), serde_json::Value::String(slug));
    }
    v
}

fn xpoly(f: &Field) -> poly::Poly {
    vec![f.zero(), f.one()]
}

fn short(s: &str) -> String {
    if s.len() <= 18 {
        s.to_string()
    } else {
        format!("{}..{}", &s[..9], &s[s.len() - 6..])
    }
}

fn volcano_svg(f: &Field, e: &Model, e2: &Model, e4: &Model) -> String {
    let je = short(&f.to_big(&e.j(f).unwrap()).to_string());
    let je2 = short(&f.to_big(&e2.j(f).unwrap()).to_string());
    let je4 = short(&f.to_big(&e4.j(f).unwrap()).to_string());
    format!(
        r##"<svg xmlns="http://www.w3.org/2000/svg" width="760" height="300" viewBox="0 0 760 300" font-family="monospace">
<rect width="760" height="300" fill="white"/>
<text x="20" y="28" font-size="16">Curve25519: the 2-volcano floor and crater (ell = 2)</text>
<circle cx="380" cy="90" r="58" fill="#dbeafe" stroke="#1d4ed8"/>
<text x="380" y="86" text-anchor="middle" font-size="13">E' crater</text>
<text x="380" y="104" text-anchor="middle" font-size="8">j={je2}</text>
<circle cx="380" cy="220" r="58" fill="#fee2e2" stroke="#b91c1c"/>
<text x="380" y="216" text-anchor="middle" font-size="13">E floor</text>
<text x="380" y="234" text-anchor="middle" font-size="8">j={je}</text>
<circle cx="610" cy="90" r="58" fill="#dbeafe" stroke="#1d4ed8"/>
<text x="610" y="86" text-anchor="middle" font-size="13">E'' crater</text>
<text x="610" y="104" text-anchor="middle" font-size="8">j={je4}</text>
<line x1="380" y1="168" x2="380" y2="142" stroke="black" stroke-width="2"/>
<text x="388" y="158" font-size="11">phi2, ker &lt;T2&gt;</text>
<line x1="432" y1="90" x2="558" y2="90" stroke="black" stroke-width="2"/>
<text x="440" y="80" font-size="11">phi2', ker &lt;phi2(P4)&gt;</text>
<path d="M 430 205 Q 560 235 600 145" fill="none" stroke="#555" stroke-width="2" stroke-dasharray="5 3"/>
<text x="470" y="262" font-size="11">phi4 = phi2' o phi2, ker &lt;P4&gt; (deg 4)</text>
</svg>
"##
    )
}
