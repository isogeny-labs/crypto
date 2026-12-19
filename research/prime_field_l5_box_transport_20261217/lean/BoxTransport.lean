/-
  BoxTransport.lean — Lean 4.35.0, zero external dependencies, no `sorry`, no `native_decide`.

  Formalises the algebraic translation-map structure for Experiment L5
  (Box transport by translation on a short Weierstrass elliptic curve `E : y² = x³ + A x + B`).

  Main results proved:
  1. Cleared-denominator polynomial identities in `ℤ[A, B, xP, yP, xS, yS]` (hence valid in
     every commutative ring and every finite field `F_p`):
     - `chord_x_cleared`: on `E`, `(yP - yS)² - (xP + xS)(xP - xS)² = (xP xS + A)(xP + xS) + 2B - 2 yP yS`.
     - `chord_neg_x_cleared`: replacing `P = (xP, yP)` by `-P = (xP, -yP)` flips the sign of `2 yP yS`.
     - `sign_decomposition_cleared`: for any sign `σ`, the numerator splits into the pure
       degree-2 polynomial `xMidNum A B xP xS = (xP xS + A)(xP + xS) + 2B` in `xP` plus `-2 σ yS yP`.
     - `vieta_sum_cleared`, `vieta_diff_cleared`, `vieta_prod_cleared`: Vieta relations for the
       two sign branches `x(P + S)` and `x(-P + S)`, including the exact `(xP - xS)²` factorisation
       of the product numerator `xAddNum * xSubNum = (xP - xS)² * ((xP xS - A)² - 4B(xP + xS))`.
  2. Division-form rational-map theorems over an arbitrary field `CommField F`:
     - `sub_sq_ne_zero`: `xP ≠ xS → (xP - xS)² ≠ 0`.
     - `xAddF_eq_mobius_plus_sign`: when `xP ≠ xS` and `P, S ∈ E(F)`,
       `x(P + S) = (((xP xS + A)(xP + xS) + 2B) - 2 yS yP) / (xP - xS)²`,
       explicitly expressing translation by `S` on the x-line as a degree-2/degree-2 Möbius-like
       rational map in `xP` composed with the sign choice `±yP`.
     - `xAddF_pair_sum`: `x(P + S) + x(-P + S) = 2 ((xP xS + A)(xP + xS) + 2B) / (xP - xS)²`.
-/

namespace BoxTransport

-- ============================================================================
-- Part 1: Cleared-denominator polynomial identities over `Int`
-- ============================================================================

/-- Midpoint numerator `(xP xS + A)(xP + xS) + 2B`, independent of `yP, yS`. -/
def xMidNum (A B xP xS : Int) : Int :=
  (xP * xS + A) * (xP + xS) + 2 * B

/-- Cleared numerator of `x(P + S)` on `y² = x³ + A x + B`. -/
def xAddNum (A B xP yP xS yS : Int) : Int :=
  xMidNum A B xP xS - 2 * yP * yS

/-- Cleared numerator of `x(-P + S)` on `y² = x³ + A x + B`. -/
def xSubNum (A B xP yP xS yS : Int) : Int :=
  xMidNum A B xP xS + 2 * yP * yS

/-- Common denominator `(xP - xS)²` of the chord addition x-coordinate. -/
def xDen (xP xS : Int) : Int :=
  (xP - xS) ^ 2

/-- Cleared-denominator chord formula for `x(P + S)` on `y² = x³ + A x + B`:
    the cubic terms `xP³` and `xS³` cancel identically. -/
theorem chord_x_cleared (A B xP yP xS yS : Int)
    (hP : yP ^ 2 = xP ^ 3 + A * xP + B)
    (hS : yS ^ 2 = xS ^ 3 + A * xS + B) :
    (yP - yS) ^ 2 - (xP + xS) * xDen xP xS = xAddNum A B xP yP xS yS := by
  unfold xDen xAddNum xMidNum
  have h1 : (yP - yS) ^ 2 = yP ^ 2 - 2 * yP * yS + yS ^ 2 := by grind
  rw [h1, hP, hS]
  grind

