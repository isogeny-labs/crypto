import TranslatePoint

noncomputable section
open Polynomial
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)
variable {d e : Datum c} {p : Aff c} {k : K}

theorem Step.back_cut (s : Step c d p k e) :
    cutPoly c e (-k) = stem c p * d.a := by
  apply mul_left_cancel₀ e.monic.ne_zero
  have h : joinPoly c e (-k) = -joinPoly c d k := by
    unfold joinPoly
    rw [s.line,map_neg]
    ring
  rw [← join_factor,h,neg_sq,s.join]
  ring

theorem cut_eval (d : Datum c) (p : Aff c) (k : K) :
    (cutPoly c d k).eval p.val.1 =
      (d.w c).eval p.val.1 - (2*k*d.v.eval p.val.1 + k^2*d.a.eval p.val.1) := by
  simp [cutPoly]

theorem Step.reverse (s : Step c d p k e) : Step c e (conjugate c p) (-k) d := by
  have t := Step.back_cut c s
  have h : e.v.eval p.val.1 + -k*e.a.eval p.val.1 = - -p.val.2 := by
    rw [s.line,eval_sub,eval_mul,eval_C,eval_sub]
    linear_combination -s.slope.1
  constructor
  · refine ⟨h,?_⟩
    have j := congrArg (Polynomial.eval p.val.1) t
    rw [cut_eval,eval_mul,stem] at j
    simp only [eval_mul,eval_sub,eval_X,eval_C,sub_self,mul_zero,zero_mul] at j
    change -k*(e.v.eval p.val.1 - -p.val.2) = (e.w c).eval p.val.1
    linear_combination -j + k*h
  · exact t
  · rw [s.line,map_neg]
    ring

theorem Step.residual (s : Step c d p k e) :
    e.w c = stem c p * d.a + (C (2*(-k)) * e.v + C ((-k)^2) * e.a) :=
  eq_add_of_sub_eq (Step.back_cut c s)

end ThetaSquare.Quintic
