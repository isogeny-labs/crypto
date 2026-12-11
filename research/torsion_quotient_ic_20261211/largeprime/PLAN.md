# PLAN — LEAD-ICP-residual-partial-relations

Date: 2026-12-11.  This file is written before any experiment is run or any result is read.

## Question and hypotheses

At arity m=2, for a known-scalar target R=aG+bQ and a factor base of B x-coordinates,
compute the 2B residuals R +/- P_v.  A residual in the factor base gives a full relation.
A miss is stored as a one-large-prime partial relation, keyed by the residual x-coordinate
with negation canonicalised.  Two partials with the same key eliminate the large prime.

H1 (prime-order curves): the plain collector has total relation-collection cost exponent
about 1 in log2(N).  Single-large-prime collision collection has exponent about
(1+beta)/2, where B=N^beta and beta is approximately 1/3 in the main ladder.  Thus the
predicted large-prime exponent is about 2/3: below the plain IC baseline but strictly
above rho's 1/2.  Constants, finite-size rank effects, and target-generation costs are
reported rather than hidden.

H2 (torsion composition): on a curve with #E=8*l and quotient by its full cyclic Z/8
2-primary torsion, the t=x(phi_C(P)) collector is the same collector on the order-l image
subgroup of E/C.  After replacing N by l and correcting the large-prime universe size,
its collision rate and cost exponent match a prime-order curve of order l.  Relative to
using the unquotiented group of order N=8l, the only predicted gain is the constant k=8
(smaller residual universe); there is no new exponent and no speedup over rho.

## Frozen cells and size ladders

All arithmetic, relation construction, duplicate detection, and rank audits use exact
integer arithmetic modulo the relevant prime subgroup order.  Floating point is used only
for regression summaries.

1. Prime-order ladder: six curves with prime #E near 2^b, b=12,14,16,18,20,24.
   For each curve B=max(8,nearest_integer(N^(1/3))).  Three deterministic target seeds.
   At each seed run matched arms:
   - plain: full relations only;
   - single-LP: full relations plus all pairwise collisions within each large-prime bucket.
   Each arm stops at exact rank B+1 (B factor-base x unknowns plus log Q), or at its stop
   rule.  The same base and target sequence seed are used in both arms.
2. Z/8 cofactor ladder: four Edwards curves with #E=8*l near 2^b, b=15,18,21,24,
   l prime, quotient by the full Z/8 torsion.  B=max(8,nearest_integer(l^(1/3))).
   Three seeds and both arms as above.  This tests the exponent on l, not on 8l.
3. Registered toy composition cell: p=3001, Edwards d=76, #E=3032=8*379.  Run the
   quotient collector at B=8 and B=16, three seeds, both arms.  Matched prime-order
   control: a prime-order curve with order within 10% of 379, using the same B and seeds.
   This cell tests the constant and collision normalisation directly.  It is not used by
   itself to claim an exponent.
4. Double-large-prime variant: at this exact m=2 residual construction every miss has
   precisely one unknown point.  A genuine two-large-prime row therefore cannot arise
   without changing the relation constructor/arity.  No artificial second residual will
   be counted as a double-LP relation.  This variant is recorded as not feasible for the
   frozen sweep unless a row with two genuine unknowns is encountered (none is predicted).

Curve setup and factor-base generation are excluded from online collection cost but their
parameters are recorded.  Bases are random distinct x-fibres in the relevant prime-order
subgroup, with a canonical representative modulo negation.  Their discrete logs are retained
only to certify every emitted equation; they are not used by the collector or rank audit.

## Exact metrics

For every attempted cell record: curve parameters, N (or l), B, realised beta, seed, arm,
targets, residual group additions, target-generation group additions, factor-base lookups,
large-prime lookups, full relations, partials, occupied LP buckets, buckets with collisions,
collision pairs/emitted combined relations, canonical distinct relations, exact rank,
unfinished status, and wall time.  Rank is computed by exact modular Gaussian elimination
over F_l.  Equations are canonicalised up to a nonzero scalar before duplicate detection.
Every row is also checked against the retained base logs and the fixed secret log Q.

The birthday normalisation is exact for the relevant x-fibre universe:
U=(l-1)/2-B for an odd prime-order subgroup and a base of B x-fibres.  For M partials,
expected collision pairs are C(M,2)/U.  Report observed/expected; raw counts accompany all
ratios.  Full-relation yield per residual is compared with 2B/l.

Collection cost is the exact operation sum
  residual additions + target-generation additions + F lookups + LP lookups
  + emitted relation assemblies.
Rank/duplicate certification is audit work and is excluded from collection cost; its role is
only to terminate at B+1 independent relations.  Cost per independent relation is
collection_cost/rank.  Components are printed so alternative accounting can be checked.

For each ladder and arm, fit OLS of log2(collection cost) on log2(subgroup order), pooling
all completed size/seed cells.  Report slope, 95% Student-t interval with n-2 degrees of
freedom, n, and realised beta range.  Also fit cost per independent relation as a secondary
metric.  A slope is a finite-toy measurement, not an asymptotic proof.

## Predictions and falsifiers

P1: plain slope is near 1; single-LP slope is near 2/3 for beta near 1/3, with a clear
negative plain-minus-LP difference.  Single-LP remains above 1/2 asymptotically because
B grows as N^beta, beta>0.  No result at or below 1/2 will be claimed as a rho speedup;
such an observation would trigger an accounting/artefact review.

F1: H1 is falsified if single-LP gives no material exponent improvement over plain
(pointwise plain-minus-LP slope difference <0.1 or its uncertainty includes zero), or if
its measured slope is inconsistent with the predicted direction and instead tracks 1.
Small-sample fluctuations are reported, not silently removed.

P2: observed/expected LP collisions are near 1 in prime and torsion-quotient cells;
quotient versus matched prime-control collision normalisations agree.  At matched B,
plain cost scales like l and single-LP cost like sqrt(l*B), so toy quotient/control cost
ratios are predicted to be about 379/347 (plain) and sqrt(379/347) (single-LP), apart from
rank/target-generation noise.  The torsion-ladder slopes should match the prime-ladder
slopes; only constants may differ.

F2: H2 is falsified by a persistent normalised-collision deviation outside [0.75,1.33]
across seeds, or by a torsion-minus-prime slope difference exceeding 0.05 with uncertainty
excluding zero.  A single small-count toy deviation is not enough; all counts are shown.

## Stop rule and reporting

No individual collection cell or curve-setup search may run beyond 20 minutes.  A hard
2,000,000-target cap per collection cell is also imposed.  Any cell hitting either limit is
marked unfinished and excluded from fits, but retained in RESULT.md and raw results.  All
attempted cells, including failed searches and unfinished cells, are reported.  No git, no
writes outside this directory, no claim of a speedup over rho.
