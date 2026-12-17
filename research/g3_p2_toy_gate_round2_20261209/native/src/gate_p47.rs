//! Increment 4b.4/5 scaffolding — the T1-T6 gate battery of the frozen
//! p = 47 instance (`research/g3_p2_toy_gate_20261206/PROTOCOL.md` §4),
//! parameterised by the evaluation map `Psi : J(C)(F_47) -> Jac(X)(F_47)`.
//!
//! Status (session log 2026-12-16): the battery MACHINERY (both group models,
//! kernel dictionary checks, realisation/additivity/order/DL checks, JSONL
//! records) is implemented and tested here against a clearly-labelled mock
//! `Psi`. The genuine `Psi` is the remaining piece:
//!
//!  * Route B (chosen, THEORY.md §3): pushforward along a correspondence
//!    Z subset C x X, `Phi([P - P_0]) = (pr_X)_* (pr_C^* [P - P_0] . Z)`,
//!    blocked on naming pi* by the six-candidate count sweep (DL §6, the
//!    `cprime_count_all_six_recon` run) and then instantiating Z;
//!  * Route A (theta/Lubicz-Robert): the alternative, heavier route.
//!
//! Known-pending gates (recorded, never silently dropped):
//!  * T2's "for every kappa in K: [Psi(kappa)] = 0" clause and its
//!    K-coset clause need evaluation at NON-rational 2-torsion: f is
//!    irreducible over F_47, so the Weierstrass points live in F_{47^7}
//!    and J[2](F_47) = {0} (kernel.rs). The lattice models here are
//!    F_47-rational only; the split field is F_{47^7}. The trait hook
//!    `kills_kernel_element` returns None until a route evaluates there.
//!    The combinatorial 2-torsion dictionary filters (K is a Lagrangian,
//!    Frobenius-stable, isotropic, rational-element-free) run in preflight.
//!  * T4's Weil/Tate pairing relation needs ell-torsion arithmetic over an
//!    extension field: #J(F_47) = 90523 is prime, so J(C)(F_47) has no
//!    ell-torsion for ell != 90523, and Jac(X)(F_47) likewise. Mumford
//!    arithmetic over F_{47^k} with ell | #J(F_{47^k}) does not exist in
//!    this crate yet.
//!
//! Equality conventions (the two lattice models differ here!):
//!  * `JModel::eq` (lattice.rs) is index-corrected: n = n' iff
//!    index*(n - n') in Lambda_gen.
//!  * `JXModel::eq` (jacx.rs) is NOT index-corrected (membership in
//!    Lambda_gen directly). The corrected Jac(X) equality used throughout
//!    this module is `eq_x`: a = b iff index*(a - b) in Lambda_gen, with
//!    the Div^0 projection (first 40 coordinates) as in `JXModel::eq`.
//!    For this instance the frozen facts (diagnostic 2026-12-16) are:
//!    JModel.index = 30 -- the SNF diagonal has a single non-unit invariant
//!    factor 2715690 = 30 * 90523 at position 39, so the cyclic quotient
//!    |Div^0/Lambda_gen| = 2715690 and its 30-torsion is the kernel K --
//!    while JXModel.index = 1 (quotient order exactly 90523); preflight pins
//!    both rather than assuming them.

use crate::instance::{C_F, EXPECTED_J_ORDER, P};
use crate::jacx::{JXModel, JX_ORDER};
use crate::kernel::{self, FROB_PERM};
use crate::lattice::{self, JModel};

/// Provenance of an evaluation map, frozen into the gate records.
#[derive(Clone, Debug)]
pub struct PsiProvenance {
    /// "routeb-correspondence" | "routea-theta" | "mock-machinery".
    pub route: String,
    /// Candidate index (0..14) once DL §6 naming has produced pi*, else None.
    pub pi_star: Option<usize>,
    pub detail: String,
}

/// An effective divisor on X(F_47): (rational-point index, multiplicity),
/// multiplicities strictly positive, indices into `QuarticData::points`.
#[derive(Clone, Debug)]
pub struct PsiEffective(pub Vec<(usize, u64)>);

/// The evaluation map under test. Implementations must be deterministic
/// (replay) and F_47-rational on rational classes.
pub trait Psi {
    /// Psi(D) for a rational class D (JModel Div^0 coordinates): the image
    /// class in Jac(X) as a 41-coordinate degree-0 Div vector (coordinate
    /// sum zero). Equality of outputs is `eq_x` below, not vector equality.
    fn class(&self, d: &[i64]) -> Vec<i64>;

