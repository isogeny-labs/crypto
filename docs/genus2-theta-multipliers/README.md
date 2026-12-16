# Endpoint of the diagonal polarization bound

Tracking PR #8499. The formal object is the triple of integral columns of the polarized Prym map. The third is minus the sum of the first two. The ordinary quotient and the common three-torsion subgroup impose further conditions. [pcc:unverified]

## Plan and inheritance

| Component in Endpoint.lean | Inherited structure or theorem | Instance obligation |
| --- | --- | --- |
| Column norm | Std Int ordered ring, Int.sq_nonneg, Int.mul_le_mul_of_nonneg_left | Bound the two imaginary coefficients at multiplier p + 1. |
| Negative sum and shared subgroup | Int addition and Euclidean remainder, omega | Classify the three imaginary vectors with equal y residues and zero sum. |
| Polarization | Int ring normalization by grind, Int.mul_eq_zero | Compare real lengths, exclude real triangles and determine x,z. |
| Action | Integer congruences | Evaluate the surviving triples on the two Frobenius lines. |

The assembly probe at Int first used Int.sq_nonneg on both real coordinates. Multiplying a putative lower bound 5 on the imaginary length by p and comparing with the norm gives p ≤ 4. The probe compiled under Lean 4.35.0. No shared theorem on this Prym and its integral columns was found in crypto-lean at 6cedf744660abed73c0e4e942210e0d50b5a0352. Only Std is needed. No changes to library laws, no limit overrides. The passage from actual Jacobians to this lattice remains a separate geometric obligation.
