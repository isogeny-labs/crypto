import Std
open Lean.Grind
namespace Crossed
variable {K : Type} [Field K]

theorem nz {a b : K} (ha : a ≠ 0) (hb : b ≠ 0) : a*b ≠ 0 := by
  intro h
  have eq := congrArg (fun x : K => a⁻¹ * x) h
  simp only [← Semiring.mul_assoc, Field.inv_mul_cancel ha, Semiring.one_mul,
    Semiring.mul_zero] at eq
  exact hb eq

theorem cancel {a b : K} (ha : a ≠ 0) (h : a*b = 0) : b = 0 := by
  apply Classical.byContradiction
  exact fun hb => nz ha hb h

-- In the pencil A + tB the critical value after clearing d has
-- the form n*(y+t*x)+c, where c=d*t*v and n=d-1 in the field.
theorem collision (x y t n d c u w : K) (k : Nat)
    (hx : x ≠ 0) (hy : y ≠ 0) (ht : t ≠ 0) (hn : n ≠ 0)
    (slope : t = -(d*x^k))
    (first : n*(y+t*x)+c = 0)
    (other : n*(w*y+t*(u*x))+c = 0)
    (distinct : u ≠ 1 ∨ w ≠ 1) :
    u ≠ 1 ∧ w ≠ 1 ∧ d*(u-1)*x^(k+2) = (x*y)*(w-1) := by
  have diff := cancel hn (show n*((w-1)*y + t*x*(u-1)) = 0 by grind)
  have hu : u ≠ 1 := by
    intro h
    have := cancel hy (show y*(w-1) = 0 by grind)
    grind
  have hw : w ≠ 1 := by
    intro h
    have := cancel (nz ht hx) (show t*x*(u-1) = 0 by grind)
    grind
  refine ⟨hu,hw,?_⟩
  rw [Semiring.pow_succ, Semiring.pow_succ]
  grind

-- The columns q and r of any nonzero derivative relation in hidden
-- coordinates satisfy [q r] M = [0 -s; s 0] in their first two rows.
theorem plane (a b c e x X y Y z Z s : K)
    (det : a*e-b*c ≠ 0)
    (ax : a*x+c*X = 0) (bx : b*x+e*X = -s)
    (ay : a*y+c*Y = s) (byy : b*y+e*Y = 0)
    (az : a*z+c*Z = 0) (bz : b*z+e*Z = 0)
    (live : x ≠ 0 ∨ X ≠ 0 ∨ y ≠ 0 ∨ Y ≠ 0 ∨ z ≠ 0 ∨ Z ≠ 0) :
    z = 0 ∧ Z = 0 ∧ x*Y-X*y ≠ 0 := by
  have hz := cancel det (show (a*e-b*c)*z = 0 by grind)
  have hZ := cancel det (show (a*e-b*c)*Z = 0 by grind)
  have hs : s ≠ 0 := by
    intro h
    have := cancel det (show (a*e-b*c)*x = 0 by grind)
    have := cancel det (show (a*e-b*c)*X = 0 by grind)
    have := cancel det (show (a*e-b*c)*y = 0 by grind)
    have := cancel det (show (a*e-b*c)*Y = 0 by grind)
    grind
  refine ⟨hz,hZ,?_⟩
  intro eq
  have id : (x*Y-X*y)*(a*e-b*c) =
      (a*x+c*X)*(b*y+e*Y)-(b*x+e*X)*(a*y+c*Y) := by grind
  rw [eq, ax, byy, bx, ay] at id
  apply nz hs hs
  grind

theorem powNZ {x : K} (h : x ≠ 0) (d : Nat) : x^d ≠ 0 := by
  induction d with
  | zero => rw [Semiring.pow_zero]; exact Ne.symm Field.zero_ne_one
  | succ d ih => rw [Semiring.pow_succ]; exact nz ih h

-- Coordinates of the two solves, with the common scale absorbed into N.
theorem axes (N : K × K → K × K) (inj : Function.Injective N)
    (v x y r s : K) (d : Nat) (hv : v ≠ 0) (hd : 0 < d)
    (first : N (y,x) = N (0,v))
    (second : N (s,r) = N (x^d,y^d)) :
    x = v ∧ y = 0 ∧ r = 0 ∧ s = v^d ∧ x*s-y*r ≠ 0 := by
  obtain ⟨hy,hx⟩ := Prod.mk.inj (inj first)
  obtain ⟨hs,hr⟩ := Prod.mk.inj (inj second)
  have h : y^d = 0 := by
    cases d with
    | zero => omega
    | succ k => rw [hy, Semiring.pow_succ, Semiring.mul_zero]
  rw [h] at hr
  rw [hx] at hs
  refine ⟨hx,hy,hr,hs,?_⟩
  rw [hx, hy, hs]
  have := nz hv (powNZ hv d)
  grind
end Crossed
#print axioms Crossed.collision
#print axioms Crossed.plane
#print axioms Crossed.axes
