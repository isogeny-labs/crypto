import SurfaceSlices
import CurveInvolution

/-! Action of inversion on the translated theta classes, and comparison
with the action of the involution on their restrictions. -/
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

def inverseClass := (reflect_regular c).onPic c

theorem index_negative (a : Classes (JObj c)) :
    jacIndex c (along (negative c) a) = inverseClass c (jacIndex c a) := by
  obtain ⟨L,rfl⟩ := all_classes a
  erw [← L.recover,← Fiber.class_pull,index_jac,index_jac]
  obtain ⟨_,r⟩ := pull_law c _ L.rank (reflect_regular c)
  exact r

theorem inverse_translate (D : PicJ c) (x : Pic c) :
    inverseClass c (translateClass c x D) = translateClass c (-x) (inverseClass c D) := by
  obtain ⟨a,rfl⟩ := (jacIndex c).surjective D
  have m : negative c ≫ shiftJ c x = shiftJ c (-x) ≫ negative c := by
    apply jmap_ext c
    intro p
    rw [← Category.assoc,shift_point,negative_point,← Category.assoc,negative_point,shift_point,
      neg_add,neg_neg]
  rw [← index_translate,← index_negative,← index_negative,← index_translate,
    along_comp,m,along_comp]

theorem inverse_theta (x : Pic c) :
    inverseClass c (thetaClass c x) = thetaClass c (-x) := by
  have e := inverse_translate c (thetaClass c 0) x
  rwa [translate_theta,add_zero,show inverseClass c (thetaClass c 0) = _ from theta_symmetric c,
    translate_theta,add_zero] at e

def conjugateClass : Pic c × ℤ →+ Pic c × ℤ :=
  (curveIndex c).toAddMonoidHom.comp ((along (involution c)).comp
    (curveIndex c).symm.toAddMonoidHom)

theorem conjugate_restriction (D : PicJ c) :
    conjugateClass c (abelPull c D) = abelPull c (inverseClass c D) := by
  obtain ⟨a,rfl⟩ := (jacIndex c).surjective D
  have i : abelPull c (jacIndex c a) = curveIndex c (along (abelOver c) a) :=
    (index_restriction c (abelOver c) a).symm
  rw [i]
  change curveIndex c (along (involution c) ((curveIndex c).symm (curveIndex c (along (abelOver c) a)))) = _
  rw [AddEquiv.symm_apply_apply,along_comp,involution_abel,← along_comp,
    index_restriction,index_negative]
  rfl

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.inverse_theta
#print axioms ThetaSquare.Quintic.conjugate_restriction
