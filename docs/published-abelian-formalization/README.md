# Textbook torsion, Frobenius and theta identities in Lean

The calculation uses the synthetic short Weierstrass curve
\(y^2=x^3+x+3\) over \(\mathbf F_7\). Its rational group has six points, with
two points killed by doubling and three killed by tripling, including the
point at infinity in each count. The proofs use Lean 4 and Std. The other
results concern factorization of maps and the integral Heisenberg model.

Run `bash verify.sh` with Lean 4.35.0 and a C11 compiler. The script compiles
the Lean source, prints the axiom dependencies and runs the C checks.
[Recorded output](verification.log) · [Tool versions](versions.txt) ·
[Source and output checksums](SHA256SUMS)

## Sources

- Division polynomials and their kernel and coordinate formulas follow the
  normalization in Andrew Sutherland's lecture on division polynomials.
  [MIT 18.783, Lecture 5](https://ocw.mit.edu/courses/18-783-elliptic-curves-fall-2025/mit18_783_f25_lec05.pdf)
- The dual isogeny identity and relative Frobenius provide the geometric
  interpretation of the factorization hypotheses.
  [MIT 18.783, Lecture 6](https://ocw.mit.edu/courses/18-783-elliptic-curves-fall-2025/mit18_783_f25_lec06.pdf)
- The line-class construction uses the convention
  \(\lambda_L(a)=t_a^*L-L\). The integral Heisenberg group uses commutators
  in the order \(aba^{-1}b^{-1}\).
  [Milne, Abelian Varieties](https://www.jmilne.org/math/CourseNotes/AV.pdf)
  · [Robert, The arithmetic of theta groups](https://www.math.u-bordeaux.fr/~damienrobert/pro/publications/notes/2023-08-thetagroup.pdf)

## Problem records

The declarations below are in [AbelianTextbook.lean](AbelianTextbook.lean).
Each name is relative to the namespace `AbelianTextbook`.
Verified rows passed the [Lean axiom audit](Audit.lean) and the corresponding
calculation in the [native control suite](controls.c). The axiom report
contains only `propext`, `Classical.choice` and `Quot.sound`.

| Declaration | Hypotheses and conclusion | Status |
| --- | --- | --- |
| `Cubic.smoothDiscriminant` | The chosen cubic over \(\mathbf F_7\) has nonzero discriminant. | Verified |
| `Cubic.fieldInverse` | A nonzero residue \(t\) has inverse \(t^5\). The C checker computes the quotient by searching all residues. | Verified |
| `Cubic.pointEnumeration` | The list consists of infinity and the five displayed affine points on the fixed cubic. | Verified |
| `Cubic.twoTorsion` | Filtering by doubling gives infinity and \((5,0)\). | Verified |
| `Cubic.threeTorsion` | Filtering by tripling gives infinity and \((6,1),(6,6)\). | Verified |
| `Cubic.torsionCounts` | For the fixed rational point set, the two kernel sizes are 2 and 3. | Verified |
| `Cubic.psi2Kernel` | On the affine cubic, doubling lands at infinity exactly when \(\psi_2(y)=0\). | Verified |
| `Cubic.psi3Kernel` | On the affine cubic, tripling lands at infinity exactly when \(\psi_3(x)=0\). | Verified |
| `Cubic.doublingFormula` | For an affine curve point with nonzero ordinate, the doubled abscissa is \(\phi_2/\psi_2^2\). | Verified |
| `Cubic.triplingFormula` | For an affine curve point with nonzero \(\psi_3\), the tripled abscissa is \(\phi_3/\psi_3^2\). | Verified |
| `Cubic.rationalFrobenius` | Coordinatewise seventh power fixes all affine pairs over \(\mathbf F_7\). | Verified |
| `Cubic.rationalExchange` | On the rational point formulas, coordinate Frobenius and the representative \([7]\) compose to \([7]\) in both orders. | Verified |
| `Frobenius.reverseFactorization` | For surjective \(F\), if \(VF=p_A\) and \(Fp_A=p_BF\), then \(FV=p_B\). The native controls include rational Frobenius and a nonidentity permutation. | Verified |
| `Frobenius.uniqueFactor` | Surjectivity of \(F\) implies pointwise uniqueness of a left factor through \(F\). The native check enumerates all factors for a two-point permutation. | Verified |
| `Theta.mulAssoc` | The integer triple multiplication is associative. | Verified |
| `Theta.inverses` | The displayed inverse gives the identity in both orders. | Verified |
| `Theta.commutatorFormula` | The central coordinate of the commutator is \(xy'-x'y\). | Verified |
| `Theta.scaleMultiplicative` | Coordinate scales \(r,s\) and central scale \(rs\) preserve multiplication. | Verified |
| `Theta.pullbackWeight` | The alternating form scales by \(rs\) under the diagonal pullback. | Verified |
| `Theta.commutatorCompatible` | Scaling commutes with the model commutator. | Verified |
| `Polarization.pullbackTranslationDifference` | With translation equivariance and preservation of differences, pullback carries the translation difference to the corresponding source translation difference. | Verified |
| Geometry behind `Frobenius.reverseFactorization` | Existence of Verschiebung and the first factorization on group schemes. | Assumed for the geometric interpretation |
| Geometry behind `Polarization.pullbackTranslationDifference` | Pullback commutes with the indicated translations and preserves line-class differences. | Assumed for the geometric interpretation |
| General geometric torsion and division polynomials | Arbitrary \(n\), extension fields, geometric kernel scheme and multiplicities. No declaration in this project. | Open |
| Geometric theta groups and polarizations | Realization of the model by a theta structure and verification on geometric line bundles. No declaration in this project. | Open |

## Negative controls

Changing the constant term of \(\psi_3\) from \(-1\) to \(+1\) broke two
kernel comparisons. Replacing \(\psi_2^2\) by \(\psi_2\) drops the repeated
factor at \(y=0\) and broke four doubling comparisons away from the pole.
Changing the sign of the rational Verschiebung representative broke four
affine exchange comparisons.

Reversing the sign of the commutator and using \(r+s\) in place of \(rs\)
each broke 20 comparisons. In the function model of pullback, using the
wrong translation on the target also broke 20 comparisons. These finite
checks test formulas and detect specific mutations. The general conditional
identities are established by Lean.
