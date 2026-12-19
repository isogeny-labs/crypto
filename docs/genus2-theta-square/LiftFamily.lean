import ColumnEvaluation

/-! Convert a regular vector of solutions into a single section of the
original line in a neighborhood of the entire fiber. -/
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

variable [Module.Finite K C.Ambient]

omit [Module.Finite K C.Ambient] in
theorem family_values (u : FieldPoint T → C.Ambient) :
    ∃ g : FieldPoint (S ⊗ T) → K, ∀ y, atPoint y ∈ V → u y ∈ C.solution y →
      ∀ x i, (u y i).val x = C.coeff i (lift x y) * g (lift x y) := by
  have e (y : FieldPoint T) : ∃ v : FieldPoint S → K, atPoint y ∈ V → u y ∈ C.solution y →
      ∀ x i, (u y i).val x = C.coeff i (lift x y) * v x := by
    by_cases b : atPoint y ∈ V ∧ u y ∈ C.solution y
    · obtain ⟨n,d⟩ := b
      rw [C.solution_eq n,C.range_iff] at d
      obtain ⟨v,k⟩ := C.solve _ d n
      exact ⟨v,fun _ _ => k⟩
    exact ⟨0,fun h j => (b ⟨h,j⟩).elim⟩
  choose v a using e
  refine ⟨fun q => v (q ≫ snd S T) (q ≫ fst S T),fun y b d x i => ?_⟩
  simp only [lift_snd,lift_fst]
  exact a y b d x i

include h in
theorem lift_family {u : FieldPoint T → C.Ambient} (r : Varying.RegularVector u t)
    (d : ∀ᶠ y in 𝓝 t, u y ∈ C.solution y) :
    ∃ g : FieldPoint (S ⊗ T) → K,
      (∀ x i, (u t i).val x = C.coeff i (lift x t) * g (lift x t)) ∧
      ∀ᶠ y in 𝓝 t, ∀ q : FieldPoint (S ⊗ T), q ≫ snd S T = y → L.RegularAt g q := by
  obtain ⟨g,a⟩ := C.family_values u
  refine ⟨g,a t h d.self_of_nhds,?_⟩
  filter_upwards [r.near,eventually_eventually_nhds.mpr d,mem_near h] with y b j m q e
  subst y
  obtain ⟨i,n⟩ := C.cover q m
  have x := C.reg i q m
  have z := (C.evaluate_regular i q b).div x n
  rw [div_div_cancel] at z
  apply z.congr
  filter_upwards [(KPoints.continuous (snd S T)).continuousAt.eventually
    (j.and (mem_near m)),x.ne n] with p w k
  have t' := a (p ≫ snd S T) w.2 w.1 (p ≫ fst S T) i
  rw [pair_id] at t'
  exact (congrArg (· / _) t').trans (mul_div_cancel_left₀ _ k)

end Columns
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.Columns.lift_family
