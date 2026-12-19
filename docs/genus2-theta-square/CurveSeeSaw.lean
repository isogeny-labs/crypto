import SeeSaw
import AlgebraicRestriction

/-! See-saw for actual scheme modules over products with the completed curve. -/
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
variable [Smooth T.hom] [IsProper T.hom] [GeometricallyIntegral T.hom]
open Scheme.Modules Sections

theorem curve_see_saw (a : Classes (CObj c ⊗ T)) (p : FieldPoint (CObj c))
    (h : ∀ t : FieldPoint T, fiberIndex c t a = 0) :
    a = along (snd (CObj c) T) (along (sliceLeft p) a) := by
  obtain ⟨L,rfl⟩ := all_classes a
  apply see_saw L (curve_generation c) (curve_sections_finite c) (constant_on_curve c) p
  exact fun t => (curveIndex c).injective ((h t).trans (map_zero (curveIndex c)).symm)

theorem scheme_see_saw (M : (CObj c ⊗ T).left.Modules) (m : RankOne M)
    (p : FieldPoint (CObj c))
    (h : ∀ t : FieldPoint T, invariant c _ (rank_pullback (sliceAt (S := CObj c) t).left m) = 0) :
    Nonempty (M ≅ (pullback (snd (CObj c) T).left).obj
      ((pullback (sliceLeft (T := T) p).left).obj M)) := by
  apply Fiber.iso_of_class (S := CObj c ⊗ T) m (rank_pullback _ (rank_pullback _ m))
  rw [Fiber.class_pull (rank_pullback (sliceLeft (T := T) p).left m) (snd (CObj c) T),
    Fiber.class_pull m (sliceLeft (T := T) p)]
  apply curve_see_saw
  intro t
  change curveIndex c (along (sliceAt t) (Fiber.cls m)) = 0
  erw [← Fiber.class_pull,index_curve]
  exact h t

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.scheme_see_saw
