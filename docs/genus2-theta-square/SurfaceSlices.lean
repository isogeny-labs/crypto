import ClassRigidity
import AlgebraicFamily

/-! Compare restriction of arbitrary surface lines with the point class.
The group translation is the given automorphism of the scheme. -/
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

theorem index_restriction (f : CObj c ⟶ JObj c) (a : Classes (JObj c)) :
    curveIndex c (along f a) = restriction c f.left (jacIndex c a) := by
  obtain ⟨L,rfl⟩ := all_classes a
  erw [← L.recover,← Fiber.class_pull,index_curve,index_jac]
  exact (restriction_module c f.left _ L.rank).symm

theorem index_translate (x : Pic c) (a : Classes (JObj c)) :
    jacIndex c (along (shiftJ c x) a) = translateClass c x (jacIndex c a) := by
  obtain ⟨L,rfl⟩ := all_classes a
  erw [← L.recover,← Fiber.class_pull,index_jac,index_jac]
  obtain ⟨_,r⟩ := pull_law c _ L.rank (move_regular c x)
  exact r

theorem index_family (L : (JObj c ⊗ T).left.Modules) (m : RankOne L) (t : FieldPoint T) :
    jacIndex c (along (sliceAt t) (Fiber.cls (S := JObj c ⊗ T) m)) =
      familyValue c T L m t := by
  erw [← Fiber.class_pull,index_jac]
  rfl

def curveAt (x : FieldPoint (JObj c)) := abelOver c ≫ byPoint c x

theorem index_at (x : FieldPoint (JObj c)) (a : Classes (JObj c)) :
    curveIndex c (along (curveAt c x) a) =
      abelPull c (translateClass c (jClass c x) (jacIndex c a)) := by
  rw [curveAt,← along_comp,index_restriction,byPoint_eq,index_translate]
  rfl

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.index_at
#print axioms ThetaSquare.Quintic.index_family