/-- Cleared-denominator chord formula for `x(-P + S)`. -/
theorem chord_neg_x_cleared (A B xP yP xS yS : Int)
    (hP : yP ^ 2 = xP ^ 3 + A * xP + B)
    (hS : yS ^ 2 = xS ^ 3 + A * xS + B) :
    ((-yP) - yS) ^ 2 - (xP + xS) * xDen xP xS = xSubNum A B xP yP xS yS := by
  unfold xDen xSubNum xMidNum
  have h1 : ((-yP) - yS) ^ 2 = yP ^ 2 + 2 * yP * yS + yS ^ 2 := by grind
  rw [h1, hP, hS]
  grind

/-- Decomposition into the pure x-rational midpoint plus the sign-choice term `-2 σ yS yP`. -/
theorem sign_decomposition_cleared (A B xP yP xS yS σ : Int) :
    xAddNum A B xP (σ * yP) xS yS = xMidNum A B xP xS - 2 * σ * yS * yP := by
  unfold xAddNum xMidNum
  grind

/-- Vieta sum of the two sign branches is purely rational in `xP` (independent of `yP, yS`). -/
theorem vieta_sum_cleared (A B xP yP xS yS : Int) :
    xAddNum A B xP yP xS yS + xSubNum A B xP yP xS yS = 2 * xMidNum A B xP xS := by
  unfold xAddNum xSubNum xMidNum
  grind

/-- Vieta difference of the two sign branches is linear in `yP`. -/
theorem vieta_diff_cleared (A B xP yP xS yS : Int) :
    xAddNum A B xP yP xS yS - xSubNum A B xP yP xS yS = -4 * yS * yP := by
  unfold xAddNum xSubNum xMidNum
  grind

/-- Vieta product of the two sign branches: `(xP - xS)²` divides `xAddNum * xSubNum`
    on the curve, yielding the symmetric quotient `(xP xS - A)² - 4B(xP + xS)`. -/
theorem vieta_prod_cleared (A B xP yP xS yS : Int)
    (hP : yP ^ 2 = xP ^ 3 + A * xP + B)
    (hS : yS ^ 2 = xS ^ 3 + A * xS + B) :
    xAddNum A B xP yP xS yS * xSubNum A B xP yP xS yS =
      xDen xP xS * ((xP * xS - A) ^ 2 - 4 * B * (xP + xS)) := by
  unfold xAddNum xSubNum xMidNum xDen
  have hdiff :
      ((xP * xS + A) * (xP + xS) + 2 * B - 2 * yP * yS) *
        ((xP * xS + A) * (xP + xS) + 2 * B + 2 * yP * yS) =
      ((xP * xS + A) * (xP + xS) + 2 * B) ^ 2 - 4 * (yP ^ 2) * (yS ^ 2) := by
    grind
  rw [hdiff, hP, hS]
  grind

-- ============================================================================
-- Part 2: Division-form rational-map identities over an arbitrary field `F`
-- ============================================================================

/-- Minimal self-contained commutative field interface (no external library dependency). -/
class CommField (F : Type) where
  zero : F
  one : F
  add : F → F → F
  neg : F → F
  mul : F → F → F
  inv : F → F
  add_assoc : ∀ a b c : F, add (add a b) c = add a (add b c)
  add_comm : ∀ a b : F, add a b = add b a
  zero_add : ∀ a : F, add zero a = a
  add_left_neg : ∀ a : F, add (neg a) a = zero
  mul_assoc : ∀ a b c : F, mul (mul a b) c = mul a (mul b c)
  mul_comm : ∀ a b : F, mul a b = mul b a
  one_mul : ∀ a : F, mul one a = a
  left_distrib : ∀ a b c : F, mul a (add b c) = add (mul a b) (mul a c)
  mul_inv_cancel : ∀ a : F, a ≠ zero → mul a (inv a) = one
  zero_ne_one : zero ≠ one

