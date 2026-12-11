# Protocol: PDP-gate 3 first-relation cost and a substituted complete RCB system

Frozen for implementation on 2026-12-11 before any solver outcome. Tracking PR
`isogeny-labs/crypto#7796`; parent Conductor task T-174. Public toy fixtures
only. Every producer-side result is `[pcc:unverified]`; no PCC claim, complete
ECDLP solve, matched-rho claim, or asymptotic lower bound is made.

## Question and preserved prior result

PDP-gate 2 killed the **whole-union per-attempt** reading on the completed
ladders: the exhaustive relation set grows. That finite result remains intact
and is not reinterpreted as an asymptotic lower bound
(`research/pdp_charted_union_extract_20261204/RESULTS.md`). This study asks the
successor question: what is the counted cost to the **first independently
verified relation**, and does a complete Renes–Costello–Batina (RCB) projective
addition encoding reduce that cost and the generic chart's closure slack?
[pcc:unverified]

A prior tier-0 C2 addition-chain encoding was negative
(`research/summation_polynomial_alternatives_20261130/notes/slot_theta_kummer.md`).
It is not a measurement of this signed pair-lift system. The present candidate
substitutes both complete additions directly instead of materializing their
intermediate projective coordinates as solver variables.

## Arms and exact polynomial systems

Fix `m = 3` initially and use the PDP-gate 2 fixtures without modification:

- `p = 769, a = 2, b = 5, r = 751`;
- `p = 12289, a = 2, b = 28, r = 12373`;
- `V = μ_{2^t}`, ascending residues, `t = 2,3,4,5`;
- signed base points have the smaller ordinate first, then its negative;
- target order is `k1,...,k8`, where `kJ = [J]G` and `G` is the first curve
  point with nonzero ordinate. `plantG`, `plantC`, and `plantI` are correctness
  controls, not randomized outcomes or tuning inputs.

Every leaf has the old tower encoding `Y_{i,j} = x_i^{2^j}`,
`Y_{i,j}² = Y_{i,j+1}`, and `Y_{i,t-1}² = 1`. Tower variables are leaf-major.

### Old path (`old`)

The frozen PDP-gate 2 generic/collision/identity systems are copied without
changing their equations. Charts run in order `G,C,I` per target. Every F4
call, failed chart, closure-consistent empty extraction, and failed target is
charged. The generic system has free variables `u,v,y,h`, including the inverse
`h(u-x1)=1`, and terminates in the x-only `S3` equation.

### Candidate (`rcb`)

For each `i`, let `P_i=(x_i:y_i:1)`. The only free variables are
`y1,y2,y3`. Include the three curve equations

```
y_i^2 - (x_i^3 + a*x_i + b) = 0.
```

Apply general-`a` RCB Algorithm 1 twice, using the same operation order as the
tested native implementations in `src/ecc/p256_point.rs` and
`examples/jet_digit_degree.rs`:

```
(U_X:U_Y:U_Z) = RCB(P1,P2)
(T_X:T_Y:T_Z) = RCB((U_X:U_Y:U_Z),P3).
```

The intermediate coordinates are substituted polynomials, not solver
variables. For finite public target `Q=(xq:yq:1)`, add exactly the two
projective-equality equations

```
T_X - xq*T_Z = 0
T_Y - yq*T_Z = 0.
```

There is no inverse, chart selector, x-only terminal `S3`, or projective
rescaling variable. The system has three free variables. Substitution does not
preserve the low bidegree of a materialized projective addition block: the
first affine-input RCB output has degree four, and the composed target
equations have total degree at most ten (the three curve equations remain
cubic). This degree overhead is recorded explicitly. RCB completeness covers
generic, collision, doubling, inverse, and identity inputs in one call. The
zero projective vector is rejected by the independent checker.

## Canonical encodings and rational-solution acceptance

An RCB encoding is the canonical signed tuple itself: all tower values followed
by `(y1,y2,y3)`. There are no auxiliary encodings and no projective scale
fibres. This is the canonical distinct-encoding set `EncRef` required by the
PDP-gate 2 audit correction.

