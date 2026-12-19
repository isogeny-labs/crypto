import RegularMatrix
import RowProjection
import Mathlib.LinearAlgebra.Matrix.ToLin

/-! A varying endomorphism starting at the identity has a regular inverse
on a neighborhood. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}
variable {E : Type} [AddCommGroup E] [Module K E]
namespace Varying
variable (W : FieldPoint S → Submodule K E) (p : FieldPoint S)

open Matrix
variable [Module.Finite K E]

theorem regular_inverse (F : FieldPoint S → Module.End K E)
    (e : F p = LinearMap.id) (h : ∀ v, RegularVector (fun q => F q v) p) :
    ∃ G : FieldPoint S → Module.End K E, G p = LinearMap.id ∧
      (∀ v, RegularVector (fun q => G q v) p) ∧
      ∀ᶠ q in 𝓝 p, Function.LeftInverse (G q) (F q) := by
  let b := Module.finBasis K E
  let M (q : FieldPoint S) := LinearMap.toMatrix b b (F q)
  have w : M p = 1 := by unfold M; rw [e,LinearMap.toMatrix_id]
  have n : (M p).det ≠ 0 := by rw [w,det_one]; exact one_ne_zero
  have r (i j) : ScalarAt (fun q => M q i j) p := by
    simp only [M,LinearMap.toMatrix_apply]
    exact h (b j) (b.coord i)
  let G (q : FieldPoint S) := toLin b b (M q)⁻¹
  refine ⟨G,?_,?_,?_⟩
  · simp only [G,w,inv_one,toLin_one]
  · intro v f
    simp only [G,toLin_apply,map_sum,map_smul,smul_eq_mul,mulVec,dotProduct]
    apply scalar_sum
    intro i _
    apply ScalarAt.mul _ (scalar_const (f (b i)))
    apply scalar_sum
    intro j _
    exact (scalar_inv r n i j).mul (scalar_const _)
  filter_upwards [(scalar_det r).ne n] with q t v
  have d : G q ∘ₗ F q = LinearMap.id := by
    have a := congrArg (toLin b b) (nonsing_inv_mul (M q) (isUnit_iff_ne_zero.mpr t))
    rw [toLin_mul b b b,toLin_one,show toLin b b (M q) = F q from toLin_toMatrix _ _ _] at a
    exact a
  exact LinearMap.congr_fun d v

end Varying
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.Varying.regular_inverse