section FieldResults

variable {F : Type} [CommField F]

local notation "𝟎" => CommField.zero (F := F)
local notation "𝟏" => CommField.one (F := F)
local infixl:65 " ⊞ " => CommField.add
local prefix:75 "⊖" => CommField.neg
local infixl:70 " ⊗ " => CommField.mul
local postfix:80 "⁻¹" => CommField.inv

def fsub (a b : F) : F := a ⊞ (⊖b)
local infixl:65 " ⊟ " => fsub

def two : F := 𝟏 ⊞ 𝟏

private theorem add_zero_f (a : F) : a ⊞ 𝟎 = a := by
  rw [CommField.add_comm, CommField.zero_add]

private theorem add_right_neg_f (a : F) : a ⊞ (⊖a) = 𝟎 := by
  rw [CommField.add_comm, CommField.add_left_neg]

private theorem mul_one_f (a : F) : a ⊗ 𝟏 = a := by
  rw [CommField.mul_comm, CommField.one_mul]

private theorem right_distrib_f (a b c : F) : (a ⊞ b) ⊗ c = (a ⊗ c) ⊞ (b ⊗ c) := by
  rw [CommField.mul_comm, CommField.left_distrib, CommField.mul_comm c a, CommField.mul_comm c b]

private theorem add_left_cancel_f {a b c : F} (h : a ⊞ b = a ⊞ c) : b = c := by
  have h1 : (⊖a) ⊞ (a ⊞ b) = (⊖a) ⊞ (a ⊞ c) := congrArg (CommField.add (⊖a)) h
  rw [← CommField.add_assoc, ← CommField.add_assoc, CommField.add_left_neg,
      CommField.zero_add, CommField.zero_add] at h1
  exact h1

private theorem mul_zero_f (a : F) : a ⊗ 𝟎 = 𝟎 := by
  have h : (a ⊗ 𝟎) ⊞ (a ⊗ 𝟎) = (a ⊗ 𝟎) ⊞ 𝟎 := by
    rw [← CommField.left_distrib, add_zero_f, add_zero_f]
  exact add_left_cancel_f h

private theorem neg_eq_of_add_eq_zero {a b : F} (h : a ⊞ b = 𝟎) : b = ⊖a := by
  have h1 : a ⊞ b = a ⊞ (⊖a) := by rw [h, add_right_neg_f]
  exact add_left_cancel_f h1

private theorem mul_neg_f (a b : F) : a ⊗ (⊖b) = ⊖(a ⊗ b) := by
  apply neg_eq_of_add_eq_zero
  rw [← CommField.left_distrib, add_right_neg_f, mul_zero_f]

private theorem neg_mul_f (a b : F) : (⊖a) ⊗ b = ⊖(a ⊗ b) := by
  rw [CommField.mul_comm, mul_neg_f, CommField.mul_comm]

private theorem neg_neg_f (a : F) : ⊖(⊖a) = a := by
  symm
  apply neg_eq_of_add_eq_zero
  exact CommField.add_left_neg a

private theorem neg_add_f (a b : F) : ⊖(a ⊞ b) = (⊖a) ⊞ (⊖b) := by
  symm
  apply neg_eq_of_add_eq_zero
  calc
    (a ⊞ b) ⊞ ((⊖a) ⊞ (⊖b))
        = (a ⊞ (⊖a)) ⊞ (b ⊞ (⊖b)) := by
          rw [CommField.add_assoc, ← CommField.add_assoc b, CommField.add_comm b (⊖a),
              CommField.add_assoc (⊖a), ← CommField.add_assoc a]
    _ = 𝟎 ⊞ 𝟎 := by rw [add_right_neg_f, add_right_neg_f]
    _ = 𝟎 := CommField.zero_add 𝟎

