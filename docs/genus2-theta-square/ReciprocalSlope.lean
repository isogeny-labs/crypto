import SurfaceDimension

/-! At W, t = 1/X and s = Y/X³. The slope k may have a pole,
but tk and k² − lc(f) X have regular expressions. -/
noncomputable section
open Polynomial
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

def backA (d : Datum c) (t : K) := 1 + d.a.coeff 1 * t + d.a.coeff 0 * t^2
def backV (d : Datum c) (t : K) := d.v.coeff 1 + d.v.coeff 0 * t
def backW (d : Datum c) (t : K) :=
  (d.w c).coeff 2 + (d.w c).coeff 1 * t + (d.w c).coeff 0 * t^2

def shortSlope (d : Datum c) (t s : K) :=
  -(s + t^2 * backV c d t) / backA c d t

def squareShift (d : Datum c) (t s : K) :=
  (backW c d t - c.f.leadingCoeff * (d.a.coeff 1 + d.a.coeff 0 * t)
    - 2 * shortSlope c d t s * backV c d t) / backA c d t

variable {t x : K}

theorem backA_eq (d : Datum c) (h : t*x = 1) :
    backA c d t = t^2 * d.a.eval x := by
  have a := congrArg (Polynomial.eval x) (decode_quad c d).symm
  simp only [quad,eval_add,eval_mul,eval_pow,eval_X,eval_C] at a
  change d.a.eval x = d.a.coeff 0 + d.a.coeff 1 * x + x ^ 2 at a
  rw [a,backA]
  linear_combination -(1+t*x+d.a.coeff 1*t)*h

theorem backV_eq (d : Datum c) (h : t*x = 1) :
    backV c d t = t*d.v.eval x := by
  rw [decode_eval,backV]
  linear_combination -d.v.coeff 1*h

theorem backW_eq (d : Datum c) (h : t*x = 1) :
    backW c d t = t^2 * (d.w c).eval x - c.f.leadingCoeff*x := by
  have a := congrArg (Polynomial.eval x) (decode_cube c d).symm
  simp only [cube,eval_add,eval_mul,eval_pow,eval_X,eval_C] at a
  change (d.w c).eval x = (d.w c).coeff 0 + (d.w c).coeff 1 * x +
    (d.w c).coeff 2 * x^2 + c.f.leadingCoeff*x^3 at a
  rw [a,backW]
  linear_combination -((d.w c).coeff 1*t+
    ((d.w c).coeff 2+c.f.leadingCoeff*x)*(1+t*x))*h

variable {p : Aff c} {d : Datum c} {s k : K}

theorem short_eq (h : t*p.val.1 = 1) (y : s = t^3*p.val.2)
    (u : backA c d t ≠ 0) (g : Slope c d p k) : shortSlope c d t s = t*k := by
  rw [shortSlope,div_eq_iff u,backA_eq c _ h,backV_eq c _ h,y]
  linear_combination -(t^3)*g.1

theorem shift_eq (h : t*p.val.1 = 1) (y : s = t^3*p.val.2)
    (u : backA c d t ≠ 0) (g : Slope c d p k) :
    squareShift c d t s = k^2-c.f.leadingCoeff*p.val.1 := by
  have e : (d.w c).eval p.val.1 = 2*k*d.v.eval p.val.1 + k^2*d.a.eval p.val.1 := by
    linear_combination -g.2 - k*g.1
  have l : p.val.1 * backA c d t = p.val.1 + (d.a.coeff 1+d.a.coeff 0*t) := by
    unfold backA
    linear_combination (d.a.coeff 1+d.a.coeff 0*t)*h
  rw [squareShift,div_eq_iff u,short_eq c h y u g,backW_eq c _ h,backV_eq c _ h,
    sub_mul,mul_assoc c.f.leadingCoeff,l,backA_eq c _ h,e]
  ring

end ThetaSquare.Quintic
