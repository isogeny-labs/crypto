# Target-dependent implicit labelled base: frozen toy protocol v1

Status: v5 frozen before accepted seeded outcomes; public synthetic toy only.
This supersedes earlier custody without changing any scientific input, seed,
budget, counter, or verdict. V5 contains only prose-lint corrections and
versioned custody text after v4's SVG provenance correction. All observations
and producer checks are `[pcc:unverified]`. No PCC claim, general ECDLP
conclusion, random-target descent theorem, wall-clock comparison, or speedup is
within this protocol's claim boundary.

## 1. Question and exact public instance

The question is whether one explicit target-dependent implicit factor-base
interface can be implemented with public-coordinate-only membership and source
recovery, and what its complete failure-charged toy cost is. The control is the
published Amadori--Pintore--Sala (APS) labelled one-relation construction, not a
static-base relabel or a relation bank reused across targets.

The registered fixture is `icv1-fp7-tm5-7bc8be1d` (EC1 alias
`EC1P7Cfphf080843839af`):

```text
p = 101
E: y^2 = x^3 + 3*x + 17
#E(F_p) = r = 107 (prime), cofactor 1
G = (0,44)
```

The group structure/order has catalogue status `proved` from exhaustive point
count. `[pcc:unverified]` The native tests independently enumerate the curve and check the generator
and prime-order semantics. The evaluator enumerates every target `Q=[d]G` for
`d=1,...,106`. The scalar `d` exists only in the evaluator loop and its final
known-answer comparison. Solver APIs receive only `E,G,Q` as public coordinates;
no solver struct or function receives `d` or a target-generation seed.

## 2. Candidate: target-dependent implicit membership

Four public anchors `A_i=[a_i]G` are derived once from the frozen anchor stream.
For public `Q`, define the x-unique implicit labelled base by

```text
B_Q = { R in E(F_101) \ {O} :
        exists i in {0,1,2,3}, S3(x(R),x(Q),x(A_i)) = 0 }.
```

Here `S3` is the ordinary short-Weierstrass Semaev summation polynomial. As a
quadratic in the third abscissa, with curve coefficients `(a,b)`,

```text
A2 = (x-z)^2
B1 = -2*((x+z)*(x*z+a)+2*b)
C0 = (x*z-a)^2-4*b*(x+z)
S3(x,z,U) = A2*U^2+B1*U+C0.
```

For nondegenerate inputs its roots are the abscissae of `Q+A_i` and `Q-A_i`.
Thus, including the explicitly handled degenerate branches, a member has a
source `R=[epsilon]Q+[delta]A_i`, `epsilon,delta in {-1,+1}`. Extraction evaluates
the specialised quadratic (including linear degeneracy), lifts the ordinate,
canonicalises global negation, and recovers `(i,epsilon,delta)` using only
public point arithmetic. Duplicate abscissae are retained once with the first
source in anchor order and counted as ambiguous sources. Every extracted source
is checked by exact public group arithmetic. The base digest hashes only the
ordered public `(x,y)` coordinates, never labels, so distinct digests certify a
changed point set rather than a static-base relabel.

`membership(E,G,Q,R)` accepts only public coordinates. It checks that `R` is on
the curve, evaluates the target-dependent predicate for each anchor, and, on a
hit, invokes the same public source-recovery routine. It has no access to `d`.
The test battery compares predicate membership against direct signed-label
enumeration, finds a negative member, and checks that two targets induce
different predicates/base digests. These are finite fixture checks, not a
general theorem.

The candidate constructs a fresh base for every target. No point, relation, or
recovered scalar is carried between targets.

## 3. APS one-relation control

For each target, three independent labelled lists of four x-unique points are
constructed from the target's frozen APS stream. Each source is
`R=[a]G+[b]Q`, rejecting `(a,b)=(0,0)`, identity, and duplicate abscissae.
Global negation is canonicalised by negating both labels. Sources remain in
insertion order within their three lists; a separate global abscissa set, never
an abscissa-sorted map, enforces uniqueness. At most 256 draws per list are
allowed; exhaustion is a retained setup failure.

