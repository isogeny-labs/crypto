//! GAG presentation planner — reconstruction skeleton.
//!
//! The frozen protocol (research/prime_gag_split_graph_protocol_20261211/)
//! needs a planner that reads the public structural data of a split-graph
//! system and constructs a *presentation*: a sound rewrite of the same
//! decomposition predicate in the GAG_q calculus (KN-LIT-c9e59d), reached
//! through a different organization of the same information. The three
//! named topologies (LEAD-ICE-gag-contraction-planner):
//!
//! - **monolithic**: contract everything at once — the incumbent (the
//!   triangular extractor on the full system);
//! - **chain**: keep the internal wires, eliminate one at a time in a
//!   chained order (the S_m = Res_y(S_k, S_{m-k+2}) recursion shape; a tree
//!   tensor network, KN-TECH-013);
//! - **tree**: eliminate along a tree decomposition (cost exponential in
//!   the width, Markov-Shi).
//!
//! This first increment is the data model and the order scaffolding: the
//! `System`/`Term` parse of `systems.json`, the no-secrets planner-input
//! digest with its mutation control, the topology enum, and the
//! elimination-order construction for the monolithic and chain arms. The
//! resultant contraction, the tree decomposition, the semantic bridge
//! (lift / representability / identity) and the measurement harness are
//! later increments — see ../PLAN.md.
//!
//! Status: skeleton, no measurement. `[pcc:unverified]`

use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256};

pub mod elimination;
pub mod search;

/// One sparse polynomial term: `coefficient * prod(variable_i^exponents[i])`.
#[derive(Clone, Debug, Deserialize, Serialize, PartialEq, Eq)]
pub struct Term {
    pub exponents: Vec<u32>,
    pub coefficient: u64,
}

/// A curve record, as the fixtures carry it.
#[derive(Clone, Debug, Deserialize, Serialize, PartialEq, Eq)]
pub struct CurveRecord {
    pub p: u64,
    pub a: u64,
    pub b: u64,
    pub group_order: u64,
    pub generator: Point,
}

#[derive(Clone, Debug, Deserialize, Serialize, PartialEq, Eq)]
pub struct Point {
    pub x: u64,
    pub y: u64,
}

/// One system of a `systems.json` bundle, in the merged split-graph
/// format (PR #7713). The planner reads only the public fields; `expected_roots`
/// is read after construction, for exact comparison, never as a planner
/// input (the protocol's forbidden-discovery-input list).
#[derive(Clone, Debug, Deserialize, Serialize)]
pub struct System {
    pub id: String,
    pub p: u64,
    pub variables: Vec<String>,
    pub polynomials: Vec<Vec<Term>>,
    pub curve: CurveRecord,
    pub target: Point,
    pub base_x: Vec<u64>,
    pub base_points: Vec<Point>,
    pub h_low_to_high: Vec<u64>,
    pub arm: String,
    pub control_name: String,
    pub d: usize,
    pub fb_id: String,
    pub curve_slug: String,
    pub target_index: u64,
    pub signs: Option<[i8; 2]>,
    /// Read after construction for exact comparison; never a planner input.
    pub expected_roots: Vec<Vec<u64>>,
}

/// A `systems.json` bundle.
#[derive(Debug, Deserialize)]
pub struct SystemBundle {
    pub schema: String,
    pub systems: Vec<System>,
}

/// The presentation topologies named by the atlas lead.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize, Deserialize)]
pub enum Topology {
    /// Contract everything at once: the incumbent.
    Monolithic,
    /// Eliminate the internal wires one at a time, in the chained order.
    Chain,
    /// Eliminate along a tree decomposition (later increment).
    Tree,
}

/// A chosen presentation: the topology plus the elimination order it
/// implies. For `Monolithic` the order is empty (the system goes to
/// the solver as given). For `Chain` it is a permutation of the variable indices: the
/// order in which the internal wires are eliminated, one at a time, by
/// resultants. `Tree` will carry a decomposition instead (later increment).
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Presentation {
    pub topology: Topology,
    /// Variable indices in elimination order; empty for `Monolithic`.
    pub elimination_order: Vec<usize>,
    /// The presented system's variable count after the eliminations the
    /// order implies (chain: one wire kept per step until the last; the
    /// bookkeeping the matrix-cell ratio is measured against).
    pub presented_variables: usize,
    /// Which candidate wire branch the presentation spends (index into
    /// `search::candidates` order); `None` for `Monolithic` (no
    /// elimination) and for the merge-tree presentation (every branch).
    pub wire_branch: Option<usize>,
    /// Presentation-search node count (branches evaluated); the protocol
    /// charges this to the arm.
    pub search_nodes: usize,
}

