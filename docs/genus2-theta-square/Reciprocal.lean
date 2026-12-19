import CurveSpace
import Centers
import Mathlib.Algebra.Polynomial.Reverse

/-! The affine ring at infinity inside the same fraction field as the quintic.
The element U = 1/X has order two and V = Y/X³ has order one at W. -/
noncomputable section
open Polynomial QuadraticAlgebra WithZero
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

abbrev xcoord := inc c (i c X)
abbrev recip := (xcoord c)⁻¹
abbrev ordinate := inc c (Y c) * recip c ^ 3

theorem xcoord_ne : xcoord c ≠ 0 := by
  intro e
  have t : atInfinity c (xcoord c) = exp (2 : ℤ) := x_size c
  rw [e,map_zero] at t
  exact exp_ne_zero t.symm

theorem recip_ne : recip c ≠ 0 := inv_ne_zero (xcoord_ne c)

theorem recip_size : atInfinity c (recip c) = exp (-2:ℤ) := by
  rw [recip,xcoord,map_inv₀,x_size,exp_neg]

theorem ord_size : atInfinity c (ordinate c) = exp (-1:ℤ) := by
  rw [ordinate,map_mul,y_size,map_pow,recip_size,← exp_nsmul,← exp_add]
  rfl

def laurent : Subring (FF c) where
  carrier := {f | ∃ n : ℕ, ∃ r : R c, inc c r * recip c ^ n = f}
  one_mem' := ⟨0,1,by simp⟩
  zero_mem' := ⟨0,0,by simp⟩
  neg_mem' := by
    rintro _ ⟨n,r,rfl⟩
    exact ⟨n,-r,by rw [map_neg,neg_mul]⟩
  mul_mem' := by
    rintro _ _ ⟨n,r,rfl⟩ ⟨m,s,rfl⟩
    exact ⟨n+m,r*s,by rw [map_mul,pow_add,mul_mul_mul_comm]⟩
  add_mem' := by
    rintro _ _ ⟨n,r,rfl⟩ ⟨m,s,rfl⟩
    refine ⟨n+m,r*i c X^m+s*i c X^n,?_⟩
    rw [map_add,map_mul,map_mul,map_pow,map_pow,pow_add,add_mul]
    change inc c r*xcoord c^m*(recip c^n*recip c^m) +
      inc c s*xcoord c^n*(recip c^n*recip c^m) = _
    have e (k : ℕ) : xcoord c^k*recip c^k = 1 := by
      rw [← mul_pow,recip,mul_inv_cancel₀ (xcoord_ne c),one_pow]
    rw [mul_mul_mul_comm (inc c r),e,mul_one,mul_comm (recip c^n),
      mul_mul_mul_comm (inc c s),e,mul_one]

def second : Subring (FF c) := laurent c ⊓ (atInfinity c).valuationSubring.toSubring

theorem second_iff (f : FF c) :
    f ∈ second c ↔ f ∈ laurent c ∧ atInfinity c f ≤ 1 := Iff.rfl

theorem base_laurent (a : R c) : inc c a ∈ laurent c := ⟨0,a,by simp⟩

theorem recip_mem : recip c ∈ second c := by
  rw [second_iff,recip_size,← exp_zero,exp_le_exp]
  exact ⟨⟨1,1,by simp⟩,by decide⟩

theorem ordinate_mem : ordinate c ∈ second c := by
  rw [second_iff,ord_size,← exp_zero,exp_le_exp]
  exact ⟨⟨3,Y c,rfl⟩,by decide⟩

def uChart : second c := ⟨_,recip_mem c⟩
def vChart : second c := ⟨_,ordinate_mem c⟩

theorem scaled (a : R c) (n : ℕ) :
    inc c a * recip c^n ∈ second c ↔ atInfinity c (inc c a) ≤ exp (2*(n : ℤ)) := by
  rw [second_iff,and_iff_right (show inc c a * recip c ^ n ∈ laurent c from ⟨n,a,rfl⟩),
    map_mul,map_pow,recip_size,← exp_nsmul,
    show n • (-2:ℤ) = -(2*(n : ℤ)) by rw [nsmul_eq_mul]; ring,exp_neg,
    ← div_eq_mul_inv,div_le_iff₀ (show 0 < exp (2*(n : ℤ)) from pos_of_ne_zero exp_ne_zero),
    one_mul]

theorem scaled_of_degree (a : R c) (n : ℕ) (h : a.norm.natDegree ≤ 2*n) :
    inc c a * recip c ^ n ∈ second c := by
  rw [scaled,atInfinity_inc,size]
  split
  · exact zero_le
  · rw [exp_le_exp]; omega

instance fraction_second : IsFractionRing (second c) (FF c) := by
  apply IsFractionRing.of_field
  intro z
  obtain ⟨a,b,_,h⟩ := IsFractionRing.div_surjective (R c) z
  let n := a.norm.natDegree + b.norm.natDegree
  refine ⟨⟨_,scaled_of_degree c a n (by unfold n; omega)⟩,
    ⟨_,scaled_of_degree c b n (by unfold n; omega)⟩,?_⟩
  change z = inc c a * recip c^n / (inc c b * recip c^n)
  rw [mul_div_mul_right _ _ (pow_ne_zero _ (recip_ne c))]
  exact h.symm

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.fraction_second