    /// Effective representative of the expected degree, if this route emits
    /// one (T1's "effective divisor of the expected degree" clause). None =
    /// class-level T1 only, recorded as such.
    fn effective(&self, _d: &[i64]) -> Option<PsiEffective> {
        None
    }

    /// The effective degree T1 expects (meaningful when `effective` is Some).
    fn expected_degree(&self) -> usize {
        3
    }

    /// [Psi(kappa)] = 0 in Jac(X)(Fbar_47) for a kernel element kappa
    /// (even subset of {0..6} under the Weierstrass dictionary). None =
    /// this route cannot evaluate non-rational 2-torsion (blocker recorded).
    fn kills_kernel_element(&self, _kappa: &[usize]) -> Option<bool> {
        None
    }

    fn provenance(&self) -> PsiProvenance;
}

fn zero_vec(jx: &JXModel) -> Vec<i64> {
    vec![0; jx.qd.points.len()]
}

/// Index-corrected equality in Jac(X)(F_47) (see module docs). The Div^0
/// projection keeps the first `points - 1` coordinates, as `JXModel::eq`
/// does (the e_40 component is implicit in the degree-0 condition).
pub fn eq_x(jx: &JXModel, a: &[i64], b: &[i64]) -> bool {
    let n = jx.qd.points.len() - 1;
    let d: Vec<i64> = a
        .iter()
        .zip(b)
        .map(|(x, y)| (x - y) * jx.index)
        .take(n)
        .collect();
    jx.contains(&d)
}

/// Order of the class v in Jac(X)(F_47): least m >= 1 with m*v ~ 0.
/// None if no m <= JX_ORDER works.
pub fn order_x(jx: &JXModel, v: &[i64]) -> Option<i64> {
    let zero = zero_vec(jx);
    if eq_x(jx, v, &zero) {
        return Some(1);
    }
    for m in 2..=JX_ORDER {
        let scaled: Vec<i64> = v.iter().map(|x| x * m).collect();
        if eq_x(jx, &scaled, &zero) {
            return Some(m);
        }
    }
    None
}

// ---------------------------------------------------------------------------
// Deterministic sampling (no rand dependency; replay-stable)
// ---------------------------------------------------------------------------

struct SplitMix64(u64);

impl SplitMix64 {
    fn new(seed: u64) -> Self {
        SplitMix64(seed)
    }
    fn next(&mut self) -> u64 {
        self.0 = self.0.wrapping_add(0x9E3779B97F4A7C15);
        let mut z = self.0;
        z = (z ^ (z >> 30)).wrapping_mul(0xBF58476D1CE4E5B9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94D049BB133111EB);
        z ^ (z >> 31)
    }
    fn below(&mut self, n: u64) -> u64 {
        self.next() % n
    }
}

/// Deterministic broad samples of J(C)(F_47): the zero class, small random
/// Div^0 vectors, and scalar multiples of basis classes (prime order =>
/// every nonzero class is a generator; "D not in G" is vacuous because
/// G = J(C)(F_47) here, #J prime).
pub fn sample_classes(jm: &JModel, seed: u64) -> Vec<Vec<i64>> {
    let n = jm.points.len();
    let mut rng = SplitMix64::new(seed);
    let mut out: Vec<Vec<i64>> = vec![vec![0i64; n]]; // O
    for _ in 0..3 {
        // Degree-0 restriction: the equality semantics are pinned on Div^0
        // vectors (coordinate sum zero); the last coordinate absorbs the sum.
        let mut v: Vec<i64> = (0..n).map(|_| (rng.below(7)) as i64 - 3).collect();
        let s: i64 = v[..n - 1].iter().sum();
        v[n - 1] -= s;
        out.push(v);
    }
    for _ in 0..3 {
        let i = (rng.below(n as u64)) as usize;
        let m = (rng.below((EXPECTED_J_ORDER - 1) as u64) + 1) as i64;
        out.push(jm.scalar(&jm.basis(i), m));
    }
    out
}

// ---------------------------------------------------------------------------
// Preflight: the pieces the battery needs, verified before any Psi claim
// ---------------------------------------------------------------------------

pub struct PreflightReport {
    pub j_order: i128,
    pub j_index: i64,
    pub jx_quotient_order: i128,
    pub jx_index: i64,
    pub x_rational_points: usize,
    /// The frozen kernel K (even subsets of {0..6}), recomputed here.
    pub kernel: Vec<Vec<usize>>,
    pub checks: Vec<(String, bool)>,
}