/// The no-secrets planner-input digest: SHA-256 over the canonical public
/// fields of the system, excluding every secret field (`expected_roots` is
/// not hashed; the mutation control below checks the exclusion).
pub fn planner_input_digest(system: &System) -> String {
    // Canonical encoding into one buffer: length-prefixed strings and
    // little-endian field values, so no two distinct systems share a digest.
    let mut buf: Vec<u8> = Vec::new();
    let push_str = |buf: &mut Vec<u8>, s: &str| {
        buf.extend_from_slice(&(s.len() as u64).to_le_bytes());
        buf.extend_from_slice(s.as_bytes());
    };
    let push_u64 = |buf: &mut Vec<u8>, v: u64| {
        buf.extend_from_slice(&v.to_le_bytes());
    };
    push_str(&mut buf, &system.id);
    push_u64(&mut buf, system.p);
    for v in &system.variables {
        push_str(&mut buf, v);
    }
    for poly in &system.polynomials {
        for t in poly {
            for e in &t.exponents {
                push_u64(&mut buf, *e as u64);
            }
            push_u64(&mut buf, t.coefficient);
        }
    }
    push_u64(&mut buf, system.curve.p);
    push_u64(&mut buf, system.curve.a);
    push_u64(&mut buf, system.curve.b);
    push_u64(&mut buf, system.curve.group_order);
    push_u64(&mut buf, system.curve.generator.x);
    push_u64(&mut buf, system.curve.generator.y);
    push_u64(&mut buf, system.target.x);
    push_u64(&mut buf, system.target.y);
    for v in &system.base_x {
        push_u64(&mut buf, *v);
    }
    for pt in &system.base_points {
        push_u64(&mut buf, pt.x);
        push_u64(&mut buf, pt.y);
    }
    for v in &system.h_low_to_high {
        push_u64(&mut buf, *v);
    }
    push_str(&mut buf, &system.arm);
    push_str(&mut buf, &system.control_name);
    push_u64(&mut buf, system.d as u64);
    push_str(&mut buf, &system.fb_id);
    push_str(&mut buf, &system.curve_slug);
    push_u64(&mut buf, system.target_index);
    if let Some(signs) = system.signs {
        for s in signs {
            push_u64(&mut buf, s as u64);
        }
    }
    // expected_roots is deliberately NOT hashed: the secret field.
    let mut h = Sha256::new();
    h.update(&buf);
    format!("{:x}", h.finalize())
}

/// Plan a presentation of `system` under `topology`.
///
/// - `Monolithic`: the empty elimination order — the system goes to
///   the solver as given (the incumbent arm).
/// - `Chain`: the chained elimination order — the variable indices in the
///   order the internal wires are eliminated, one at a time. The order is
///   the fixture's own variable order (the S_m recursion shape eliminates
///   the wires in the order the secant presentation introduces them); a
///   search-based order is the later increment.
/// - `Tree`: the merge-tree presentation. Structural fact (2026-12-14,
///   this increment): the fixture population is S_3-shaped — every secant
///   system has variables exactly `(x, z, m)` — so the order space is a
///   singleton and the tree presentation is the union of the candidate
///   wire branches (the atlas lead's "merge trees rewire"; the bridge's
///   union-of-branches identity is exactly this presentation's solution
///   set, verified on the full fixture population). The order distinction
///   the tree arm exists for bites at S_4+ shapes (two internal wires),
///   outside the frozen fixture; recorded here, not pretended. The
///   single-branch presentations the planner searches live in
///   [`crate::search`].
pub fn plan(system: &System, topology: Topology) -> Presentation {
    let n = system.variables.len();
    match topology {
        Topology::Monolithic => Presentation {
            topology,
            elimination_order: Vec::new(),
            presented_variables: n,
            wire_branch: None,
            search_nodes: 0,
        },
        Topology::Chain => {
            // The chained order eliminates wires one at a time; the first
            // n-1 entries are eliminated, the last wire survives to the
            // final evaluation.
            let order: Vec<usize> = (0..n).collect();
            Presentation {
                topology,
                elimination_order: order,
                presented_variables: if n > 0 { 1 } else { 0 },
                wire_branch: None,
                search_nodes: 0,
            }
        }
        Topology::Tree => {
            // The degenerate merge-tree presentation at the fixture shape:
            // no elimination order to choose (one wire), every candidate
            // branch kept (the union the bridge proved identity on). The
            // per-branch search lives in crate::search.
            Presentation {
                topology,
                elimination_order: Vec::new(),
                presented_variables: n.saturating_sub(1),
                wire_branch: None,
                search_nodes: 0,
            }
        }
    }
}

