import SurfaceSlices

/-! Restrict a surface family to all Abel translates at once. -/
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
variable {T : OverK K}

def moveCurve (T : OverK K) : CObj c ⊗ (JObj c ⊗ T) ⟶ JObj c ⊗ T :=
  lift ((fst _ _ ≫ abelOver c) * (snd _ _ ≫ fst _ _)) (snd _ _ ≫ snd _ _)

theorem move_slice (x : FieldPoint (JObj c)) (t : FieldPoint T) :
    sliceAt (lift x t) ≫ moveCurve c T = curveAt c x ≫ sliceAt t := by
  unfold moveCurve curveAt sliceAt byPoint
  simp only [comp_lift,MonObj.comp_mul,lift_fst_assoc,lift_snd_assoc,Category.id_comp,
    Category.comp_id,lift_fst,lift_snd,comp_toUnit_assoc]
  rw [← Category.assoc,comp_lift,Category.comp_id,comp_toUnit_assoc]
  rfl

def movingFamily (a : Classes (JObj c ⊗ T)) := along (moveCurve c T) a

theorem moving_index (a : Classes (JObj c ⊗ T)) (x : FieldPoint (JObj c))
    (t : FieldPoint T) :
    fiberIndex c (lift x t) (movingFamily c a) =
      abelPull c (translateClass c (jClass c x) (jacIndex c (along (sliceAt t) a))) := by
  change curveIndex c (along (sliceAt (lift x t)) (along (moveCurve c T) a)) = _
  rw [along_comp,move_slice,← along_comp,index_at]

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.moving_index