private theorem sub_ne_zero_of_ne {a b : F} (h : a ≠ b) : (a ⊟ b) ≠ 𝟎 := by
  intro h0
  apply h
  have h1 : (a ⊟ b) ⊞ b = 𝟎 ⊞ b := congrArg (fun z => z ⊞ b) h0
  unfold fsub at h1
  rw [CommField.add_assoc, CommField.add_left_neg, add_zero_f, CommField.zero_add] at h1
  exact h1

private theorem mul_ne_zero_f {a b : F} (ha : a ≠ 𝟎) (hb : b ≠ 𝟎) : a ⊗ b ≠ 𝟎 := by
  intro h0
  apply hb
  have h1 : (a⁻¹) ⊗ (a ⊗ b) = (a⁻¹) ⊗ 𝟎 := congrArg (CommField.mul (a⁻¹)) h0
  rw [← CommField.mul_assoc, CommField.mul_comm (a⁻¹) a, CommField.mul_inv_cancel a ha,
      CommField.one_mul, mul_zero_f] at h1
  exact h1

/-- When `xP ≠ xS`, the denominator `(xP - xS)²` is nonzero in any field `F`. -/
theorem sub_sq_ne_zero {xP xS : F} (h : xP ≠ xS) :
    (xP ⊟ xS) ⊗ (xP ⊟ xS) ≠ 𝟎 :=
  mul_ne_zero_f (sub_ne_zero_of_ne h) (sub_ne_zero_of_ne h)

private theorem inv_mul_inv_f {a b : F} (ha : a ≠ 𝟎) (hb : b ≠ 𝟎) :
    (a ⊗ b)⁻¹ = a⁻¹ ⊗ b⁻¹ := by
  have hab : a ⊗ b ≠ 𝟎 := mul_ne_zero_f ha hb
  have hmul : (a ⊗ b) ⊗ (a⁻¹ ⊗ b⁻¹) = 𝟏 := by
    calc
      (a ⊗ b) ⊗ (a⁻¹ ⊗ b⁻¹)
          = (a ⊗ a⁻¹) ⊗ (b ⊗ b⁻¹) := by
            rw [CommField.mul_assoc, ← CommField.mul_assoc b, CommField.mul_comm b (a⁻¹),
                CommField.mul_assoc (a⁻¹), ← CommField.mul_assoc a]
      _ = 𝟏 ⊗ 𝟏 := by rw [CommField.mul_inv_cancel a ha, CommField.mul_inv_cancel b hb]
      _ = 𝟏 := CommField.one_mul 𝟏
  have h1 : (a ⊗ b)⁻¹ ⊗ ((a ⊗ b) ⊗ (a⁻¹ ⊗ b⁻¹)) = (a ⊗ b)⁻¹ ⊗ 𝟏 :=
    congrArg (CommField.mul ((a ⊗ b)⁻¹)) hmul
  rw [← CommField.mul_assoc, CommField.mul_comm ((a ⊗ b)⁻¹) (a ⊗ b),
      CommField.mul_inv_cancel (a ⊗ b) hab, CommField.one_mul, mul_one_f] at h1
  exact h1.symm

/-- Affine chord-addition x-coordinate `x(P + S) = ((yP - yS)/(xP - xS))² - xP - xS` over `F`. -/
def xAddF (xP yP xS yS : F) : F :=
  (((yP ⊟ yS) ⊗ (xP ⊟ xS)⁻¹) ⊗ ((yP ⊟ yS) ⊗ (xP ⊟ xS)⁻¹)) ⊟ xP ⊟ xS

/-- Pure x-rational midpoint numerator `(xP xS + A)(xP + xS) + 2B` over `F`. -/
def xMidNumF (A B xP xS : F) : F :=
  ((xP ⊗ xS ⊞ A) ⊗ (xP ⊞ xS)) ⊞ (two ⊗ B)

/-- Cleared numerator of `x(P + S)` over `F`: `xMidNumF - 2 yS yP`. -/
def xAddNumF (A B xP yP xS yS : F) : F :=
  xMidNumF A B xP xS ⊟ (two ⊗ yS ⊗ yP)

