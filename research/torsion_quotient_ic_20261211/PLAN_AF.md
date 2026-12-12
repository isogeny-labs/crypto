# AF-1: approximate sum-compatible filters and the sub-MITM gap (pre-registered, 2026-12-11)

## Question

The prime-field relation phase beats rho iff a decomposition attempt costs `p^(e/m)` with
`e < m/2 - 1` (m = 3: e < 0.5; measured MITM/algebraic slopes are about 2). The only known
sub-MITM relation tools (Wagner k-list, Howgrave-Graham–Joux, Becker–Coron–Joux) need a
homomorphic filter mod M. Theorem C excludes every EXACT sum-compatible quotient/filter of a
prime-order group for 1 < M < N. The residual gap: filters that are sum-compatible only on a
positive-density subset of pairs. This experiment measures whether any coordinate- or
torsion-derived filter has enough approximate sum-compatibility to be worth a k-list build.

## Objects

- Prime-order toy curves `y^2 = x^3 + A x + B` over F_p, group order N prime, on a ladder
  b = log2 N in {12, 16, 20, 24}. Random base of B = round(N^(1/4)) points for the arity-4
  collector; random points for the compatibility statistic.
- Filters (label chi(P) in Z/M, from the integer representative of x(P)):
  top-nu-bits with M = 2,4,8,16; low bits x mod 16; x mod 7; a deterministic random-label null.
- Torsion arms on the Z/8 cofactor curve of the Stage 0-3 record (p = 3001, #E = 8*379):
  (a) the EXACT cofactor homomorphism E(F_p) -> E(F_p)/G of order 8, label = log of [379]P in the
      order-8 subgroup (positive control: instrument must read delta = 1);
  (b) top bits of the torsion-quotient coordinate t = x' o phi_C (predicted null by the Stage-1
      identity: it is an interval filter on E/C).

## Metrics

1. `delta(chi) = Pr_{P,Q}[ chi(P+Q) = chi(P) + chi(Q) ]`, against the null 1/M.
   100,000 random pairs per filter per size; exact standard error reported.
2. Arity-4 relation collection, plain MITM versus a label-filtered two-level tree (single label
   slice a = 0): counted operations per target, relations found, retention = relations found /
   relations found by plain MITM on the same targets, and counted cost per relation.
3. Slope of cost per relation against log2 N for both collectors.

## Predictions (frozen before data)

- Coordinate-derived filters: delta = 1/M up to sampling error at every size; retention about 1/M;
  filtered cost per relation no better than plain MITM, and worse by about M.
- Cofactor homomorphism: delta = 1 exactly, M = 8; any gain bounded by h = 8 (constant).
- No filter gives a sub-MITM slope. A deviation of delta from 1/M that GROWS with log2 N is a lead,
  not a null, and is routed to a k-list build.

## Falsifier of the barrier (what a crack would look like)

A filter with delta bounded away from 1/M as N grows AND retention >> 1/M in the arity-4 tree,
giving filtered cost per relation below plain MITM by a factor that grows with N.

## Stop rule

No cell beyond 10 minutes; every attempted cell reported, including unfinished ones. Nulls are
reported only with the positive control passing (dynamic range) and the random null at 1/M
(unbiasedness), per LEAD-ICP-construction-normal-form.
