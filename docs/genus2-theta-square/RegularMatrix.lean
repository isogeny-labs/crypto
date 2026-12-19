import ScalarArithmetic
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse

/-! Invert a matrix of regular functions near a nonsingular value. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}
variable {I : Type} [Fintype I] [DecidableEq I] {M : FieldPoint S → Matrix I I K}

omit [Fintype I] in
theorem scalar_prod (s : Finset I) (v : I → FieldPoint S → K)
    (h : ∀ i ∈ s, ScalarAt (v i) p) : ScalarAt (fun q => ∏ i ∈ s, v i q) p := by
  induction s using Finset.induction_on with
  | empty => simpa using (scalar_const (p := p) (1:K))
  | @insert i l n ih =>
    simp only [Finset.prod_insert n]
    exact (h _ (Finset.mem_insert_self _ _)).mul (ih fun j u => h j (Finset.mem_insert_of_mem u))

theorem scalar_det (h : ∀ i j, ScalarAt (fun q => M q i j) p) :
    ScalarAt (fun q => (M q).det) p := by
  simp only [Matrix.det_apply']
  apply scalar_sum
  intro e _
  exact (scalar_const _).mul (scalar_prod _ _ fun _ _ => h _ _)

theorem scalar_adj (h : ∀ i j, ScalarAt (fun q => M q i j) p) (i j : I) :
    ScalarAt (fun q => (M q).adjugate i j) p := by
  simp only [Matrix.adjugate_apply]
  apply scalar_det
  intro a b
  by_cases e : a = j
  · simp only [e,Matrix.updateRow_self]
    exact scalar_const _
  simp only [Matrix.updateRow_ne e]
  exact h _ _

theorem scalar_inv (h : ∀ i j, ScalarAt (fun q => M q i j) p)
    (n : (M p).det ≠ 0) (i j : I) : ScalarAt (fun q => (M q)⁻¹ i j) p := by
  simp only [Matrix.inv_def,Ring.inverse_eq_inv,Matrix.smul_apply,smul_eq_mul]
  exact ((scalar_det h).inv n).mul (scalar_adj h i j)

end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.scalar_inv