/-- On-curve predicate `y² = x³ + A x + B` over `F`. -/
def OnCurve (A B x y : F) : Prop :=
  y ⊗ y = (x ⊗ x ⊗ x) ⊞ (A ⊗ x) ⊞ B

private theorem sub_sq_expand (a b : F) :
    (a ⊞ (⊖b)) ⊗ (a ⊞ (⊖b)) = ((a ⊗ a) ⊞ (b ⊗ b)) ⊞ (⊖((a ⊗ b) ⊞ (a ⊗ b))) := by
  rw [CommField.left_distrib, right_distrib_f, right_distrib_f,
      mul_neg_f, neg_mul_f, mul_neg_f, neg_mul_f, neg_neg_f,
      neg_add_f, CommField.mul_comm b a]
  have hswap : ∀ u v w t : F, (u ⊞ v) ⊞ (w ⊞ t) = (u ⊞ t) ⊞ (v ⊞ w) := by
    intro u v w t
    rw [CommField.add_assoc u v, CommField.add_comm w t, ← CommField.add_assoc v t w,
        CommField.add_comm v t, CommField.add_assoc t v w, ← CommField.add_assoc u t]
  exact hswap (a ⊗ a) (⊖(a ⊗ b)) (⊖(a ⊗ b)) (b ⊗ b)

private theorem xAddF_eq_div (xP yP xS yS : F) (hne : xP ≠ xS) :
    xAddF xP yP xS yS =
      (((yP ⊟ yS) ⊗ (yP ⊟ yS)) ⊟ ((xP ⊞ xS) ⊗ ((xP ⊟ xS) ⊗ (xP ⊟ xS))))
        ⊗ ((xP ⊟ xS) ⊗ (xP ⊟ xS))⁻¹ := by
  have hd : xP ⊟ xS ≠ 𝟎 := sub_ne_zero_of_ne hne
  have hd2 : (xP ⊟ xS) ⊗ (xP ⊟ xS) ≠ 𝟎 := mul_ne_zero_f hd hd
  have hinv : ((xP ⊟ xS) ⊗ (xP ⊟ xS))⁻¹ = (xP ⊟ xS)⁻¹ ⊗ (xP ⊟ xS)⁻¹ := inv_mul_inv_f hd hd
  have hrhs :
      (((yP ⊟ yS) ⊗ (yP ⊟ yS)) ⊟ ((xP ⊞ xS) ⊗ ((xP ⊟ xS) ⊗ (xP ⊟ xS))))
        ⊗ ((xP ⊟ xS) ⊗ (xP ⊟ xS))⁻¹ =
      (((yP ⊟ yS) ⊗ (yP ⊟ yS)) ⊗ ((xP ⊟ xS)⁻¹ ⊗ (xP ⊟ xS)⁻¹)) ⊞ (⊖(xP ⊞ xS)) := by
    unfold fsub at hd2 hinv ⊢
    rw [right_distrib_f, neg_mul_f, CommField.mul_assoc (xP ⊞ xS),
        CommField.mul_inv_cancel _ hd2, mul_one_f, hinv]
  rw [hrhs]
  unfold xAddF
  have hlam :
      ((yP ⊟ yS) ⊗ (xP ⊟ xS)⁻¹) ⊗ ((yP ⊟ yS) ⊗ (xP ⊟ xS)⁻¹) =
      ((yP ⊟ yS) ⊗ (yP ⊟ yS)) ⊗ ((xP ⊟ xS)⁻¹ ⊗ (xP ⊟ xS)⁻¹) := by
    rw [CommField.mul_assoc, ← CommField.mul_assoc ((xP ⊟ xS)⁻¹),
        CommField.mul_comm ((xP ⊟ xS)⁻¹) (yP ⊟ yS),
        CommField.mul_assoc (yP ⊟ yS), ← CommField.mul_assoc (yP ⊟ yS)]
  rw [hlam]
  unfold fsub
  rw [neg_add_f, CommField.add_assoc]

