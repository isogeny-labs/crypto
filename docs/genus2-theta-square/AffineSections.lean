import ProductOpens

/-! A section cutting out the complement of an affine chart. -/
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
variable {U V : S.left.Opens}

def AffineSections (S : OverK K) : Prop :=
  ∀ p : FieldPoint S, ∃ U : S.left.Opens, IsAffineOpen U ∧
    ∃ L : PLine S, ∃ v ∈ L.globals, v p ≠ 0 ∧ ∀ q, v q ≠ 0 → atPoint q ∈ U

theorem chart_section (e : U ⊔ V = ⊤) (a : FieldPoint S → K)
    (r : ∀ p, atPoint p ∈ V → ScalarAt a p)
    (z : ∀ p, atPoint p ∈ V → (a p ≠ 0 ↔ atPoint p ∈ U)) :
    ∃ L : PLine S, ∃ v ∈ L.globals, ∀ p, v p ≠ 0 ↔ atPoint p ∈ U := by
  classical
  let D := pointSet (S := S) U
  let E := pointSet (S := S) V
  have o : IsOpen D := pointSet_open (S := S) U
  have u : IsOpen E := pointSet_open (S := S) V
  have alt (q : FieldPoint S) (i : q ∉ D) : q ∈ E := by
    have h : atPoint q ∈ U ⊔ V := by rw [e]; exact True.intro
    exact Or.resolve_left h i
  let g (q : FieldPoint S) : Kˣ := if h : a q ≠ 0 then (Units.mk0 (a q) h)⁻¹ else 1
  have ge (q : FieldPoint S) (n : a q ≠ 0) : (g q : K) = (a q)⁻¹ := by
    simp [g,n]
  let F (p q : FieldPoint S) : Kˣ := if p ∈ D then 1 else g q
  have ok : F ∈ lineFrames S := by
    intro x
    by_cases h : x ∈ D
    · filter_upwards [o.eventually_mem h] with y i
      simp only [F,ite_eq_left h,ite_eq_left i,Units.val_one,div_one]
      exact scalar_const (1:K)
    filter_upwards [u.eventually_mem (alt x h)] with y i
    by_cases k : y ∈ D
    · simp only [F,ite_eq_right h,ite_eq_left k,Units.val_one,div_one]
      have l := (z y i).mpr k
      exact ((r y i).inv l).congr ((ScalarAt.ne (r y i) l).mono fun _ b => (ge _ b).symm)
    simp only [F,ite_eq_right h,ite_eq_right k,div_self (Units.ne_zero _)]
    exact scalar_const (1:K)
  let f (q : FieldPoint S) : K := if q ∈ D then 1 else 0
  refine ⟨⟨F,ok⟩,f,fun x => ?_,fun q => by simp [f,D,pointSet]⟩
  change ScalarAt (fun y => f y / (F x y : K)) x
  by_cases h : x ∈ D
  · apply (scalar_const (1:K)).congr
    filter_upwards [o.eventually_mem h] with y i
    simp [f,F,h,i]
  apply (r x (alt x h)).congr
  filter_upwards [u.eventually_mem (alt x h)] with y i
  by_cases n : a y ≠ 0
  · have j : y ∈ D := (z y i).mp n
    simp [f,F,j,h,ge _ n]
  have j : y ∉ D := mt (z y i).mpr n
  simp [f,F,j,not_not.mp n]

end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.chart_section
