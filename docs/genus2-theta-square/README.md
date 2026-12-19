# The square on a genus-two Jacobian

In `ThetaSquare.lean`, `ThetaSquare.square` proves the square identity in
Pic(J), written additively. Equality means isomorphism of line bundles.
`stabilizer` gives invariance exactly at zero. `twoTorsion` gives invariance
of the tensor square. `counterexample` and `failsOnBase` refute invariance
of the original bundle even with symmetry. The square needs no symmetry.

## Scope of the Lean proof

This is a conditional proof. `Geometry` takes an algebraically closed field
of characteristic zero and the point model of a smooth genus-two quintic
y² = f(x) with Weierstrass point W at infinity. It requires degree five
and nonvanishing derivative at every root. The identification of this
model with a smooth projective curve of genus two and the passage from an
arbitrary genus-two curve to this model are external.

J and B are abstract groups interpreted as Pic⁰(C) and Pic(J).
The Abel embedding a(P) = [P−W], its involution laws, degree-two
effectivity and uniqueness off the canonical class are inputs.
D represents O(a(C)). The theta hypothesis identifies L with a translate
of D. Pullback laws including inversion, algebraic triviality of translation
differences, and additive injective restriction on Pic⁰(J) are assumed.
The latter is a substantial Jacobian duality input. No scheme or Picard
functor construction is provided.

The cut assumption packages proper intersection of degree two, its support,
and adjunction D|C ~ 2W. Geometrically a nonzero translation preserving
a(C) would generate a free finite cyclic action on C (its automorphism
group is finite). Riemann–Hurwitz forces its order to divide g−1 = 1.
Adjunction on the abelian surface then gives intersection number two.
These geometric facts are not proved in Lean.

Lean derives the support for −x = a(P)+a(Q) using degree-two uniqueness.
The support determines the unordered pair even when P = Q. Thus restriction
sends the translation difference to −x. Injectivity gives additivity,
and a finite branch point gives the counterexample.

## Independent checks

Run `exp build -- bash verify.sh "$MATHLIB_PARENT"` with Lean 4.35.0 and compiled
Mathlib packages (tested at cfc55fc58714a59dc06e6e79edc6d1d95140d3c2). Set `MATHLIB_PARENT` to the Lake packages directory containing mathlib and its dependencies. See `audit.txt` for the axiom reports. Run
`g++ -std=c++17 -Wall -Wextra check.cpp -o check && ./check` with assertions enabled.

Over the algebraic closure of Q use f(X) = ∏(X−r) for roots
(−2,−1,0,1,2) and (0,1,3,4,7). The checker uses branch divisors, with
two-element subsets added by symmetric difference modulo complement.
It tests principality independently using pole orders of A(X)+Y B(X)
after clearing denominators. All 256 ordered pairs per curve passed after
restriction to C. Every corruption by a branch point minus infinity failed,
and all 15 nonzero classes violated the proposed corollary on each curve.
The repeated-root input (0,1,1,4,7) was rejected as singular.
These checks cover branch classes only and do not verify restriction
injectivity or the general geometric assumptions.
