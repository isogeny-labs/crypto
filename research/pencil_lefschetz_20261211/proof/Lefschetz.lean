import Std
open Lean.Grind
namespace Lefschetz

-- Hidden vertical coordinates x,x' and powers u=x^n, w=x'^n.
-- Multiply both vertical derivative equations by their nonzero coordinate.
theorem onePoint {K : Type} [Field K] (x r u w y t d : K)
    (units : d ≠ 0) (n : d-1 ≠ 0)
    (collision : t*u = t*w)
    (vertical : d*u*x + x + (d-1)*t*y*u = 0)
    (other : d*w*r + r + (d-1)*t*y*w = 0)
    (value : x*(u+1) + t*y*u = r*(w+1) + t*y*w)
    (hx : x ≠ 0) (hr : r ≠ 0) : x = r := by
  have dn := Field.mul_inv_cancel n
  have same : u = w := by
    by_cases ht : t = 0
    · subst t
      have hu := Field.mul_inv_cancel units
      have ix := Field.mul_inv_cancel hx
      have ir := Field.mul_inv_cancel hr
      grind
    · have it := Field.mul_inv_cancel ht
      grind
  subst w
  grind

section Chain
variable {K : Type} [CommRing K]

-- R_i is the residual of X^i B after the first block, b = -qY.
def residual (X b B U : K) : Nat → K
  | 0 => B
  | i+1 => X^i * U + b * residual X b B U i

-- Ordered list of shifted U terms, accumulated from the largest X power.
def chain (X b U : K) (i : Nat) : Nat → K
  | 0 => 0
  | j+1 => X^(i+j) * U + b * chain X b U i j

theorem firstStep (X Y A B q : K) :
    X*B - Y*(A+q*B) = (X*B-Y*A) + (-q*Y)*B := by grind

theorem unwind (X b B U : K) (i j : Nat) :
    residual X b B U (i+j) = b^j * residual X b B U i + chain X b U i j := by
  induction j with
  | zero => simp only [chain, Semiring.pow_zero, Semiring.one_mul, Semiring.add_zero]
  | succ j ih =>
    rw [Nat.add_succ, residual, chain, ih, Semiring.pow_succ]
    grind

-- After clearing the column at X^(d-1), the remainder is a sum
-- of consecutive shifted pivots. Peeling off the first j leaves the last.
theorem lastTerm (X b U : K) (i j : Nat) :
    chain X b U i (j+1) - chain X b U (i+1) j = b^j * (X^i * U) := by
  induction j with
  | zero =>
    simp only [chain, Semiring.pow_zero, Semiring.one_mul,
      Semiring.mul_zero, Semiring.add_zero]
    grind
  | succ j ih =>
    rw [chain, chain.eq_2 X b U (i+1) j,
        show i+1+j = i+(j+1) by omega, Semiring.pow_succ]
    grind

theorem pivotRemainder (X b B U : K) (i j : Nat) :
    residual X b B U (i+(j+1)) - b^(j+1)*residual X b B U i -
      chain X b U (i+1) j = b^j*(X^i * U) := by
  rw [unwind]
  have h := lastTerm X b U i j
  grind
end Chain
end Lefschetz
#print axioms Lefschetz.onePoint
#print axioms Lefschetz.unwind
#print axioms Lefschetz.pivotRemainder
