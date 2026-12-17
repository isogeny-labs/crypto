# Lean inheritance map

The advertised `lean-instance-gate` skill was unavailable in this runtime.
This file applies its required discipline explicitly before the Lean edit.

| report object | existing structure or theorem | new instance / obligation |
| --- | --- | --- |
| sphere sum | finite list folded in an additive monoid | prove a single-support sum equals the unique weight |
| zero sphere | additive identity and finite fold | prove an unsupported sphere sums to zero |
| digit branch | finite candidate list plus a score in a type with decidable zero | prove the first nonzero branch is the unique supported digit |
| repeated recovery | recursive `Option` composition over levels | prove pointwise-correct branch selection returns the full digit list |
| elliptic gate | PR #8448 `GateSupport.omega_support_iff` | supply its support equivalence; no net identity is re-proved here |

The central theorem is therefore an instance of finite single-support
summation. Curve geometry, the elliptic-net recurrence, and Proposition 3.2
remain upstream obligations and are not encoded as new axioms.

