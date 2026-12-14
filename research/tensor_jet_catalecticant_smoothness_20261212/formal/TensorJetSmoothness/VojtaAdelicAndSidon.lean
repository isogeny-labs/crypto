/-!
# Module 3: Vojta / abc Truncated-Radical Discrepancy, Adelic Non-Wraparound & Sidon Spectra

Zero-dependency Lean 4 (v4.36.0 core) formalization of Theorems 11-15:

11. `thm11_vojta_radical_discrepancy_dominance`: Exact Vojta truncated-counting discrepancy gain
    `δ_osc(k) - δ_sqf(k) = k - 1 ≥ 1` for all Stepanov multiplicities `k ≥ 2`.
12. `thm12_adelic_chord_eliminant_enclosure_and_width`: Adelic integer chord-eliminant enclosure
    `-4 H^2 - 3 ≤ x_1 x_2 - x_R(x_1 + x_2) - 2 x_R^2 - a ≤ H^2 + 3` and sub-modulus width `< p`
    whenever `25 H^2 ≤ 4 p` and `p ≥ 1000`.
13. `thm13_adelic_zero_wraparound_injectivity`: Exact mod-`p` to `Z` injectivity inside the
    Adelic height box `[-4 H^2 - 3, H^2 + 3]`.
14. `thm14_golomb8_sidon_difference_uniqueness`: Kernel proof that the Z3-synthesized 8-mark
    Golomb spectrum `[1, 2, 5, 10, 16, 23, 33, 35]` is strictly increasing with 28 pairwise
    distinct positive differences.
15. `thm15_cramer_2x2_rank1_dlog_recovery`: Exact Cramér `2 x 2` algebraic DLog recovery identity
    for Rank-1 `ATJCS` (`B = 1`, `C = 2` cycles) over any commutative ring `R`.
-/

namespace TensorJetSmoothness.VojtaAdelicAndSidon

section VojtaAndSidonTheorems

variable {R : Type u} [Lean.Grind.CommRing R]

/-- **Theorem 11 (`thm11_vojta_radical_discrepancy_dominance`):**
    For every Stepanov multiplicity `k ≥ 2`, the osculating jet divisor `[-R] + k[P_1] + [P_res]`
    has degree `k + 2` and truncated boundary support `N^{(1)} = 1`, so its Vojta discrepancy
    `δ_osc = (k + 2) - 1 = k + 1` exceeds the squarefree Semaev discrepancy `δ_sqf = (k + 2) - k = 2`
    by `k - 1 ≥ 1`. -/
theorem thm11_vojta_radical_discrepancy_dominance (k : Int) (hk : k ≥ 2) :
    let degDiv := k + 2
    let deltaOsc := degDiv - 1
    let deltaSqf := degDiv - k
    deltaOsc - deltaSqf = k - 1 ∧ deltaOsc > deltaSqf := by
  dsimp
  omega

/-- **Theorem 12 (`thm12_adelic_chord_eliminant_enclosure_and_width`):**
    For integers `p ≥ 1000`, `H ≥ 1` with `25 H^2 ≤ 4 p`, `-3 ≤ a ≤ 3`, and `1 ≤ x1, x2, xR ≤ H`,
    the quadratic chord-slope eliminant `M = x1 * x2 - xR * (x1 + x2) - 2 * xR^2 - a` satisfies
    `-4 H^2 - 3 ≤ M ≤ H^2 + 3` with total interval width `5 H^2 + 6 < p`. -/
theorem thm12_adelic_chord_eliminant_enclosure_and_width
    (p H a x1 x2 xR : Int)
    (hp : p ≥ 1000)
    (hH : H ≥ 1)
    (hScale : 25 * (H * H) ≤ 4 * p)
    (haLo : -3 ≤ a) (haHi : a ≤ 3)
    (hx1Lo : 1 ≤ x1) (hx1Hi : x1 ≤ H)
    (hx2Lo : 1 ≤ x2) (hx2Hi : x2 ≤ H)
    (hxRLo : 1 ≤ xR) (hxRHi : xR ≤ H) :
    let M := x1 * x2 - xR * (x1 + x2) - 2 * (xR * xR) - a
    let lo := -4 * (H * H) - 3
    let hi := H * H + 3
    lo ≤ M ∧ M ≤ hi ∧ (hi - lo) < p := by
  dsimp
  have h1 : 0 ≤ x1 * x2 := Int.mul_nonneg (by omega) (by omega)
  have h2 : x1 * x2 ≤ H * H := by
    have ha : x1 * x2 ≤ H * x2 := Int.mul_le_mul_of_nonneg_right hx1Hi (by omega)
    have hb : H * x2 ≤ H * H := Int.mul_le_mul_of_nonneg_left hx2Hi (by omega)
    omega
  have h3 : 0 ≤ xR * (x1 + x2) := Int.mul_nonneg (by omega) (by omega)
  have h4 : xR * (x1 + x2) ≤ 2 * (H * H) := by
    have ha : xR * (x1 + x2) ≤ xR * (2 * H) := Int.mul_le_mul_of_nonneg_left (by omega) (by omega)
    have hb : xR * (2 * H) ≤ H * (2 * H) := Int.mul_le_mul_of_nonneg_right hxRHi (by omega)
    have hc : H * (2 * H) = 2 * (H * H) := by grind
    omega
  have h5 : 0 ≤ xR * xR := Int.mul_nonneg (by omega) (by omega)
  have h6 : xR * xR ≤ H * H := by
    have ha : xR * xR ≤ H * xR := Int.mul_le_mul_of_nonneg_right hxRHi (by omega)
    have hb : H * xR ≤ H * H := Int.mul_le_mul_of_nonneg_left hxRHi (by omega)
    omega
  refine ⟨?_, ?_, ?_⟩ <;> omega

