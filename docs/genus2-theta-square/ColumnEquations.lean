import ColumnRows

/-! The section spaces are cut out by regular equations near each parameter. -/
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

def row (x : FieldPoint S) (t : FieldPoint T) (i j : C.I) (y : FieldPoint T) :
    Module.Dual K C.Ambient :=
  C.entry x t i y • C.coordAt j x - C.entry x t j y • C.coordAt i x

theorem row_zero (x : FieldPoint S) (i j : C.I) (y : FieldPoint T) (a : C.Ambient) :
    C.row x t i j y a = 0 ↔
    C.coeff i (lift x y) * (a j).val x = C.coeff j (lift x y) * (a i).val x := by
  change C.entry x t i y * (a j).val x - C.entry x t j y * (a i).val x = 0 ↔ _
  rw [sub_eq_zero,entry,entry,mul_right_comm,mul_right_comm (C.coeff j _),
    mul_left_inj' (L.frame_ne _ _)]

include h in
theorem equations : Varying.CutOut C.solution t := by
  intro a b
  rw [C.solution_eq h,C.range_iff]
  intro x i j
  apply (C.row_zero (t := t) x i j t a).mp
  apply b
  refine ⟨C.row x t i j,rfl,fun v =>
    ((C.entry_regular h x i).mul (scalar_const ((v j).val x))).sub
      ((C.entry_regular h x j).mul (scalar_const ((v i).val x))),?_⟩
  filter_upwards [mem_near h] with y e v g
  rw [C.solution_eq e,C.range_iff] at g
  exact (C.row_zero x i j y v).mpr (g x i j)

end Columns
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.Columns.equations