The native census enumerates signed base triples in the fixed base order. For
each tuple it:

1. constructs every tower/free coordinate in canonical reduced form;
2. checks `0 <= c < p` and `c^p-c = 0` for every coordinate (the explicit
   field-equation gate; unreduced inputs are rejected);
3. evaluates every input equation with counted field work;
4. for every algebraic acceptance, lifts no sign from an x-only value: the
   candidate already contains all three signed ordinates, and the checker
   independently verifies on-curve membership and `P1+P2+P3=Q` using
   `PrimeCurve` arithmetic;
5. compares the distinct accepted tuple set with the independently constructed
   exhaustive group-law reference in both directions. [pcc:unverified]

A target mismatch is a spurious rational solution. A reference tuple missing
from the algebraic acceptance set is a completeness failure. Either is a kill.
The checker also compares numeric RCB addition against `PrimeCurve` on generic,
doubling, inverse, and identity controls and checks projective-scale invariance.

For a complete consistent F4 basis, `D_quot` is read through the existing
`TowerF4Report::quotient_dimension` accessor with bound `2^20`. `D_quot` counts
algebraic-closure solutions with multiplicity; it is not called a rational
count. RCB closure slack is `D_quot - |EncRef|`. Rational soundness is settled
separately by the field-equation/signed-lift/target census above. A complete
read missing `D_quot` is not silently treated as equality.

## First-relation algorithm and cost accounting

The experiment is a relation-generation algorithm, not a full DLP pipeline.
For each arm and target:

1. Run the arm's next F4 system with the frozen bounds below.
2. If F4 refutes, charge it and advance. If it is censored, retain the censor
   and stop that cell; no decision is inferred from a timeout/resource stop.
3. If F4 is complete and consistent, run the canonical enumeration in the same
   fixed tuple order, evaluating that arm's equations until the first verified
   relation. Charge every evaluation, including a complete empty extraction.
   Production enumeration constructs only reduced `F_p` coordinates, so the
   field equations are discharged by that representation rather than by a
   repeated exponentiation; the separate correctness census explicitly evaluates
   `c^p-c` and reports its control cost. The independent group target check is
   mandatory for every accepted point. Old-chart candidates that fail the full
   signed target check are counted as `spurious_rejected` and skipped, with
   their evaluation and target-check work charged; any such RCB candidate kills
   the candidate representation instead of being silently skipped.
4. Stop after the first verified relation for that target. If no chart/tuple
   yields one, retain an exhaustive failure. [pcc:unverified]

The old path pays its charts in `G,C,I` order; RCB pays one complete system.
The witness enumerator is deliberately part of the measured algorithm, not
hidden as a free oracle. It is shared in structure but each arm pays its own
polynomial-evaluation and chart-filter costs. The separately constructed
exhaustive group-law reference is evaluator-custody validation only: it is not
an input to F4 or extraction. It is excluded from `W`, and its control cost is
reported separately rather than hidden in an algorithmic phase.

The counted unit is `pdp-gate3-work/v1`:

```
W = f4_muladds
  + extraction_fp_muls + extraction_fp_sqrs + extraction_fp_adds
  + 32 * extraction_fp_invs
  + target_check_fp_muls + target_check_fp_sqrs
  + 32 * target_check_fp_invs.
```

The inversion weight 32 is a frozen accounting convention, not a calibrated
timing. Native additions inside `PrimeCurve` target checks are reported as an
unpriced counter on both arms; all other listed work is counted. Wall time and
RSS are diagnostics only. No GAE, rho ratio, or external-speed claim follows.

Report per target and per `(p,t,arm)`:

- F4 degree, muladds, completeness/censor disposition, `D_quot`;
- candidate evaluations, accepted algebraic points, spurious/completeness
  failures, extraction counters, target-check counters, and `W`;
