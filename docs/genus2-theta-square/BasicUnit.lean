import FunctionResidue

/-! A basic open determines units of the stalk subrings. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite
namespace ThetaSquare.Functions
variable {X : TopCat} {F : Type} [Field F] (L : X → Subring F)
  (η : Generic X) (a : AffineCover (space L η)) {U : Opens X}

theorem unit_basic (x : X) (h : x ∈ U) (s : ringOn L U)
    (m : x ∈ (spaceScheme L η a).basicOpen (U := U) s) :
    Chart.UnitAt (L x) (s.val ⟨_,h⟩) := by
  let S := spaceScheme L η a
  let W := S.basicOpen (U := U) s
  have t : IsUnit (restrict L (show W ≤ U from S.basicOpen_le s) s) :=
    S.toRingedSpace.isUnit_res_basicOpen s
  have e := t.map (readAt L W ⟨_,m⟩)
  obtain ⟨v,hv⟩ := isUnit_iff_exists_inv.mp t
  have w : s.val ⟨_,h⟩ * v.val ⟨_,m⟩ = 1 := congrArg (readAt L W ⟨_,m⟩) hv
  exact ⟨e.ne_zero,by rw [inv_eq_of_mul_eq_one_right w]; exact v.property.2 ⟨_,m⟩⟩

end ThetaSquare.Functions
