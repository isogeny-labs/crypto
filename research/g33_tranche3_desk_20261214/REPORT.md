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

Exact `(x₁,x₂) | (x₃,…,x_Q)` flattening ranks over `F_p` (the groupings of
the plan's falsifier; for `S₅` the right block is `(x₃,x₄,x_Q)`), run
2026-12-14 on this session's standalone build of the byte-identical
construction — `[SCRATCH-UNCERTIFIED]`, self-checked by
`dense_matches_evaluator_off_grid`; the in-workspace tests on PR #8155 are
the certification path (the shared build slice was memory-saturated by
sibling sessions all session).

| p | shape | S₄ rank (full 25) | S₄ monomials | S₅ rank (full 81×729) | S₅ monomials |
|---|---|---:|---:|---:|---:|
| 10007 | a=0 (secp256k1 shape) | **6** | 191 | **15** | 18,882 |
| 10007 | a=−3 | 6 | 439 | 15 | 54,777 |
| 10007 | generic (a,b) | 6 | 439 | 15 | 54,777 |
| 65537 | a=0 | 6 | 191 | 15 | 18,882 |
| 65537 | a=−3 | 6 | 439 | 15 | 54,777 |
| 65537 | generic | 6 | 439 | 15 | 54,777 |

- The a=0 monomial counts (191 vs 439; 18,882 vs 54,777) reproduce G31-004's
  recorded S₄ drop exactly — a cross-validation of the construction.
- Neither plan criterion fires. No kill: the flattening is far below the
  degree-box dimension. No promotion: the rank is identical on `a = 0`,
  `a = −3` and generic — the compression is not an `a = 0` exploit.
- Structural reading (`[DERIVED-UNCERTIFIED]`, confirmed by the measured
  values): `S_n` is the repo recursion's resultant
  `Res_X(S₃(x₁,x₂,X), S_{n−1}(X, x₃, …, x_Q))`; the Sylvester determinant of
  the quadratic and the degree-`2^{n−2}` factor has `2^{n−2}` f-rows, so
  every term is a degree-`2^{n−2}` product of the three
  `S₃(x₁,x₂,·)` coefficients — the flattening rank is at most
  `C(2^{n−2}+2, 2)` = 6 (`S₄`) and 15 (`S₅`), and both bounds are attained
  generically. The compression fades toward 2× as `n` grows
  (`(d+2)/(2(d+1)) → 1/2`), so this is a constant-factor, curve-independent
  split-variable evaluation identity, not an exponent lever and not
  `secp256k1`-family-specific.

### G33-003 — `U³` paired-cube probe (`src/cryptanalysis/g33_u3_uniformity.rs`)

Paired cube averages of `1_B` for the plan's bases against negation-matched
random controls (Gate B); frozen seed manifest in the module (master seed
`0x337C3A9E11D4B7F2`, SplitMix64, domain-separated streams, `2^18` samples ×
64 batches per cell, frozen decision rule |z| < 3 with Holm–Bonferroni over
cells). Curves found by the deterministic scan: p = 12289 (a=13, b=1,
N=12487), p = 65537 (a=17, b=1, N=65599) — both prime order. Densities swept
at {0.10, 0.25, 0.40} because at IC densities (`q ≈ N^{−2/3}`) the 8-fold
product fires with probability `≈ q^8` — statistically inaccessible to
direct cube sampling at toy sizes; recorded as a scope statement, not a
verdict. Standalone run `[SCRATCH-UNCERTIFIED]` (same note as G33-009);
24 cells:

| curve | base | density | \|B\| | arm A | ctrl A | z |
|---|------|--------:|----:|------:|-------:|---:|
| 12289 | window | 0.10 | 1250 | 0.0 | 0.0 | +0.00 |
| 12289 | window | 0.25 | 3122 | 1.907e-5 | 1.526e-5 | +0.33 |
| 12289 | window | 0.40 | 4996 | 7.019e-4 | 5.951e-4 | +1.72 |
| 12289 | pullback x² | 0.10 | 1250 | 0.0 | 0.0 | +0.00 |
| 12289 | pullback x² | 0.25 | 3122 | 1.907e-5 | 1.144e-5 | +0.81 |
| 12289 | pullback x² | 0.40 | 4996 | 6.447e-4 | 6.599e-4 | −0.21 |
| 12289 | pullback x²+c | 0.10 | 1250 | 0.0 | 0.0 | +0.00 |
| 12289 | pullback x²+c | 0.25 | 3122 | 0.0 | 2.670e-5 | −2.78 |
| 12289 | pullback x²+c | 0.40 | 4996 | 6.981e-4 | 6.371e-4 | +0.71 |
| 12289 | first-kP | 0.10 | 1249 | 5.074e-4 | 0.0 | **+9.18** |
| 12289 | first-kP | 0.25 | 3122 | 2.042e-2 | 1.526e-5 | **+78.92** |
| 12289 | first-kP | 0.40 | 4995 | 1.872e-1 | 6.294e-4 | **+230.88** |
| 65537 | window | 0.10 | 6560 | 0.0 | 0.0 | +0.00 |
| 65537 | window | 0.25 | 16400 | 1.144e-5 | 1.907e-5 | −0.70 |
| 65537 | window | 0.40 | 26240 | 5.989e-4 | 5.798e-4 | +0.29 |
| 65537 | pullback x² | 0.10 | 6560 | 0.0 | 0.0 | +0.00 |
| 65537 | pullback x² | 0.25 | 16400 | 1.144e-5 | 1.526e-5 | −0.38 |
| 65537 | pullback x² | 0.40 | 26240 | 5.531e-4 | 6.332e-4 | −1.18 |
| 65537 | pullback x²+c | 0.10 | 6560 | 0.0 | 0.0 | +0.00 |
| 65537 | pullback x²+c | 0.25 | 16400 | 1.144e-5 | 1.144e-5 | +0.00 |
| 65537 | pullback x²+c | 0.40 | 26240 | 6.371e-4 | 7.057e-4 | −1.00 |
| 65537 | first-kP | 0.10 | 6560 | 5.341e-4 | 0.0 | **+11.59** |
| 65537 | first-kP | 0.25 | 16400 | 2.104e-2 | 1.907e-5 | **+81.42** |
| 65537 | first-kP | 0.40 | 26240 | 1.876e-1 | 6.599e-4 | **+287.29** |

Reading:
- The plan's named bases — x-window and the `x²`, `x²+c` pullbacks — match
  the negation-matched controls in **every** cell: max |z| = 2.78 (one cell,
  arm *below* control), under the Holm-adjusted threshold ≈ 3.11 for the
  most significant of 24 cells. The plan's barrier condition ("`U³(1_B)`
  matches negation-closed random controls within sampling noise") is met for
  these bases on both curves at all three densities.
- The `first-kP` base (`{x(kP) : 1 ≤ k ≤ B}` — the plan title's base, added
  as an arm) is massively structured: arm A up to 300× control, z up to
  +287. This is the expected additive-progression closure (`h`'s between two
  in-base cube vertices are forced into the signed orbit `±aP`), and it
  doubles as the sensitivity control: the statistic detects structure when
  it exists, so the null readings above are meaningful. The `x(kP)` base's
  higher-order non-randomness is consistent with the corpus's recorded
  coverage collapse for `x(kP)` bases (lever-2 exact-count study, 2026-11-01)
  and is not a new lever.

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
