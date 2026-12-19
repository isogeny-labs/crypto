import Mathlib.AlgebraicGeometry.EllipticCurve.Affine.Point
import Mathlib.RingTheory.Nakayama
import Mathlib.RingTheory.DiscreteValuationRing.TFAE
import Mathlib.FieldTheory.IsAlgClosed.Basic
import Mathlib.SetTheory.Cardinal.NatCard

namespace AbelianTextbook.Doubling

open WeierstrassCurve WeierstrassCurve.Affine Polynomial

variable {K : Type*} [Field K]

def short (a b : K) : WeierstrassCurve.Affine K := ⟨0, 0, 0, a, b⟩

def rhs (a b x : K) : K := x ^ 3 + a * x + b

def numerator (a b x : K) : K := (3 * x ^ 2 + a) ^ 2 - 8 * x * rhs a b x

theorem equation_short (a b x y : K) :
    (short a b).Equation x y ↔ y ^ 2 = rhs a b x := by
  simp [equation_iff, short, rhs]

theorem numerator_at_root (a b r : K) (hr : rhs a b r = 0) :
    numerator a b r = (3 * r ^ 2 + a) ^ 2 := by
  simp [numerator, hr]

theorem translate_root (a b r x : K) (hr : rhs a b r = 0) :
    rhs a b x = (x - r) * (x ^ 2 + r * x + r ^ 2 + a) := by
  calc
    rhs a b x = (x - r) * (x ^ 2 + r * x + r ^ 2 + a) + rhs a b r := by
      unfold rhs
      ring
    _ = _ := by rw [hr, add_zero]

theorem tangent_identity (a b x y : K) (h : y ^ 2 = rhs a b x)
    (h2 : (2 : K) ≠ 0) (hy : y ≠ 0) :
    ((3 * x ^ 2 + a) / (2 * y)) ^ 2 - 2 * x = numerator a b x / (4 * y ^ 2) := by
  unfold numerator
  rw [← h]
  have h4 : (4 : K) ≠ 0 := by
    convert mul_ne_zero h2 h2 using 1
    norm_num
  field_simp
  ring

theorem y_ne_neg (y : K) (h2 : (2 : K) ≠ 0) (hy : y ≠ 0) : y ≠ -y := by
  intro e
  have h : (2 : K) * y = 0 := by calc
    (2 : K) * y = y + y := two_mul y
    _ = -y + y := congrArg (· + y) e
    _ = 0 := neg_add_cancel y
  exact mul_ne_zero h2 hy h

def affineX {W : WeierstrassCurve.Affine K} : W.Point → Option K
  | .zero => none
  | .some x _ _ => some x

theorem doubled_abscissa [DecidableEq K] {a b x y : K}
    (h : (short a b).Nonsingular x y) (h2 : (2 : K) ≠ 0) (hy : y ≠ 0) :
    affineX ((Point.some x y h : (short a b).Point) + Point.some x y h) =
      some (numerator a b x / (4 * y ^ 2)) := by
  have hn : y ≠ (short a b).negY x y := by
    simpa [negY, short] using y_ne_neg y h2 hy
  have hX : (short a b).addX x x ((short a b).slope x x y y) =
      numerator a b x / (4 * y ^ 2) := by
    rw [slope_of_Y_ne rfl hn]
    simp only [addX, negY, short, zero_mul, mul_zero, add_zero, sub_zero, sub_neg_eq_add]
    rw [← two_mul y, sub_sub, ← two_mul x]
    exact tangent_identity a b x y ((equation_short a b x y).mp h.1) h2 hy
  rw [Point.add_self_of_Y_ne hn]
  exact congrArg some hX

theorem affine_doubling_zero [DecidableEq K] {a b x y : K}
    (h : (short a b).Nonsingular x y) (h2 : (2 : K) ≠ 0) :
    (Point.some x y h : (short a b).Point) + Point.some x y h = 0 ↔ y = 0 := by
  by_cases hy : y = 0
  · subst y
    simp only [iff_true]
    apply Point.add_self_of_Y_eq
    simp [negY, short]
  · refine iff_of_false ?_ hy
    have hn : y ≠ (short a b).negY x y := by
      simpa [negY, short] using y_ne_neg y h2 hy
    rw [Point.add_self_of_Y_ne hn]
    exact Point.some_ne_zero _


