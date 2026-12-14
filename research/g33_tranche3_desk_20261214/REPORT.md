# G33 Tranche-3 desk-screens — report

**Date.** 2026-12-14. **Status.** Desk-screen closures plus two toy probes.
**Plan.** `Research_Goals_20261122_Prime_Field_Ic_Tranche3.md` (twelve leads,
§3 sequencing). **Branch/PR.** `research/g33-tranche3-desk-20261213`, PR
#8155 (draft at the time of writing). **Scope.** Public/toy instances only;
Rust only; no production keys, no unbounded searches, no overall ECDLP
verdict and no rho comparison (dispatch scope rule).

## 1. Status sweep (done first)

`git grep "G33-0" origin/main -- '*.md'` at tip `2e9ad134c4` returns only the
plan file itself: none of G33-001..G33-012 had any closure, protocol, report
or experiment under `research/`, `research_notes/`, `docs/` on `origin/main`
before this session. The `codex/g33-f4-*` branches (2026-11-23) are an
unrelated ID collision (an F4 CLI task). Knowledge-base receipt:
`research-kb` revision `d47bbc48`, refreshed `2026-11-20T01:04:31Z` (stale —
pre-dates the 2026-11-22 plan, so it cannot reflect Tranche-3 status); ten
topic searches returned only generic ledger proposals and literature notes;
closest relative on disk:
`research/prime_field_moreleads_20261209/leads/LEAD-MORE-survey-propagation/PROTOCOL.md`
is `proposed_unrun` (registration only, distinct from G33-005 execution).

## 2. Desk-screen closures (§4.6 remarks in
`RESEARCH_PRIME_FIELD_BREAKTHROUGH_PROGRAM.md`; derivations in
`docs/session-logs/2026-12-14.md`, entry 05:35Z)

