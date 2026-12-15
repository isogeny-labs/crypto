/-
Genus-puzzle resolution (T-167): the committed Route-B (t,Z) model
{G_orig = 0} is NOT the genus-3 Donagi--Livne C' (alg-geom/9712027 §6,
Thm 5: genus 3, 12 ramification = 6 points contributing 1 + 3 contributing 2).

Two exact native checks over F_{47^7} establish this (native/src/fp7.rs
staged Frobenius gcds + pairing_dictionary.rs::fiber_ramification_recon).
They are native exact checks, not reproved in Lean, because the Lean
environment carries only CommRing algebra and integer arithmetic, not smooth
curves, Jacobians, ramification divisors or Riemann--Hurwitz:

  (1) G_orig is IRREDUCIBLE over F_{47^7}(t): it is monic in Z and every
      candidate has a type-(4) fibre (an irreducible quartic over
      F_{47^7}); a product G = A*B would force lc_Z(A)*lc_Z(B) = 1, so both
      leading Z-coefficients are nonzero constants that never vanish and every
      fibre would split, never a single irreducible quartic.
  (2) the radical of the reduced discriminant has 60 distinct F_{47^7}
      factors, so the degree-4 cover has >= 60 branch values, each ramified
      (tame Riemann--Hurwitz sum_P (e_P - 1) >= 60).

Tame Riemann--Hurwitz for a degree-4 cover of P^1 (base genus 0):
  2g - 2 = 4*(2*0 - 2) + ram = -8 + ram,  ram >= 60  =>  g >= 27,
so the cover has geometric genus >= 27 (not 3) and affine F_47 point count 0
(not 41). The numerical consequence is formalized below. The natural next
Lean target is the general lemma "a polynomial monic in Z with one
irreducible fibre is irreducible over the rational-function field", which
needs bivariate specialization on coefficients plus Gauss's lemma; it is
recorded as open in PROOF_MAP.md.
-/
import Mathlib

namespace G3P2Round2.GenusPuzzle

/-- Numerical genus lower bound for the Route-B auxiliary (t,Z) cover: a
degree-4 cover of the projective line with at least 60 ramified branch values
has geometric genus at least 27. The Riemann--Hurwitz equation is an exposed
geometric hypothesis, as in `G3P2Round2.Bigonal`. -/
theorem genus_ge_27_of_degree_four_cover_with_sixty_branch_values
    (g ram : ℤ)
    (hur : 2 * g - 2 = 4 * (2 * 0 - 2) + ram)
    (hram : 60 ≤ ram) :
    27 ≤ g := by
  omega

#print axioms genus_ge_27_of_degree_four_cover_with_sixty_branch_values

end G3P2Round2.GenusPuzzle
