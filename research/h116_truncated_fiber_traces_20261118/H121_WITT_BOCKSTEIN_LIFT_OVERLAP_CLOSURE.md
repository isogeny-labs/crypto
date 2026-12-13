# H121 Witt/Bockstein lift-defect overlap closure

Registration: `H121-WITT-BOCKSTEIN-LIFT-DEFECT-001`

Status: **closed before panel selection or implementation by exact repository
overlap and a prime-to-characteristic structural boundary**. No H121
scalar-labelled outcome was computed. [pcc:unverified]

## Exact overlap found

H121 proposed the first formal-kernel coefficient of `[r]s(Q)` for a
deterministic Hensel section `s:E(F_p)->E(Z/p^2Z)` on non-anomalous
prime-order curves. That mechanism is already H110:

- commit `ca2f9224c5` preregistered the canonical `p^2` lift defect;
- commit `45dc538c04` completed it;
- crypto PR #3111 and independently composed cryptanalysis PR #1346 retain
  the paired evidence;
- result SHA-256 is
  `7d6c390d0156a4ed101bddd0969132a85505fa884282ef505dc4621b7852124e`.

H110 uses the denominator-safe projective formal parameter

```text
t([r]s_u(Q)) = -X_r Z_r / Y_r mod p^2,
tau_u(Q) = t([r]s_u(Q))/p mod p.
```

All 9,096 canonical targets passed lift, reduction, kernel, projective curve,
formal-parameter and torsion-correction checks. On seven curves and four
generator relabellings, all 28 scalar words had the maximum possible
interpolation degree `r-2` (81 through 945), versus frozen gates 49 through
100. All 32 random-section/permutation controls and both coordinate-isomorphic
controls were also maximal. Every canonical torsion lift had `tau=0`. No
decoder opened. [pcc:unverified]

The direct translation-structure successor is also complete:

- protocol commit `4da4a01f06`, frozen implementation `6930d073e2`;
- completed run commit `4d2588f93f`, report commit `bdc263f222`;
- result SHA-256
  `21591ebbafaea0477b4aeb7cd2fdb9caae00c6c7f77902373e90e5332340bf1e`.

Across 21 curves, four multipliers and four observables (336 rows), every
first-layer lift sequence had full DFT support `c=N=(r-1)/ord_r(p)` and linear
complexity `r-1` or `r`. Zero of 4,200 random sequences had smaller support;
the planted trace-exponential control had complexity two; all 21 decimation
A/A checks passed. This closes the sparse spectral/recurrence form of H121's
proposed multi-target transfer at toy sizes through 16-bit subgroup orders.
[pcc:unverified]

## Structural boundary

For good reduction modulo `p`, the first reduction kernel is an additive
`p`-group. If `r != p` is prime, multiplication by `r` is injective on that
kernel, so it contains no nonzero `r`-torsion. The prime-to-`p` `r`-torsion
lifts uniquely through reduction; the relation `Q=[d]G` is preserved by those
torsion lifts, but multiplying by `r` sends both lifts to zero and reveals no
formal logarithm. Arbitrary non-torsion lifts enter the formal kernel under
`[r]`, but choosing compatible lifts is exactly the unknown-relation problem.

This is the standard boundary summarized by Silverman's lifting treatment and
the repository fact `FACT-XT-ANOMALOUS-ONLY-L-EQ-P`. Smart and
Satoh--Araki exploit the exceptional anomalous case `r=p`; their attack is the
positive control, not evidence for non-anomalous curves.

The accompanying Lean module proves only the elementary kernel statement:
injectivity of `[r]` on a kernel implies that an `r`-torsion kernel element is
zero. Concrete reduction exactness and unique torsion lifting remain cited or
experimental premises. [pcc:unverified]

## Decision

Do not scan a fresh H121 panel or rerun the same lift defect. Close PR #8046 as
the attempted-step evidence. A future lift experiment must differ from both
H110's first-layer coordinate sections and F2's complete first-layer spectral
diagnostic—for example a preregistered higher formal layer with a new
structural mechanism, not merely additional scalar fitting. No generic ECDLP,
subexponential runtime or speed improvement follows. [pcc:unverified]