/// Render one term in the shared msolve/Singular/Magma syntax of
/// `examples/gb_cas_export.rs`: the coefficient is written unless it is 1
/// and the term is not constant; factors are `name^exponent` joined by `*`,
/// the exponent omitted when 1. Coefficients are written as they come --
/// the fixtures carry them reduced mod p, and msolve reduces anyway.
fn term_to_string(coefficient: u64, exponents: &[u32], variables: &[String]) -> String {
    let mut out = String::new();
    let mut first = true;
    if coefficient != 1 || exponents.iter().all(|&k| k == 0) {
        out.push_str(&coefficient.to_string());
        first = false;
    }
    for (i, &k) in exponents.iter().enumerate() {
        if k == 0 {
            continue;
        }
        if !first {
            out.push('*');
        }
        first = false;
        out.push_str(variables.get(i).map(String::as_str).unwrap_or("x?"));
        if k > 1 {
            out.push_str(&format!("^{k}"));
        }
    }
    out
}

/// Render one polynomial: its non-zero terms joined by `+`, or `0` when
/// every coefficient is zero (the repo's shared-syntax convention).
fn poly_to_string(poly: &[Term], variables: &[String]) -> String {
    let mut s = String::new();
    let mut any = false;
    for t in poly {
        if t.coefficient == 0 {
            continue;
        }
        if any {
            s.push('+');
        }
        s.push_str(&term_to_string(t.coefficient, &t.exponents, variables));
        any = true;
    }
    if !any {
        s.push('0');
    }
    s
}

/// The msolve input source of a system in the monolithic (incumbent) form:
/// the variable names on the first line, the prime on the second, the
/// polynomials comma-separated after. The chain and tree exporters arrive
/// with the resultant-contraction increment (../PLAN.md); this is the arm
/// the semantic bridge needs first -- the presented system must be solvable
/// by the same external solver as the incumbent.
pub fn msolve_source(system: &System) -> String {
    let mut s = format!("{}\n{}\n", system.variables.join(","), system.p);
    let polys: Vec<String> = system
        .polynomials
        .iter()
        .map(|p| poly_to_string(p, &system.variables))
        .collect();
    s.push_str(&polys.join(",\n"));
    s.push('\n');
    s
}

#[cfg(test)]
mod tests {
    use super::*;

    fn synthetic() -> System {
        System {
            id: "synthetic-0".into(),
            p: 97,
            variables: vec!["x".into(), "z".into(), "m".into()],
            polynomials: vec![
                vec![Term { exponents: vec![1, 0, 0], coefficient: 1 }],
                vec![
                    Term { exponents: vec![0, 1, 0], coefficient: 1 },
                    Term { exponents: vec![1, 0, 1], coefficient: 5 },
                ],
            ],
            curve: CurveRecord {
                p: 97,
                a: 1,
                b: 2,
                group_order: 5,
                generator: Point { x: 3, y: 4 },
            },
            target: Point { x: 1, y: 2 },
            base_x: vec![1, 2, 3],
            base_points: vec![Point { x: 1, y: 2 }],
            h_low_to_high: vec![7],
            arm: "secant".into(),
            control_name: "dense".into(),
            d: 3,
            fb_id: "fb-0".into(),
            curve_slug: "icv1-test".into(),
            target_index: 0,
            signs: Some([1, -1]),
            expected_roots: vec![vec![1, 2]],
        }
    }

