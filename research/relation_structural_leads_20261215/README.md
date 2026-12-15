# Three structural successors for certified relations

The next candidates are shared symbolic work in native certification, a
different internal quotient basis with a compiled elimination plan, and
coprime quotient-chart splitting. All are proposed and unexecuted. None is a
measured speedup or degree reduction. The first candidate targets work shared
by the mandatory checks, rather than another constructor-only optimization.
[pcc:unverified]

## What the source review rules out

The existing implementation already has direct f3-pair cubic cancellation,
quadratic resultants, certified vertex GCDs, quotient-coordinate propagation,
an FGLM frontier, compact/packed proof replay, product/chain pair certificates,
and augmented P/Q-rank checks. These are controls and prerequisites, not new
leads. The reviewed degree-space implementation already distinguishes raw
rank gains from gains after multiplication/reduction closure.

The prior [relation-class report](../relation_degree_trace_20261115/FOLLOWUP_LEAD_REPORT.md)
records no degree decrease in its 18 development cells. It also records a
roughly 1.08 free-candidate ceiling under one particular common-fee policy.
That ceiling is historical and conditional; it is not a bound measured for
the present application boundary. It does explain why construction-only
improvements must not be extrapolated into another full-pipeline gain.
[pcc:unverified]

## Priority 1: compile shared symbolic work in native certification

**Observation.** Root's exhaustive checker constructs each input/S-pair
reduction separately. Each term repeats the first-dividing-basis search and
construction of shifted reducer monomials. The pair-graph checker reuses
product/chain certificates, but its remaining direct edges call the same
individual reducer. The ordered frontier changes leading-term storage; it
does not share these symbolic decisions across obligations.

**Hypothesis.** During one call with an immutable basis, many obligations
encounter the same monomial. A bounded, call-local plan can reuse its first
divisor and shifted reducer support. Each row still executes its own original
coefficient updates and zero tests in the original order. This is a reuse of
symbolic work, not a cache of previously accepted answers. [pcc:unverified]

**First discriminator.** Instrument the genuine native reduction path to
record repeated monomial/divisor/shift signatures across every retained
obligation. Charge plan creation, misses, hits, memory and fallback work.
Compare against the current strongest control on all six original systems.
This is an unexecuted counter/trace diagnostic, not permission to collect
comparison clocks or to replace the agreed application boundary.

**Correctness gate.** Preserve the first divisor, term/update order, zero
entries, logical Stats, checked overflow behavior, deadline and resource
checks. A shift that cannot be safely planned takes the unchanged path before
any cached-path mutation; preserve partial-update/refusal behavior there.
Bound the cache and fall back instead of increasing any original cap. Keep
all native obligations, extra worker Tree and parent Tree replays. Independent
checkers build their own plans; they do not trust producer cache contents.

**Kill condition.** Park it if reuse is too low, charged plan work offsets the
saved work, or exact behavior/proofs diverge. Even successful symbolic counts
do not establish runtime gain. It changes no polynomial generator, so it
claims no intrinsic solving-degree or regularity improvement.
[pcc:unverified]

## Priority 2: choose an internal quotient basis, then compile its plan

**Observation.** The producer already obtains a certified small univariate
quotient and coordinate maps without a reference-GB oracle. Its `dependence`
routine reconstructs and eliminates a small matrix for successive quotient
vectors. The current frontier changes enumeration while retaining that body.

**Hypothesis.** Use a fixed deterministic family of alternative monomial
bases inside the certified quotient. Choose by charged elimination/proof
fill, not final-row sparsity. Reuse an incremental factorization for repeated
dependence queries and compile a guarded sparse arithmetic schedule for the
fixed input family. Export the same canonical grevlex basis only at the end.
The intended unit of specialization is a coefficient-parameterized family,
not the known solution or a binary rebuilt for one target. [pcc:unverified]

**First discriminator.** Before implementation, freeze the candidate-basis
family and deterministic ordering, including the existing basis as control.
Build its vectors by evaluation in the already certified quotient; do not run
a reference GB to select them. Record every dependent/invalid candidate and
all selection work. Compare total setup, arithmetic, proof construction and
canonical export, including the work needed to change back to grevlex.

**Correctness gate.** Check independence over the actual finite field,
every inversion/unit guard and the complete original-input certificates.
Keep nonradical algebra; do not infer correctness from root samples. Guard
specialized pivots at runtime and retain a generic fallback with all its cost.
No new selection seeds, hidden warm cache, free instance-specific compilation
or witness injection. Retain the full Root/native/caller/entry qualification
requirements before any application claim.

**Kill condition.** Park it if basis selection and canonical export consume
the savings, generic-plan guards fail too often, or the benefit disappears
under the complete mandatory checks. A different internal linear basis alone
does not change the ideal, its supplied generators or their degree invariant.

The transfer is based on established minimal-solver work, not a novelty claim.
Larsson et al. use alternative quotient bases and, in their sampling method,
an existing GB to test independence. Here the proposed replacement for that
scout is the already certified quotient representation. Their random sampling
and numerical speed figures are not imported. Their complex/geometric solver
setting does not supply finite-field, certificate or nonradical guarantees.

