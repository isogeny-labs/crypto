import ScalarArithmetic
import Mathlib.LinearAlgebra.Dual.Lemmas

/-! Equations of a varying subspace. Allow any collection of locally
regular rows, including a collection indexed by all points of a curve. -/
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

def rows : Submodule K (Module.Dual K E) where
  carrier := {f | ∃ a : FieldPoint S → Module.Dual K E, a p = f ∧
    (∀ v, ScalarAt (fun q => a q v) p) ∧
      ∀ᶠ q in 𝓝 p, ∀ v ∈ W q, a q v = 0}
  zero_mem' := ⟨0,rfl,fun _ => scalar_const 0,Eventually.of_forall fun _ _ _ => rfl⟩
  add_mem' := by
    rintro _ _ ⟨a,rfl,h,j⟩ ⟨b,rfl,k,l⟩
    refine ⟨a+b,rfl,fun v => (h v).add (k v),?_⟩
    filter_upwards [j,l] with q v w t i
    exact (congrArg₂ (· + ·) (v t i) (w t i)).trans (zero_add _)
  smul_mem' := by
    rintro r _ ⟨a,rfl,h,j⟩
    refine ⟨r • a,rfl,fun v => (scalar_const r).mul (h v),?_⟩
    filter_upwards [j] with q v t i
    exact (congrArg (r * ·) (v t i)).trans (mul_zero _)

def CutOut : Prop := ∀ v, (∀ f ∈ rows W p, f v = 0) → v ∈ W p

theorem all_rows [Module.Finite K E] (h : CutOut W p) (f : Module.Dual K E)
    (i : ∀ v ∈ W p, f v = 0) : f ∈ rows W p := by
  rw [← Subspace.dualCoannihilator_dualAnnihilator_eq (W := rows W p)]
  exact (Submodule.mem_dualAnnihilator _).mpr fun v a =>
    i _ (h v ((Submodule.mem_dualCoannihilator v).mp a))

end Varying
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.Varying.all_rows
