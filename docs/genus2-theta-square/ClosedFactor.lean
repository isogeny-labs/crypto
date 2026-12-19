import ProperPoints
import Mathlib.AlgebraicGeometry.IdealSheaf.Functorial

/-! Factor a morphism from a reduced variety through a closed immersion
using its values on field points. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}
open AlgebraicGeometry.Scheme.IdealSheafData

theorem closed_factor [IsAlgClosed K] [LocallyOfFiniteType S.hom]
    [AlgebraicGeometry.IsReduced S.left] (i : A ⟶ T) [IsClosedImmersion i.left]
    (f : S ⟶ T) (h : ∀ p : FieldPoint S, ∃ q : FieldPoint A, p ≫ f = q ≫ i) :
    ∃ g : S ⟶ A, g ≫ i = f := by
  have e : i.left.ker ≤ f.left.ker := by
    rw [← Scheme.IdealSheafData.map_bot f.left,le_map_iff_comap_le,le_bot_iff,
      ← support_eq_top_iff,support_comap]
    apply top_unique
    intro x _
    change f.left x ∈ i.left.ker.support
    by_contra b
    obtain ⟨p,m⟩ := exists_point (S := S)
      (i.left.ker.support.isClosed.isOpen_compl.preimage f.left.continuous).isLocallyClosed
      ⟨x,b⟩
    obtain ⟨q,r⟩ := h p
    apply m
    change atPoint (p ≫ f) ∈ _
    rw [r]
    exact i.left.range_subset_ker_support ⟨atPoint q,rfl⟩
  have a := IsClosedImmersion.lift_fac i.left f.left e
  refine ⟨Over.homMk (IsClosedImmersion.lift i.left f.left e) ?_,Over.OverMorphism.ext a⟩
  rw [← Over.w i,← Category.assoc,a,Over.w]

end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.closed_factor
