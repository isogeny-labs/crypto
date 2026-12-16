/-
C' section-invariant quartic (Donagi--Livne alg-geom/9712027 §6, Thm 5):
algebraic core.

Over a ruling fibre with section discriminants D₁, D₂, D₃ (each δᵢ = vᵢ²),
the 8 Y-lifts of the sections of νπ' quotient by complementation (global
sign flip) into 4 classes. The class invariant e₂ = Y₁Y₂ + Y₁Y₃ + Y₂Y₃
takes the four even-sign values secA, secB, secC, secD below, and the C'
equation is the product quartic

  (Z−A)(Z−B)(Z−C)(Z−D) = Z⁴ − 2σ₂Z² − 8σ₃Z + (σ₂² − 4σ₁σ₃),

with σᵢ = eᵢ(D₁,D₂,D₃). Confirmed symbolically and numerically on every
split fibre over F₄₇ for all 6 candidate pairings (commit 262a205edb,
diagnostic `cprime_section_invariant_recon` in pairing_dictionary.rs).

This file is the ring identity only. The geometric interface — which
discriminants are the section discriminants over the g'ν' : νT' → P¹
fibres, and the genus/ramification consequence — is a native check; see
PROOF_MAP.md for the missing definitions.
-/
import Mathlib

namespace G3P2Round2.CprimeQuartic

variable {R : Type*} [CommRing R]

/-- The four even-sign values of the section invariant
`e₂ = Y₁Y₂ + Y₁Y₃ + Y₂Y₃`, one per complementation class (the global sign
flip identifies each listed value with its negation-invariant complement),
for lifts `vᵢ` with `vᵢ² = δᵢ`. -/
def secA (v₁ v₂ v₃ : R) : R := v₁ * v₂ + v₁ * v₃ + v₂ * v₃
def secB (v₁ v₂ v₃ : R) : R := v₁ * v₂ - v₁ * v₃ - v₂ * v₃
def secC (v₁ v₂ v₃ : R) : R := -v₁ * v₂ + v₁ * v₃ - v₂ * v₃
def secD (v₁ v₂ v₃ : R) : R := -v₁ * v₂ - v₁ * v₃ + v₂ * v₃

theorem secA_add_secB (v₁ v₂ v₃ : R) :
    secA v₁ v₂ v₃ + secB v₁ v₂ v₃ = 2 * v₁ * v₂ := by
  unfold secA secB; ring

theorem secC_add_secD (v₁ v₂ v₃ : R) :
    secC v₁ v₂ v₃ + secD v₁ v₂ v₃ = -(2 * v₁ * v₂) := by
  unfold secC secD; ring

theorem secA_mul_secB (v₁ v₂ v₃ δ₁ δ₂ δ₃ : R)
    (h₁ : v₁ ^ 2 = δ₁) (h₂ : v₂ ^ 2 = δ₂) (h₃ : v₃ ^ 2 = δ₃) :
    secA v₁ v₂ v₃ * secB v₁ v₂ v₃ = δ₁ * δ₂ - δ₃ * (v₁ + v₂) ^ 2 := by
  have e : secA v₁ v₂ v₃ * secB v₁ v₂ v₃ = (v₁ * v₂) ^ 2 - (v₃ * (v₁ + v₂)) ^ 2 := by
    unfold secA secB; ring
  rw [e, mul_pow, mul_pow, h₁, h₂, h₃]

theorem secC_mul_secD (v₁ v₂ v₃ δ₁ δ₂ δ₃ : R)
    (h₁ : v₁ ^ 2 = δ₁) (h₂ : v₂ ^ 2 = δ₂) (h₃ : v₃ ^ 2 = δ₃) :
    secC v₁ v₂ v₃ * secD v₁ v₂ v₃ = δ₁ * δ₂ - δ₃ * (v₁ - v₂) ^ 2 := by
  have e : secC v₁ v₂ v₃ * secD v₁ v₂ v₃ = (v₁ * v₂) ^ 2 - (v₃ * (v₁ - v₂)) ^ 2 := by
    unfold secC secD; ring
  rw [e, mul_pow, mul_pow, h₁, h₂, h₃]