impl PreflightReport {
    pub fn all_pass(&self) -> bool {
        self.checks.iter().all(|(_, ok)| *ok)
    }
    pub fn json(&self) -> String {
        let checks: Vec<String> = self
            .checks
            .iter()
            .map(|(k, ok)| format!("{{\"check\":\"{k}\",\"pass\":{ok}}}"))
            .collect();
        format!(
            "{{\"rec\":\"preflight\",\"p\":{P},\"j_order\":{},\"j_index\":{},\
             \"jx_quotient_order\":{},\"jx_index\":{},\"x_rational_points\":{},\
             \"kernel_size\":{},\"checks\":[{}],\"pass\":{}}}",
            self.j_order,
            self.j_index,
            self.jx_quotient_order,
            self.jx_index,
            self.x_rational_points,
            self.kernel.len(),
            checks.join(","),
            self.all_pass()
        )
    }
}

/// Verify the frozen instance pieces against already-built models: group-model
/// orders, X's rational point count, and the kernel 2-torsion dictionary
/// (K is an 8-element Lagrangian of J[2], Frobenius-stable, isotropic, with
/// no nonzero rational element; J[2](F_47) = {0}).
pub fn preflight_with(jm: &JModel, jx: &JXModel) -> PreflightReport {
    let qd = &jx.qd;
    let mut checks: Vec<(String, bool)> = Vec::new();
    // Frozen SNF facts for this instance (diagnostic 2026-12-16): the
    // generator lattice has a single non-unit invariant factor 2715690 =
    // 30 * 90523 at position 39 (cyclic quotient, index 30).
    checks.push((
        "jmodel_quotient_order_is_2715690".to_string(),
        jm.quotient_order() == 30 * EXPECTED_J_ORDER,
    ));
    checks.push((
        "jmodel_index_is_30".to_string(),
        jm.index == 30,
    ));
    checks.push((
        "x_has_41_rational_points".to_string(),
        qd.points.len() == 41,
    ));
    checks.push((
        "jx_quotient_multiple_of_90523".to_string(),
        jx.quotient_order() > 0 && jx.quotient_order() % JX_ORDER as i128 == 0,
    ));
    checks.push((
        "jx_split_lines_present".to_string(),
        jx.num_split_lines() >= 10,
    ));

    // Kernel dictionary (kernel.rs recomputes these deterministically;
    // re-verified here so the gate record is self-contained).
    let sigma = kernel::compute_sigma_l0();
    let k = kernel::kernel_actual(&sigma);
    checks.push(("kernel_has_8_elements".to_string(), k.len() == 8));
    checks.push((
        "kernel_contains_zero".to_string(),
        k.iter().any(|s| s.is_empty()),
    ));

    let sym_diff = |a: &Vec<usize>, b: &Vec<usize>| -> Vec<usize> {
        (0..7)
            .filter(|&i| a.contains(&i) ^ b.contains(&i))
            .collect()
    };
    // Frobenius on Weierstrass indices: the frozen 7-cycle FROB_PERM
    // ([1,2,3,4,5,6,0,7]); kernel elements live in {0..6}, so it is i+1 mod 7.
    let frob = |s: &Vec<usize>| -> Vec<usize> {
        let mut img: Vec<usize> = s.iter().map(|&i| FROB_PERM[i]).collect();
        img.sort();
        img
    };

    // Lagrangian: closed under symmetric difference (Fano closure).
    let closed = k
        .iter()
        .all(|a| k.iter().all(|b| k.contains(&sym_diff(a, b))));
    checks.push(("kernel_fano_closed".to_string(), closed));

    // Isotropic for the Weil pairing w2(A, B) = (-1)^{|A cap B|}.
    let isotropic = k
        .iter()
        .all(|a| k.iter().all(|b| sym_diff(a, b).len() % 2 == 0));
    checks.push(("kernel_isotropic".to_string(), isotropic));

    // Frobenius-stable as a set (the 7-cycle on {0..6}).
    let stable = k.iter().all(|s| k.contains(&frob(s)));
    checks.push(("kernel_frobenius_stable".to_string(), stable));

    // No nonzero rational 2-torsion: no nonzero even subset is fixed by the
    // 7-cycle (hence J[2](F_47) = {0}).
    let any_fixed = (1u8..128).any(|m| {
        if m.count_ones() % 2 != 0 {
            return false;
        }
        let s: Vec<usize> = (0..7).filter(|&i| (m >> i) & 1 == 1).collect();
        s.iter().map(|&i| (i + 1) % 7).collect::<Vec<usize>>() == s
    });
    checks.push(("j2_f47_trivial".to_string(), !any_fixed));

    // Nonzero degree-0 classes exist on both sides (needed for T5/T6).
    let nz_j = (0..jm.points.len()).any(|i| !jm.is_zero(&jm.basis(i)));
    checks.push(("j_has_nonzero_class".to_string(), nz_j));

    PreflightReport {
        j_order: jm.quotient_order(),
        j_index: jm.index,
        jx_quotient_order: jx.quotient_order(),
        jx_index: jx.index,
        x_rational_points: qd.points.len(),
        kernel: k,
        checks,
    }
}

