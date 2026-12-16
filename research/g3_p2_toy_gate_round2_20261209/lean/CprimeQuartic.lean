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

/-- Elementary symmetric functions σ₁, σ₂, σ₃ of three section
discriminants δ₁, δ₂, δ₃. -/
def sig1 (δ₁ δ₂ δ₃ : R) : R := δ₁ + δ₂ + δ₃
def sig2 (δ₁ δ₂ δ₃ : R) : R := δ₁ * δ₂ + δ₁ * δ₃ + δ₂ * δ₃
def sig3 (δ₁ δ₂ δ₃ : R) : R := δ₁ * δ₂ * δ₃

/-- Discriminant of the depressed quartic `Z⁴ + pZ² + qZ + r`, the formula
`trigonal_true_discriminant` uses (verified on `x⁴ − 1`: Δ = −256). -/
def depressedDiscr (p q r : R) : R :=
  16 * p ^ 4 * r - 4 * p ^ 3 * q ^ 2 - 128 * p ^ 2 * r ^ 2 +
    144 * p * q ^ 2 * r - 27 * q ^ 4 + 256 * r ^ 3

/-- The section-space lift relations of the C' section cover X̃ (DL §3/§6):
for lifts `Yᵢ` with `Yᵢ² = δᵢ`, the slot-symmetric functions
`sY = Y₁+Y₂+Y₃`, `Z = e₂ = Y₁Y₂+Y₁Y₃+Y₂Y₃`, `m = Y₁Y₂Y₃` satisfy
`sY² = σ₁ + 2Z`, `m² = σ₃`, and `2·(sY·m) = Z² − σ₂`. These are the
relations that make `F(X̃) = k(t)(sY, Z, m)` (m = W/sY from the third
relation, so a degree-8 extension) with `ι : sY ↦ −sY, Z ↦ Z, m ↦ −m`,
hence `F(C') = F(X̃)^ι = k(t)(Z)` and `[F(C'):k(t)] = 4 = deg f'` — the
section-space resolution of the DL §6 obstruction (session log
2026-12-16T21:30Z). -/
theorem section_space_lift_relations (Y₁ Y₂ Y₃ δ₁ δ₂ δ₃ : R)
    (h₁ : Y₁ ^ 2 = δ₁) (h₂ : Y₂ ^ 2 = δ₂) (h₃ : Y₃ ^ 2 = δ₃) :
    (Y₁ + Y₂ + Y₃) ^ 2 = (δ₁ + δ₂ + δ₃) +
        2 * (Y₁ * Y₂ + Y₁ * Y₃ + Y₂ * Y₃) ∧
      (Y₁ * Y₂ * Y₃) ^ 2 = δ₁ * δ₂ * δ₃ ∧
      2 * ((Y₁ + Y₂ + Y₃) * (Y₁ * Y₂ * Y₃)) =
        (Y₁ * Y₂ + Y₁ * Y₃ + Y₂ * Y₃) ^ 2 -
          (δ₁ * δ₂ + δ₁ * δ₃ + δ₂ * δ₃) := by
  refine ⟨?_, ?_, ?_⟩
  · rw [← h₁, ← h₂, ← h₃]; ring
  · rw [← h₁, ← h₂, ← h₃]; ring
  · rw [← h₁, ← h₂, ← h₃]; ring

/-- Discriminant of the C' section-invariant quartic
`Z⁴ − 2σ₂Z² − 8σ₃Z + (σ₂² − 4σ₁σ₃)` (depressed quartic with
`p = −2σ₂`, `q = −8σ₃`, `r = σ₂² − 4σ₁σ₃`) equals
`2¹²·σ₃²·[(δ₁−δ₂)(δ₁−δ₃)(δ₂−δ₃)]²`. This pins the branch values of the
C' cover `{Q=0} → P¹(t)`: the discriminant vanishes exactly at the node
images (σ₃ = D₁D₂D₃ = 0, the 3 type-(2,2) branch values) and at the
coincidences δᵢ = δⱼ. Verified numerically on D=(1,2,3): 589824 both
ways, and on six integer triples incl. two degenerate ones. -/
theorem cprime_quartic_discriminant (δ₁ δ₂ δ₃ : R) :
    depressedDiscr (-2 * sig2 δ₁ δ₂ δ₃) (-8 * sig3 δ₁ δ₂ δ₃)
      ((sig2 δ₁ δ₂ δ₃) ^ 2 - 4 * sig1 δ₁ δ₂ δ₃ * sig3 δ₁ δ₂ δ₃) =
    2 ^ 12 * (sig3 δ₁ δ₂ δ₃) ^ 2 *
      ((δ₁ - δ₂) * (δ₁ - δ₃) * (δ₂ - δ₃)) ^ 2 := by
  simp only [depressedDiscr, sig1, sig2, sig3]
  ring

#print axioms cprime_quartic_section_invariant
#print axioms section_space_lift_relations
#print axioms cprime_quartic_discriminant

end G3P2Round2.CprimeQuartic