/-- The C' section-invariant quartic: the product over the four even-sign
section classes of `(Z - e₂)` is `Z⁴ - 2σ₂Z² - 8σ₃Z + (σ₂² - 4σ₁σ₃)`,
where σᵢ are the elementary symmetric polynomials in the section
discriminant roots δᵢ = vᵢ². Holds in every commutative ring. -/
theorem cprime_quartic_section_invariant (v₁ v₂ v₃ δ₁ δ₂ δ₃ Z : R)
    (h₁ : v₁ ^ 2 = δ₁) (h₂ : v₂ ^ 2 = δ₂) (h₃ : v₃ ^ 2 = δ₃) :
    (Z - secA v₁ v₂ v₃) * (Z - secB v₁ v₂ v₃) *
      (Z - secC v₁ v₂ v₃) * (Z - secD v₁ v₂ v₃) =
    Z ^ 4 - 2 * (δ₁ * δ₂ + δ₁ * δ₃ + δ₂ * δ₃) * Z ^ 2 -
      8 * (δ₁ * δ₂ * δ₃) * Z +
      ((δ₁ * δ₂ + δ₁ * δ₃ + δ₂ * δ₃) ^ 2 - 4 * (δ₁ + δ₂ + δ₃) * (δ₁ * δ₂ * δ₃)) := by
  have hp₁ : (Z - secA v₁ v₂ v₃) * (Z - secB v₁ v₂ v₃) =
      Z ^ 2 + δ₁ * δ₂ - δ₃ * (δ₁ + δ₂) - 2 * v₁ * v₂ * (Z + δ₃) := by
    have e : (Z - secA v₁ v₂ v₃) * (Z - secB v₁ v₂ v₃) =
        Z ^ 2 - (secA v₁ v₂ v₃ + secB v₁ v₂ v₃) * Z +
          secA v₁ v₂ v₃ * secB v₁ v₂ v₃ := by ring
    rw [e, secA_add_secB v₁ v₂ v₃,
      secA_mul_secB v₁ v₂ v₃ δ₁ δ₂ δ₃ h₁ h₂ h₃]
    have hv : (v₁ + v₂) ^ 2 = δ₁ + δ₂ + 2 * v₁ * v₂ := by
      have sq : (v₁ + v₂) ^ 2 = v₁ ^ 2 + 2 * v₁ * v₂ + v₂ ^ 2 := by ring
      rw [sq, h₁, h₂]; ring
    rw [hv]; ring
  have hp₂ : (Z - secC v₁ v₂ v₃) * (Z - secD v₁ v₂ v₃) =
      Z ^ 2 + δ₁ * δ₂ - δ₃ * (δ₁ + δ₂) + 2 * v₁ * v₂ * (Z + δ₃) := by
    have e : (Z - secC v₁ v₂ v₃) * (Z - secD v₁ v₂ v₃) =
        Z ^ 2 - (secC v₁ v₂ v₃ + secD v₁ v₂ v₃) * Z +
          secC v₁ v₂ v₃ * secD v₁ v₂ v₃ := by ring
    rw [e, secC_add_secD v₁ v₂ v₃,
      secC_mul_secD v₁ v₂ v₃ δ₁ δ₂ δ₃ h₁ h₂ h₃]
    have hv : (v₁ - v₂) ^ 2 = δ₁ + δ₂ - 2 * v₁ * v₂ := by
      have sq : (v₁ - v₂) ^ 2 = v₁ ^ 2 - 2 * v₁ * v₂ + v₂ ^ 2 := by ring
      rw [sq, h₁, h₂]; ring
    rw [hv]; ring
  have hsq : (2 * v₁ * v₂) ^ 2 = 4 * δ₁ * δ₂ := by
    have e : (2 * v₁ * v₂) ^ 2 = 2 ^ 2 * (v₁ * v₂) ^ 2 := by ring
    rw [e, mul_pow, h₁, h₂]; ring
  calc (Z - secA v₁ v₂ v₃) * (Z - secB v₁ v₂ v₃) *
        (Z - secC v₁ v₂ v₃) * (Z - secD v₁ v₂ v₃)
    _ = ((Z - secA v₁ v₂ v₃) * (Z - secB v₁ v₂ v₃)) *
        ((Z - secC v₁ v₂ v₃) * (Z - secD v₁ v₂ v₃)) := by ring
    _ = (Z ^ 2 + δ₁ * δ₂ - δ₃ * (δ₁ + δ₂) - 2 * v₁ * v₂ * (Z + δ₃)) *
        (Z ^ 2 + δ₁ * δ₂ - δ₃ * (δ₁ + δ₂) + 2 * v₁ * v₂ * (Z + δ₃)) := by
          rw [hp₁, hp₂]
    _ = (Z ^ 2 + δ₁ * δ₂ - δ₃ * (δ₁ + δ₂)) ^ 2 -
        (2 * v₁ * v₂) ^ 2 * (Z + δ₃) ^ 2 := by ring
    _ = (Z ^ 2 + δ₁ * δ₂ - δ₃ * (δ₁ + δ₂)) ^ 2 -
        4 * δ₁ * δ₂ * (Z + δ₃) ^ 2 := by rw [hsq]
    _ = Z ^ 4 - 2 * (δ₁ * δ₂ + δ₁ * δ₃ + δ₂ * δ₃) * Z ^ 2 -
        8 * (δ₁ * δ₂ * δ₃) * Z +
        ((δ₁ * δ₂ + δ₁ * δ₃ + δ₂ * δ₃) ^ 2 - 4 * (δ₁ + δ₂ + δ₃) * (δ₁ * δ₂ * δ₃)) := by
          ring

#print axioms cprime_quartic_section_invariant

end G3P2Round2.CprimeQuartic