- **cold-first**: cumulative `W` over `k1,...,k8` until the first relation;
- **batch-amortized**: sum of each target's independent first-relation-or-
  exhaustive-failure `W`, divided by verified relations, with failures retained;
- least-squares slope of `log2(W)` against `t` over completed `t=2..5`, separately
  for cold-first and batch-amortized totals. Fewer than four completed sizes is
  inconclusive, not a fitted growth result. [pcc:unverified]

## Acceptance, admission, and kill rules

Correctness precedes every solver panel: unit tests and CLI census controls at
`t=2,3` must have zero numeric-RCB mismatches, zero missing reference tuples,
zero spurious rational acceptances, and zero target-check failures.

- **m=4 admission:** admit only if m=3 has zero correctness exceptions and RCB
  strictly improves both cold-first and batch-amortized `W` against old at the
  largest completed common size, and both fitted RCB slopes are strictly below
  the corresponding old slopes. Otherwise m=4 is not run. [pcc:unverified]
- **Representation kill:** kill RCB on any spurious rational solution, missing
  reference encoding, failed signed/target check, or complete consistent basis
  whose rational census cannot be reconciled.
- **Closure kill:** kill if RCB needs extra chart calls or full empty closure
  extractions that make its total `W` at least old at the largest common size.
- **Growth kill:** if either RCB first-relation slope is greater than or equal
  to the old path's corresponding slope, record first-relation growth matching
  the old path and do not admit m=4. A constant-factor-only improvement is not
  promoted as a growth improvement.
- **Censoring:** oversize, memory, deadline, or unavailable EKS admission is an
  infrastructure/resource outcome, never a mathematical negative.

No whole-union requirement is reimposed: extraction stops at the first valid
relation. The old whole-union kill remains a finite result for its own reading.

## Bounds, determinism, and execution route

F4 uses degree cap 32, `max_nnz = 400,000,000`,
`max_dense = 800,000,000`, no internal wall deadline, and `B_dim = 2^20`.
There are no random streams. `SEED_MANIFEST.json` fixes the empty stream set,
public deterministic inputs, target order, and replay semantics before outcomes.

Local commands are limited to builds, unit tests, and deterministic correctness
/census controls. Counted-work arm comparisons are performance comparisons and
must run through the repository EKS/isolation workflow from a committed and
pushed source/protocol revision. Unisolated local timing is not a substitute.
One EKS attempt is authorized with at most 8 vCPU, 32 GiB RAM, zero automatic
retries, an original absolute deadline recorded in the launch receipt, and a
finite ceiling of USD 25 including build, idle, failed, and interrupted work.
No launch occurs if cost headroom, source/image identity, checkpoint upload, or
L2 admission is unavailable.

Raw outcomes, manifests, source/image hashes, and reports are stored with
`AWS_PROFILE=isogeny` and `ARTIFACTS_REMOTE=s3://clyde-frog/store`. A
source-linked SVG and PDF report are required if results exist. Large raw run
trees follow the repository archive/artifact rules.

## Sources checked

- `research/pdp_charted_complete_20261204/{PROTOCOL,RESULTS}.md` and
  `research/pdp_charted_union_extract_20261204/{PROTOCOL,RESULTS}.md`;
- `research/summation_polynomial_alternatives_20261130/notes/slot_theta_kummer.md`
  (prior C2 negative, different system);
- Renes, Costello, Batina, *Complete addition formulas for prime order elliptic
  curves*, <https://eprint.iacr.org/2015/1060> (landing page; PDF returned 403),
  with formulas taken from tested `src/ecc/p256_point.rs` and
  `examples/jet_digit_degree.rs`;
- KB revision `d47bbc4827ae4884b5df841f6110b2f2`, refresh 2026-11-20 (stale):
  `source:5e20806dfde2b4721d8536e0cab5d5de` and
  `source:a153643197e14eb848daafd6ed965dd6`, supplemented by current repository
  sources. Searches covered the exact mechanism, negative form, application,
  and adjacent addition-law encodings.
