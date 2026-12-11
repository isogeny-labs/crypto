import Std
open Lean.Grind
namespace Ambient
variable {K : Type} [Field K]

theorem nonzero {a b : K} (ha : a ≠ 0) (hb : b ≠ 0) : a*b ≠ 0 := by
  intro h
  have eq := congrArg (fun x : K => a⁻¹ * x) h
  simp only [← Semiring.mul_assoc, Field.inv_mul_cancel ha, Semiring.one_mul,
    Semiring.mul_zero] at eq
  exact hb eq

theorem divide {a b : K} (hb : b ≠ 0) (eq : a = b) : a/b = 1 := by
  rw [eq, Field.div_eq_mul_inv, Field.mul_inv_cancel hb]

def xcoord (u U V w t : K) := (t - V*w)/(u*(U-V))
def ycoord (v U V w t : K) := (t - U*w)/(v*(V-U))

-- Work in hidden coordinates normalized so the third vector is (0,0,1).
-- N is the unknown generator mixing including the common scalar.
theorem recover (N : K × K → K × K) (inj : Function.Injective N)
    (u v x y s t : K) (n : Nat)
    (hu : u ≠ 0) (hv : v ≠ 0) (sep : u^n ≠ v^n)
    (first : N (x,y) = N (u,v))
    (second : N (s,t) = N (x^(n+1), y^(n+1))) :
    u*(u^n-v^n) ≠ 0 ∧ v*(v^n-u^n) ≠ 0 ∧
    (xcoord u (u^n) (v^n) x s, xcoord u (u^n) (v^n) y t) = (1,0) ∧
    (ycoord v (u^n) (v^n) x s, ycoord v (u^n) (v^n) y t) = (0,1) := by
  obtain ⟨rfl,rfl⟩ := Prod.mk.inj (inj first)
  obtain ⟨rfl,rfl⟩ := Prod.mk.inj (inj second)
  have hx := nonzero hu (show x^n - y^n ≠ 0 by grind)
  have hy := nonzero hv (show y^n - x^n ≠ 0 by grind)
  refine ⟨hx, hy, ?_, ?_⟩
  · unfold xcoord
    apply Prod.ext
    · exact divide hx (by rw [Semiring.pow_succ]; grind)
    · change (y^(n+1) - y^n*y)/(x*(x^n-y^n)) = 0
      rw [Semiring.pow_succ, Field.div_eq_mul_inv]
      grind
  · unfold ycoord
    apply Prod.ext
    · change (x^(n+1) - x^n*x)/(y*(y^n-x^n)) = 0
      rw [Semiring.pow_succ, Field.div_eq_mul_inv]
      grind
    · exact divide hy (by rw [Semiring.pow_succ]; grind)
end Ambient
#print axioms Ambient.recover

namespace Ambient
variable {K : Type} [Field K]

-- Entries of a pair of directions in the hidden frame, grouped by axis.
def relation (a b c e x X y Y z Z : K) : Prop :=
  a*x + c*X = 0 ∧ b*y + e*Y = 0 ∧ a*z + c*Z = 0 ∧ b*z + e*Z = 0

theorem kernelPlane (a b c e x X y Y z Z : K) (det : a*e-b*c ≠ 0)
    (h : relation a b c e x X y Y z Z) : z = 0 ∧ Z = 0 := by
  obtain ⟨_,_,r,s⟩ := h
  constructor
  · apply Classical.byContradiction
    intro hn
    apply nonzero det hn
    grind
  · apply Classical.byContradiction
    intro hn
    apply nonzero det hn
    grind

-- Both components of each displayed pair are available as directions.
-- A nonzero projection on each axis therefore occurs among these pairs.
theorem witnesses (a b c e : K) (det : a*e-b*c ≠ 0) :
    relation a b c e c (-a) 0 0 0 0 ∧ relation a b c e 0 0 e (-b) 0 0 ∧
    (c ≠ 0 ∨ -a ≠ 0) ∧ (e ≠ 0 ∨ -b ≠ 0) := by
  unfold relation
  grind
end Ambient
#print axioms Ambient.kernelPlane
#print axioms Ambient.witnesses
