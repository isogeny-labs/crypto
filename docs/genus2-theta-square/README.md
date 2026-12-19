# The square on a genus-two Jacobian

In `ThetaSquare.lean`, `ThetaSquare.square` proves the square identity in
Pic(J), written additively. Equality means isomorphism of line bundles.
`stabilizer` gives invariance exactly at zero. `twoTorsion` gives invariance
of the tensor square. `counterexample` and `failsOnBase` refute invariance
of the original bundle even with symmetry. The square needs no symmetry.

## What Lean proves

Let W be infinity on y² = f(x), with f a squarefree quintic over an
algebraically closed field of characteristic zero. Write a(P) = [P−W],
J = Pic⁰(C), B = Pic(J) and D = [a(C)]. This interpretation is conditional
on the data below. Here is the proof from those inputs.

1. `LinearSystems.effective` and `uniquePair` use Riemann–Roch. Away from
   the canonical class, the complementary degree-zero class has no
   effective representative, so the degree-two system has dimension
   zero after projectivization. `embedding` deduces injectivity of a by
   adding a point that keeps the pair outside the canonical class.
2. `Geometry.invol` negates the ordinate. The vertical divisor gives
   conjugation, and pulling back the reduced support gives
   `Geometry.inversion` and symmetry.
3. `properCut` excludes containment for every nonzero translate by
   producing a third point outside the only possible pair.
   `selfDegree` takes a finite branch point P. Translation by a(P)
   meets the curve at exactly W and P. Their canonical directions
   (0,1) and (1,x(P)) are independent. Both multiplicities are one.
   Constancy of degree now gives degree two for all translates.
4. `cut` and `restrictAway` compute the normalized restriction of a
   translate by x ≠ 0 as −x. If the support is a singleton the degree
   forces multiplicity two. No transversality is assumed at such a cut.
5. Write δ(x) = tₓ*D − D and c = res(D). Off zero, res(δ(x)) = −x−c.
   Any collisions of δ lie in {0,−c}. `fills` transports strict chains
   of irreducible closed subsets under a closed continuous map with
   these possible collisions. An irreducible set strictly containing a
   nonempty closed subset cannot be covered by that subset and two
   closed points. A missed target point would extend the chain, contrary
   to the dimension bound. Thus `allClasses` proves surjectivity.
6. `originRestriction` chooses x,y nonzero with x+y = −c. Surjectivity
   represents δ(x)+δ(y) as δ(z). The restriction of t_z*D is then zero,
   forcing z = 0 and hence c = 0. This proves the normalized
   self-restriction without adjunction. `faithful` gives injectivity on
   Pic⁰(J), and `deltaAdd` gives the square identity.

## Remaining geometric inputs

No instance of `Geometry` for a scheme-theoretic Jacobian is constructed.
The following are hypotheses, including the links between abstract groups
and geometric objects.

- A smooth quintic point model, W, the pointed class map and the
  principal vertical divisor of X−x(P). Passage from an arbitrary smooth
  genus-two curve to this model is external.
- `LinearSystems` assumes Riemann–Roch with canonical class 2W, the
  effective-divisor criterion for a section, and that distinct effective
  representatives give at least two independent sections.
- The reduced divisor class of the Abel image, its behavior under
  translation and inversion, and membership of translation differences
  in Pic⁰(J). The input L is identified with a translate of D.
- Degree and normalized restriction as additive maps, vanishing of degree
  on Pic⁰(J), and the divisor and support of a nonzero restricted section.
  The simple-intersection criterion for independent canonical directions
  remains an input. In particular the Abel differential has not been
  constructed from the equation.
- `SurfaceFamily` requires closed source points, source dimension at
  least two, irreducible target of dimension at most two, and continuity
  and closedness of δ for the supplied topologies. It does not assume
  injectivity or surjectivity.

## Reproduction

Set MATHLIB_PARENT to a Lake packages directory containing compiled
Mathlib and its dependencies. The recorded run used Lean 4.35.0 and
Mathlib cfc55fc58714a59dc06e6e79edc6d1d95140d3c2. From this directory run

```bash
set -eo pipefail
exp build -- bash verify.sh "$MATHLIB_PARENT" | diff -u audit.txt -
g++ -std=c++17 -Wall -Wextra -Werror check.cpp -o /tmp/theta-check
/tmp/theta-check | diff -u native.txt -
```

Over the algebraic closure of Q use f(X) = ∏(X−r) for roots
(−2,−1,0,1,2) and (0,1,3,4,7). The checker decides principality for
branch divisors by pole orders of A(X)+Y B(X) after clearing denominators.
It checks addition by symmetric difference modulo complement and
evaluates the tangent determinants of all 30 ordered contacts per curve.
Among 16 candidate offsets only zero gives a subgroup in the finite model.
Each of 256 restricted squares per curve passed, and adding a branch point
minus infinity broke every identity. All 15 nonzero classes violated the
proposed corollary. The input (0,1,1,4,7) was rejected as singular.
These finite checks do not establish the geometric inputs.