For both arms, a relation query is an ordered-by-index triple (one from each
list for APS; `i<j<k` for the candidate). The solver evaluates `S3` on the three
abscissae. On zero it checks the four global-negation-unique sign patterns
`(+,+,+),(+,+,-),(+,-,+),(+,-,-)` with exact group arithmetic. A zero relation
gives `A*G+B*Q=O`; `B=0` is retained as unusable. Otherwise recovery computes
`k=-A/B mod 107`, and a separately charged `[k]G=Q` check must pass. The
candidate has at most 70 triple queries per target and APS at most 64. Reaching
the cap without a usable relation is a failed target, not a negative proof
outside the enumerated bounded search.

## 4. Same-target rho control

A seeded Pollard rho control runs independently on every public target. It uses
four public jumps, Floyd's tortoise/hare schedule, canonical negation-map
representatives, at most 512 iterations per attempt, and at most four frozen
attempts. Jump/start labels are public and generated from the attempt's frozen
stream. Every restart, fruitless collision, step cap, and failure is retained.
The returned scalar must pass the same separately charged `[k]G=Q` check.

This is a counted-operation control, not a claim of an optimized or fastest rho
implementation. No wall time is recorded or compared. Local deterministic
correctness and exact logical counts are permitted; no unisolated local timing
is substituted for EKS/isolation.

## 5. Exclusive cost ledger and coverage

Each target/arm record has five exclusive phases:

1. `setup`: public anchors or APS/rho source construction;
2. `membership_extraction`: target-dependent S3 extraction, ordinate lifts,
   membership and source recovery (zero for arms without this stage);
3. `relation_search`: every S3 query, failed query, signed candidate, and rho
   walk/collision work;
4. `recovery`: modular inversion and scalar recovery;
5. `verification`: the independent `[k]G=Q` replay.

A group addition/doubling is one GAE; its internal field arithmetic is not
counted again. Direct field additions/multiplications/inversions/square roots,
modular-coefficient operations, predicate/membership calls, canonicalisations,
and table/hash choices are `native_ops`. Event counters separately retain S3
calls, root lifts, membership calls, source-recovery calls, relation queries,
failed queries, signed candidates, unusable `B=0` relations, rho steps, and
restarts. The sensitivity reading charges `group_adds + w*native_ops` at
`w in {0,0.1,1}` GAE per native operation on every arm. This is a logical cost
model, not a calibrated host-time claim.

Target coverage is `recovered_targets/106` on the fixed exhaustive cohort.
Failure-charged expected work per recovery at weight `w` is

```text
sum_{all 106 targets} (setup + extraction + search + recovery + verification)(w)
----------------------------------------------------------------------------- .
                         number of recovered targets
```

It is infinite/undefined when there are no recoveries. This includes failed
targets and does not condition on a relation bank. Rho's reference is its mean
per-target cost over the same 106 targets. Per-target and aggregate records are
retained, including all misses.

## 6. Frozen budgets and kill rules

Candidate extraction limits per target are:

```text
anchors / S3 specialised quadratics: 4
maximum x-unique base entries:       8
maximum extraction group additions:  128
maximum extraction native ops:       8192
```

Exceeding any extraction limit returns `killed_extraction_budget`; the candidate
panel stops and later targets are marked `not_run_candidate_kill`. The kill
record retains all partial extraction cost and counters. A unit test uses a
zero-call budget to exercise this path and check the partial ledger.

After the census, the candidate is killed as
`killed_coverage_expected_work_exceeds_rho` if its failure-charged expected work
per recovery exceeds matched rho at `w=0`, the reading most favourable to the
candidate. The same ratio is reported at 0.1 and 1 for both candidate and APS,
without using them to relax the kill. No recovery also triggers this kill. The
APS control is always run to completion unless its own setup/search cap fails;
it is not used to rescue a killed candidate.

Positive closure is not available in v1. Even a lower toy count would establish
only this finite implementation/cost observation and would require a separately
frozen growing-size, independent-replay, and matched-reference protocol before
any broader statement.

## 7. Seeds, freeze, replay, and artifacts