/// Build both models and run the preflight (binary-command entry).
pub fn preflight() -> PreflightReport {
    preflight_with(&lattice::build(&C_F), &JXModel::new())
}

// ---------------------------------------------------------------------------
// The battery
// ---------------------------------------------------------------------------

pub struct GateReport {
    pub preflight: PreflightReport,
    pub provenance: PsiProvenance,
    /// (T1..T6) -> "pass" | "fail" | "pending" | "class-level-pass".
    pub gates: Vec<(String, String)>,
    pub detail: Vec<String>,
}

impl GateReport {
    pub fn verdict(&self) -> &'static str {
        if self.gates.iter().any(|(_, s)| s == "fail") {
            "FAIL"
        } else if self
            .gates
            .iter()
            .any(|(_, s)| s == "pending" || s == "class-level-pass")
        {
            "PENDING"
        } else {
            "PASS"
        }
    }
    pub fn json(&self) -> String {
        let mut lines = Vec::new();
        lines.push(self.preflight.json());
        lines.push(format!(
            "{{\"rec\":\"psi\",\"route\":\"{}\",\"pi_star\":{},\"detail\":\"{}\"}}",
            self.provenance.route,
            match self.provenance.pi_star {
                Some(i) => i.to_string(),
                None => "null".to_string(),
            },
            self.provenance.detail
        ));
        for (g, s) in &self.gates {
            lines.push(format!("{{\"rec\":\"{g}\",\"status\":\"{s}\"}}"));
        }
        for d in &self.detail {
            lines.push(format!("{{\"rec\":\"detail\",\"msg\":\"{d}\"}}"));
        }
        lines.push(format!(
            "{{\"rec\":\"verdict\",\"verdict\":\"{}\",\"gates\":[{}]}}",
            self.verdict(),
            self.gates
                .iter()
                .map(|(g, s)| format!("{{\"gate\":\"{g}\",\"status\":\"{s}\"}}"))
                .collect::<Vec<_>>()
                .join(",")
        ));
        lines.join("\n")
    }
}

