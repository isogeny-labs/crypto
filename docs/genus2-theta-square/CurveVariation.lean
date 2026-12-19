import CurveGeneration
import UpperSections

/-! Degree, class and section dimension of the fibers of a line on C × T. -/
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

def fiberIndex (t : FieldPoint T) : Classes (CObj c ⊗ T) →+ Pic c × ℤ :=
  (curveIndex c).toAddMonoidHom.comp (along (sliceAt t))

theorem fiber_cl (t : FieldPoint T) (L : PLine (CObj c ⊗ T)) :
    fiberIndex c t L.cl = curveIndex c (fiberLine L t).cl := rfl

theorem constant_index (t : FieldPoint T) (a : Classes (CObj c)) :
    fiberIndex c t (along (fst (CObj c) T) a) = curveIndex c a := by
  change curveIndex c (along (sliceAt t) (along (fst (CObj c) T) a)) = _
  rw [along_comp,sliceAt,lift_fst,along_id]

theorem index_full (d : Pic c × ℤ) :
    ∃ a : Classes (CObj c ⊗ T), ∀ t : FieldPoint T, fiberIndex c t a = d :=
  ⟨along (fst _ _) ((curveIndex c).symm d),fun t =>
    (constant_index c t _).trans ((curveIndex c).apply_symm_apply _)⟩

variable [Smooth T.hom] [IsProper T.hom] [GeometricallyIntegral T.hom]

theorem degree_upper (a : Classes (CObj c ⊗ T)) (p : FieldPoint T) :
    ∀ᶠ t in 𝓝 p, (fiberIndex c t a).2 ≤ (fiberIndex c p a).2 := by
  obtain ⟨b,r⟩ := index_full (T := T) c (0,3-(fiberIndex c p a).2)
  obtain ⟨L,l⟩ := all_classes (a+b)
  have h (t : FieldPoint T) :
      (curveIndex c (fiberLine L t).cl).2 = (fiberIndex c t a).2 + (3-(fiberIndex c p a).2) := by
    rw [← fiber_cl,l,map_add,r]
    rfl
  have j := (hZero_bounds c (fiberLine L p)).2 (by rw [h p]; omega)
  rw [h p] at j
  filter_upwards [section_upper L (curve_generation c) (curve_sections_finite c) p] with q e
  change hZero c (fiberLine L q) ≤ hZero c (fiberLine L p) at e
  have z := (hZero_bounds c (fiberLine L q)).1
  rw [h q] at z
  omega

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.degree_upper