Policy: `isogeny-labs/experiment-seeds/v1`. The 256-bit public master seed is
SHA-256 of the exact UTF-8 string (without a trailing newline)

```text
isogeny-labs/crypto/target-dependent-implicit-base/2026-12-11/v1
```

and equals `12a2cb0d093c9aa3a525d9c5b2fcb9d4414fcf168a05805d80a05ee9cd67c076`.
The native `seeds` command materializes `seed-manifest.json` before outcomes.
Every child seed is the unsigned big-endian first eight bytes of

```text
SHA256(domain || 0x00 || master_32_bytes || target_u16_be || attempt_u8).
```

Domains are `tdib/anchors/v1` (target=0, attempt=0), `tdib/aps/v1`
(attempt=0), and `tdib/rho/v1` (attempt=0,1,2,3). The PRNG is the source-defined
64-bit SplitMix64 with wrapping increment `0x9e3779b97f4a7c15`; output is the
finalizer's 64-bit value. Target order is fixed as 1 through 106; no scheduling
randomness, entropy default, process ID, wall clock, or language-randomized hash
is used. Candidate extraction has no per-target random stream. Anchor seeds are
shared across targets; APS and rho streams are target/attempt-separated and are
not shared with each other.

The native `freeze` command refuses overwrite and writes a caller-selected
versioned freeze file binding SHA-256 hashes of this protocol, the seed manifest,
`native/Cargo.toml`, `native/Cargo.lock`, `native/src/lib.rs`, and
`native/src/main.rs`. All earlier protocol/freeze pairs are preserved;
`FREEZE.v5.json` is the only admitted execution freeze. `run` checks every hash
before executing and refuses to overwrite an earlier result. The output
directory contains raw `results.json`, `RESULTS.svg`, and `RESULTS.pdf`.
A representative replay is a second complete deterministic run into a new
directory and a byte comparison of `results.json`; it is same-source replay, not
independent verification or a noise estimate.

Before experiment execution, the repository checkpoint gate must pass. Raw
evidence is uploaded with `AWS_PROFILE=isogeny` and
`ARTIFACTS_REMOTE=s3://clyde-frog/store`, preserving hashes and extraction
commands. Any upload/checkpoint/access failure is recorded explicitly and does
not authorize an uncheckpointed run.

## 8. Sources checked before freeze

- KB revision `d47bbc4827ae4884b5df841f6110b2f2`, refresh
  `2026-11-20T01:04:31Z`, ready, lexical current, hybrid not built. Queries
  covered the exact mechanism, negative obstruction, public-coordinate
  application, and APS/paired-S3 adjacent controls.
- `source:b410da74d4c42000353bf4e5beb39c57`,
  `crypto-autoresearcher:knowledge/open-problems/KN-OPEN-020.md`: leaves
  target-dependent implicit membership/source recovery open and rejects
  inferring random-target descent from a relation bank.
- `source:91b6bbe9fb73267bbeb5d7c97f493b26`, `crypto:docs/ecbench/README.md`:
  APS public-target and complete-cost accounting boundary.
- `research/prime31_ic_20261115/native/APS_ONE_RELATION_PRIME31_RUST_20261116.md`
  and `native/examples/prime31_aps_one_relation.rs`: implemented APS control,
  evaluator-side known scalars, and generic-equivalence limitation.
- `research/prime31_ic_20261115/native/S3_DISCRIMINANT_CLASSIFICATION_GATE_20261115.md`
  and `PAIR_S3_ELIMINATION_POLYNOMIAL_20261115.md`: exact S3 quadratic,
  root/group-sum identity, degenerate branches, and generic-decomposition
  warning.
- Amadori--Pintore--Sala, *Index calculus for elliptic curves: the
  characteristic two case and the prime case*, DOI
  `10.1016/j.ffa.2018.01.009`, as reviewed in the APS source report.
- ecdb record for `icv1-fp7-tm5-7bc8be1d`, sourced to
  `research/twist_index_calculus_20261020/ecbench_curves.json`: exact model,
  generator, order/cofactor with catalogue status `proved`, and EC1
  representation. `[pcc:unverified]`
