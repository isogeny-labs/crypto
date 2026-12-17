/-
Genus-puzzle resolution (T-167): the committed Route-B (t,Z) model
{G_orig = 0} is NOT the genus-3 Donagi--Livne C' (alg-geom/9712027 §6,
Thm 5: genus 3, 12 ramification = 6 points contributing 1 + 3 contributing 2).

Two exact native checks over F_{47^7} establish this (native/src/fp7.rs
staged Frobenius gcds + pairing_dictionary.rs::fiber_ramification_recon):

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
(not 41). The numerical consequence is formalized below, and the
irreducibility check (1) is formalized as
`irreducible_of_monic_of_one_irreducible_fibre` below, as an instance of
Mathlib's `Monic.irreducible_of_irreducible_map` (R = K[t], S = K, phi =
evaluation at t0): a polynomial monic in Z with one irreducible fibre is
irreducible. The remaining native checks are the finite-instance computations
(the type-(4) fibre, the 60-factor radical) and the Riemann--Hurwitz
geometric interface; the transfer from irreducibility in K[t][Z] to the
rational-function field K(t)[Z] is Gauss's lemma (monic => primitive), whose
Mathlib interface is recorded as open in PROOF_MAP.md.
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

/-- The DL §6 genus that the construction must realize: `g'nu' : nu T' -> P^1`
has degree 3 and is ramified over exactly `n = 6` simple branch points (DL §6:
"2 - 2g(nu T') = 0 = 3(2 - 2g(P^1)) - n"), so Riemann-Hurwitz
`2g - 2 = 3*(2*0 - 2) + ram` with `ram = 6` gives `g = 1`. This is the genus
of `nu T'` in the correct construction; the committed `(t,Z)` auxiliary model
instead has genus >= 27 (the theorem above), which is exactly why it is not
the DL C' input. -/
theorem genus_one_of_degree_three_cover_with_six_simple_branch_points
    (g ram : ℤ)
    (hur : 2 * g - 2 = 3 * (2 * 0 - 2) + ram)
    (hram : ram = 6) :
    g = 1 := by
  omega

#print axioms genus_one_of_degree_three_cover_with_six_simple_branch_points

/-- The genus that the DL §6 curve C' = {Q = 0} realizes. The section-invariant
quartic {Q=0} -> P^1(t) is a degree-4 cover with 9 branch values and tame
ramification sum_P (e_P - 1) = 12 = 6*1 + 3*2 (native measurement 592c6f4a01,
evidence/routeb_cprime_branch_structure_p47.log), so Riemann-Hurwitz
`2g - 2 = 4*(2*0 - 2) + ram` with `ram = 12` gives `g = 3`. This is the genus
the construction must realize; the committed (t,Z) auxiliary model instead has
genus >= 27 (theorem above). The ramification value and branch-value count are
native exact checks; the ramification-divisor machinery that would derive them
from the cover geometry remains open (PROOF_MAP.md). -/
theorem genus_three_of_degree_four_cover_with_twelve_ramification
    (g ram : ℤ)
    (hur : 2 * g - 2 = 4 * (2 * 0 - 2) + ram)
    (hram : ram = 12) :
    g = 3 := by
  omega

#print axioms genus_three_of_degree_four_cover_with_twelve_ramification

/-- Evaluation at `t0 : K`, bundled as a ring homomorphism `K[t] -> K`. This
is the fibre specialisation of the native check (1): `Polynomial.map
(specHom t0)` sends `G` over `K[t]` to its fibre `G(t0, Z)` over `K`. -/
noncomputable def specHom {K : Type*} [Field K] (t0 : K) : Polynomial K →+* K where
  toFun := fun p => Polynomial.eval t0 p
  map_one' := by simp
  map_mul' := fun _ _ => Polynomial.eval_mul
  map_zero' := by simp
  map_add' := fun _ _ => Polynomial.eval_add

/-- The irreducibility argument behind the genus-puzzle native check (1): a
polynomial `G` over `K[t]`, monic in `Z`, with one irreducible fibre (at
`t0`) is irreducible in `K[t][Z]`.

Instantiates Mathlib's `Monic.irreducible_of_irreducible_map` at
`R = Polynomial K`, `S = K`, `φ = specHom t0`: the monicity of `G` keeps the
leading Z-coefficient equal to 1 under the specialisation, so a factorisation
`G = A*B` would specialise to `G(t0) = A(t0)*B(t0)` with both factors
positive-degree unless one of `A`, `B` is already a unit — an irreducible
fibre therefore forces the factorisation to be trivial. The native check
applies this with `K = F_{47^7}` and the type-(4) fibre. -/
theorem irreducible_of_monic_of_one_irreducible_fibre
    {K : Type*} [Field K]
    (G : Polynomial (Polynomial K)) (hG : G.Monic)
    (t0 : K)
    (hfib : Irreducible (Polynomial.map (specHom t0) G)) :
    Irreducible G :=
  Polynomial.Monic.irreducible_of_irreducible_map (φ := specHom t0) (f := G) hG hfib

#print axioms irreducible_of_monic_of_one_irreducible_fibre

end G3P2Round2.GenusPuzzle