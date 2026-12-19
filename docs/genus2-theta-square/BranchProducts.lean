import BranchPair

/-! Exact transition factors at two distinct finite branch points. -/
noncomputable section
open Polynomial ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)
variable {p q : Aff c} {d e : Datum c} {k : K}

def tangentValue (p : Aff c) := c.f.derivative.eval p.val.1 / c.f.leadingCoeff

theorem tangentValue_ne (h : p.val.2 = 0) : tangentValue c p ≠ 0 :=
  div_ne_zero (c.simple _ (by rw [← p.property,h]; simp)) (lead_ne c)

theorem branch_reciprocal (s : Step c d p k e) (h : p.val.2 = 0) :
    rootAt c p.val.1 d * rootAt c p.val.1 e = tangentValue c p := by
  have a : (joinPoly c d k).eval p.val.1 = 0 := by
    rw [joinPoly,eval_add,eval_mul,eval_C,s.slope.1,h,neg_zero]
  have b := join_factor c d k
  rw [s.cut] at b
  have j := congrArg (fun f : K[X] => f.derivative.eval p.val.1) b
  simp only [map_sub,derivative_pow,derivative_mul,stem,derivative_X,
    derivative_C,eval_add,eval_mul,eval_sub,eval_C,eval_X,
    show 2 - 1 = (1 : ℕ) by decide,pow_one,a,sub_self,mul_zero,zero_mul,add_zero,zero_add,
    sub_zero,mul_one] at j
  rw [tangentValue,eq_div_iff (lead_ne c),j,rootAt,rootAt]
  ring

def crossValue (p q : Aff c) (d : Datum c) :=
  (rootAt c p.val.1 d * tailAt c q.val.1 d + rootAt c q.val.1 d * tailAt c p.val.1 d +
    2 * valueAt c p.val.1 d * valueAt c q.val.1 d) / gap c p q

theorem cross_flip (p q : Aff c) (d : Datum c) :
    crossValue c q p d = -crossValue c p q d := by
  rw [crossValue,crossValue,show gap c q p = -gap c p q by unfold gap; ring,div_neg]
  congr 2
  ring

theorem branch_cross (s : Step c d p k e) (h : p.val.2 = 0)
    (n : p.val.1 ≠ q.val.1) :
    rootAt c p.val.1 d * rootAt c q.val.1 e = crossValue c p q d := by
  have w := congrArg (Polynomial.eval q.val.1) s.cut
  rw [cutPoly,stem,eval_sub,eval_add,eval_mul,eval_mul,eval_C,eval_C,eval_mul,eval_mul,
    eval_C,eval_sub,eval_X,eval_C] at w
  have a := s.slope.1
  have b := s.slope.2
  rw [h,neg_zero] at a
  rw [h,sub_zero] at b
  rw [crossValue,eq_div_iff (gap_ne c n)]
  unfold rootAt tailAt valueAt gap
  linear_combination -d.a.eval p.val.1 * w -
    (2 * d.v.eval q.val.1 + k * d.a.eval q.val.1) * a + d.a.eval q.val.1 * b

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.branch_reciprocal
#print axioms ThetaSquare.Quintic.branch_cross
