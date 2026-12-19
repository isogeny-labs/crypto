import ScalarArithmetic

/-! A line in pointwise coordinates. Each point chooses its own frame.
Only changes of frame are required to be regular. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}

def lineFrames (S : OverK K) : Subgroup (FieldPoint S → FieldPoint S → Kˣ) where
  carrier := {e | ∀ x, ∀ᶠ y in 𝓝 x, ScalarAt (fun z => ((e x z : K) / e y z)) y}
  one_mem' := by
    intro x
    exact Eventually.of_forall fun y => by simpa using (scalar_const (p := y) (1:K))
  mul_mem' := by
    intro e f h i x
    filter_upwards [h x,i x] with y b d
    apply (b.mul d).congr
    exact Eventually.of_forall fun z => by simp [div_mul_div_comm]
  inv_mem' := by
    intro e h x
    filter_upwards [h x] with y b
    apply (b.inv (div_ne_zero (e x y).ne_zero (e y y).ne_zero)).congr
    exact Eventually.of_forall fun z => by simp [div_eq_mul_inv,mul_comm]

abbrev PLine (S : OverK K) := ↥(lineFrames S)

namespace PLine
variable {L M : PLine S} {v w : FieldPoint S → K}

def frame (L : PLine S) (x y : FieldPoint S) : K := L.val x y

theorem frame_ne (L : PLine S) (x y : FieldPoint S) : L.frame x y ≠ 0 :=
  (L.val x y).ne_zero

def RegularAt (L : PLine S) (v : FieldPoint S → K) (x : FieldPoint S) :=
  ScalarAt (fun y => v y / L.frame x y) x

theorem regular_frame (L : PLine S) (x : FieldPoint S) :
    ∀ᶠ y in 𝓝 x, L.RegularAt (L.frame x) y := L.property x

theorem regular_one : RegularAt 1 v p ↔ ScalarAt v p := by
  simp [RegularAt,frame]

theorem RegularAt.congr (h : L.RegularAt v p) (e : v =ᶠ[𝓝 p] w) : L.RegularAt w p :=
  ScalarAt.congr h (e.mono fun _ b => congrArg (· / _) b)

theorem RegularAt.mul (h : L.RegularAt v p) (j : M.RegularAt w p) :
    (L*M).RegularAt (fun x => v x * w x) p := by
  apply (ScalarAt.mul h j).congr
  exact Eventually.of_forall fun _ => div_mul_div_comm _ _ _ _

theorem RegularAt.div (h : L.RegularAt v p) (j : M.RegularAt w p) (e : w p ≠ 0) :
    (L/M).RegularAt (fun x => v x / w x) p := by
  apply (ScalarAt.div h j (div_ne_zero e (M.frame_ne _ _))).congr
  exact Eventually.of_forall fun x => by
    change v x / L.frame p x / (w x / M.frame p x) = v x / w x / ↑(L.val p x / M.val p x)
    rw [Units.val_div_eq_div_val]
    exact div_div_div_comm _ _ _ _

theorem RegularAt.ratio (h : L.RegularAt v p) (j : L.RegularAt w p) (e : w p ≠ 0) :
    ScalarAt (fun x => v x / w x) p := by
  simpa only [div_self',regular_one] using h.div j e

end PLine
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.PLine.RegularAt.ratio
