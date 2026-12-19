import InverseMove

/-! The slope difference cuts out the next theta translate on a chart. -/
noncomputable section
open Polynomial
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)
variable {d e f : Datum c} {p q : Aff c} {k l m : K}

def gap (p q : Aff c) : K := c.f.leadingCoeff * (q.val.1 - p.val.1)

theorem gap_ne (h : p.val.1 ≠ q.val.1) : gap c p q ≠ 0 :=
  mul_ne_zero (lead_ne c) (sub_ne_zero.mpr h.symm)

theorem Step.compare_v (s : Step c d p k e) (u : Slope c d q l) :
    e.v.eval q.val.1 - q.val.2 - k*e.a.eval q.val.1 = (l-k)*d.a.eval q.val.1 := by
  rw [s.line,eval_sub,eval_mul,eval_C,eval_sub]
  linear_combination -u.1

theorem Step.compare_a (s : Step c d p k e) (u : Slope c d q l) :
    gap c p q * e.a.eval q.val.1 =
    (l-k)*(d.v.eval q.val.1 - q.val.2 + k*d.a.eval q.val.1) := by
  have h := congrArg (Polynomial.eval q.val.1) s.cut
  rw [cut_eval,eval_mul,stem,eval_mul,eval_C,eval_sub,eval_X,eval_C] at h
  unfold gap
  linear_combination -h - u.2 - k*u.1

theorem Step.crossing (s : Step c d p k e) (u : Slope c d q l)
    (h : p.val.1 ≠ q.val.1) (hu : Usable c d q) :
    Usable c e q ↔ l ≠ k := by
  have a := s.compare_a c u
  have b := s.compare_v c u
  constructor
  · rintro t rfl
    rw [sub_self,zero_mul] at a b
    have z := (mul_eq_zero.mp a).resolve_left (gap_ne c h)
    rw [z,mul_zero,sub_zero] at b
    exact t.elim (· z) (· (sub_eq_zero.mp b))
  · intro ne
    by_contra hn
    unfold Usable at hn
    push Not at hn
    rw [hn.1,mul_zero] at b a
    rw [hn.2,sub_self,sub_zero] at b
    have z := (mul_eq_zero.mp b.symm).resolve_left (sub_ne_zero.mpr ne)
    rw [z,mul_zero,add_zero] at a
    exact hu.elim (· z) (· (sub_eq_zero.mp ((mul_eq_zero.mp a.symm).resolve_left
      (sub_ne_zero.mpr ne))))

theorem Step.exchange (s : Step c d p k e) (u : Slope c d q l) (t : Slope c e q m)
    (hu : Usable c d q) : (l-k)*(m+k) = gap c p q := by
  have a := s.compare_a c u
  have b := s.compare_v c u
  have h : (m+k) * e.a.eval q.val.1 =
      d.v.eval q.val.1 - q.val.2 + k*d.a.eval q.val.1 := by
    have r := t.1
    rw [s.line,eval_sub,eval_mul,eval_C,eval_sub] at r
    linear_combination r
  have w := congrArg (Polynomial.eval q.val.1) (s.residual c)
  rw [eval_add,eval_mul,stem,eval_mul,eval_C,eval_sub,eval_X,eval_C,eval_add,
    eval_mul,eval_C,eval_mul,eval_C] at w
  have g : (l-k)*(m+k)*d.a.eval q.val.1 = gap c p q*d.a.eval q.val.1 := by
    unfold gap
    linear_combination t.2 + w - (m+k)*b - k*t.1
  by_cases z : d.a.eval q.val.1 = 0
  · have ne := hu.resolve_left (not_not.mpr z)
    have y := sub_ne_zero.mpr ne
    apply mul_right_cancel₀ y
    rw [z,mul_zero,add_zero] at a h
    linear_combination -(m+k)*a + gap c p q*h
  · exact mul_right_cancel₀ z g

end ThetaSquare.Quintic
