import ExternalSum
import CurveInvolution
import PairSlices

/-! A translation-invariant line pulls back to the external product
of its two Abel restrictions. This product is trivial on conjugate pairs. -/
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

theorem pair_external (a : Classes (JObj c)) (h : jacIndex c a ∈ homogeneous c) :
    along (pairCover c) a =
    along (fst (CObj c) (CObj c)) (along (abelOver c) a) +
    along (snd (CObj c) (CObj c)) (along (abelOver c) a) := by
  have r (t : FieldPoint (CObj c)) :
      along (curveAt c (t ≫ abelOver c)) a = along (abelOver c) a := by
    apply (curveIndex c).injective
    rw [index_at,h _,index_restriction]
    rfl
  have s (t : FieldPoint (CObj c)) :
      along (sliceAt t) (along (pairCover c) a) = along (abelOver c) a := by
    rw [along_comp,slice_sum,r]
  rw [external_sum c _ (nameC c none) _ s,
    along_comp (sliceLeft (nameC c none)) (pairCover c),left_sum,r]

theorem conjugate_sum :
    lift (𝟙 (CObj c)) (involution c) ≫ pairCover c = toUnit _ ≫ namedPoint c 0 := by
  rw [pairCover,comp_lift_assoc,lift_fst_assoc,Category.id_comp,lift_snd_assoc,
    involution_abel]
  have e : lift (abelOver c) (abelOver c ≫ negative c) =
      abelOver c ≫ lift (𝟙 _) (negative c) := by rw [comp_lift,Category.comp_id]
  rw [e,Category.assoc,sum_neg_right,comp_toUnit_assoc]

theorem homogeneous_conjugate (a : Classes (JObj c)) (h : jacIndex c a ∈ homogeneous c) :
    let b := along (abelOver c) a
    b + along (involution c) b = 0 := by
  let f := lift (𝟙 (CObj c)) (involution c)
  have e := congrArg (along f) (pair_external c a h)
  rw [along_comp,show f ≫ pairCover c = _ from conjugate_sum c,along_unit,map_add,
    along_comp f,along_comp f] at e
  unfold f at e
  rw [lift_fst,along_id,lift_snd] at e
  exact e.symm

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.homogeneous_conjugate
