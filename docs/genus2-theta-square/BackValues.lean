import FiniteValues

/-! Comparing values of the reciprocal coordinates through the common local ring. -/
noncomputable section
open Polynomial Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)
attribute [local instance] placeTopology secondAlgebra
open ThetaSquare.Chart

theorem scaled_zero {Q : SecondPlace c} {p : Aff c}
    (e : toCurve c Q = placeOf c (some p)) (b : second c)
    (a : R c) (n : ℕ) (w : b.val = inc c a * recip c ^ n)
    (h : atPoint c p a = 0) : b ∈ Q.asIdeal := by
  let P : FinitePlace c := ⟨RingHom.ker (atPoint c p),RingHom.ker_isPrime _⟩
  have m : localRing (FF c) Q = localRing (FF c) P := by
    rw [← toCurve_ring,e]
    rfl
  by_contra u
  have g : UnitAt (localRing (FF c) Q) b.val := (avoids (FF c) Q b).mp u
  apply (avoids (FF c) P a).mpr _ (RingHom.mem_ker.mpr h)
  rw [← m]
  have x := (localRing (FF c) Q).pow_mem (Chart.base_mem (FF c) Q (uChart c)) n
  change recip c ^ n ∈ localRing (FF c) Q at x
  rw [w] at g
  refine ⟨left_ne_zero_of_mul g.1,?_⟩
  have t := (localRing (FF c) Q).mul_mem x g.2
  rw [mul_inv,mul_left_comm, mul_inv_cancel₀ (pow_ne_zero _ (recip_ne c)),mul_one] at t
  exact t

theorem back_finite {Q : SecondPlace c} {p : Aff c}
    (e : toCurve c Q = placeOf c (some p)) :
    uChart c * scalarChart c p.val.1 - 1 ∈ Q.asIdeal ∧
    vChart c - uChart c ^ 3 * scalarChart c p.val.2 ∈ Q.asIdeal := by
  constructor
  · apply scaled_zero c e _ (i c (C p.val.1) - i c X) 1
    · change recip c * inc c (i c (C p.val.1)) - 1 = _
      rw [map_sub,sub_mul,pow_one,mul_comm (recip c),
        show inc c (i c X) = xcoord c from rfl,recip,mul_inv_cancel₀ (xcoord_ne c)]
    · simp [atPoint,i]
  apply scaled_zero c e _ (Y c - i c (C p.val.2)) 3
  · change inc c (Y c) * recip c^3 - recip c^3 * inc c (i c (C p.val.2)) = _
    rw [map_sub,sub_mul,mul_comm (recip c ^ 3)]
  · simp [atPoint,i,Y]

theorem back_origin {Q : SecondPlace c} (e : toCurve c Q = none) :
    uChart c ∈ Q.asIdeal ∧ vChart c ∈ Q.asIdeal := by
  have w := toCurve_injective c (e.trans (toCurve_infinity c).symm)
  exact w.symm ▸ ⟨infinity_overZero c,overZero c _ (infinity_overZero c)⟩

end ThetaSquare.Quintic
