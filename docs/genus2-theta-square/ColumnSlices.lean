import FamilyColumns
import ThetaFamily

/-! On a slice the generators land in fixed lines on the first factor. -/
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

def sliceLeft {S T : OverK K} (x : FieldPoint S) : T ⟶ S ⊗ T :=
  lift (toUnit _ ≫ x) (𝟙 _)

@[simp] theorem at_right (x : FieldPoint S) (t : FieldPoint T) :
    x ≫ sliceAt t = lift x t := by
  rw [sliceAt,comp_lift,Category.comp_id,comp_toUnit_assoc,toUnit_unit,Category.id_comp]

@[simp] theorem at_left (x : FieldPoint S) (t : FieldPoint T) :
    t ≫ sliceLeft x = lift x t := by
  rw [sliceLeft,comp_lift,Category.comp_id,comp_toUnit_assoc,toUnit_unit,Category.id_comp]

abbrev fiberLine (L : PLine (S ⊗ T)) (t : FieldPoint T) := pull (sliceAt t) L

theorem fiber_pull (N : PLine S) (t : FieldPoint T) :
    fiberLine (pull (fst S T) N) t = N := by
  rw [fiberLine,pull_comp,sliceAt,lift_fst,pull_id]

namespace Columns
variable (C : Columns L V) {t : FieldPoint T} (h : atPoint t ∈ V)

include h in
theorem some_col (x : FieldPoint S) : ∃ i, C.coeff i (lift x t) ≠ 0 :=
  C.cover _ (show atPoint (lift x t ≫ snd S T) ∈ V by rwa [lift_snd])

include h in
theorem on_fiber (i : C.I) (x : FieldPoint S) :
    (C.target i / fiberLine L t).RegularAt (fun y => C.coeff i (lift y t)) x := by
  have j : x ≫ sliceAt t ∈ strip S V := by
    change atPoint ((x ≫ sliceAt t) ≫ snd S T) ∈ V
    rwa [at_right,lift_snd]
  have b := (C.reg i _ j).comp (sliceAt (S := S) t)
  simp only [map_div,at_right] at b
  rw [show pull (sliceAt t) (pull (fst S T) (C.target i)) = _ from fiber_pull _ _] at b
  exact b

end Columns
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.Columns.on_fiber