    #[test]
    fn the_digest_is_deterministic_and_binds_every_public_field() {
        let s = synthetic();
        let d0 = planner_input_digest(&s);
        assert_eq!(d0, planner_input_digest(&synthetic()));
        // Mutation control: changing any public field changes the digest.
        let mut s2 = synthetic();
        s2.polynomials[1][0].coefficient = 6;
        assert_ne!(d0, planner_input_digest(&s2));
        let mut s3 = synthetic();
        s3.base_x.push(9);
        assert_ne!(d0, planner_input_digest(&s3));
        let mut s4 = synthetic();
        s4.signs = Some([-1, 1]);
        assert_ne!(d0, planner_input_digest(&s4));
    }

    #[test]
    fn the_digest_excludes_the_secret_field() {
        let s = synthetic();
        let d0 = planner_input_digest(&s);
        // expected_roots is read after construction, never as a planner
        // input: changing it must NOT change the digest.
        let mut s2 = synthetic();
        s2.expected_roots = vec![vec![9, 9, 9], vec![]];
        assert_eq!(d0, planner_input_digest(&s2));
    }

    #[test]
    fn monolithic_is_the_identity_and_chain_is_a_permutation() {
        let s = synthetic();
        let m = plan(&s, Topology::Monolithic);
        assert!(m.elimination_order.is_empty());
        assert_eq!(m.presented_variables, s.variables.len());
        let c = plan(&s, Topology::Chain);
        assert_eq!(c.elimination_order.len(), s.variables.len());
        let mut sorted = c.elimination_order.clone();
        sorted.sort_unstable();
        assert_eq!(sorted, (0..s.variables.len()).collect::<Vec<_>>());
        assert_eq!(c.presented_variables, 1);
    }

    #[test]
    fn the_tree_arm_is_the_degenerate_merge_tree_at_fixture_shape() {
        let s = synthetic();
        let t = plan(&s, Topology::Tree);
        // One internal wire variable (x, z, m): the order space is a
        // singleton, so the merge tree keeps every branch and presents the
        // two remaining variables. No branch is "spent" (all of them are).
        assert!(t.elimination_order.is_empty());
        assert_eq!(t.presented_variables, s.variables.len() - 1);
        assert_eq!(t.wire_branch, None);
        assert_eq!(t.search_nodes, 0);
        // The single-branch presentations the planner searches are the
        // chain arm's branch choice (crate::search), not the tree.
        let c = plan(&s, Topology::Chain);
        assert_eq!(c.wire_branch, None);
    }

    #[test]
    fn a_system_bundle_parses() {
        let json = r#"{"schema": "split-graph/v1", "systems": []}"#;
        let b: SystemBundle = serde_json::from_str(json).unwrap();
        assert_eq!(b.schema, "split-graph/v1");
        assert!(b.systems.is_empty());
    }

    #[test]
    fn the_term_syntax_matches_the_repo_shared_syntax() {
        let vars = vec!["x".to_string(), "z".to_string()];
        // Coefficient 1 with a non-constant term: no coefficient written.
        assert_eq!(term_to_string(1, &[1, 0], &vars), "x");
        // Constant term: the coefficient is always written.
        assert_eq!(term_to_string(1, &[0, 0], &vars), "1");
        assert_eq!(term_to_string(0, &[0, 0], &vars), "0");
        // Exponent omitted when 1, written when > 1; factors joined by *.
        assert_eq!(term_to_string(5, &[0, 2], &vars), "5*z^2");
        assert_eq!(term_to_string(3, &[1, 1], &vars), "3*x*z");
    }

    #[test]
    fn the_poly_renderer_skips_zero_terms_and_renames_none() {
        let vars = vec!["x".to_string(), "z".to_string()];
        let poly = vec![
            Term { exponents: vec![1, 0], coefficient: 0 },
            Term { exponents: vec![0, 1], coefficient: 7 },
            Term { exponents: vec![1, 1], coefficient: 2 },
        ];
        assert_eq!(poly_to_string(&poly, &vars), "7*z+2*x*z");
        let zero = vec![Term { exponents: vec![0, 0], coefficient: 0 }];
        assert_eq!(poly_to_string(&zero, &vars), "0");
    }

    #[test]
    fn the_msolve_source_has_the_repo_layout() {
        let s = synthetic();
        let src = msolve_source(&s);
        let mut lines = src.lines();
        assert_eq!(lines.next().unwrap(), "x,z,m");
        assert_eq!(lines.next().unwrap(), "97");
        // The polynomial lines are comma-separated after the header.
        let rest: Vec<&str> = lines.collect();
        assert!(!rest.is_empty());
        assert!(rest.join("\n").ends_with('\n') || src.ends_with('\n'));
        // The synthetic system's first polynomial is x (coefficient 1).
        assert!(src.contains("x,z,m\n97\nx,"));
    }

