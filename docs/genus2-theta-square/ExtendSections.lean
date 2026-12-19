import LiftFamily
import UpperSections

/-! Extension to a neighborhood when the section dimension is constant. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}
open PLine
variable [IsAlgClosed K] [IsProper S.hom] [IsProper T.hom]
  [AlgebraicGeometry.IsReduced (S ⊗ T).left]
attribute [local instance] proper_prod
variable (L : PLine (S ⊗ T)) {V : T.left.Opens}
variable (aff : AffineSections S) (fin : ∀ M : PLine S, Module.Finite K M.globals)
  (t : FieldPoint T)

include aff fin in
theorem extend_sections (d : ∀ᶠ y in 𝓝 t, sectionDim L y = sectionDim L t)
    (s : (fiberLine L t).globals) :
    ∃ g : FieldPoint (S ⊗ T) → K, (∀ x, g (lift x t) = s.val x) ∧
      ∀ᶠ y in 𝓝 t, ∀ q : FieldPoint (S ⊗ T), q ≫ snd S T = y → L.RegularAt g q := by
  obtain ⟨V,h,b,_⟩ := shrink_affine (show atPoint t ∈ ⊤ from True.intro)
  obtain ⟨C⟩ := columns L aff h
  have := C.finite_ambient fin
  have n : ∀ᶠ y in 𝓝 t, Module.finrank K (C.solution y) = Module.finrank K (C.solution t) := by
    filter_upwards [d,mem_near b] with y w i
    rwa [C.solution_rank b,C.solution_rank i]
  have i : C.includeSection b s ∈ C.solution t := by
    rw [C.solution_eq b]
    exact ⟨s,rfl⟩
  obtain ⟨u,e,r,k⟩ := Varying.extend _ _ (C.equations b) n _ i
  obtain ⟨g,w,j⟩ := C.lift_family b r k
  refine ⟨g,fun x => ?_,j⟩
  obtain ⟨a,o⟩ := C.some_col b x
  have l := w x a
  rw [e] at l
  exact mul_left_cancel₀ o l.symm

end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.extend_sections
