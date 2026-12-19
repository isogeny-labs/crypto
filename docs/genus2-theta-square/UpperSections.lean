import ColumnEquations
import KernelVariation

/-! Upper semicontinuity of the section dimension on a product.
The hypotheses on the first factor are verified for the quintic. -/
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

def sectionDim (L : PLine (S ⊗ T)) (t : FieldPoint T) :=
  Module.finrank K (fiberLine L t).globals

include aff fin in
theorem section_upper (p : FieldPoint T) :
    ∀ᶠ q in 𝓝 p, sectionDim L q ≤ sectionDim L p := by
  obtain ⟨V,r,b,_⟩ := shrink_affine (show atPoint p ∈ ⊤ from True.intro)
  obtain ⟨C⟩ := columns L aff r
  have := C.finite_ambient fin
  filter_upwards [Varying.upper _ _ (C.equations b),mem_near b] with q h i
  rwa [C.solution_rank b,C.solution_rank i] at h

end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.section_upper