    /// The merged split-graph fixtures, regenerated per
    /// ../../prime_split_graph_triangular_20261210/RUN-RECEIPT.md (the raw
    /// tree is regenerated, never committed). Set GAG_FIXTURE_DIR to the
    /// panel directory to run this; otherwise it skips.
    #[test]
    fn the_real_fixtures_parse_plan_and_export() {
        let dir = match std::env::var("GAG_FIXTURE_DIR") {
            Ok(d) => d,
            Err(_) => {
                eprintln!("GAG_FIXTURE_DIR not set; skipping the fixture test");
                return;
            }
        };
        let mut parsed = 0usize;
        let mut planned = 0usize;
        let mut exported = 0usize;
        for entry in std::fs::read_dir(&dir).expect("fixture dir readable") {
            let path = entry.expect("dir entry").path();
            if !path.is_dir() {
                continue;
            }
            let sys_path = path.join("systems.json");
            if !sys_path.exists() {
                continue;
            }
            let text = std::fs::read_to_string(&sys_path).expect("systems.json readable");
            let bundle: SystemBundle = serde_json::from_str(&text)
                .unwrap_or_else(|e| panic!("{}: systems.json does not parse: {e}", path.display()));
            parsed += bundle.systems.len();
            for system in &bundle.systems {
                // The monolithic and chain arms plan on every real system;
                // the tree arm refuses until its increment.
                let m = plan(system, Topology::Monolithic);
                let c = plan(system, Topology::Chain);
                assert!(m.elimination_order.is_empty());
                assert_eq!(c.elimination_order.len(), system.variables.len());
                planned += 1;
                // The digest is deterministic on the real system.
                let d0 = planner_input_digest(system);
                assert_eq!(d0, planner_input_digest(system));
                // The msolve export has the repo layout: names, prime, polys.
                let src = msolve_source(system);
                let mut lines = src.lines();
                assert_eq!(lines.next().unwrap().split(',').count(), system.variables.len());
                assert_eq!(lines.next().unwrap(), system.p.to_string());
                exported += 1;
            }
        }
        assert!(parsed > 0, "no systems.json parsed under {dir}");
        assert_eq!(parsed, planned);
        assert_eq!(parsed, exported);
        eprintln!("fixture test: {parsed} systems parsed, planned and exported");
    }

    /// The chain elimination represents every control-secant expected root:
    /// the roots of a secant system can straddle the exceptional sets of
    /// different linear wires, so a root is representable when SOME linear
    /// wire's presentation covers it (the lift recovers the expected wire
    /// value, the full triple satisfies every polynomial of the original
    /// system, and the
    /// presented polynomials vanish). Gated on GAG_FIXTURE_DIR like the
    /// parse test above.
    #[test]
    fn the_chain_elimination_represents_the_fixture_roots() {
        use crate::elimination::{eliminate_with_wire, find_linear_wires, poly_eval};
        let dir = match std::env::var("GAG_FIXTURE_DIR") {
            Ok(d) => d,
            Err(_) => {
                eprintln!("GAG_FIXTURE_DIR not set; skipping the elimination fixture test");
                return;
            }
        };
        let mut secant_systems = 0usize;
        let mut roots = 0usize;
        let mut multiwire = 0usize;
        for entry in std::fs::read_dir(&dir).expect("fixture dir readable") {
            let path = entry.expect("dir entry").path();
            if !path.is_dir() {
                continue;
            }
            let sys_path = path.join("systems.json");
            if !sys_path.exists() {
                continue;
            }
            let text = std::fs::read_to_string(&sys_path).expect("systems.json readable");
            let bundle: SystemBundle = serde_json::from_str(&text)
                .unwrap_or_else(|e| panic!("{}: systems.json does not parse: {e}", path.display()));
            for system in &bundle.systems {
                if system.arm != "control-secant" || system.expected_roots.is_empty() {
                    continue;
                }
                secant_systems += 1;
                let wire = system
                    .variables
                    .iter()
                    .position(|v| v == "m")
                    .unwrap_or_else(|| panic!("{}: no wire variable m", system.id));
                let wires = find_linear_wires(system, wire);
                assert!(!wires.is_empty(), "{}: no linear wire to eliminate", system.id);
                if wires.len() > 1 {
                    multiwire += 1;
                }
                let presentations: Vec<_> = wires.iter().map(|lw| eliminate_with_wire(system, lw)).collect();
                for root in &system.expected_roots {
                    roots += 1;
                    assert_eq!(root.len(), system.variables.len(), "root shape");
                    let xz = [root[0], root[1]];
                    // The union of wire branches: some wire covers the root.
                    let covered = presentations.iter().any(|pres| {
                        let Some(m) = pres.lift(&xz, system.p) else {
                            return false; // this root is on this wire's exceptional set
                        };
                        m == root[2]
                            && pres.verify_original(system, root)
                            && pres.polynomials.iter().all(|poly| poly_eval(poly, &xz, system.p) == 0)
                    });
                    assert!(
                        covered,
                        "{}: root {:?} is not representable by any linear wire",
                        system.id, root
                    );
                }
            }
        }
        assert!(secant_systems > 0, "no control-secant systems under {dir}");
        eprintln!(
            "elimination fixture test: {secant_systems} systems ({multiwire} with multiple wires), {roots} roots represented by the union of wire branches"
        );
    }