open CoordinateRing

noncomputable def branchIdeal (a b r : K) : Ideal (short a b).CoordinateRing :=
  XYIdeal (short a b) r 0

theorem branchIdeal_isMaximal {a b r : K} (hr : rhs a b r = 0) :
    (branchIdeal a b r).IsMaximal := by
  have h : (((short a b).polynomial.eval (0 : K[X])).eval r) = 0 := by
    simp [WeierstrassCurve.Affine.polynomial, short]
    unfold rhs at hr
    linear_combination -hr
  exact Ideal.Quotient.maximal_of_isField _ <|
    (quotientXYIdealEquiv h).toRingEquiv.toMulEquiv.isField (Field.toIsField K)

noncomputable instance branchIdeal_isPrime (a b r : K) [h : Fact (rhs a b r = 0)] :
    (branchIdeal a b r).IsPrime :=
  (branchIdeal_isMaximal h.out).isPrime

abbrev BranchLocal (a b r : K) [Fact (rhs a b r = 0)] :=
  Localization.AtPrime (branchIdeal a b r)

noncomputable def localY (a b r : K) [Fact (rhs a b r = 0)] : BranchLocal a b r :=
  algebraMap _ _ (YClass (short a b) 0)

theorem maximalIdeal_generated_by_y {a b r : K} [Fact (rhs a b r = 0)]
    (h : (short a b).Nonsingular r 0) :
    IsLocalRing.maximalIdeal (BranchLocal a b r) = Ideal.span {localY a b r} := by
  let W := short a b
  let S := BranchLocal a b r
  let m := IsLocalRing.maximalIdeal S
  let i := algebraMap W.CoordinateRing S
  let Y₀ : Ideal S := Ideal.span {localY a b r}
  have hm : Ideal.map i (branchIdeal a b r) = m :=
    Localization.AtPrime.map_eq_maximalIdeal
  have hm_span : m = Ideal.span {i (XClass W r)} ⊔ Y₀ := by
    rw [← hm]
    change Ideal.map i (Ideal.span {XClass W r, YClass W 0}) =
      Ideal.span {i (XClass W r)} ⊔ Y₀
    rw [Ideal.map_span, Set.image_insert_eq, Set.image_singleton, Ideal.span_insert]
    rfl
  have hm_sq : m * m = Ideal.span {i (XClass W r)} := by
    have hsq := XYIdeal_neg_mul h
    simp only [negY, short, zero_mul, sub_zero, neg_zero, C_0] at hsq
    change branchIdeal a b r * branchIdeal a b r = XIdeal W r at hsq
    rw [← hm, ← Ideal.map_mul, hsq, XIdeal, Ideal.map_span, Set.image_singleton]
  have hmfg : (m : Submodule S S).FG := by
    rw [hm_span]
    exact (Submodule.fg_span_singleton _).sup (Submodule.fg_span_singleton _)
  have hle : (m : Submodule S S) ≤ Y₀ ⊔ m • (m : Submodule S S) := by
    rw [Ideal.smul_eq_mul, hm_sq]
    exact le_of_eq (hm_span.trans (sup_comm _ _))
  have hk := Submodule.sup_eq_sup_smul_of_le_smul_of_le_jacobson
    (I := m) (J := ⊥) hmfg (IsLocalRing.maximalIdeal_le_jacobson _) hle
  rw [Submodule.bot_smul, sup_bot_eq, sup_eq_right.mpr (hm_span ▸ le_sup_right)] at hk
  exact hk


noncomputable def cubic (a b : K) : K[X] := X ^ 3 + C a * X + C b