/-- Division-form rational-map theorem over any field `F`:
    for `P = (xP, yP)` and `S = (xS, yS)` on `E : y² = x³ + A x + B` with `xP ≠ xS`,
    `x(P + S) = (xMidNumF(xP, xS) - 2 yS yP) / (xP - xS)²`,
    expressly separating the degree-2/degree-2 Möbius-like rational map in `xP`
    from the sign-choice term `± 2 yS yP / (xP - xS)²`. -/
theorem xAddF_eq_mobius_plus_sign (A B xP yP xS yS : F)
    (hP : OnCurve A B xP yP) (hS : OnCurve A B xS yS) (hne : xP ≠ xS) :
    xAddF xP yP xS yS =
      xAddNumF A B xP yP xS yS ⊗ ((xP ⊟ xS) ⊗ (xP ⊟ xS))⁻¹ := by
  rw [xAddF_eq_div xP yP xS yS hne]
  apply congrArg (fun z => z ⊗ ((xP ⊟ xS) ⊗ (xP ⊟ xS))⁻¹)
  unfold xAddNumF xMidNumF fsub two
  unfold OnCurve at hP hS
  have hy : (yP ⊞ (⊖yS)) ⊗ (yP ⊞ (⊖yS)) =
      ((yP ⊗ yP) ⊞ (yS ⊗ yS)) ⊞ (⊖(((𝟏 ⊞ 𝟏) ⊗ yS) ⊗ yP)) := by
    rw [sub_sq_expand yP yS, right_distrib_f 𝟏 𝟏 yS, CommField.one_mul,
        right_distrib_f yS yS yP, CommField.mul_comm yS yP]
  have hx :
      (xP ⊞ xS) ⊗ ((xP ⊞ (⊖xS)) ⊗ (xP ⊞ (⊖xS))) =
      ((xP ⊗ xP ⊗ xP) ⊞ (xS ⊗ xS ⊗ xS)) ⊞ (⊖((xP ⊗ xS) ⊗ (xP ⊞ xS))) := by
    rw [sub_sq_expand xP xS, CommField.left_distrib, mul_neg_f,
        CommField.left_distrib (xP ⊞ xS) (xP ⊗ xP) (xS ⊗ xS),
        right_distrib_f xP xS (xP ⊗ xP), right_distrib_f xP xS (xS ⊗ xS),
        CommField.left_distrib (xP ⊞ xS) (xP ⊗ xS) (xP ⊗ xS), neg_add_f]
    have hmid : (xS ⊗ (xP ⊗ xP)) ⊞ (xP ⊗ (xS ⊗ xS)) = (xP ⊗ xS) ⊗ (xP ⊞ xS) := by
      rw [CommField.left_distrib (xP ⊗ xS) xP xS,
          CommField.mul_comm (xP ⊗ xS) xP, ← CommField.mul_assoc xP xP xS,
          CommField.mul_comm (xP ⊗ xP) xS, CommField.mul_assoc xP xS xS]
    have hcomm : (xP ⊞ xS) ⊗ (xP ⊗ xS) = (xP ⊗ xS) ⊗ (xP ⊞ xS) := CommField.mul_comm _ _
    have hx3 : xP ⊗ (xP ⊗ xP) = xP ⊗ xP ⊗ xP := (CommField.mul_assoc xP xP xP).symm
    have hs3 : xS ⊗ (xS ⊗ xS) = xS ⊗ xS ⊗ xS := (CommField.mul_assoc xS xS xS).symm
    rw [hcomm, hx3, hs3]
    have hre :
        (((xP ⊗ xP ⊗ xP) ⊞ (xS ⊗ (xP ⊗ xP))) ⊞ ((xP ⊗ (xS ⊗ xS)) ⊞ (xS ⊗ xS ⊗ xS))) =
        ((xP ⊗ xP ⊗ xP) ⊞ (xS ⊗ xS ⊗ xS)) ⊞ ((xP ⊗ xS) ⊗ (xP ⊞ xS)) := by
      rw [← hmid]
      calc
        ((xP ⊗ xP ⊗ xP) ⊞ (xS ⊗ (xP ⊗ xP))) ⊞ ((xP ⊗ (xS ⊗ xS)) ⊞ (xS ⊗ xS ⊗ xS))
            = (xP ⊗ xP ⊗ xP) ⊞ ((xS ⊗ (xP ⊗ xP)) ⊞ ((xP ⊗ (xS ⊗ xS)) ⊞ (xS ⊗ xS ⊗ xS))) :=
              CommField.add_assoc _ _ _
        _ = (xP ⊗ xP ⊗ xP) ⊞ (((xS ⊗ (xP ⊗ xP)) ⊞ (xP ⊗ (xS ⊗ xS))) ⊞ (xS ⊗ xS ⊗ xS)) := by
              rw [CommField.add_assoc]
        _ = (xP ⊗ xP ⊗ xP) ⊞ ((xS ⊗ xS ⊗ xS) ⊞ ((xS ⊗ (xP ⊗ xP)) ⊞ (xP ⊗ (xS ⊗ xS)))) := by
              rw [CommField.add_comm _ (xS ⊗ xS ⊗ xS)]
        _ = ((xP ⊗ xP ⊗ xP) ⊞ (xS ⊗ xS ⊗ xS)) ⊞ ((xS ⊗ (xP ⊗ xP)) ⊞ (xP ⊗ (xS ⊗ xS))) :=
              (CommField.add_assoc _ _ _).symm
    rw [hre, CommField.add_assoc ((xP ⊗ xP ⊗ xP) ⊞ (xS ⊗ xS ⊗ xS)),
        ← CommField.add_assoc ((xP ⊗ xS) ⊗ (xP ⊞ xS)),
        add_right_neg_f, CommField.zero_add]
  rw [hy, hx, hP, hS, neg_add_f, neg_neg_f,
      right_distrib_f (xP ⊗ xS) A (xP ⊞ xS), CommField.left_distrib A xP xS,
      right_distrib_f 𝟏 𝟏 B, CommField.one_mul]
  have hlhs1 :
      (((xP ⊗ xP ⊗ xP) ⊞ (A ⊗ xP)) ⊞ B) ⊞ (((xS ⊗ xS ⊗ xS) ⊞ (A ⊗ xS)) ⊞ B) =
      ((xP ⊗ xP ⊗ xP) ⊞ (xS ⊗ xS ⊗ xS)) ⊞ (((A ⊗ xP) ⊞ (A ⊗ xS)) ⊞ (B ⊞ B)) := by
    have h4 : ∀ p3 ap s3 as b1 : F,
        ((p3 ⊞ ap) ⊞ b1) ⊞ ((s3 ⊞ as) ⊞ b1) = (p3 ⊞ s3) ⊞ ((ap ⊞ as) ⊞ (b1 ⊞ b1)) := by
      intro p3 ap s3 as b1
      calc
        ((p3 ⊞ ap) ⊞ b1) ⊞ ((s3 ⊞ as) ⊞ b1)
            = ((p3 ⊞ ap) ⊞ (s3 ⊞ as)) ⊞ (b1 ⊞ b1) := by
              rw [CommField.add_assoc (p3 ⊞ ap) b1, CommField.add_comm (s3 ⊞ as) b1,
                  ← CommField.add_assoc b1 b1, CommField.add_comm (b1 ⊞ b1) (s3 ⊞ as),
                  ← CommField.add_assoc (p3 ⊞ ap)]
        _ = ((p3 ⊞ s3) ⊞ (ap ⊞ as)) ⊞ (b1 ⊞ b1) := by
              have hmid4 : (p3 ⊞ ap) ⊞ (s3 ⊞ as) = (p3 ⊞ s3) ⊞ (ap ⊞ as) := by
                rw [CommField.add_assoc p3 ap, ← CommField.add_assoc ap s3 as,
                    CommField.add_comm ap s3, CommField.add_assoc s3 ap as,
                    ← CommField.add_assoc p3 s3]
              rw [hmid4]
        _ = (p3 ⊞ s3) ⊞ ((ap ⊞ as) ⊞ (b1 ⊞ b1)) := CommField.add_assoc _ _ _
    exact h4 _ _ _ _ _
  rw [hlhs1]
  have hcancel : ∀ ps r t m : F,
      (((ps ⊞ r) ⊞ t) ⊞ ((⊖ps) ⊞ m)) = ((m ⊞ r) ⊞ t) := by
    intro ps r t m
    calc
      ((ps ⊞ r) ⊞ t) ⊞ ((⊖ps) ⊞ m)
          = (((ps ⊞ (⊖ps)) ⊞ (m ⊞ r)) ⊞ t) := by
            rw [CommField.add_assoc (ps ⊞ r) t, CommField.add_comm t ((⊖ps) ⊞ m),
                ← CommField.add_assoc (ps ⊞ r),
                CommField.add_assoc ps r ((⊖ps) ⊞ m),
                ← CommField.add_assoc r (⊖ps) m, CommField.add_comm r (⊖ps),
                CommField.add_assoc (⊖ps) r m, CommField.add_comm r m,
                ← CommField.add_assoc ps (⊖ps) (m ⊞ r)]
      _ = (𝟎 ⊞ (m ⊞ r)) ⊞ t := by rw [add_right_neg_f]
      _ = (m ⊞ r) ⊞ t := by rw [CommField.zero_add]
  rw [hcancel, ← CommField.add_assoc ((xP ⊗ xS) ⊗ (xP ⊞ xS)) ((A ⊗ xP) ⊞ (A ⊗ xS)) (B ⊞ B)]