| item | falsifier executed | outcome |
|---|---|---|
| G33-010 banded/low-treewidth relation graphs | minimise the plan's `cost(B,w) = p·T_dec/w² + B·w²` with the honest LA term `min(B·w², B²)` | kill — banded infimum `≈ 1.89(p·T_dec)^{2/3}` vs unbanded `≈ 3(p·T_dec)^{1/2}`, worse by `0.63(p·T_dec)^{1/6}` for `p·T_dec > 16` (≈ 64× at `2^40`); figure `g33_010_banded_cost.svg` |
| G33-011 multi-curve CRT-Semaev | evaluate `β²/d` reach at `β = 1/k` vs k single-curve runs | kill — per-curve reach `δ_1/k` (shrinks exactly with `k`), amortization linear; shared-box premise fails |
| G33-007 Farey/rational-reconstruction factor bases | Jochemsz–May determinant for the multihomogeneous `(u_i, v_i)` system at m = 2, 3 | kill — generic count `δ_F < 2/(m(2m+1)d)` = 1/10 (m=2), 1/42 (m=3), under the plan's kill thresholds (1/6, 1/24); optimistic pair-structured count `0.8/d`, `16/(35d)` still under §2.1's requirement |
| G33-001 AG list decoding on `E(F_p)` | Johnson/Singleton radius vs forced-zero agreement | promotion-criterion condition met — the GS/Johnson agreement threshold `√(nk) ≈ √(2m)·p^{1/(2m)}` exceeds the `m+1` zeros a decomposition function has for every `|B| ≈ p^{1/m}`; all multiplicity weightings included |
| G33-004 singular-curve p-adic homotopy | start-system isolation / monodromy check (desk) | kill — cuspidal start is an m-dimensional continuum, discriminant `Δ(t) ∝ t²(4a³t+27b²)` ramifies at `t = 0`, all roots emerge branch-mixed; numeric `p ~ 1009` probe not run |
| G33-006 leakage-assisted Coppersmith–Semaev | derive the leaked-bit threshold and compare with HNP/BKZ (desk, exactly the plan's falsifier) | kill — `L ≥ (δ_true − 1/6)·log₂ p ≈ 210` of ~253 bits *per summand*, at which point brute force beats the lattice; scalar leaks never enter the x-box; HNP/BKZ dominates at every `L` |
| G33-008 SoS/Lasserre SDP | structural desk closure (cvxpy/SCS run not possible: Python out of scope, no Rust SDP tool in the registry) | kill — the modular constraint's real form `∏_k(S_{m+1}(x) − k·p) = 0` is a hypersurface union of dimension `m−1`; the relaxation is feasible on a positive-dimensional set at every degree and rank-1 extraction cannot isolate the planted point |

All seven are `[DERIVED-UNCERTIFIED]` (scratch-labelling rule): they are
hand derivations, not verified-tooling outputs, and no PCC ids are minted.

## 3. Toy probes (verified tooling: `src/cryptanalysis/semaev_prime_poly.rs`)

### G33-009 — flattening ranks of `S₄`/`S₅` (`src/cryptanalysis/g33_tranche3_desk.rs`)

Exact `(x₁,x₂) | (x₃,…)` flattening ranks over `F_p`, deterministic,
cross-checked against the module's evaluator at off-grid points
(`dense_matches_evaluator_off_grid`). Table (filled from the run):

<!-- G33-009_RESULTS -->

Desk-side structural note (`[DERIVED-UNCERTIFIED]`): `S₄` is the resultant
of two quadratics in `X` (`S₃(x₁,x₂,X)` × `S₃(X,x₃,x₄)`), so every term of
the Sylvester determinant is (two `(x₁,x₂)`-coefficients) × (two
`(x₃,x₄)`)-coefficients — the flattening rank is bounded by 6 on *every*
curve shape, and the same argument through the recursion bounds the `S₅`
`(x₁,x₂)|(x₃,x₄,x_Q)` rank by 6. The measured table checks this and decides
the plan's kill/promotion criterion.

### G33-003 — `U³` paired-cube probe (`src/cryptanalysis/g33_u3_uniformity.rs`)

Paired cube averages of `1_B` for window / pullback / first-kP bases against
negation-matched random controls (Gate B), frozen seed manifest in the module
(master seed, SplitMix64, domain-separated streams, `2^18` samples × 64
batches per cell, frozen decision rule |z| < 3). Densities swept at
{0.10, 0.25, 0.40} because at IC densities (`q ≈ N^{−2/3}`) the 8-fold
product fires with probability `≈ q^8` — statistically inaccessible to
direct cube sampling at toy sizes; recorded as a scope statement. Table
(filled from the run):

<!-- G33-003_RESULTS -->

## 4. Not reached this session (unstarted, with reasons)

- **G33-002** (Dixon/Bézoutian vs `f4_fp`/`f4_gf2` benchmark): solver
  benchmark needing the `f4_fp`/`f4_gf2` engines on matched draws — beyond
  this session's budget; the plan sequences it after the fast probes.
- **G33-005** (survey propagation / 1-RSB diagnostics on Semaev-SAT): needs
  the Lead-2B CNF corpus and an SP/BP implementation — beyond budget; note
  the adjacent `LEAD-MORE-survey-propagation` is `proposed_unrun`.
- **G33-012** (Lean-verified algebraic-oracle lower bound): flagship
  formalisation, sequenced last; not started.

## 5. Artifacts and honesty labels

- `RESEARCH_PRIME_FIELD_BREAKTHROUGH_PROGRAM.md` §4.6 — the seven closures
  as inline remarks (anti-gate-inflation routing; no standalone screen files).
- `src/cryptanalysis/g33_tranche3_desk.rs`, `src/cryptanalysis/g33_u3_uniformity.rs`
  — probe code with tests; deterministic (G33-009) and frozen-seed
  (G33-003) respectively.
- `g33_010_banded_cost.svg` — the G33-010 figure. **PDF blocker:** no
  PDF toolchain (pandoc/typist/LaTeX) exists on this host, so the
  research-visuals PDF could not be produced; the SVG and this report carry
  the content. Recorded as a named gap, not silently dropped.
- Every number outside the verified-tooling registry is labelled
  `[DERIVED-UNCERTIFIED]` or `[SCRATCH-UNCERTIFIED]`; the probe outputs are
  exact mod-p computations from the verified `semaev_prime_poly`
  construction, with a self-check test — labelled as self-checked, **not**
  independently verified.
