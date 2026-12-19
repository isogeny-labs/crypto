# The genus-two theta square

`ThetaSquare.square` in [ThetaSquare.lean](ThetaSquare.lean) proves the
square identity **conditional on the surface data** in `Geometry`.
`stabilizer` gives invariance exactly at zero. A finite branch point
refutes invariance of the original bundle under every two-torsion point
(`failsOnBase`). The tensor square is invariant (`twoTorsion`).
The square itself needs no symmetry.

## Curve results independent of the surface

Fix an algebraically closed field K of characteristic zero and a quintic
f over K with nonzero derivative at every root. The curve point model
is y² = f(x) with one additional point W. The group used throughout is
the additive ideal class group of R = K[X,Y]/(Y² − f). The Abel map
sends W to zero and a finite point to the negative of its ideal class.

| Lean file | Verified result |
| --- | --- |
| [Vertical](Vertical.lean) | `Quintic.verticalIdeal` proves the product with the conjugate ideal is (X−x), including at a branch. `finite_ne` proves no finite point has zero class. |
| [Pairs](Pairs.lean) | `Quintic.uniquePair` proves uniqueness off the canonical class. The generator of a principal product of four point ideals has norm degree at most four. Odd quintic degree forces its Y coefficient to vanish. Cancellation then forces a conjugate partner. |
| [Representatives](Representatives.lean) | `Quintic.covers` gives a pair for every invertible fractional ideal class. The proof removes polynomial content, derives the form (a,Y+v), and lowers the degree using the complementary factor of v²−f. Smoothness handles factors sharing a root. |
| [Sections](Sections.lean) | `Quintic.mem_sections` identifies the coefficient space with the filtered ideal. `Quintic.riemannRoch` proves the complementary dimension identity for every integer degree and reduced pair. |
| [Tangents](Tangents.lean) | `Quintic.part_iff` computes the principal-parts test in both directions. Two distinct points support a nonconstant function in the specified simple-pole space exactly when conjugate. |

All names in this table are under `ThetaSquare`. In particular,
`ThetaSquare.classRiemannRoch`, `embedding`, `properCut` and `tangent`
take no `Geometry` argument. Class coverage and uniqueness use no
Riemann–Roch assumption.

For a reduced pair with finite part E of degree m, the section space
models (d+m)W−E. It consists of A+BY in the product ideal subject to
2 deg A ≤ d+m and 5+2 deg B ≤ d+m, with zero always allowed.
The ideal basis gives dimension b(d−m)+b(d+m−5), where
b(t) = max(0, ⌊t/2⌋+1). Subtracting the dimension for the conjugate
pair in degree 2−d gives d−1. This is a theorem about the explicit
polynomial spaces. Identifying them with sheaf sections on a smooth
projective model is still open.

## Conditional surface argument

The surface proof uses the Abel image as the support of the reduced
theta divisor D. For a nonzero translation the incidence set has at
most two points. At the translate by a branch point the two points
are that branch and W. Their distinct canonical directions exclude
a repeated intersection under the first-order hypothesis in `zeros`.
This computes the degree two used by `cut`.

Write δ(x) = tₓ*D − D. Away from zero the normalized restriction of
tₓ*D is −x. If c = res(D), collisions of δ are confined to {0,−c}.
`fills` transports chains of irreducible closed subsets despite those
two exceptions. The dimension bound gives surjectivity onto Pic⁰(J).
The subgroup argument in `originRestriction` then gives c = 0.
`faithful` proves injectivity of restriction and `deltaAdd` gives the square.

## What remains open

- Construct the projective curve and its Jacobian as schemes. Prove
  the passage from an arbitrary smooth genus-two curve to the quintic
  model and the comparison of Pic⁰(C) with the affine class group.
- Realize B as Pic(J), its subgroup Pic⁰(J), reduced divisor classes,
  translation and inversion pullbacks, and the membership of translation
  differences in Pic⁰(J). Identify the given theta bundle with a
  translate of the Abel image.
- Construct additive restriction and degree and prove degree constancy.
  For `Geometry.zeros`, prove the divisor and support of the restricted
  section and show that a multiple zero produces the specified principal
  part. The polynomial test alone does not construct that deformation.
- Realize `SurfaceFamily` in the Zariski topologies. Its inputs include
  closed source points, source dimension at least two, irreducible target
  of dimension at most two, and continuity and closedness of δ.

## Reproduction

Set MATHLIB_PARENT to the Lake packages directory with compiled Mathlib
and dependencies. The verified versions are Lean 4.35.0 and Mathlib
cfc55fc58714a59dc06e6e79edc6d1d95140d3c2. Run from this directory.

```bash
set -eo pipefail
exp build -- bash verify.sh "$MATHLIB_PARENT" | diff -u audit.txt -
g++ -std=c++17 -Wall -Wextra -Werror check.cpp -o /tmp/theta-check
/tmp/theta-check | diff -u native.txt -
```

[check.cpp](check.cpp) uses monic quintics with roots (−2,−1,0,1,2)
and (0,1,3,4,7) over the algebraic closure of Q. The repeated-root
input (0,1,1,4,7) is rejected. Independent value and derivative matrices
test 190 complementary dimensions per smooth curve in degrees −8 to 10.
Removing the derivative at a double point changes the computed dimension.
The checks distinguish a double unramified point from a conjugate pair.
For each curve the checker also tests 30 ordered branch contacts, rejects
15 nonzero offsets, and checks 256 restricted squares with one deliberate
corruption each. These finite checks do not establish the surface hypotheses.
