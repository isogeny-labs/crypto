import AbelMap
import Mathlib.Algebra.Polynomial.Reverse

noncomputable section
open Filter Polynomial ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

theorem reciprocal_zero : (reflect 6 c.f).eval 0 = 0 := by
  rw [← coeff_zero_eq_eval_zero,coeff_reflect,revAt_le (by decide)]
  exact coeff_eq_zero_of_natDegree_lt (by rw [c.quintic]; decide)

theorem reciprocal_eval (t x : K) (h : t*x = 1) :
    (reflect 6 c.f).eval t = t^6*c.f.eval x := by
  have n := right_ne_zero_of_mul (h.trans_ne one_ne_zero)
  let _ := invertibleOfNonzero n
  have w := eval₂_reflect_mul_pow (RingHom.id K) x 6 c.f (by rw [c.quintic]; decide)
  rw [invOf_eq_inv,← eq_inv_of_mul_eq_one_left h] at w
  change (reflect 6 c.f).eval t * x^6 = c.f.eval x at w
  rw [← w,mul_left_comm,← mul_pow,h,one_pow,mul_one]

theorem back_equation (p : Back c) : p.s^2 = (reflect 6 c.f).eval p.t := by
  rcases p.valid with ⟨_,ht,hs⟩|⟨q,_,ht,hs⟩
  · rw [ht,hs,reciprocal_zero,zero_pow (by decide : 2 ≠ 0)]
  · rw [hs,reciprocal_eval c p.t _ ht,mul_pow,← pow_mul,q.property]

theorem back_point_exists (t s : K) (h : s^2 = (reflect 6 c.f).eval t) :
    ∃ p : Back c, p.t = t ∧ p.s = s := by
  by_cases ht : t = 0
  · subst t
    rw [reciprocal_zero,sq_eq_zero_iff] at h
    exact ⟨origin c,rfl,h.symm⟩
  have e := reciprocal_eval c t t⁻¹ (mul_inv_cancel₀ ht)
  let p : Aff c := ⟨(t⁻¹,s/t^3),by
    change (s/t^3)^2 = _
    rw [div_pow,h,e,← pow_mul,mul_div_cancel_left₀ _ (pow_ne_zero _ ht)]⟩
  exact ⟨⟨some p,t,s,Or.inr ⟨p,rfl,mul_inv_cancel₀ ht,
    (mul_div_cancel₀ s (pow_ne_zero _ ht)).symm⟩⟩,rfl,rfl⟩

theorem back_polynomial {g : Back c → K} (h : g ∈ backRing c) :
    ∃ a b : K[X], ∀ p, g p = a.eval p.t + b.eval p.t*p.s := by
  induction h using Algebra.adjoin_induction with
  | mem u e =>
    obtain ⟨j,rfl⟩ := e
    fin_cases j
    · exact ⟨X,0,fun _ => by simp⟩
    · exact ⟨0,1,fun _ => by simp⟩
  | algebraMap a => exact ⟨C a,0,fun _ => by simp⟩
  | add _ _ _ _ h k =>
    obtain ⟨a,b,e⟩ := h
    obtain ⟨u,v,w⟩ := k
    exact ⟨a+u,b+v,fun p => by simp only [Pi.add_apply,e,w,eval_add]; ring⟩
  | mul _ _ _ _ h k =>
    obtain ⟨a,b,e⟩ := h
    obtain ⟨u,v,w⟩ := k
    exact ⟨a*u+b*v*reflect 6 c.f,a*v+b*u,fun p => by
      simp only [Pi.mul_apply,e,w,eval_add,eval_mul,← back_equation]
      ring⟩

end ThetaSquare.Quintic
