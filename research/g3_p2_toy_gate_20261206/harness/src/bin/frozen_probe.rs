//! Probe: does the Smith reference machinery run on the frozen round-2
//! instance (research/g3_p2_toy_gate_round2_20261209/native/src/instance.rs:
//! C_F = [33, 20, 21, 5, 29, 38, 16, 1] over F_47, the monic irreducible
//! septic whose theta-route model builder reproduces counts
//! [41, 2267, 103469] and #Jac(X) = 90523)?
//!
//! For each seed: SmithIso::new(&C_F, 47, seed) -> report Ok/Err, the domain
//! order #J_H, and (when Ok) whether the T6 chain (planted + solve_public)
//! recovers the planted scalar. This tells us whether the gate runner's first
//! control (Smith reference) can run on the frozen instance, and whether
//! find_trigonal's first-valid-map pick lands on a Smith-positive kernel.
use crypto_lib::cryptanalysis::quartic_ladder::{QArm, QIcParams};
use crypto_lib::cryptanalysis::smith_isogeny::SmithIso;
use crypto_lib::cryptanalysis::smith_prop24::SplitMix64;

const P: u64 = 47;
const C_F: [u64; 8] = [33, 20, 21, 5, 29, 38, 16, 1];
const SEED: u64 = 20261209;

fn t6_params(p: u64) -> QIcParams {
    QIcParams {
        arm: QArm::Full,
        nb: (3.0 * (p as f64).sqrt()).ceil() as usize,
        seed: SEED ^ 0x6,
        max_lines: 1 << 22,
        verify_relations: true,
    }
}

fn main() {
    for seed in 0..16u64 {
        let s = SEED ^ (seed << 8);
        match SmithIso::new(&C_F, P, s) {
            Ok(si) => {
                let t6 = match si.planted(64, SEED) {
                    Ok(pl) => match si.solve_public(&pl.g_h, &pl.t_h, SEED ^ 0x6, t6_params(P)) {
                        Ok(res) => format!(
                            "T6 {} (planted k={})",
                            if res.scalar == Some(pl.t) { "RECOVERED" } else { "MISMATCH" },
                            pl.t
                        ),
                        Err(e) => format!("T6 solve error: {e}"),
                    },
                    Err(e) => format!("planted error: {e}"),
                };
                println!("seed {seed}: OK  order_JH = {}  {t6}", si.order);
            }
            Err(e) => println!("seed {seed}: ERR {e}"),
        }
    }
    let _ = SplitMix64(0);
}
