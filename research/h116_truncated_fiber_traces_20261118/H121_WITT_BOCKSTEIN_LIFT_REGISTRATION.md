# H121 Witt/Bockstein lift-defect registration

Registration ID: `H121-WITT-BOCKSTEIN-LIFT-DEFECT-001`

Status: active registration before any H121 panel scan, lift implementation,
scalar-labelled outcome or candidate fit. This document proposes a bounded
small-curve experiment, not an ECDLP algorithm or complexity result.
[pcc:unverified]

## Distinct mechanism

H120 closes a frozen recurrence/spectral-shift model for projected relative
holonomy sequences. H121 does not reuse those selectors, projections,
recurrences or sequences. It instead asks whether a canonical lift of a public
point from `E(F_p)` to `E(Z/p^2 Z)` exposes a scalar-dependent Bockstein defect.

Let `E/F_p : y^2=x^3+Ax+B` have odd prime order `r`, with canonical generator
`G`, and let `Q=[d]G`. Choose the lexicographically least Hensel lift of each
affine coordinate pair to a point `Q~` on the same short Weierstrass equation
over `Z/p^2 Z`, using a fully specified branch rule. Since `[r]Q=O mod p`, the
point `[r]Q~` lies in the formal kernel. Its first formal parameter coefficient

```text
beta(Q) = ((-x([r]Q~)/y([r]Q~)) / p) mod p
```

is the proposed lift defect, with the quotient interpreted in the formal
neighbourhood rather than by inverting a nonunit denominator. Equivalent
projective/formal formulas must be derived before implementation.

The research question is whether one or more coordinate-free combinations of
`beta(Q+iG)` obey a frozen low-degree scalar law that is invertible for an
unknown public `Q` at cost below enumerating all `d`. Candidate families may
include only preregistered additive, Möbius or bounded rational transfer laws;
post-outcome interpolation is forbidden.

## Known boundary and controls

Smart/Satoh--Araki anomalous-curve attacks use `#E(F_p)=p` and a `p`-adic lift
to turn ECDLP into an additive formal-group quotient. That is existing prior
art and will be the positive control, not a novelty claim. H121 targets fresh
non-anomalous curves with prime `r != p`. Multiplication by `r` is a unit on
the height-one formal group, so any simple additive logarithm may collapse or
remain a disguised generic DLP; this is a central falsification route, not an
assumption to hide. [pcc:unverified]

Required controls before a result:

1. anomalous prime-order curves where the classical lift attack recovers all
   toy scalars;
2. non-anomalous matched curves where randomised Hensel branches test whether
   the defect is canonical or lift-dependent;
3. negation and translation identities for `Q`, `-Q` and `Q+G`;
4. two independent `Z/p^2Z` group-law/formal-parameter implementations;
5. exact reduction to the original point and exact `[d]G=Q` verification;
6. matched constant/linear/rational planted laws and null permutations;
7. complete setup, lift, query-window, fit, recovery and verification costs;
8. byte-identical producers, semantic mutations and a conditional Lean proof
   stating exactly when an additive lift defect would recover a scalar.

## Fresh-panel and decision rule

Exclude every prime used by H116--H120. Select disjoint anomalous positive
controls and non-anomalous odd-prime-order candidates using only curve order,
discriminant, `j`, canonical point order and lift nonsingularity. Freeze exact
ranges, seeds, transfer families, train/held-out split, multiple-testing rule,
operation accounting and failure semantics before scanning.

An algorithmic pass requires all of the following on every held-out
non-anomalous candidate:

- the canonical lift is evaluator-computable from coordinates alone;
- a preregistered succinct law predicts every held-out defect exactly;
- its inverse recovers every toy scalar and verifies `[d]G=Q`;
- setup and recovery use sublinear storage and explicitly costed work; and
- the same law passes a fresh out-of-sample size extension.

Association, low-degree fit, or anomalous-control success alone is not an
algorithmic pass. No H121 fresh panel or outcome has been computed at this
registration boundary. [pcc:unverified]

## Immediate next gate

Before implementation or panel selection:

1. review Smart, Satoh--Araki and formal-group lift literature;
2. search the repository and private ledger for lift-defect/Bockstein overlap;
3. derive a denominator-safe formal/projective formula over `Z/p^2 Z`;
4. freeze the exact panel predicate, candidates, nulls, seeds and costs; and
5. record a theorem-level obstruction if unit `[r]` makes the proposed defect
   a lift-choice coboundary on non-anomalous curves.