## Priority 3: split a nonunit quotient into certified coprime charts

**Observation.** The quotient constructor can stop when propagation reaches
a nonunit linear-subresultant coefficient. Connectedness alone is not enough
to make that coefficient invertible. This blocks otherwise useful geometric
configurations before a general fallback is considered.

**Hypothesis.** When the root polynomial factors into coprime pieces, solve
and certify each quotient component separately. A coordinate denominator can
be a unit on one component even when it is a nonunit in the whole quotient.
Use different propagation edges or the generic route on the remaining
component, then combine with checked CRT identities. [pcc:unverified]

**First discriminator.** Audit actual nonunit refusals before implementing
this. Preserve the original six systems and every old failure. In a separately
named extension arm, record component degrees, coprimality, unit checks, total
branch work, original-input witnesses and recombination cost. If the fixed
six never encounter this failure, this is a collector-coverage lead rather
than a speed lead for those six systems.

**Correctness gate.** Preserve multiplicities and all original equations.
Do not replace an ideal by its radical or by a point set. If a proposed split
is not coprime, keep the old refusal/fallback; no unproved saturation or
division by a zero divisor. Every branch needs a complete proof or a certified
inconsistency, and recombination must preserve the complete original ideal.
Retain old unsupported behavior in legacy modes and all original budgets.

**Kill condition.** Park it if refusals are unrelated to nonunits, chart work
and recombination dominate, or the scheme-level certificate does not close.
Smaller chart matrices are not evidence of a smaller global solving degree.

## The first next experiment

Start with priority 1's repeated-symbolic-work inventory, then compare priority
2 against it as a separate constructor candidate. Both can address the
unchanged six-system workload. Priority 3 is conditional on finding real
nonunit refusals and may only broaden the pool of manageable configurations.

These proposals do not fill the original geometric-collection gap: the current
fixtures have no factor-base restriction and no actual curve P/Q labels.
Existing scalar37 linear fixtures are not curve logarithm recovery. A future
collector must verify point/subgroup/sign reconstruction and a target-bearing
dependency using the existing augmented-rank audit. More dependent rows with
zero target coefficient do not close that gap.

The unchanged gate for a claimed degree improvement is an independently
checked new consequence outside the baseline closed degree space at the
specified degree, with its original-generator certificate and paid derivation
degree. Sparse output, fewer temporary rows, a smaller internal basis or a
chart-local degree do not substitute for this check. The three leads above
are not reported as having passed it.
[pcc:unverified]

## Scope, evidence and sources

All future comparisons retain p=2147483647 and 9007199254740881, n=3/4/6,
seed7 LAST-star, CPU0/thread1, strongest qualified control
`f7d4e5ae90c2afc8ff74fa1f482d6466c7bac9fd`, immutable original baseline
`496897f9464939dc9e6b5d882a8921044bc8d452`, and every old arm/key/source/
failure/proof/degree/PQ/scalar obligation. No new cloud capacity, changed cap,
comparative clocks or performance promotion is authorized by this dossier.
Conductor/checkpoint/S3 remain waived. A separately frozen, admitted protocol
is still required before a new execution or performance claim.

[SOURCE_REVIEW.json](SOURCE_REVIEW.json) pins the exact reviewed source blobs
at executed receipt `51cd9e6fc0d7378446bb6b72e55cc24fe7d42a53` and the fetched
primary texts. The new branch does not qualify its combined main source.
[LEADS.json](LEADS.json) makes proposed/tested status explicit.
The [visual report](reports/search-20261215/report.pdf) and editable rendering
show observed source stages and proposed interventions. No new run, timing,
rank, degree, scalar or speedup observation was generated. No benchmark or
canonical scoreboard value changes; the new figure is a proposal diagram.
[pcc:unverified]

Primary literature read:

- Caminata–Gorla, [Solving degree, last fall degree, and related invariants,
  arXiv:2112.05579v2](https://arxiv.org/html/2112.05579v2), Definitions 1.1,
  1.4, 1.5 and the degree-compatible closure discussion. Top-form regularity
  requires its finiteness hypothesis; no first-fall shortcut is inferred.
- Larsson et al., [Beyond Gröbner Bases: Basis Selection for Minimal Solvers,
  arXiv:1803.04360v1](https://arxiv.org/pdf/1803.04360v1), Sections 1–3.
- Bhayani–Kukelova–Heikkilä, [A sparse resultant based method for efficient
  minimal solvers, arXiv:1912.10268v1](https://arxiv.org/pdf/1912.10268v1),
  background and solver-generation method. Offline template work is not free
  instance-specific preprocessing in the proposed application comparison.

Shared research-KB tools were absent. The bounded fallback reviewed the
named study reports, actual producer/checker source and these primary texts;
it is not a comprehensive novelty search. No new PCC ID or algebraic theorem
is claimed. Run report: Codex; model/version/effort unavailable. Original15×
remains active and unachieved. Unsigned research planning.
