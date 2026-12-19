import MoveScheme
import SurfaceProjective
import Mathlib.AlgebraicGeometry.Morphisms.Smooth

/-! Smoothness follows from the dense smooth locus and the transitive translations. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

theorem classical_mem_iff (U : (jacScheme c).Opens) (p : jacScheme c) :
    p ∈ U ↔ ∃ z ∈ (show Surface c from p).locus, classicalPoint c z ∈ U := by
  have e := ZPoint.opens_eq (X := Pic c) (S := U.1) U.isOpen
  exact (Set.ext_iff.mp e p).symm

theorem classical_cover (U : (jacScheme c).Opens)
    (h : ∀ z : Pic c, classicalPoint c z ∈ U) : U = ⊤ := by
  apply top_unique
  intro p _
  obtain ⟨z,l⟩ := (show Surface c from p).irr.nonempty
  exact (classical_mem_iff c U p).mpr ⟨z,l,h z⟩

theorem transport_smooth {X Y : Scheme.{0}} (f : X ⟶ Y)
    [LocallyOfFinitePresentation f] (e : X ≅ X) (h : e.hom ≫ f = f)
    (x : X) (hx : e.hom x ∈ f.smoothLocus) : x ∈ f.smoothLocus := by
  have s : e.hom ⁻¹ᵁ f.smoothLocus = f.smoothLocus := by
    rw! [Scheme.Hom.preimage_smoothLocus_eq,h]
    rfl
  exact (congrArg (fun U : X.Opens => x ∈ U) s).mp (e.hom.mem_preimage.mpr hx)

theorem jac_smooth : Smooth (jacBase c) := by
  have := integral_surface c
  have := surface_finiteType c
  have : LocallyOfFinitePresentation (jacBase c) := by infer_instance
  obtain ⟨p,a⟩ := (jacBase c).dense_smoothLocus_of_perfectField.nonempty
  obtain ⟨z,_,m⟩ := (classical_mem_iff c (jacBase c).smoothLocus p).mp a
  rw [← Scheme.Hom.smoothLocus_eq_top_iff]
  apply classical_cover c
  intro y
  refine transport_smooth (jacBase c) (translation c (z-y)) (translation_base c _) _ ?_
  rwa [translation_apply,add_sub_cancel]

theorem surfaceSmoothProjective :
    Smooth (jacBase c) ∧ AlgebraicGeometry.IsIntegral (jacScheme c) ∧
    topologicalKrullDim (jacScheme c) = 2 ∧ IsProper (jacBase c) ∧
    ∃ j : jacScheme c ⟶ Projective.projectiveSpace SurfaceIndex K, IsClosedImmersion j ∧
      j ≫ Projective.projectiveBase SurfaceIndex K = jacBase c :=
  ⟨jac_smooth c,surfaceProjective c⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.surfaceSmoothProjective
