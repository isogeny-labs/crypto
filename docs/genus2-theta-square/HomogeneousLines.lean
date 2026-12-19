import OppositePair
import InversionClasses
import PicardZero

/-! The translation-invariant lines are precisely the algebraically
trivial lines. Degree is computed only in the integers. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open KPoints
attribute [local instance] fieldTopology
attribute [local instance] jo_proper jo_integral
attribute [local instance] co_smooth co_proper co_integral co_geo smooth_product
  integral_product proper_prod
open KPoints.PLine
attribute [local instance] jo_geo jo_smooth

theorem conjugate_degree (v : Pic c × ℤ) : (conjugateClass c v).2 = v.2 := by
  let x := -(v.1 + v.1)
  let D := v.2 • thetaClass c 0 + thetaDifference c x
  have e : v + v = abelPull c D := by
    rw [show abelPull c D = _ from theta_coordinates c v.2 x]
    exact Prod.ext (neg_neg _).symm (two_mul _).symm
  have r : inverseClass c D = v.2 • thetaClass c 0 + thetaDifference c (-x) := by
    change inverseClass c (_ + (thetaClass c x - thetaClass c 0)) = _
    rw [map_add,map_zsmul,map_sub,inverse_theta,inverse_theta,neg_zero]
    rfl
  have u := congrArg Prod.snd (conjugate_restriction c D)
  rw [← e,map_add,r,theta_coordinates] at u
  change (conjugateClass c v).2 + (conjugateClass c v).2 = 2*v.2 at u
  omega

theorem homogeneous_degree {D : PicJ c} (h : D ∈ homogeneous c) : degreeOn c D = 0 := by
  obtain ⟨a,rfl⟩ := (jacIndex c).surjective D
  let b := along (abelOver c) a
  have e : b + along (involution c) b = 0 := homogeneous_conjugate c a h
  have m : curveIndex c (along (involution c) b) = conjugateClass c (curveIndex c b) := by
    change _ = curveIndex c (along (involution c) ((curveIndex c).symm (curveIndex c b)))
    rw [AddEquiv.symm_apply_apply]
  have z := congrArg (curveIndex c) e
  rw [map_add,m,map_zero] at z
  have u : (curveIndex c b).2 + (conjugateClass c (curveIndex c b)).2 = 0 :=
    congrArg Prod.snd z
  rw [conjugate_degree] at u
  have t : (curveIndex c b).2 = 0 := by omega
  unfold b at t
  rw [index_restriction] at t
  exact t

theorem homogeneous_algebraic : homogeneous c = algebraicSubgroup c := by
  rw [algebraic_flat]
  refine le_antisymm (fun D h => ?_) (flat_homogeneous c)
  rw [← constant_flat]
  exact ⟨homogeneous_degree c h,fun z => congrArg (abelPull c) (h z)⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.conjugate_degree
#print axioms ThetaSquare.Quintic.homogeneous_algebraic