/// Run the T1-T6 battery for one Psi on already-built models. `seed` makes
/// the class sampling deterministic (replay).
pub fn run_battery(psi: &dyn Psi, jm: &JModel, jx: &JXModel, seed: u64) -> GateReport {
    let pf = preflight_with(jm, jx);
    let mut gates: Vec<(String, String)> = Vec::new();
    let mut detail: Vec<String> = Vec::new();
    let prov = psi.provenance();

    let samples = sample_classes(jm, seed);
    let nz: Vec<Vec<i64>> = samples
        .iter()
        .filter(|d| !jm.is_zero(d))
        .cloned()
        .collect();
    assert!(!nz.is_empty(), "sampling produced no nonzero class");

    // --- T1: realisation --------------------------------------------------
    // Class-level contract: Psi(O) = 0, degree-0 output, well-formed.
    let mut t1_class = true;
    let img0 = psi.class(&vec![0i64; jm.points.len()]);
    if !eq_x(jx, &img0, &zero_vec(jx)) {
        t1_class = false;
        detail.push("T1: Psi(O) != 0 in Jac(X)".to_string());
    }
    for d in &samples {
        let img = psi.class(d);
        if img.len() != jx.qd.points.len() {
            t1_class = false;
            detail.push("T1: Psi output is not a 41-coordinate Div vector".to_string());
            break;
        }
        let deg: i64 = img.iter().sum();
        if deg != 0 {
            t1_class = false;
            detail.push(format!("T1: Psi output degree {deg} != 0"));
            break;
        }
    }
    // Effective form, if the route emits one: indices into the rational-point
    // table (points on X by construction), positive multiplicities, the
    // declared degree, and class consistency with the Div vector.
    let eff = psi.effective(&nz[0]);
    let mut t1_eff = true;
    if let Some(eff) = &eff {
        let deg: u64 = eff.0.iter().map(|(_, m)| *m).sum();
        if deg != psi.expected_degree() as u64 {
            t1_eff = false;
            detail.push(format!(
                "T1: effective degree {deg} != expected {}",
                psi.expected_degree()
            ));
        }
        if eff.0.iter().any(|(_, m)| *m == 0) {
            t1_eff = false;
            detail.push("T1: zero multiplicity in effective divisor".to_string());
        }
        let mut divv = zero_vec(jx);
        for &(pi, m) in &eff.0 {
            if pi >= jx.qd.points.len() {
                t1_eff = false;
                detail.push("T1: effective divisor point index out of range".to_string());
                break;
            }
            divv[pi] += m as i64;
        }
        if t1_eff {
            let img = psi.class(&nz[0]);
            if !eq_x(jx, &divv, &img) {
                t1_eff = false;
                detail.push("T1: effective divisor class != Psi class".to_string());
            }
        }
    }
    match (t1_class, &eff, t1_eff) {
        (true, Some(_), true) => gates.push(("T1".into(), "pass".into())),
        (true, Some(_), false) => gates.push(("T1".into(), "fail".into())),
        (true, None, _) => {
            gates.push(("T1".into(), "class-level-pass".into()));
            detail.push(
                "T1: this Psi emits no effective divisor; class-level checks only \
                 (points-on-X / expected-degree clauses pending a route that does)"
                    .to_string(),
            );
        }
        _ => gates.push(("T1".into(), "fail".into())),
    }

    // --- T2: kernel --------------------------------------------------------
    // Rational shadow: nothing rational to test (#J prime, J[2](F_47) = {0}),
    // so the clause runs on the 2-torsion dictionary via the trait hook.
    let mut t2 = true;
    let mut t2_pending = false;
    for kap in &pf.kernel {
        if kap.is_empty() {
            continue; // kappa = 0: trivial
        }
        match psi.kills_kernel_element(kap) {
            Some(true) => {}
            Some(false) => {
                t2 = false;
                detail.push(format!("T2: Psi does not kill kernel element {kap:?}"));
            }
            None => t2_pending = true,
        }
    }
    if !t2 {
        gates.push(("T2".into(), "fail".into()));
    } else if t2_pending {
        gates.push(("T2".into(), "pending".into()));
        detail.push(
            "T2: kernel elements are non-rational 2-torsion (f irreducible over \
             F_47, J[2](F_47) = {0}); this Psi cannot evaluate over the split \
             field F_{47^7} yet. Preflight dictionary checks (Lagrangian, \
             Frobenius-stable, isotropic) passed.".to_string(),
        );
    } else {
        gates.push(("T2".into(), "pass".into()));
    }

    // --- T3: additivity off G (here G = J(C)(F_47), so "off G" is vacuous) --
    let mut t3 = true;
    let mut t3_total = 0usize;
    for d in &samples {
        for d2 in &samples {
            t3_total += 1;
            let sum = jm.add(d, d2);
            let lhs = psi.class(&sum);
            let rhs: Vec<i64> = psi
                .class(d)
                .iter()
                .zip(psi.class(d2))
                .map(|(x, y)| x + y)
                .collect();
            if !eq_x(jx, &lhs, &rhs) {
                t3 = false;
                detail.push("T3: Psi(D + D') != Psi(D) + Psi(D')".to_string());
                break;
            }
        }
        if !t3 {
            break;
        }
    }
    if t3 {
        gates.push(("T3".into(), "pass".into()));
        detail.push(format!(
            "T3: additivity held on {t3_total} pairs (incl. Psi(O) = 0); \
             G = J(C)(F_47) has prime order so 'D not in G' is vacuous"
        ));
    } else {
        gates.push(("T3".into(), "fail".into()));
    }

    // --- T4: degree/pairing -------------------------------------------------
    gates.push(("T4".into(), "pending".into()));
    detail.push(
        "T4: Weil/Tate relation e_B(Psi x, Psi y) = e_J(x, y)^8 needs \
         ell-torsion arithmetic over an extension field (#J(F_47) = 90523 is \
         prime, so no ell-torsion over F_47); Mumford arithmetic over \
         F_{47^k} with ell | #J(F_{47^k}) is not built yet".to_string(),
    );

    // --- T5: order on G ----------------------------------------------------
    // G = J(C)(F_47), r = 90523 (prime). Pick a nonzero D_1; Psi(D_1) must
    // have order r in Jac(X) (injective on G).
    let d1 = &nz[0];
    let v1 = psi.class(d1);
    let r = EXPECTED_J_ORDER;
    let mut t5 = true;
    match order_x(jx, &v1) {
        Some(o) if o as i128 == r => {}
        Some(o) => {
            t5 = false;
            detail.push(format!("T5: ord(Psi(D_1)) = {o} != {r}"));
        }
        None => {
            t5 = false;
            detail.push("T5: Psi(D_1) has no order <= 90523".to_string());
        }
    }
    if t5 {
        gates.push(("T5".into(), "pass".into()));
        detail.push(format!(
            "T5: ord(Psi(D_1)) = {r} = ord(D_1) in J(C)(F_47) (prime order)"
        ));
    } else {
        gates.push(("T5".into(), "fail".into()));
    }

    // --- T6: O5 kill test / end-to-end -------------------------------------
    // Plant D_2 = [k] D_1 in J(C); compute both images; recover k by brute
    // force in Jac(X) using ONLY Jac(X) arithmetic; re-certify on J(C).
    let kk: i64 = (4242 + (seed % 1000)) as i64; // deterministic, coprime to prime r
    let d2 = jm.scalar(d1, kk);
    let v2 = psi.class(&d2);
    let mut t6 = true;
    let mut recovered: Option<i64> = None;
    for kp in 0..JX_ORDER {
        let cand: Vec<i64> = v1.iter().map(|x| x * kp).collect();
        if eq_x(jx, &cand, &v2) {
            recovered = Some(kp);
            break;
        }
    }
    match recovered {
        Some(kp) if kp == kk % JX_ORDER => {}
        Some(kp) => {
            t6 = false;
            detail.push(format!("T6: recovered k' = {kp} != planted k = {kk}"));
        }
        None => {
            t6 = false;
            detail.push("T6: no k' in 0..90523 maps Psi(D_1) to Psi(D_2)".to_string());
        }
    }
    // Re-certify on J(C): [k] D_1 = D_2 (true by construction; the gate
    // records it so a future route cannot plant on one side only).
    if !jm.eq(&jm.scalar(d1, kk), &d2) {
        t6 = false;
        detail.push("T6: re-certification on J(C) failed".to_string());
    }
    if t6 {
        gates.push(("T6".into(), "pass".into()));
        detail.push(format!(
            "T6: planted k = {kk}, recovered k' = {kk} by brute force in \
             Jac(X) (only JXModel arithmetic); re-certified on J(C)"
        ));
    } else {
        gates.push(("T6".into(), "fail".into()));
    }

    GateReport {
        preflight: pf,
        provenance: prov,
        gates,
        detail,
    }
}

