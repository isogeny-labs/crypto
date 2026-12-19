import ColumnSlices

/-! Embed all nearby spaces of sections into one vector space. -/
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

abbrev Ambient := ∀ i : C.I, ↥(C.target i).globals

theorem finite_ambient (a : ∀ N : PLine S, Module.Finite K N.globals) : Module.Finite K C.Ambient := by
  have := C.finite
  have (i : C.I) := a (C.target i)
  infer_instance

def includeSection (h : atPoint t ∈ V) : (fiberLine L t).globals →ₗ[K] C.Ambient where
  toFun s i := ⟨fun x => C.coeff i (lift x t) * s.val x,fun x =>
    (C.on_fiber h i x).swap (s.property x)⟩
  map_add' _ _ := funext fun _ => Subtype.ext (funext fun _ => mul_add _ _ _)
  map_smul' _ _ := funext fun _ => Subtype.ext (funext fun _ => mul_left_comm _ _ _)

theorem section_injective : Function.Injective (C.includeSection h) := by
  intro v w e
  apply Subtype.ext
  funext x
  obtain ⟨i,j⟩ := C.some_col h x
  exact mul_left_cancel₀ j (congrArg (fun a : C.Ambient => (a i).val x) e)

def Fits (t : FieldPoint T) (a : C.Ambient) : Prop :=
  ∀ x i j, C.coeff i (lift x t) * (a j).val x = C.coeff j (lift x t) * (a i).val x

theorem fits (s : (fiberLine L t).globals) : C.Fits t (C.includeSection h s) :=
  fun _ _ _ => mul_left_comm _ _ _

theorem lift_values (a : C.Ambient) (v : FieldPoint S → K)
    (e : ∀ x i, (a i).val x = C.coeff i (lift x t) * v x)
    (h : atPoint t ∈ V) : v ∈ (fiberLine L t).globals := by
  intro x
  obtain ⟨i,n⟩ := C.some_col h x
  have d := ((a i).property x).div (C.on_fiber h i x) n
  rw [div_div_cancel] at d
  apply d.congr
  filter_upwards [(C.on_fiber h i x).ne n] with y j
  exact (congrArg (· / _) (e y i)).trans (mul_div_cancel_left₀ _ j)

end Columns
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.Columns.lift_values
