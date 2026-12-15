# Skipped curves and the plane quartic test

This calculation concerns the genus-three double covers in [crypto PR 4348](https://github.com/isogeny-labs/crypto/pull/4348). The comparison case is the published P-192 cover at d=7, kernel 3, in [crypto PR 4471](https://github.com/isogeny-labs/crypto/pull/4471). Candidate numbers refer to positions within each field's reconstructed stream.

## Scope

The inputs are the fourteen Frobenius-stable maximal isotropic subgroups explicitly lifted in the earlier audit. See NOTES.txt for the cover coordinates, source arithmetic, and the argument ruling out decomposable polarized quotients. That argument lets us work with geometric genus-three Jacobians. The question here is whether the target curve is hyperelliptic or a smooth plane quartic.

| Bits | Skipped candidate | d | Kernels | Degree to the inherited elliptic factor |
|---|---:|---:|---:|---:|
| 192 | 5405 | 0 | 8 | 6 |
| 224 | 777 | 7 | 2 | 2 |
| 224 | 1485 | 7 | 1 | 2 |
| 224 | 5736 | 7 | 1 | 2 |
| 256 | 876 | 7 | 2 | 2 |

## Why three tests suffice

Write O for the origin of J(H) and Θ for the effective degree-two locus shifted by twice the point at infinity in the odd-degree model. A genus-three hyperelliptic curve has exactly one effective even theta characteristic, its unique degree-two pencil. A nonhyperelliptic genus-three curve has none. Indeed an effective even characteristic has at least two sections, so it would give such a pencil. Thus on a hyperelliptic target the unique vanishing even characteristic must be fixed by Frobenius, including when the Jacobian identification requires a quadratic twist since negation fixes two-torsion.

The quotient map identifies the two-torsion groups. Symmetric representatives of the target polarization pull back to cubes of symmetric theta bundles on the source. This correspondence preserves parity because the normalized inversion signs on two-torsion are unchanged by cubing. Equivalently the associated quadratic refinements have the same Arf invariant. The correspondence commutes with Frobenius.

On each source the seven finite branch points factor into orbits of sizes 1, 3, 3. The even characteristics are Θ and its translates by triples of distinct finite branch points. This follows from the reduced divisors of two-torsion, with sizes zero through three. Sizes one and two give the 28 odd characteristics. Only two triples are Frobenius fixed. Thus the only cases to test are T=O and the two cubic factors in the output files.

## Evaluating a descended section

For each such T use the symmetric bundle with divisor 3Θ_T, where Θ_T is Θ translated by T. Write K for the kernel. Its canonical symmetric linearization on this bundle gives a sum of 27 translates of the cubed source section. This sum descends to a section of the target principal polarization. A nonzero evaluation at O suffices to exclude the corresponding vanishing theta constant. A zero sum would be inconclusive because projection can annihilate the chosen section.

Here are the details of the rational functions in theta_test.py. Represent z+W by a reduced degree-three divisor D, subtracting 3∞ implicitly. W is an auxiliary class. For P in K let A represent T+P-W, with Mumford pair (a,v). A basis for L(8∞-A) is a, xa, y-v. Evaluate it on D by reducing modulo its Mumford polynomial, then take the determinant. Away from incidence with A the determinant vanishes when 8∞-A-D is effective up to linear equivalence, precisely z+P in Θ_T. This is the usual determinantal theta divisor, with multiplicity one generically. Evaluating in the ordinary function frame also introduces an incidence divisor where D meets A.

Choose a reference B from the same list of A values. Since 3(A-B) is principal, there is a function g with divisor 3A+3ιB-18∞, where ι denotes hyperelliptic conjugation. The code obtains g by lifting y modulo the cubed support polynomials and rational reconstruction. The two congruences and pole bound certify the divisor. For A=B use the cube of the support polynomial. Dividing the cubed determinant by the norm of g on D cancels the incidence with A and leaves a common frame for all 27 sections. The ratio f_P to the P=O term has divisor 3 times the difference of the translated and original theta divisors.

The translation operator with multiplier f_P has cube a constant a_P given by the product at z, z+P and z-P. The product f_P(z) f_P(-z-P) is another constant b_P by symmetry. Scaling by b_P/a_P makes the lift symmetric and of order dividing three, as b_P cubed equals a_P squared. The code checks the inversion identity and the group multiplication law with each of three generators against all 27 elements. The latter identities have constant ratios by their divisors, so a single regular evaluation suffices. The values at O agree for opposite elements. The identity summand vanishes exactly for T=O, a control on the known hyperelliptic source.

## Replay

Use the dependencies in NOTES.txt. The included kernel JSON files suffice without rebuilding the earlier audit. Keep Python assertions enabled.

    python theta_test.py 5405 777 1485 5736 876
    python theta_test.py --repeat 5405 777 1485 5736 876
    python verify_theta.py

The repeat changes W, the evaluation point for normalization and the reference B. Each result records the trace divided by the first nonzero summand, in low-to-high field coordinates. These ratios are for checking the calculation. They are not absolute theta constants or values of the modular form χ18.

## Interpretation

All 42 sums are nonzero in both runs. Each of the fourteen geometric target curves is a smooth plane quartic. This test gives no quartic coefficients and does not decide whether the specified polarized abelian variety or its quadratic twist is the Jacobian over the prime field. It gives no historical evidence that a curve generator evaluated this construction. The computation is a local extension of the linked work and has not been reviewed by the lab.
