import LocalRows

/-! Move nearby solution spaces injectively into the central one.
The varying endomorphism starts at the identity. -/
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

def RegularVector (v : FieldPoint S → E) (p : FieldPoint S) :=
  ∀ f : Module.Dual K E, ScalarAt (fun q => f (v q)) p

variable [Module.Finite K E]

theorem projection_family (h : CutOut W p) :
    ∃ F : FieldPoint S → Module.End K E, F p = LinearMap.id ∧
      (∀ v, RegularVector (fun q => F q v) p) ∧
      ∀ᶠ q in 𝓝 p, ∀ v ∈ W q, F q v ∈ W p := by
  classical
  obtain ⟨r,e⟩ := LinearMap.exists_leftInverse_of_injective (W p).subtype (W p).ker_subtype
  let P := (W p).subtype.comp r
  have fix (v : E) (m : v ∈ W p) : P v = v :=
    congrArg (W p).subtype (LinearMap.congr_fun e (⟨v,m⟩ : W p))
  let b := Module.finBasis K E
  have j (i : Fin (Module.finrank K E)) :
      b.coord i - (b.coord i).comp P ∈ rows W p :=
    all_rows W p h _ fun v m => sub_eq_zero.mpr (congrArg (b.coord i) (fix v m).symm)
  choose A a d k using j
  let F (q : FieldPoint S) := P + ∑ i, (A i q).smulRight (b i)
  have val (q : FieldPoint S) (v : E) :
      F q v = P v + ∑ i, A i q v • b i := by
    simp only [F,LinearMap.add_apply,LinearMap.sum_apply,LinearMap.smulRight_apply]
  refine ⟨F,?_,?_,?_⟩
  · apply LinearMap.ext
    intro v
    rw [val]
    simp only [a,LinearMap.sub_apply,LinearMap.comp_apply,Module.Basis.coord_apply,
      sub_smul,Finset.sum_sub_distrib,b.sum_repr,LinearMap.id_apply]
    abel
  · intro v f
    simp only [val,map_add,map_sum,map_smul,smul_eq_mul]
    exact (scalar_const _).add (scalar_sum _ _ fun i _ => (d i v).mul (scalar_const _))
  filter_upwards [eventually_all.mpr k] with q eq v m
  have t (i : Fin (Module.finrank K E)) := eq i v m
  simp only [val,t,zero_smul,Finset.sum_const_zero,add_zero]
  exact (r v).property

end Varying
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.Varying.projection_family