/-- Division-form Vieta sum over any field `F`: the sum of the two sign branches
    `x(P + S) + x(-P + S)` is a pure degree-2/degree-2 rational function of `xP`. -/
theorem xAddF_pair_sum (A B xP yP xS yS : F)
    (hP : OnCurve A B xP yP) (hS : OnCurve A B xS yS) (hne : xP ≠ xS) :
    xAddF xP yP xS yS ⊞ xAddF xP (⊖yP) xS yS =
      (two ⊗ xMidNumF A B xP xS) ⊗ ((xP ⊟ xS) ⊗ (xP ⊟ xS))⁻¹ := by
  have hPneg : OnCurve A B xP (⊖yP) := by
    unfold OnCurve at hP ⊢
    rw [mul_neg_f, neg_mul_f, neg_neg_f]
    exact hP
  rw [xAddF_eq_mobius_plus_sign A B xP yP xS yS hP hS hne,
      xAddF_eq_mobius_plus_sign A B xP (⊖yP) xS yS hPneg hS hne,
      ← right_distrib_f]
  apply congrArg (fun z => z ⊗ ((xP ⊟ xS) ⊗ (xP ⊟ xS))⁻¹)
  unfold xAddNumF fsub two
  rw [mul_neg_f, neg_neg_f, right_distrib_f 𝟏 𝟏 (xMidNumF A B xP xS), CommField.one_mul]
  have hpair : ∀ m k : F, (m ⊞ (⊖k)) ⊞ (m ⊞ k) = m ⊞ m := by
    intro m k
    calc
      (m ⊞ (⊖k)) ⊞ (m ⊞ k)
          = (m ⊞ m) ⊞ ((⊖k) ⊞ k) := by
            rw [CommField.add_assoc m (⊖k), ← CommField.add_assoc (⊖k) m k,
                CommField.add_comm (⊖k) m, CommField.add_assoc m (⊖k) k,
                ← CommField.add_assoc m m]
      _ = (m ⊞ m) ⊞ 𝟎 := by rw [CommField.add_left_neg]
      _ = m ⊞ m := add_zero_f _
  exact hpair _ _

end FieldResults

end BoxTransport