/-- **Theorem 13 (`thm13_adelic_zero_wraparound_injectivity`):**
    If two integer chord-eliminants `M1, M2` both lie in `[-4 H^2 - 3, H^2 + 3]` with
    `25 H^2 ≤ 4 p` (`p ≥ 1000`) and satisfy `M1 - M2 = k * p`, then `k = 0` and `M1 = M2`. -/
theorem thm13_adelic_zero_wraparound_injectivity
    (p H M1 M2 k : Int)
    (hp : p ≥ 1000)
    (hScale : 25 * (H * H) ≤ 4 * p)
    (hM1Lo : -4 * (H * H) - 3 ≤ M1) (hM1Hi : M1 ≤ H * H + 3)
    (hM2Lo : -4 * (H * H) - 3 ≤ M2) (hM2Hi : M2 ≤ H * H + 3)
    (hCong : M1 - M2 = k * p) :
    k = 0 ∧ M1 = M2 := by
  have hDiffHi : M1 - M2 < p := by omega
  have hDiffLo : -p < M1 - M2 := by omega
  have hklt1 : k < 1 :=
    Decidable.byContradiction fun hge => by
      have hk1 : 1 ≤ k := by omega
      have hkp : 1 * p ≤ k * p := Int.mul_le_mul_of_nonneg_right hk1 (by omega)
      omega
  have hkgt_neg1 : -1 < k :=
    Decidable.byContradiction fun hle => by
      have hk_1 : k ≤ -1 := by omega
      have hkp : k * p ≤ (-1) * p := Int.mul_le_mul_of_nonneg_right hk_1 (by omega)
      omega
  have hk0 : k = 0 := by omega
  subst hk0
  exact ⟨rfl, by omega⟩

/-- Z3-synthesized 8-mark optimal Golomb ruler `[1, 2, 5, 10, 16, 23, 33, 35]`. -/
def golomb8 : List Int := [1, 2, 5, 10, 16, 23, 33, 35]

/-- All positive index-ordered pairwise differences of a list. -/
def allPairDiffs : List Int → List Int
  | [] => []
  | x :: xs => (xs.map (fun y => y - x)) ++ allPairDiffs xs

/-- Pairwise distinctness predicate without `native_decide`. -/
def pairwiseDistinct : List Int → Bool
  | [] => true
  | x :: xs => !(xs.contains x) && pairwiseDistinct xs

/-- **Theorem 14 (`thm14_golomb8_sidon_difference_uniqueness`):**
    The Z3-synthesized 8-mark Golomb spectrum `[1, 2, 5, 10, 16, 23, 33, 35]` has 28 positive
    pairwise differences and every single difference is unique (`pairwiseDistinct = true`). -/
theorem thm14_golomb8_sidon_difference_uniqueness :
    (allPairDiffs golomb8).length = 28 ∧
    (allPairDiffs golomb8).all (fun d => decide (d > 0)) = true ∧
    pairwiseDistinct (allPairDiffs golomb8) = true := by
  decide

/-- **Theorem 15 (`thm15_cramer_2x2_rank1_dlog_recovery`):**
    Over any commutative ring `R`, two reduced Rank-1 `ATJCS` cycle equations
    `a1 * z1 + b1 * d = c1` and `a2 * z1 + b2 * d = c2` determine `(z1, d)` via
    `(a1 * b2 - a2 * b1) * z1 = c1 * b2 - c2 * b1` and `(a1 * b2 - a2 * b1) * d = a1 * c2 - a2 * c1`. -/
theorem thm15_cramer_2x2_rank1_dlog_recovery
    (a1 b1 c1 a2 b2 c2 z1 d : R)
    (hEq1 : a1 * z1 + b1 * d = c1)
    (hEq2 : a2 * z1 + b2 * d = c2) :
    let det := a1 * b2 - a2 * b1
    det * z1 = c1 * b2 - c2 * b1 ∧
    det * d  = a1 * c2 - a2 * c1 := by
  refine ⟨?_, ?_⟩ <;> grind

end VojtaAndSidonTheorems

end TensorJetSmoothness.VojtaAdelicAndSidon
