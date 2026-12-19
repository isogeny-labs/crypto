import CurveDifferential

/-! Agreement of the two coefficient maps, including the ramified point
over zero on the reciprocal plane. -/
noncomputable section
open Polynomial WithZero
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)
attribute [local instance] secondAlgebra

theorem back_injective : Function.Injective (backPlane c) :=
  Subtype.val_injective.comp (secondEquiv c).injective

theorem back_coefficient [CharZero K] (z : Plane.A (reflect 6 c.f)) :
    backDiff c (backPlane c z) = backPlane c (Plane.slope _ z) := by
  let g := reflect 6 c.f
  let p := backPlane c
  have l : Along (Plane.base g) p (backDiff c ∘ p) :=
    (back_along c).pull _ _ (back_base c)
  have r : Along (Plane.base g) p (p ∘ Plane.slope g) := by
    refine ⟨fun a => ?_,fun x y => ?_,fun x y => ?_⟩
    · rw [Function.comp_apply,(Plane.slope_along g).constant,map_zero]
    · simp only [Function.comp_apply,(Plane.slope_along g).add,map_add]
    · simp only [Function.comp_apply,(Plane.slope_along g).product,map_mul,map_add,smul_eq_mul]
  have x : (backDiff c ∘ p) (Plane.px g) = (p ∘ Plane.slope g) (Plane.px g) := by
    simp only [Function.comp_apply,p,g,back_x,back_diff,Plane.slope_x,Plane.dxFactor,
      map_mul,map_ofNat,back_y]
  have n : p (Plane.dxFactor g) ≠ 0 := by
    have ny : ordinate c ≠ 0 := by
      intro h
      have t := ord_size c
      rw [h,map_zero] at t
      exact exp_ne_zero t.symm
    have m : (2 : FF c) ≠ 0 := by
      rw [← map_ofNat (ground c) 2]
      exact fun h => two_ne_zero ((ground c).injective (h.trans (map_zero _).symm))
    simp only [p,Plane.dxFactor,map_mul,map_ofNat,g,back_y]
    exact mul_ne_zero m ny
  have a := Plane.derivative_relation g l
  rw [x,← Plane.derivative_relation g r] at a
  exact congrFun (Plane.derivative_ext g l r x (mul_left_cancel₀ n a)) z

theorem diff_back [CharZero K] (z : Plane.A (reflect 6 c.f)) :
    diff c (backPlane c z) = backPlane c (Plane.slope _ z) * (-xcoord c) := by
  rw [← back_coefficient c,backDiff,neg_mul,neg_mul_neg,
    mul_comm (recip c),mul_assoc,recip,inv_mul_cancel₀ (xcoord_ne c),mul_one]

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.diff_back
