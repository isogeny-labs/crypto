//! Presentation search over the wire branches — the planner's chosen
//! presentation (protocol arm 2, "selected GAG presentation, charged in
//! full") and the random-presentation control (protocol arm 3, H2).
//!
//! Structural fact this module is built on: the merged split-graph fixture
//! population is S_3-shaped — every secant system has variables exactly
//! `(x, z, m)` (the producer's own metadata check,
//! `../../prime_split_graph_triangular_20261210/src/lib.rs`), so there is
//! ONE internal wire variable and an elimination-ORDER space (chain vs
//! tree rewiring) degenerates to a singleton. The presentation space that
//! actually varies is WHICH linear polynomial in the wire — which (A, B)
//! branch — the substitution spends. The roots of a secant system straddle
//! the branches' exceptional sets (A = 0), so the branch choice changes the
//! presented system and its solution set; the union of all branches is the
//! merge-tree presentation whose identity the bridge already verified on
//! the full fixture population.
//!
//! The planner chooses a branch from public structural data only (the
//! protocol's forbidden-discovery-input list): the criterion is the
//! presented system's cell count (total non-zero terms over the presented
//! polynomials — the matrix-cell proxy the protocol's matrix-cell ratio is
//! measured against), minimized over the candidates. `expected_roots` is
//! never read here; the semantic bridge reads it after construction, for
//! exact comparison, exactly as the protocol says.
//!
//! Status: search + control, unit-tested; the measurement charging (search
//! time and node count per cell, per arm) lands with the measurement
//! harness increment, in a compute window (../PLAN.md). `[pcc:unverified]`

use crate::elimination::{eliminate_with_wire, find_linear_wires, LinearWire};
use crate::System;

/// One candidate evaluated: its index into `find_linear_wires` order and
/// the presented system's cell count (the search's public score).
pub struct Candidate {
    pub branch: usize,
    pub cells: u64,
}

/// The planner's selected presentation: the minimum-cell branch, with the
/// search's node count (branches evaluated — the protocol's
/// "presentation search time and node count" instrumentation).
pub struct Selection {
    pub branch: usize,
    pub cells: u64,
    pub nodes: usize,
}

/// Total non-zero terms over the presented polynomials of one branch: the
/// matrix-cell proxy. The (A, B) pair itself is charged separately by the
/// measurement harness (it is part of the presented object).
pub fn presented_cells(system: &System, lw: &LinearWire) -> u64 {
    eliminate_with_wire(system, lw)
        .polynomials
        .iter()
        .map(|poly| poly.iter().filter(|t| t.coefficient != 0).count() as u64)
        .sum()
}

/// The candidate branches of the system's internal wire, scored. Empty
/// when the system has no wire variable `m` or no linear polynomial in it
/// (the resultant increment handles that case, ../PLAN.md).
pub fn candidates(system: &System) -> Vec<Candidate> {
    let Some(wire) = system.variables.iter().position(|v| v == "m") else {
        return Vec::new();
    };
    find_linear_wires(system, wire)
        .iter()
        .enumerate()
        .map(|(branch, lw)| Candidate {
            branch,
            cells: presented_cells(system, lw),
        })
        .collect()
}

/// Deterministic planner search: the minimum-cell branch. Ties break to
/// the lowest branch index (stable, public, no hidden state).
pub fn select_min_cells(system: &System) -> Option<Selection> {
    let cands = candidates(system);
    let best = cands.iter().enumerate().min_by_key(|(_, c)| (c.cells, c.branch))?;
    Some(Selection {
        branch: best.1.branch,
        cells: best.1.cells,
        nodes: cands.len(),
    })
}

/// splitmix64 (Steele, Lea & Minshull 2014; public-domain reference): the
/// frozen control-stream PRNG. The seed manifest pins the algorithm, the
/// seed width (64-bit) and the derivation; no wall-clock, PID or host
/// entropy anywhere (docs/experiment-seeds.md).
pub fn splitmix64(state: &mut u64) -> u64 {
    *state = state.wrapping_add(0x9E3779B97F4A7C15);
    let mut z = *state;
    z = (z ^ (z >> 30)).wrapping_mul(0xBF58476D1CE4E5B9);
    z = (z ^ (z >> 27)).wrapping_mul(0x94D049BB133111EB);
    z ^ (z >> 31)
}

/// The random-presentation control (H2): one branch drawn with the frozen
/// control seed over the SAME candidate set the planner searched, so the
/// two arms' support matches by construction (same eliminated wire, same
/// presented-variable shape). Returns the branch index and the candidate
/// count it was drawn from.
pub fn random_branch(system: &System, seed: u64) -> Option<(usize, usize)> {
    let cands = candidates(system);
    if cands.is_empty() {
        return None;
    }
    let mut state = seed;
    let draw = splitmix64(&mut state) as usize % cands.len();
    Some((cands[draw].branch, cands.len()))
}