theorem cubic_natDegree (a b : K) : (cubic a b).natDegree = 3 := by
  have hdeg : (C a * X : K[X]).natDegree < 3 := by
    calc
      (C a * X : K[X]).natDegree ≤ (C a : K[X]).natDegree + (X : K[X]).natDegree :=
        natDegree_mul_le
      _ < 3 := by simp
  have hdeg' : (X ^ 3 + C a * X : K[X]).natDegree = 3 := by
    rw [natDegree_add_eq_left_of_natDegree_lt (by simpa using hdeg)]
    simp
  unfold cubic
  rw [natDegree_add_eq_left_of_natDegree_lt (by rw [hdeg']; simp), hdeg']

theorem cubic_eval (a b x : K) : (cubic a b).eval x = rhs a b x := by
  simp [cubic, rhs]

theorem cubic_derivative_eval (a b x : K) :
    (cubic a b).derivative.eval x = 3 * x ^ 2 + a := by
  simp [cubic, derivative_add, derivative_mul, derivative_pow]

theorem simple_of_smooth {a b r : K} (hΔ : (short a b).Δ ≠ 0)
    (hr : rhs a b r = 0) : 3 * r ^ 2 + a ≠ 0 := by
  have heq : (short a b).Equation r 0 := (equation_short a b r 0).mpr (by simp [hr])
  have h := (equation_iff_nonsingular_of_Δ_ne_zero hΔ).mp heq
  have hn := h.2
  simpa only [evalEval_polynomialX, evalEval_polynomialY, short, zero_mul, mul_zero,
    add_zero, zero_sub, ne_eq, neg_eq_zero, not_true_eq_false, or_false] using hn

noncomputable def rootEquiv [DecidableEq K] {a b : K} (h2 : (2 : K) ≠ 0)
    (hΔ : (short a b).Δ ≠ 0) :
    {p : (short a b).Point // p + p = 0} ≃ Option {r : K // rhs a b r = 0} where
  toFun
    | ⟨.zero, _⟩ => none
    | ⟨.some x y h, hsum⟩ =>
      have hy := (affine_doubling_zero h h2).mp hsum
      some ⟨x, by simpa [hy, eq_comm] using (equation_short a b x y).mp h.1⟩
  invFun
    | none => ⟨0, zero_add _⟩
    | some ⟨r, hr⟩ =>
      have h := (equation_iff_nonsingular_of_Δ_ne_zero hΔ).mp
        ((equation_short a b r 0).mpr (by simp [hr]))
      ⟨.some r 0 h, (affine_doubling_zero h h2).mpr rfl⟩
  left_inv := by
    rintro ⟨(_ | ⟨x, y, h⟩), hp⟩
    · rfl
    · obtain rfl := (affine_doubling_zero h h2).mp hp
      rfl
  right_inv := by rintro (_ | ⟨x, hx⟩) <;> rfl

theorem geometric_two_torsion [IsAlgClosed K] [DecidableEq K] {a b : K} (h2 : (2 : K) ≠ 0)
    (hΔ : (short a b).Δ ≠ 0) :
    Nat.card {p : (short a b).Point // p + p = 0} = 4 := by
  classical
  let p := cubic a b
  have hdeg : p.natDegree = 3 := cubic_natDegree a b
  have hne : p ≠ 0 := by intro h; simp [h] at hdeg
  have hn : p.roots.Nodup := by
    apply Multiset.nodup_iff_count_le_one.mpr
    intro x
    rw [count_roots]
    by_contra! h
    obtain ⟨hr, hd⟩ := (one_lt_rootMultiplicity_iff_isRoot hne).mp h
    have he : rhs a b x = 0 := by simpa [p, IsRoot.def, cubic_eval] using hr
    have hd' : 3 * x ^ 2 + a = 0 := by simpa [p, IsRoot.def, cubic_derivative_eval] using hd
    exact simple_of_smooth hΔ he hd'
  let e : {x : K // rhs a b x = 0} ≃ ↥p.roots.toFinset :=
    Equiv.subtypeEquivRight fun x => by
      simp [mem_roots hne, p, IsRoot.def, cubic_eval]
  let : Fintype {x : K // rhs a b x = 0} := Fintype.ofEquiv _ e.symm
  rw [Nat.card_congr (rootEquiv h2 hΔ), Finite.card_option, Nat.card_congr e,
    Nat.card_eq_fintype_card, Fintype.card_coe, Multiset.toFinset_card_of_nodup hn,
    IsAlgClosed.card_roots_eq_natDegree, hdeg]


private theorem equation_eval_at_branch {a b r : K} (hr : rhs a b r = 0) :
    (short a b).polynomial.eval₂ (evalRingHom r) 0 = 0 := by
  simp only [WeierstrassCurve.Affine.polynomial, eval₂_sub, eval₂_add, eval₂_mul, eval₂_pow,
    eval₂_X, eval₂_C, short, zero_pow (by decide : 2 ≠ 0), mul_zero, add_zero, zero_sub]
  change -((X ^ 3 + C (0 : K) * X ^ 2 + C a * X + C b).eval r) = 0
  simpa [rhs] using congrArg Neg.neg hr

noncomputable def branchEval {a b r : K} (hr : rhs a b r = 0) :
    (short a b).CoordinateRing →+* K :=
  AdjoinRoot.lift (evalRingHom r) 0 (equation_eval_at_branch hr)

theorem branchEval_ker {a b r : K} (hr : rhs a b r = 0) :
    RingHom.ker (branchEval hr) = branchIdeal a b r := by
  symm
  apply (branchIdeal_isMaximal hr).eq_of_le (RingHom.ker_ne_top _)
  rw [branchIdeal, XYIdeal, Ideal.span_le]
  intro x hx
  simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hx
  rcases hx with rfl | rfl <;>
    simp [RingHom.mem_ker, branchEval, XClass, YClass]

noncomputable def coordinateNumerator (a b : K) : (short a b).CoordinateRing :=
  mk (short a b) (C ((C 3 * X ^ 2 + C a) ^ 2 - C 8 * X * cubic a b))

theorem coordinateNumerator_isUnit {a b r : K} [h : Fact (rhs a b r = 0)]
    (hΔ : (short a b).Δ ≠ 0) :
    IsUnit (algebraMap _ (BranchLocal a b r) (coordinateNumerator a b)) := by
  rw [IsLocalization.AtPrime.isUnit_to_map_iff (S := BranchLocal a b r) (I := branchIdeal a b r)]
  change coordinateNumerator a b ∉ branchIdeal a b r
  rw [← branchEval_ker h.out, RingHom.mem_ker]
  change branchEval h.out (coordinateNumerator a b) ≠ 0
  have he : branchEval h.out (coordinateNumerator a b) = numerator a b r := by
    simp [branchEval, coordinateNumerator, cubic_eval, numerator]
  rw [he, numerator_at_root a b r h.out]
  exact pow_ne_zero 2 (simple_of_smooth hΔ h.out)


theorem localY_ne_zero {a b r : K} [Fact (rhs a b r = 0)] :
    localY a b r ≠ 0 := by
  have hinj : Function.Injective
      (algebraMap (short a b).CoordinateRing (BranchLocal a b r)) :=
    IsLocalization.injective (BranchLocal a b r) (Ideal.primeCompl_le_nonZeroDivisors (branchIdeal a b r))
  exact fun h => YClass_ne_zero 0 (hinj (h.trans (map_zero _).symm))

noncomputable def localDoubledX (a b r : K) [Fact (rhs a b r = 0)] :
    FractionRing (BranchLocal a b r) :=
  let S := BranchLocal a b r
  let F := FractionRing S
  algebraMap S F (algebraMap _ S (coordinateNumerator a b)) /
    ((4 : F) * (algebraMap S F (localY a b r)) ^ 2)

/-- Multiplying by the square of the parameter gives a unit. Multiplying by the
parameter just once still gives an element outside the local ring. -/
theorem exact_pole_two {a b r : K} [h : Fact (rhs a b r = 0)]
    (hΔ : (short a b).Δ ≠ 0) (h2 : (2 : K) ≠ 0) :
    let S := BranchLocal a b r
    let F := FractionRing S
    let t := algebraMap S F (localY a b r)
    (∃ u : Sˣ, t ^ 2 * localDoubledX a b r = algebraMap S F u.val) ∧
      ¬ ∃ z : S, t * localDoubledX a b r = algebraMap S F z := by
  let S := BranchLocal a b r
  let F := FractionRing S
  let i := algebraMap S F
  let y := localY a b r
  let n := algebraMap (short a b).CoordinateRing S (coordinateNumerator a b)
  have h4K : (4 : K) ≠ 0 := by
    convert mul_ne_zero h2 h2 using 1
    norm_num
  have h4S : IsUnit (4 : S) := by
    have hmap := (isUnit_iff_ne_zero.mpr h4K).map (algebraMap K S)
    rwa [map_ofNat] at hmap
  obtain ⟨v, hv⟩ := h4S
  obtain ⟨w, hw⟩ := coordinateNumerator_isUnit (r := r) hΔ
  let u := w * v⁻¹
  have hval : u.val * 4 = n := by
    change u.val * 4 = algebraMap _ (BranchLocal a b r) (coordinateNumerator a b)
    rw [← hv, ← hw]
    simp [u, mul_assoc]
  have hi : Function.Injective i := IsFractionRing.injective S F
  have hy : i y ≠ 0 := fun hy => localY_ne_zero (hi (hy.trans (map_zero i).symm))
  have h4F : (4 : F) ≠ 0 := by
    have hu := ((show IsUnit (4 : S) from ⟨v, hv⟩).map i).ne_zero
    rwa [map_ofNat] at hu
  have cleared : i y ^ 2 * localDoubledX a b r = i u.val := by
    change i y ^ 2 * (i n / (4 * i y ^ 2)) = i u.val
    rw [← hval, map_mul, map_ofNat]
    have hp : i y ^ 2 ≠ 0 := pow_ne_zero _ hy
    field_simp
    rw [mul_comm, div_mul_cancel₀ _ hp]
  refine ⟨⟨u, cleared⟩, ?_⟩
  rintro ⟨z, hz⟩
  have hz' : y * z = u.val := hi <| calc
    i (y * z) = i y * i z := map_mul i _ _
    _ = i y ^ 2 * localDoubledX a b r := by rw [← hz, pow_two, mul_assoc]
    _ = i u.val := cleared
  have heq : (short a b).Equation r 0 := (equation_short a b r 0).mpr (by simp [h.out])
  have hns := (equation_iff_nonsingular_of_Δ_ne_zero hΔ).mp heq
  have hm : y ∈ IsLocalRing.maximalIdeal S := by
    rw [maximalIdeal_generated_by_y hns]
    exact Ideal.subset_span (Set.mem_singleton y)
  have hu : u.val ∈ IsLocalRing.maximalIdeal S := by
    rw [← hz', mul_comm]
    exact (IsLocalRing.maximalIdeal S).mul_mem_left z hm
  exact hu u.isUnit


theorem branchLocal_isDVR {a b r : K} [Fact (rhs a b r = 0)]
    (h : (short a b).Nonsingular r 0) :
    IsDiscreteValuationRing (BranchLocal a b r) := by
  let S := BranchLocal a b r
  have hm : IsLocalRing.maximalIdeal S = Ideal.span {localY a b r} :=
    maximalIdeal_generated_by_y h
  have hn : ¬ IsField S := by
    rw [IsLocalRing.isField_iff_maximalIdeal_eq, hm, Ideal.span_singleton_eq_bot]
    exact localY_ne_zero
  have hp : (IsLocalRing.maximalIdeal S).IsPrincipal := by
    rw [Submodule.isPrincipal_iff]
    exact ⟨localY a b r, hm⟩
  exact ((IsDiscreteValuationRing.TFAE S hn).out 5 1).mp hp

theorem localY_uniformizer {a b r : K} [Fact (rhs a b r = 0)]
    (h : (short a b).Nonsingular r 0) : Irreducible (localY a b r) :=
  IsDiscreteValuationRing.irreducible_of_span_eq_maximalIdeal _ localY_ne_zero (maximalIdeal_generated_by_y h)



noncomputable def toLocalFraction (a b r : K) [Fact (rhs a b r = 0)] :
    (short a b).CoordinateRing →+* FractionRing (BranchLocal a b r) :=
  (algebraMap (BranchLocal a b r) _).comp (algebraMap _ (BranchLocal a b r))

noncomputable def mapPoly {E : Type*} [Field E] {a b : K}
    (j : (short a b).CoordinateRing →+* E) : K[X] →+* E :=
  (j.comp (mk (short a b))).comp C

theorem doubled_abscissa_of_coordinate_map {E : Type*} [Field E] [DecidableEq E]
    {a b : K} (j : (short a b).CoordinateRing →+* E)
    (h2 : (2 : K) ≠ 0) (hy : j (YClass (short a b) 0) ≠ 0) :
    let g := mapPoly j
    let x := g X
    let y := j (YClass (short a b) 0)
    let V := short (g (C a)) (g (C b))
    ∃ h : V.Nonsingular x y,
      let p : V.Point := Point.some x y h
      affineX (p + p) = some (j (coordinateNumerator a b) / (4 * y ^ 2)) := by
  let W := short a b
  let g := mapPoly j
  let x := g X
  let y := j (YClass W 0)
  have h2E : (2 : E) ≠ 0 := by
    have hg := (_root_.map_ne_zero (g.comp C)).mpr h2
    rwa [map_ofNat] at hg
  have hy2 : YClass W 0 ^ 2 = mk W (C (cubic a b)) := by
    have hp : W.polynomial = (X : K[X][X]) ^ 2 - C (cubic a b) := by
      simp [WeierstrassCurve.Affine.polynomial, W, short, cubic]
    have hz : CoordinateRing.mk W ((X : K[X][X]) ^ 2 - C (cubic a b)) = 0 := by
      rw [← hp]
      exact AdjoinRoot.mk_self
    rw [map_sub, map_pow] at hz
    simpa only [YClass, C_0, sub_zero] using sub_eq_zero.mp hz
  have hr : y ^ 2 = rhs (g (C a)) (g (C b)) x := calc
    y ^ 2 = g (cubic a b) := by
      simpa only [map_pow, g, y, mapPoly, RingHom.comp_apply] using congrArg j hy2
    _ = _ := by simp only [cubic, rhs, x, map_pow, map_add, map_mul]
  have hn : (short (g (C a)) (g (C b))).Nonsingular x y :=
    ⟨(equation_short _ _ _ _).mpr hr, Or.inr (by
      simpa only [evalEval_polynomialY, short, zero_mul, add_zero] using
        (mul_ne_zero h2E (show y ≠ 0 from hy)))⟩
  refine ⟨hn, (doubled_abscissa hn h2E hy).trans ?_⟩
  apply congrArg some
  apply congrArg (· / (4 * y ^ 2))
  change numerator (g (C a)) (g (C b)) x =
    g ((C 3 * X ^ 2 + C a) ^ 2 - C 8 * X * cubic a b)
  have h3 : g (C 3) = 3 := by
    change (g.comp C) (3 : K) = 3
    exact map_ofNat _ _
  have h8 : g (C 8) = 8 := by
    change (g.comp C) (8 : K) = 8
    exact map_ofNat _ _
  simp [numerator, rhs, cubic, x, h3, h8]

open scoped Classical in
theorem pole_is_of_doubled_abscissa {a b r : K} [Fact (rhs a b r = 0)] (h2 : (2 : K) ≠ 0) :
    let j := toLocalFraction a b r
    let g := mapPoly j
    let x := g X
    let y := j (YClass (short a b) 0)
    let V := short (g (C a)) (g (C b))
    ∃ h : V.Nonsingular x y,
      let p : V.Point := Point.some x y h
      affineX (p + p) = some (localDoubledX a b r) := by
  let S := BranchLocal a b r
  let E := FractionRing S
  have hy : toLocalFraction a b r (YClass (short a b) 0) ≠ 0 := by
    change algebraMap S E (localY a b r) ≠ 0
    exact fun hy => localY_ne_zero ((IsFractionRing.injective S E) (hy.trans (map_zero _).symm))
  exact doubled_abscissa_of_coordinate_map (toLocalFraction a b r) h2 hy

end AbelianTextbook.Doubling
