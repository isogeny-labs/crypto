import FieldDifferential
import PlaneDifferential
import SecondPlane

/-! One rational differential on the two affines. Its coefficient map on
the reciprocal plane is scaled by -1/x. -/
noncomputable section
open Polynomial WithZero
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)
attribute [local instance] secondAlgebra

def diff : FF c → FF c :=
  ((Plane.slope_along c.f).extend (FF c)).choose

theorem diff_inc (z : R c) : diff c (inc c z) = inc c (Plane.slope c.f z) :=
  ((Plane.slope_along c.f).extend (FF c)).choose_spec.2 z

theorem diff_along : Along (ground c) (RingHom.id _) (diff c) := by
  have h : ground c = (inc c).comp (Plane.base c.f) :=
    RingHom.ext fun a => congrArg (inc c) (Plane.incl_C c.f a)
  rw [h]
  exact ((Plane.slope_along c.f).extend (FF c)).choose_spec.1

theorem diff_x : diff c (xcoord c) = 2 * inc c (Y c) := by
  change diff c (inc c (Plane.px c.f)) = _
  rw [diff_inc,Plane.slope_x,Plane.dxFactor,map_mul,map_ofNat]

def backDiff (z : FF c) := -recip c * diff c z

theorem back_along : Along (ground c) (RingHom.id _) (backDiff c) where
  constant a := by rw [backDiff,(diff_along c).constant,mul_zero]
  add x y := by rw [backDiff,(diff_along c).add,mul_add]; rfl
  mul x y := by
    simp only [backDiff,(diff_along c).product,RingHom.id_apply,smul_eq_mul]
    ring

theorem back_diff : backDiff c (recip c) = 2 * ordinate c := by
  have b : xcoord c * recip c = 1 := mul_inv_cancel₀ (xcoord_ne c)
  have e := (diff_along c).product (xcoord c) (recip c)
  rw [b,(diff_along c).one,diff_x] at e
  rw [backDiff,ordinate]
  linear_combination (recip c)^2 * e + (recip c * diff c (recip c)) * b

def backPlane : Plane.A (reflect 6 c.f) →+* FF c :=
  (second c).subtype.comp (secondEquiv c).toAlgHom.toRingHom

theorem back_x : backPlane c (Plane.px _) = recip c :=
  congrArg Subtype.val (Plane.eval_x _ (uChart c) (vChart c) ((chart_square c).trans
    (congrArg (fun h : K[X] →+* second c => h (reflect 6 c.f)) (poly_eval c).symm)))

theorem back_y : backPlane c (Plane.py _) = ordinate c :=
  congrArg Subtype.val (Plane.eval_y _ (uChart c) (vChart c) ((chart_square c).trans
    (congrArg (fun h : K[X] →+* second c => h (reflect 6 c.f)) (poly_eval c).symm)))

theorem back_base (t : K) : backPlane c (Plane.base _ t) = ground c t :=
  congrArg Subtype.val ((secondEquiv c).commutes t)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.back_diff
