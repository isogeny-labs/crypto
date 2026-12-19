import PointClasses

/-! A section that never vanishes gives a change of global coordinates. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}
namespace PLine
variable {L M : PLine S} {v w : FieldPoint S → K}

theorem RegularAt.cancel (h : (L*M).RegularAt (fun x => v x * w x) p)
    (j : M.RegularAt w p) (n : w p ≠ 0) : L.RegularAt v p := by
  have t := h.div j n
  rw [mul_div_cancel_right] at t
  exact t.congr ((j.ne n).mono fun x e => mul_div_cancel_right₀ _ e)

theorem RegularAt.swap (h : (L/M).RegularAt v p) (j : M.RegularAt w p) :
    L.RegularAt (fun x => v x * w x) p := by
  simpa only [div_mul_cancel] using h.mul j

def globalsIso (e : L.cl = M.cl) : M.globals ≃ₗ[K] L.globals := by
  let u := (class_equal.mp e).choose
  have h : u ∈ (L/M).globals := (class_equal.mp e).choose_spec.1
  have n : ∀ x, u x ≠ 0 := (class_equal.mp e).choose_spec.2
  refine {
    toFun := fun w => ⟨fun x => u x * w.val x,fun p => (h p).swap (w.property p)⟩
    invFun := fun v => ⟨fun x => v.val x / u x,fun p => ?_⟩
    left_inv := fun w => Subtype.ext (funext fun x => mul_div_cancel_left₀ _ (n x))
    right_inv := fun v => Subtype.ext (funext fun x => mul_div_cancel₀ _ (n x))
    map_add' := fun v w => Subtype.ext (funext fun x => mul_add _ _ _)
    map_smul' := fun r w => Subtype.ext (funext fun x => mul_left_comm _ _ _) }
  simpa only [div_div_cancel] using (v.property p).div (h p) (n p)

end PLine
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.PLine.globalsIso
