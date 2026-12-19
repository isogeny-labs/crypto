import ClosedFactor
import PairCover
import AbelClosed

/-! Restriction of group inversion to the closed Abel curve. -/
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
attribute [local instance] co_smooth co_proper co_integral

theorem bar_lift : ∃ b : CObj c ⟶ CObj c,
    b ≫ abelOver c = abelOver c ≫ negative c := by
  have : IsClosedImmersion (abelOver c).left := abel_closed c
  apply closed_factor (abelOver c)
  intro p
  obtain ⟨x,rfl⟩ := (nameC c).surjective p
  refine ⟨nameC c (bar c x),?_⟩
  rw [← Category.assoc,abel_named,abel_named,neg_bar,named_negative]

def involution : CObj c ⟶ CObj c := (bar_lift c).choose

theorem involution_abel :
    involution c ≫ abelOver c = abelOver c ≫ negative c := (bar_lift c).choose_spec

theorem involution_point (p : Points c) :
    nameC c p ≫ involution c = nameC c (bar c p) := by
  have : IsClosedImmersion (abelOver c).left := abel_closed c
  apply Over.OverMorphism.ext
  apply (cancel_mono (abelOver c).left).mp
  change ((nameC c p ≫ involution c) ≫ abelOver c).left =
    (nameC c (bar c p) ≫ abelOver c).left
  rw [Category.assoc,involution_abel,← Category.assoc,abel_named,abel_named,neg_bar,named_negative]

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.involution_point