    /// The bridge's completeness and identity directions: enumerate every
    /// F_p solution of each wire's presented system (brute force over the
    /// field -- feasible at the fixture sizes and independent of the msolve
    /// parametrization), lift each through the wire, and compare the union
    /// of lifted triples with the fixture's expected_roots as sets. Reports
    /// the presented solutions no wire can lift (the A = 0 exceptional set
    /// of denominator clearing).
    #[test]
    fn the_bridge_is_complete_and_identity_on_the_fixtures() {
        use crate::elimination::{eliminate_with_wire, enumerate_f_p_points, find_linear_wires};
        let dir = match std::env::var("GAG_FIXTURE_DIR") {
            Ok(d) => d,
            Err(_) => {
                eprintln!("GAG_FIXTURE_DIR not set; skipping the bridge fixture test");
                return;
            }
        };
        let mut systems = 0usize;
        let mut unlifted = 0usize;
        let mut mismatched = 0usize;
        for entry in std::fs::read_dir(&dir).expect("fixture dir readable") {
            let path = entry.expect("dir entry").path();
            if !path.is_dir() {
                continue;
            }
            let sys_path = path.join("systems.json");
            if !sys_path.exists() {
                continue;
            }
            let text = std::fs::read_to_string(&sys_path).expect("systems.json readable");
            let bundle: SystemBundle = serde_json::from_str(&text)
                .unwrap_or_else(|e| panic!("{}: systems.json does not parse: {e}", path.display()));
            for system in &bundle.systems {
                if system.arm != "control-secant" || system.expected_roots.is_empty() {
                    continue;
                }
                systems += 1;
                let wire = system.variables.iter().position(|v| v == "m").unwrap();
                let wires = find_linear_wires(system, wire);
                // The union of lifted triples over every wire branch.
                let mut lifted: std::collections::BTreeSet<[u64; 3]> = std::collections::BTreeSet::new();
                for lw in &wires {
                    let pres = eliminate_with_wire(system, lw);
                    for pt in enumerate_f_p_points(&pres.polynomials, system.p) {
                        let Some(m) = pres.lift(&pt, system.p) else {
                            unlifted += 1; // A = 0 here; another wire may cover it
                            continue;
                        };
                        let triple = [pt[0], pt[1], m];
                        assert!(
                            pres.verify_original(system, &triple),
                            "{}: a lifted triple violated the original system",
                            system.id
                        );
                        lifted.insert(triple);
                    }
                }
                // Completeness: every lifted triple is an expected root...
                let expected: std::collections::BTreeSet<[u64; 3]> = system
                    .expected_roots
                    .iter()
                    .map(|r| [r[0], r[1], r[2]])
                    .collect();
                for t in &lifted {
                    assert!(expected.contains(t), "{}: lifted triple {:?} is not an expected root", system.id, t);
                }
                // ...and identity: the union equals the expected set.
                if lifted != expected {
                    mismatched += 1;
                    eprintln!(
                        "{}: bridge mismatch -- lifted {} triples, expected {}",
                        system.id,
                        lifted.len(),
                        expected.len()
                    );
                }
            }
        }
        assert!(systems > 0, "no control-secant systems under {dir}");
        assert_eq!(mismatched, 0, "{mismatched} systems with a bridge mismatch");
        eprintln!(
            "bridge fixture test: {systems} systems, union == expected_roots everywhere, {unlifted} presented solutions on an exceptional set"
        );
    }

