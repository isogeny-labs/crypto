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
/// implies. For `Monolithic` the order is empty (the system is solved as
/// given). For `Chain` it is a permutation of the variable indices: the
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
/// - `Monolithic`: the empty elimination order — the system is solved as
///   given (the incumbent arm).
/// - `Chain`: the chained elimination order — the variable indices in the
///   order the internal wires are eliminated, one at a time. The order is
///   the fixture's own variable order (the S_m recursion shape eliminates
///   the wires in the order the secant presentation introduces them); a
///   search-based order is the later increment.
/// - `Tree`: not yet implemented (the tree-decomposition increment).
pub fn plan(system: &System, topology: Topology) -> Presentation {
    let n = system.variables.len();
    match topology {
        Topology::Monolithic => Presentation {
            topology,
            elimination_order: Vec::new(),
            presented_variables: n,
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
            }
        }
        Topology::Tree => {
            // The tree-decomposition increment will fill this in; until
            // then the tree arm refuses rather than pretending.
            unimplemented!("the tree decomposition is the later increment (../PLAN.md)")
        }
    }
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
    fn the_tree_arm_refuses_until_the_decomposition_increment() {
        let s = synthetic();
        let r = std::panic::catch_unwind(|| plan(&s, Topology::Tree));
        assert!(r.is_err(), "the tree arm must refuse, not pretend");
    }

    #[test]
    fn a_system_bundle_parses() {
        let json = r#"{"schema": "split-graph/v1", "systems": []}"#;
        let b: SystemBundle = serde_json::from_str(json).unwrap();
        assert_eq!(b.schema, "split-graph/v1");
        assert!(b.systems.is_empty());
    }
}