import Incidence
import Comparison

noncomputable section
open FractionalIdeal Polynomial WithZero
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] [CharZero K] (c : Model K)

def placeOf : Points c → Place c
  | none => none
  | some p => some ⟨RingHom.ker (atPoint c p),RingHom.ker_isPrime _⟩

omit [CharZero K] in
theorem weight_le (p q : Points c) : weight c p q ≤ 2 := by
  unfold weight u
  rw [natDegree_mul (base_ne c p) (base_ne c q)]
  have := base_deg c p
  have := base_deg c q
  omega

theorem regularOne (p q : Points c) (P : Place c) :
    germ c (pairLine c p q) P 1 := by
  cases P with
  | none =>
    rw [atW,map_one,← exp_zero,exp_le_exp]
    exact sub_nonneg.mpr (weight_le c p q)
  | some P =>
    apply (allAffine c _ _ _).mpr _ P
    let M := U c p * U c q
    have e : M.val ≤ 1 := by
      unfold M
      rw [Units.val_mul,val_U,val_U,← coeIdeal_mul]
      exact coeIdeal_le_one
    have h : (M⁻¹).val * M.val ≤ (M⁻¹).val * 1 := mul_le.mpr fun _ ha _ hb => mul_mem_mul ha (e hb)
    rw [Units.inv_mul,mul_one] at h
    exact h ((mem_one_iff _).mpr ⟨1,map_one _⟩)

/-- The constant section is a local generator precisely where its inverse
is regular in the dual line. -/
theorem zeroSet (p q r : Points c) :
    ¬ germ c (-(pairLine c p q)) (placeOf c r) 1 ↔ r = p ∨ r = q := by
  cases r with
  | none =>
    rw [placeOf,atW,map_one,← exp_zero,exp_le_exp]
    change ¬ (0:ℤ) ≤ -(2-weight c p q) ↔ _
    unfold weight u
    rw [natDegree_mul (base_ne c p) (base_ne c q)]
    cases p <;> cases q <;> norm_num [weight,u,base]
  | some r =>
    let P := RingHom.ker (atPoint c r)
    have e : (-(pairLine c p q)).1.toMul.val = (↑(I c p * I c q) : FI c) := by
      change (- -Additive.ofMul (U c p * U c q)).toMul.val = _
      rw [neg_neg]
      change (U c p * U c q).val = _
      rw [Units.val_mul,val_U,val_U,coeIdeal_mul]
    have d : denom c (↑(I c p * I c q)) 1 = I c p * I c q := by
      ext z
      change inc c z * 1 ∈ (↑(I c p * I c q) : FI c) ↔ _
      rw [mul_one,mem_coeIdeal]
      simp only [inc,(IsFractionRing.injective (R c) (FF c)).eq_iff,exists_eq_right]
    change ¬ ¬ denom c (-(pairLine c p q)).1.toMul.val 1 ≤ P ↔ _
    rw [not_not,e,d]
    constructor
    · intro h
      by_contra! hn
      obtain ⟨a,ha,na⟩ := separates c r p hn.1
      obtain ⟨b,hb,nb⟩ := separates c r q hn.2
      have hz := RingHom.mem_ker.mp (h (Ideal.mul_mem_mul ha hb))
      rw [map_mul] at hz
      exact mul_ne_zero na nb hz
    · rintro (rfl|rfl)
      · exact Ideal.mul_le_left.trans (vanishes c r)
      · exact Ideal.mul_le_right.trans (vanishes c r)

variable [IsAlgClosed K]

theorem translated_support (x : Pic c) (hx : x ≠ 0) (r : Points c) :
    ¬ germ c (-(axis c x)) (placeOf c r) 1 ↔ ∃ s, abel c r + x = abel c s := by
  rw [axis,dite_eq_right hx,zeroSet]
  exact (incidence c x hx _ _ (covers c (-x)).choose_spec.choose_spec).1 r

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.regularOne
#print axioms ThetaSquare.Quintic.translated_support
