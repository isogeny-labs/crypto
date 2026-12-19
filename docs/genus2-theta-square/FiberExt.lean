import FiberLine
import OpenExt
import GlueOn

/-! Sections of a line on a reduced scheme locally of finite type
over an algebraically closed field are determined by their values. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}
open ThetaSquare.Sections Opposite
namespace Fiber
variable {M N : S.left.Modules} {U V W : S.left.Opens}
variable (m : RankOne M) (n : RankOne N)
variable [IsAlgClosed K] [LocallyOfFiniteType S.hom] [AlgebraicGeometry.IsReduced S.left]

theorem read_ext {s t : Sections.Sec M U} (m : RankOne M)
    (h : ∀ q, atPoint q ∈ U → read m s q = read m t q) : s = t := by
  apply local_ext
  intro x
  obtain ⟨W,i,b,d⟩ := near_basis m x.val
  let V := U ⊓ W
  let k : V ≤ U := inf_le_left
  let j : V ≤ W := inf_le_right
  refine ⟨V,k,⟨x.property,i⟩,?_⟩
  obtain ⟨a,ea⟩ := (d V j).surjective (res M k s)
  obtain ⟨z,ez⟩ := (d V j).surjective (res M k t)
  have eq : a = z := by
    apply openValue_ext S.hom
    intro p hp
    obtain ⟨q,rfl⟩ := (toPoint S).surjective p
    have e := h q (k hp)
    rw [← read_res m s hp k,← read_res m t hp k,← ea,← ez] at e
    change read m (a • res M j b) q = read m (z • res M j b) q at e
    rw [read_smul m _ _ hp,read_smul m _ _ hp] at e
    exact mul_right_cancel₀ (basis_ne m (d.restrict j) hp) e
  exact ea.symm.trans ((congrArg (· • res M j b) eq).trans ez)

omit [AlgebraicGeometry.IsReduced S.left] in
theorem cover_classical (h : ∀ q : FieldPoint S, atPoint q ∈ U → atPoint q ∈ V) :
    U ≤ V := by
  intro x i
  by_contra b
  obtain ⟨q,j,l⟩ := exists_point (S := S)
    (U.isOpen.isLocallyClosed.inter V.isOpen.isClosed_compl.isLocallyClosed) ⟨x,i,b⟩
  exact l (h q j)

end Fiber
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.Fiber.read_ext