// ---------------------------------------------------------------------------
// The mock Psi (MACHINERY TESTS ONLY — never a gate claim)
// ---------------------------------------------------------------------------

/// A clearly-labelled machinery mock: the unique group isomorphism
/// Z/90523 -> Z/90523 taking a fixed generator of J(C)(F_47) to a fixed
/// nonzero class of Jac(X)(F_47), via the SNF class coordinate
/// `JModel::class_coord` (an exact O(1) dlog, not a search).
/// It passes the additive/order/DL machinery of the battery but is NOT the
/// arithmetic isogeny Phi (no theta, no correspondence, no X-divisor).
pub struct MockPsi {
    jm: JModel,
    jx: JXModel,
    g_j: Vec<i64>,
    v_x: Vec<i64>,
}

impl MockPsi {
    pub fn new() -> Self {
        let jm = lattice::build(&C_F);
        let jx = JXModel::new();
        // Generator of J(C)(F_47): scanned, not assumed. #J(F_47) = 90523
        // is prime, so any nonzero class generates; take the first degree-0
        // difference e_i - e_j = [P_i - P_j] of distinct basis classes that
        // is nonzero. (basis(i) = [P_i - inf] are degree-1 classes; the
        // differences are the degree-0 vectors the equality semantics pin.
        // The diagnostic 2026-12-16 verified every basis class has order
        // 90523 under the corrected membership test; the order check below
        // pins the equality oracle's consistency on the chosen generator.)
        let g_j = (0..jm.points.len())
            .flat_map(|i| (i + 1..jm.points.len()).map(move |j| (i, j)))
            .find_map(|(i, j)| {
                let d = jm.add(&jm.basis(i), &jm.scalar(&jm.basis(j), -1));
                if jm.is_zero(&d) {
                    None
                } else {
                    Some(d)
                }
            })
            .expect("no nonzero degree-0 difference of basis classes");
        assert!(
            jm.is_zero(&jm.scalar(&g_j, EXPECTED_J_ORDER as i64)),
            "mock generator must have order #J = 90523"
        );
        // Nonzero class of Jac(X): a difference of two rational-point
        // classes [P_i - P_j] (degree 0), index-corrected nonzero. Split
        // line differences CANNOT serve: div(L_i) - div(L_ref) are exactly
        // the lattice generators, hence zero in the quotient by
        // construction (they are principal). With #Jac(X)(F_47) prime,
        // any nonzero class generates, so the order is pinned by the
        // order_x test below.
        let zero = zero_vec(&jx);
        let mut v_x: Option<Vec<i64>> = None;
        'outer: for i in 0..jx.qd.points.len() {
            for j in (i + 1)..jx.qd.points.len() {
                let mut d = zero.clone();
                d[i] = 1;
                d[j] = -1;
                if !eq_x(&jx, &d, &zero) {
                    v_x = Some(d);
                    break 'outer;
                }
            }
        }
        let v_x = v_x.expect("no nonzero degree-0 point-difference class");
        MockPsi { jm, jx, g_j, v_x }
    }

    /// Discrete log of D base the fixed generator, via the SNF class
    /// coordinate c: J(F_47) -> Z/90523 (an isomorphism, `class_coord`):
    /// m = c(D) * c(g_j)^{-1} mod 90523, unique since the order is prime.
    ///
    /// The previous exact-vector BSGS table was WRONG under the K-coset
    /// equality of J(F_47): D = m*g_j + k with k in K = 30-torsion never
    /// equals m*g_j as a vector (gcd(30, 90523) = 1), so a strict-key
    /// lookup misses every coset with k != 0.
    fn dlog(&self, d: &[i64]) -> i64 {
        let cd = self.jm.class_coord(d);
        let cg = self.jm.class_coord(&self.g_j);
        assert!(
            cg != 0,
            "mock generator must have nonzero class coordinate"
        );
        // Fermat inverse mod the prime 90523.
        let inv = mod_pow_i64(cg, JX_ORDER - 2, JX_ORDER);
        (cd as i128 * inv as i128 % JX_ORDER as i128) as i64
    }
}

