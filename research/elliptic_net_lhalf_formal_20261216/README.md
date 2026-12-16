# Lean formalization bridge notes for the elliptic-net L^1/2 paper

Extension of K. Zhang, *Elliptic Curve Discrete Logarithms in \(L[1/2]\) Time*
(Hexagon `2612.02490v1`, 2026-12-15/16; upstream `ec-dlog-sqrt12-v1` and
`ec-dlog-lean-v1`).

The upstream machine-checked theorem
`ECSolve.elliptic_discrete_logarithm` proves `∃ c > 0, SearchAt c` for a
different deterministic machine (executed externally by Nanoda and con-leche;
see the upstream release).  The explicit-constant paper proves
`L_q[1/2, sqrt(12)]` by mathematical analysis and only checks supplement
modules.  This directory contains standalone Lean statements/bridges that
connect the pieces without rebuilding the 508-module upstream development.

## Files

- `lean/ExplicitSpec.lean`: standalone copy of the pure `SearchAt` /
  `OrderAndSearchAt` interface (`rate`, `halts`, bit codes, outputs) for an
  arbitrary problem input, definitionally matching the archived specification
  when instantiated with `ECSolve.CurveInput`.
- `lean/GateSupport.lean`: paper Proposition 3.2 (`Omega` telescoping identity
  and support criterion) derived from the existing generic telescoping
  theorem, with the elliptic-net construction/regularization supplied as
  stated hypotheses.
- `lean/ShellWeights.lean`: kernel-checked small instance of Lemma 6.1
  (`A=2, h=2, B=5, H_2=66`) verifying the cleared-denominator shell-weight
  identity `3 a_0 - 45 a_2 + a_66 = 3` by finite enumeration.  The general
  modular-form lemma remains unproved here.
- `lean/SphereBridge.lean`: packaging step from correctness plus eventual
  `Schedule` cost bounds to `MachineProblem.At (sqrt 12)`, using the upstream
  `RateSqrtTwelve` and `LocalTape` modules.  No machine, correctness proof or
  stage-cost proof is supplied; those remain the mathematical inputs of
  Theorem 1.2.
- `lean/ECSolveAdapter.lean`: optional adapter to the full
  `ECSolve.Specification`; not compiled by the lightweight supplement check
  because the local Mathlib cache is Lean 4.31 while the archived 508-module
  project pins Lean 4.30.0-rc2.
- `patches/upstream-4.31-compat.patch`: compatibility edits to upstream
  `Rate.lean` and `LocalTape.lean` needed only for the local 4.31 cache.
- `notes/roadmap.md`: exact relation map, gap list G1--G11, proved-vs-assumed inventory and phased roadmap.
- `check.sh`: reproducible lightweight Lean check using locally cached Lean
  4.31 + Mathlib; stages the four extension modules plus upstream
  `LocalTape`, `RateSqrtTwelve`, `ECIdentity/Rate`, `ECIdentity/Telescope`.
  It does not attempt the full 508-module build.

## Exact scope

The four extension modules check the interface/definitional bridge, the
generic gate-support implication, the finite Example 6.2 shell weights and the
conditional clock packaging.  They do not prove the elliptic-net construction
`W_v` (Lemma 3.1), the general shell-weight Lemma 6.1, the numerical
Gaussian-sum/truncation arguments, or Theorem 1.2 end-to-end.  The upstream
Lean theorem's constant remains existential and its machine is a different
algorithm.  All eight staged modules (`ECIdentity.Rate`, `Telescope`, `LocalTape`,
`RateSqrtTwelve`, `ExplicitSpec`, `GateSupport`, `SphereBridge`,
`ShellWeights`) compiled with `-DwarningAsError=true` under the local Lean
4.31.0 + cached Mathlib; audited declarations depend only on `propext`,
`Classical.choice`, `Quot.sound`. Logs are in `results/`. `ECSolveAdapter.lean`
is written but not compiled locally (requires the archived 4.30.0-rc2 /
508-module tree).

## Sources checked (KB)

The earlier session queries (`elliptic nets ECDLP`,
`elliptic divisibility sequences discrete logarithm`, `EV-NET-001`) returned
`source:8660fc1adcaaded9fa1206a072f861b8`,
`source:f0f0be76db5752b110cdd1bb0c01d477`,
`source:58e62846b4ad9dcd763f129aca383f00`.  KB refresh 2026-11-20 predates
the imported 2026-12-15/16 preprints. [pcc:unverified]
