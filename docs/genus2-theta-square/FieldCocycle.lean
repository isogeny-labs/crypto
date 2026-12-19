import FieldFrames

/-! The changes of coordinates form a cocycle of units. -/
noncomputable section
open TopologicalSpace CategoryTheory Opposite
namespace ThetaSquare.Functions.FieldFrames
variable {X : TopCat} {F : Type} [Field F] {L : X → Subring F} {M : ModuleData (ringData L)}
  (T : FieldFrames L M) (η : Generic X)

theorem factor_self (i : X) : T.factor η i i = 1 := by
  unfold factor entry basic
  rw [Equiv.apply_symm_apply]
  rfl

theorem factors (i j k : X) : T.factor η i j * T.factor η j k = T.factor η i k := by
  let U := (T.chart i ⊓ T.chart j) ⊓ T.chart k
  let p : U := ⟨η.pt,⟨T.common η i,T.common η j⟩,T.common η k⟩
  have l : U ≤ T.chart i := inf_le_left.trans inf_le_left
  have m : U ≤ T.chart j := inf_le_left.trans inf_le_right
  have r : U ≤ T.chart k := inf_le_right
  let s := T.basic i U l
  have e (a : X) (h : U ≤ T.chart a) :
      T.factor η i a = (T.readFrame a U h s).val p := by
    have g := T.change η i a U l h s p
    have w : T.readFrame i U l s = 1 := Equiv.apply_symm_apply _ _
    rw [w] at g
    exact (one_mul _).symm.trans g
  rw [e j m,e k r]
  exact T.change η j k U m r s p

theorem factor_nonzero (i j : X) : T.factor η i j ≠ 0 :=
  left_ne_zero_of_mul_eq_one ((T.factors η i j i).trans (T.factor_self η i))

theorem factor_reverse (i j : X) : (T.factor η i j)⁻¹ = T.factor η j i :=
  inv_eq_of_mul_eq_one_right ((T.factors η i j i).trans (T.factor_self η i))

theorem factor_at (i j p : X) (a : p ∈ T.chart i) (b : p ∈ T.chart j) :
    T.factor η i j ∈ L p := by
  let q : ↥(T.chart i ⊓ T.chart j) := ⟨p,a,b⟩
  unfold factor
  rw [(T.entry i j).property.1 _ q]
  exact (T.entry i j).property.2 q

theorem factor_ratio (i j : X) :
    T.factor η η.pt i / T.factor η η.pt j = T.factor η j i :=
  (div_eq_iff (T.factor_nonzero η _ _)).mpr
    ((T.factors η η.pt j i).symm.trans (mul_comm _ _))

end ThetaSquare.Functions.FieldFrames
#print axioms ThetaSquare.Functions.FieldFrames.factors
