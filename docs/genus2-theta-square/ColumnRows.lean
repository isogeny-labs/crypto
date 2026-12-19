import ColumnRange
import LocalRows

/-! The changing target frames cancel in each linear equation. -/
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
variable {L : PLine (S ⊗ T)} {V : T.left.Opens}
namespace Columns
variable (C : Columns L V) {t : FieldPoint T} (h : atPoint t ∈ V)

open scoped Classical in
def solution (s : FieldPoint T) : Submodule K C.Ambient :=
  if d : atPoint s ∈ V then LinearMap.range (C.includeSection d) else ⊥

include h in
theorem solution_eq :
    C.solution t = LinearMap.range (C.includeSection h) := by rw [solution,dite_eq_left h]

include h in
theorem solution_rank :
    Module.finrank K (C.solution t) = Module.finrank K (fiberLine L t).globals := by
  rw [C.solution_eq h,C.range_rank]

def entry (x : FieldPoint S) (t : FieldPoint T) (i : C.I) (y : FieldPoint T) :=
  C.coeff i (lift x y) * L.frame (lift x t) (lift x y)

include h in
theorem entry_regular (x : FieldPoint S) (i : C.I) : ScalarAt (C.entry x t i) t := by
  have b : lift x t ∈ strip S V := by
    change atPoint (lift x t ≫ snd _ _) ∈ V
    rwa [lift_snd]
  have j : ScalarAt (fun q => C.coeff i q /
      (pull (fst S T) (C.target i) / L).frame (lift x t) q) (t ≫ sliceLeft x) := by
    rw [at_left]
    exact C.reg i _ b
  apply ((j.comp (sliceLeft x)).mul (scalar_const ((C.target i).frame x x))).congr
  apply Eventually.of_forall
  intro y
  simp only [at_left]
  change C.coeff i (lift x y) / (↑((C.target i).val
    (lift x t ≫ fst S T) (lift x y ≫ fst S T) / L.val (lift x t) (lift x y)) : K) *
    (C.target i).frame x x = _
  erw [lift_fst,lift_fst,Units.val_div_eq_div_val,div_div_eq_mul_div,
    div_mul_cancel₀ _ ((C.target i).val x x).ne_zero]
  rfl

def coordAt (i : C.I) (x : FieldPoint S) : Module.Dual K C.Ambient where
  toFun w := (w i).val x
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

end Columns
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.Columns.entry_regular