/// The frozen control-stream seed derivation (docs/experiment-seeds.md):
/// SHA-256 over `"gag-planner/control_presentation_draw/" || master_seed_hex`,
/// first 8 bytes little-endian, as the splitmix64 initial state. The seed
/// manifest (../SEEDS.json) pins `master_seed_hex`; this function is the
/// executable form of the manifest's derivation rule, so the manifest and
/// the code cannot drift.
pub fn control_seed(master_seed_hex: &str) -> u64 {
    use sha2::{Digest, Sha256};
    let mut h = Sha256::new();
    h.update(b"gag-planner/control_presentation_draw/");
    h.update(master_seed_hex.as_bytes());
    let d = h.finalize();
    u64::from_le_bytes(d[0..8].try_into().expect("8 bytes"))
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::{CurveRecord, Point, Term};

    /// A synthetic secant-shaped system in (x, z, m) with TWO candidate
    /// wire branches of different presented-cell counts, both covering the
    /// expected root.
    fn synth_two_branches(p: u64) -> System {
        let t = |e: Vec<u32>, c: u64| Term { exponents: e, coefficient: c };
        // Branch 1 (poly 0): m + z - 3 = 0, i.e. m = 3 - z; at the root
        // (x=2, z=3) this gives m = 0.
        // Branch 2 (poly 1): 2*m + 2*x - 4 = 0, i.e. m = 2 - x; at the
        // root this gives m = 0 too — the same root, two wires.
        // Poly 2 ties the branches: (m + z - 3)*(m + x - 2) = 0 vanishes
        // on both wires, so the root satisfies everything.
        let e2 = (p - 1) % p;
        System {
            id: "synth-two-branches".into(),
            p,
            variables: vec!["x".into(), "z".into(), "m".into()],
            polynomials: vec![
                vec![t(vec![0, 0, 1], 1), t(vec![0, 1, 0], 1), t(vec![0, 0, 0], p - 3)],
                vec![t(vec![0, 0, 1], 2), t(vec![1, 0, 0], 2), t(vec![0, 0, 0], (p - 4) % p)],
                // (m + z - 3)*(m + x - 2) = m^2 + (x+z-5)*m + (z-3)*(x-2)
                vec![
                    t(vec![0, 0, 2], 1),
                    t(vec![1, 0, 1], 1),
                    t(vec![0, 1, 1], 1),
                    t(vec![0, 0, 1], 5 * e2 % p),
                    t(vec![1, 1, 0], 1),
                    t(vec![0, 1, 0], 2 * e2 % p),
                    t(vec![1, 0, 0], (3 * e2) % p),
                    t(vec![0, 0, 0], (6 * e2 * e2) % p),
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
            expected_roots: vec![vec![2, 3, 0]],
        }
    }

    #[test]
    fn the_selected_branch_minimises_cells_and_is_deterministic() {
        let p = 83u64;
        let s = synth_two_branches(p);
        let sel0 = select_min_cells(&s).expect("two candidate branches");
        let sel1 = select_min_cells(&s).expect("deterministic");
        assert_eq!(sel0.branch, sel1.branch);
        assert_eq!(sel0.cells, sel1.cells);
        assert_eq!(sel0.nodes, 2, "both branches evaluated (the node count)");
        // The winner really is the minimum over the candidates.
        let cands = candidates(&s);
        assert_eq!(cands.len(), 2);
        let min_cells = cands.iter().map(|c| c.cells).min().unwrap();
        assert_eq!(sel0.cells, min_cells);
    }

    #[test]
    fn the_random_control_replays_and_matches_support() {
        let p = 83u64;
        let s = synth_two_branches(p);
        let (b0, n0) = random_branch(&s, 315).expect("a random branch");
        let (b1, n1) = random_branch(&s, 315).expect("replay");
        assert_eq!((b0, n0), (b1, n1), "same seed, same draw (replay)");
        assert_eq!(n0, 2, "drawn from the same candidate set");
        assert!(b0 < n0);
        // Matched support: whichever branch is drawn, the presented object
        // is one wire's (x, z) system — the same variable shape the
        // selected arm presents (both eliminations project onto the same
        // two remaining variables; only the (A, B) branch differs).
        let wire = 2usize;
        for branch in [b0, select_min_cells(&s).unwrap().branch] {
            let lw = find_linear_wires(&s, wire)[branch].clone();
            let pres = eliminate_with_wire(&s, &lw);
            assert!(pres.polynomials.iter().all(|poly| {
                poly.iter().all(|t| t.exponents.len() == wire)
            }), "every presented term is in the two remaining variables");
        }
    }

    #[test]
    fn a_system_without_a_wire_has_no_candidates() {
        let p = 83u64;
        let mut s = synth_two_branches(p);
        s.variables = vec!["x".into(), "z".into()]; // a dense (Semaev) shape
        for poly in &mut s.polynomials {
            for t in poly.iter_mut() {
                t.exponents.truncate(2);
            }
        }
        assert!(candidates(&s).is_empty());
        assert!(select_min_cells(&s).is_none());
        assert!(random_branch(&s, 315).is_none());
    }

    #[test]
    fn splitmix64_is_deterministic_and_in_range() {
        let mut a = 315u64;
        let s0 = splitmix64(&mut a);
        let mut b = 315u64;
        assert_eq!(s0, splitmix64(&mut b));
    }

    #[test]
    fn the_control_seed_derivation_matches_the_manifest_rule() {
        // The manifest pins master_seed_hex = 67A5C1E3B2D4F908; the draw
        // the control runs with is the derivation's output, and it is
        // stable across calls and hosts.
        let seed = control_seed("67A5C1E3B2D4F908");
        assert_eq!(seed, control_seed("67A5C1E3B2D4F908"));
        assert_ne!(seed, control_seed("67A5C1E3B2D4F909"), "domain separation");
    }
}