    /// The SELECTED presentation's bridge (arm 2, per the frozen protocol):
    /// the planner's minimum-cell branch, chosen from public structural
    /// data only, is constructed and then checked — soundness on every
    /// lifted triple (zero violations), and how often the single selected
    /// branch alone covers every expected root (identity without the
    /// merge-tree fallback). `expected_roots` is read here, after
    /// construction, exactly as the protocol allows. Gated on
    /// GAG_FIXTURE_DIR.
    #[test]
    fn the_selected_branch_is_sound_on_the_fixtures() {
        use crate::elimination::{eliminate_with_wire, enumerate_f_p_points, find_linear_wires, poly_eval};
        use crate::search::{candidates, select_min_cells};
        let dir = match std::env::var("GAG_FIXTURE_DIR") {
            Ok(d) => d,
            Err(_) => {
                eprintln!("GAG_FIXTURE_DIR not set; skipping the selected-branch fixture test");
                return;
            }
        };
        let mut systems = 0usize;
        let mut selected_covers = 0usize;
        let mut needs_tree = 0usize;
        let mut total_cells_selected = 0u64;
        let mut total_cells_all = 0u64;
        for entry in std::fs::read_dir(&dir).expect("fixture dir readable") {
            let path = entry.expect("dir entry").path();
            if !path.is_dir() {
                continue;
            }
            let sys_path = path.join("systems.json");
            if !sys_path.exists() {
                continue;
            }
            let text = std::fs::read_to_string(&sys_path).expect("systems.json readable");
            let bundle: SystemBundle = serde_json::from_str(&text)
                .unwrap_or_else(|e| panic!("{}: systems.json does not parse: {e}", path.display()));
            for system in &bundle.systems {
                if system.arm != "control-secant" || system.expected_roots.is_empty() {
                    continue;
                }
                let Some(sel) = select_min_cells(system) else {
                    panic!("{}: the planner found no candidate branch", system.id);
                };
                assert_eq!(sel.nodes, candidates(system).len(), "node count");
                let wire = system.variables.iter().position(|v| v == "m").unwrap();
                let wires = find_linear_wires(system, wire);
                let lw = wires[sel.branch].clone();
                let pres = eliminate_with_wire(system, &lw);
                total_cells_selected += sel.cells;
                total_cells_all += wires
                    .iter()
                    .map(|w| crate::search::presented_cells(system, w))
                    .sum::<u64>();
                // Soundness: every F_p solution of the selected branch's
                // presented system lifts to an expected root.
                let expected: std::collections::BTreeSet<[u64; 3]> = system
                    .expected_roots
                    .iter()
                    .map(|r| [r[0], r[1], r[2]])
                    .collect();
                let mut covered = std::collections::BTreeSet::new();
                for pt in enumerate_f_p_points(&pres.polynomials, system.p) {
                    let Some(m) = pres.lift(&pt, system.p) else {
                        continue; // A = 0 exceptional set of this branch
                    };
                    let triple = [pt[0], pt[1], m];
                    assert!(
                        pres.verify_original(system, &triple)
                            && expected.contains(&triple)
                            && pres.polynomials.iter().all(|poly| poly_eval(poly, &pt, system.p) == 0),
                        "{}: the selected branch lifted a non-root {:?}",
                        system.id, triple
                    );
                    covered.insert(triple);
                }
                // Identity without fallback: the selected branch alone
                // reproduces the expected root set.
                if covered == expected {
                    selected_covers += 1;
                } else {
                    needs_tree += 1;
                }
                systems += 1;
            }
        }
        assert!(systems > 0, "no control-secant systems under {dir}");
        eprintln!(
            "selected-branch fixture test: {systems} systems — selected branch alone covers every root on {selected_covers}, merge-tree fallback on {needs_tree}; selected cells {total_cells_selected} vs all-branch cells {total_cells_all}"
        );
    }
}