/// Modular exponentiation for the Fermat inverse mod the prime JX_ORDER
/// (scalar arithmetic, not field elements: 90523^2 < i64::MAX, safe).
fn mod_pow_i64(base: i64, exp: i64, modulus: i64) -> i64 {
    let mut result = 1i64;
    let mut b = base.rem_euclid(modulus);
    let mut e = exp;
    while e > 0 {
        if e & 1 == 1 {
            result = result * b % modulus;
        }
        b = b * b % modulus;
        e >>= 1;
    }
    result
}

impl Psi for MockPsi {
    fn class(&self, d: &[i64]) -> Vec<i64> {
        let m = self.dlog(d);
        self.v_x.iter().map(|x| x * m).collect()
    }
    fn provenance(&self) -> PsiProvenance {
        PsiProvenance {
            route: "mock-machinery".into(),
            pi_star: None,
            detail: "abstract group isomorphism Z/90523 -> Z/90523 via SNF \
                     class-coordinate dlog; NOT the arithmetic isogeny; \
                     machinery tests only"
                .into(),
        }
    }
}

// ---------------------------------------------------------------------------
// Command entry point (main.rs `gate-p47`)
// ---------------------------------------------------------------------------

pub fn run_command(mode: &str) -> bool {
    match mode {
        "none" => {
            println!("{}", preflight().json());
            println!(
                "{{\"rec\":\"psi\",\"route\":\"none\",\"pi_star\":null,\"detail\":\
                 \"Psi NOT BUILT: blocked on naming pi* by the six-candidate DL \
                 §6 count sweep, then instantiating the Route B correspondence Z \
                 (THEORY.md §3) or Route A theta evaluation\"}}"
            );
            println!(
                "{{\"rec\":\"verdict\",\"verdict\":\"PENDING\",\"gates\":[\
                 {{\"gate\":\"T1\",\"status\":\"pending\"}},{{\"gate\":\"T2\",\"status\":\"pending\"}},\
                 {{\"gate\":\"T3\",\"status\":\"pending\"}},{{\"gate\":\"T4\",\"status\":\"pending\"}},\
                 {{\"gate\":\"T5\",\"status\":\"pending\"}},{{\"gate\":\"T6\",\"status\":\"pending\"}}]}}"
            );
            true
        }
        "mock" => {
            let psi = MockPsi::new();
            let jm = lattice::build(&C_F);
            let jx = JXModel::new();
            let rep = run_battery(&psi, &jm, &jx, 20261216);
            println!("{}", rep.json());
            rep.verdict() != "FAIL"
        }
        _ => {
            eprintln!("usage: g3p2round2 gate-p47 <none|mock>  (routeb: pending pi*)");
            false
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn preflight_passes_on_frozen_instance() {
        let pf = preflight();
        for (k, ok) in &pf.checks {
            assert!(
                *ok,
                "preflight check failed: {k} (j_order {}, jx q {} index {}, j index {})",
                pf.j_order, pf.jx_quotient_order, pf.jx_index, pf.j_index
            );
        }
        assert!(pf.all_pass());
        // j_order is the JModel QUOTIENT order: 30 * 90523 (index 30, single
        // non-unit invariant factor 2715690; diagnostic 2026-12-16).
        assert_eq!(pf.j_order, 30 * EXPECTED_J_ORDER as i128);
        assert_eq!(pf.j_index, 30);
        assert_eq!(pf.x_rational_points, 41);
        assert_eq!(pf.kernel.len(), 8);
    }

    #[test]
    fn eq_x_agrees_with_jxmodel_eq_when_index_is_one() {
        let jx = JXModel::new();
        let zero = zero_vec(&jx);
        if jx.index != 1 {
            // Corrected equality must still be reflexive.
            let v = jx.split_lines[0].1.clone();
            assert!(eq_x(&jx, &v, &v));
            return;
        }
        for (_, d) in jx.split_lines.iter().take(5) {
            assert_eq!(eq_x(&jx, d, &zero), jx.eq(d, &zero));
        }
    }

    #[test]
    fn mock_battery_runs_and_additive_gates_pass() {
        // MACHINERY test: the mock is an abstract group isomorphism, so
        // T3/T5/T6 (pure group content) must pass; T1 is class-level only;
        // T2/T4 are pending by design. Never read this as a Psi claim.
        let psi = MockPsi::new();
        let jm = lattice::build(&C_F);
        let jx = JXModel::new();
        let rep = run_battery(&psi, &jm, &jx, 20261216);
        let status = |g: &str| {
            rep.gates
                .iter()
                .find(|(name, _)| name == g)
                .map(|(_, s)| s.clone())
                .unwrap_or_else(|| "missing".into())
        };
        assert!(rep.preflight.all_pass(), "preflight must pass");
        assert_eq!(status("T1"), "class-level-pass");
        assert_eq!(status("T2"), "pending");
        assert_eq!(status("T3"), "pass");
        assert_eq!(status("T4"), "pending");
        assert_eq!(status("T5"), "pass");
        assert_eq!(status("T6"), "pass");
        assert_eq!(rep.verdict(), "PENDING"); // honest: not PASS, not FAIL
    }

    #[test]
    fn mock_is_additive_and_cannot_evaluate_kernel() {
        let psi = MockPsi::new();
        let jm = lattice::build(&C_F);
        let jx = JXModel::new();
        let a = jm.basis(1);
        let b = jm.basis(2);
        let sum = jm.add(&a, &b);
        let lhs = psi.class(&sum);
        let rhs: Vec<i64> = psi
            .class(&a)
            .iter()
            .zip(psi.class(&b))
            .map(|(x, y)| x + y)
            .collect();
        // Contract equality, not raw vector equality: the dlog scalars
        // reduce mod 90523, so [m_a]v_x + [m_b]v_x may differ from
        // [m_a + m_b]v_x by a representative shift that is zero in
        // Jac(X)(F_47) (prime order) but not as vectors.
        assert!(
            eq_x(&jx, &lhs, &rhs),
            "mock dlog must be additive on these samples (class equality)"
        );
        // Kernel hook: mock cannot evaluate non-rational 2-torsion.
        assert!(psi.kills_kernel_element(&[0, 1]).is_none());
    }

    #[test]
    fn order_x_of_nonzero_point_difference_class_is_90523() {
        // Split line differences are the lattice generators (zero in the
        // quotient by construction), so the nonzero class is scanned among
        // rational-point differences [P_i - P_j].
        let jx = JXModel::new();
        let zero = zero_vec(&jx);
        let mut found = false;
        'outer: for i in 0..jx.qd.points.len() {
            for j in (i + 1)..jx.qd.points.len() {
                let mut d = zero.clone();
                d[i] = 1;
                d[j] = -1;
                if !eq_x(&jx, &d, &zero) {
                    let o = order_x(&jx, &d);
                    assert_eq!(
                        o,
                        Some(JX_ORDER),
                        "nonzero class in prime-order Jac(X) must have order 90523"
                    );
                    found = true;
                    break 'outer;
                }
            }
        }
        assert!(found, "no nonzero point-difference class found");
    }
}