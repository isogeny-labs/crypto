/-
Algebraic core of the Donagi--Livne bigonal trace/norm construction.

The section coordinates are z = v₁v₂ and y = v₁+v₂, where vᵢ² = δᵢ.
Complementary selection (v₁,v₂) ↦ (-v₁,-v₂) fixes z and negates y.
The final two theorems are only the numerical Riemann--Hurwitz corollaries:
their geometric equations are explicit hypotheses, not constructed here from
smooth curves or ramification divisors.
-/
import Mathlib

namespace G3P2Round2.Bigonal

variable {R : Type*} [CommRing R]

/-- The product of the two selected square roots has the norm as its square. -/
theorem section_product_sq (v₁ v₂ δ₁ δ₂ : R)
    (h₁ : v₁ ^ 2 = δ₁) (h₂ : v₂ ^ 2 = δ₂) :
    (v₁ * v₂) ^ 2 = δ₁ * δ₂ := by
  rw [mul_pow, h₁, h₂]

/-- The sum of the two selected square roots satisfies the section equation. -/
theorem section_sum_sq (v₁ v₂ δ₁ δ₂ : R)
    (h₁ : v₁ ^ 2 = δ₁) (h₂ : v₂ ^ 2 = δ₂) :
    (v₁ + v₂) ^ 2 = δ₁ + δ₂ + 2 * (v₁ * v₂) := by
  calc
    (v₁ + v₂) ^ 2 = v₁ ^ 2 + v₂ ^ 2 + 2 * (v₁ * v₂) := by ring
    _ = δ₁ + δ₂ + 2 * (v₁ * v₂) := by rw [h₁, h₂]

/-- Complementary selection on the two points of the input double cover. -/
def complement (v : R × R) : R × R := (-v.1, -v.2)

@[simp] theorem complement_product (v : R × R) :
    (complement v).1 * (complement v).2 = v.1 * v.2 := by
  simp [complement, mul_comm]

@[simp] theorem complement_sum (v : R × R) :
    (complement v).1 + (complement v).2 = -(v.1 + v.2) := by
  simp [complement, add_comm]

@[simp] theorem complement_complement (v : R × R) :
    complement (complement v) = v := by
  simp [complement]

/-- Product of the two candidate section right-hand sides. -/
theorem section_factors_product (S z N : R) (hz : z ^ 2 = N) :
    (S + 2 * z) * (S - 2 * z) = S ^ 2 - 4 * N := by
  calc
    (S + 2 * z) * (S - 2 * z) = S ^ 2 - 4 * z ^ 2 := by ring
    _ = S ^ 2 - 4 * N := by rw [hz]

/-- Numerical genus consequence of a quartic double cover of a genus-zero base.
The Riemann--Hurwitz equation itself is an exposed geometric hypothesis. -/
theorem genus_one_of_quartic_double_cover (g : ℤ)
    (h : 2 * g - 2 = 2 * (2 * 0 - 2) + 4) : g = 1 := by
  omega

/-- Numerical genus consequence of six simple branch points over a genus-one
base. The Riemann--Hurwitz equation is again an exposed hypothesis. -/
theorem genus_four_of_six_point_double_cover (g : ℤ)
    (h : 2 * g - 2 = 2 * (2 * 1 - 2) + 6) : g = 4 := by
  omega

#print axioms section_product_sq
#print axioms section_sum_sq
#print axioms complement_product
#print axioms complement_sum
#print axioms complement_complement
#print axioms section_factors_product
#print axioms genus_one_of_quartic_double_cover
#print axioms genus_four_of_six_point_double_cover

end G3P2Round2.Bigonal
