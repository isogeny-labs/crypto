import Vertical
import Mathlib.Tactic.Abel

/-!
Uniqueness off the canonical class. A principal product of four point
ideals has a generator of norm degree at most four. Such a generator
lies in K[X]. Cancel a finite factor to force its partner, retaining
multiplicities even at ramification points.
-/

open Polynomial QuadraticAlgebra FractionalIdeal
open scoped nonZeroDivisors
noncomputable section
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

def bar : Points c → Points c := Option.map (conjugate c)
def I : Points c → Ideal (R c)
  | none => 1
  | some p => pointIdeal c p.val.1 p.val.2

def base : Points c → K[X]
  | none => 1
  | some p => X - C p.val.1

theorem base_ne (p : Points c) : base c p ≠ 0 := by
  cases p with
  | none => exact one_ne_zero
  | some p => exact X_sub_C_ne_zero _

theorem base_deg (p : Points c) : (base c p).natDegree ≤ 1 := by
  cases p <;> simp [base]

theorem bar_bar (p : Points c) : bar c (bar c p) = p := by
  cases p <;> simp [bar,conjugate]

def sigma : R c →+* R c where
  toFun := star
  map_add' := star_add
  map_mul' := fun x y => by rw [star_mul,mul_comm]
  map_zero' := star_zero _
  map_one' := star_one _

theorem map_I (p : Points c) : Ideal.map (sigma c) (I c p) = I c (bar c p) := by
  cases p with
  | none => simp [bar,I,Ideal.map_top]
  | some p =>
    have hs (r : K[X]) : sigma c (i c r) = i c r := by
      change star _ = _
      ext <;> simp [i]
    have hy : sigma c (Y c) = -Y c := by
      change star _ = _
      ext <;> simp [Y]
    simp only [bar,Option.map_some,I,pointIdeal,conjugate,Ideal.map_span,
      Set.image_insert_eq,Set.image_singleton,map_sub (sigma c),hs,hy,map_neg]
    rw [show -Y c - i c (C p.val.2) = -(Y c - -i c (C p.val.2)) by abel]
    simp only [Ideal.span_insert,Ideal.span_singleton_neg]

variable [CharZero K]

def U : Points c → (FractionalIdeal (R c)⁰ (FractionRing (R c)))ˣ
  | none => 1
  | some p => unitIdeal c p

theorem val_U (p : Points c) :
    (U c p).val = (↑(I c p) : FractionalIdeal (R c)⁰ (FractionRing (R c))) := by
  cases p with
  | none => simp [U,I]
  | some p => rfl

theorem abel_U (p : Points c) : abel c p =
    -Additive.ofMul (ClassGroup.mk (FractionRing (R c)) (U c p)) := by
  cases p <;> simp [abel,U]

theorem pair_prod (p : Points c) : I c p * I c (bar c p) = Ideal.span {i c (base c p)} := by
  cases p with
  | none => simp [I,bar,base]
  | some p => exact verticalIdeal c _ _ p.property

theorem principalFour (p q r s : Points c)
    (h : abel c p + abel c q + abel c r + abel c s = 0) :
    ∃ z : R c, I c p * I c q * I c r * I c s = Ideal.span {z} := by
  have H : ClassGroup.mk (FractionRing (R c)) (U c p * U c q * U c r * U c s) = 1 := by
    simp only [abel_U, ← neg_add, neg_eq_zero] at h
    rw [map_mul,map_mul,map_mul]
    exact h
  have hv : (U c p * U c q * U c r * U c s).val =
      (↑(I c p * I c q * I c r * I c s) : FractionalIdeal (R c)⁰ (FractionRing (R c))) := by
    simp only [Units.val_mul, val_U, coeIdeal_mul]
  obtain ⟨z,_,e⟩ := (ClassGroup.mk_eq_one_of_coe_ideal hv).mp H
  exact ⟨z,e⟩

theorem polyFour (p q r s : Points c) (z : R c)
    (h : I c p * I c q * I c r * I c s = Ideal.span {z}) : z.im = 0 := by
  have hc := congrArg (Ideal.map (sigma c)) h
  simp only [Ideal.map_mul, map_I, Ideal.map_span, Set.image_singleton] at hc
  have prod : Ideal.span {i c (base c p * base c q * base c r * base c s)} =
      Ideal.span {i c z.norm} := by
    simp only [map_mul, ← Ideal.span_singleton_mul_span_singleton, ← pair_prod]
    rw [i, algebraMap_norm_eq_mul_star, ← Ideal.span_singleton_mul_span_singleton]
    change _ = Ideal.span {z} * Ideal.span {sigma c z}
    rw [← h, ← hc]
    ac_rfl
  have dv : z.norm ∣ base c p * base c q * base c r * base c s := by
    apply (algebraMap_dvd_iff_dvd (a := c.f) (b := 0)).mp
    apply Ideal.mem_span_singleton.mp
    rw [← prod]
    exact Ideal.subset_span (by simp)
  have lo := natDegree_le_of_dvd dv
    (mul_ne_zero (mul_ne_zero (mul_ne_zero (base_ne c p) (base_ne c q)) (base_ne c r)) (base_ne c s))
  apply lowPole c
  rw [natDegree_mul (mul_ne_zero (mul_ne_zero (base_ne c p) (base_ne c q)) (base_ne c r)) (base_ne c s),
      natDegree_mul (mul_ne_zero (base_ne c p) (base_ne c q)) (base_ne c r),
      natDegree_mul (base_ne c p) (base_ne c q)] at lo
  have := base_deg c p
  have := base_deg c q
  have := base_deg c r
  have := base_deg c s
  omega

omit [CharZero K] in
theorem separates (p : Aff c) (q : Points c) (h : some p ≠ q) :
    ∃ z ∈ I c q, atPoint c p z ≠ 0 := by
  cases q with
  | none => exact ⟨1,by simp [I],by simp⟩
  | some q =>
    by_cases hx : p.val.1 = q.val.1
    · have hy : p.val.2 ≠ q.val.2 := fun e =>
        h (congrArg some (Subtype.ext (Prod.ext hx e)))
      refine ⟨Y c - i c (C q.val.2), Ideal.subset_span (by simp), ?_⟩
      simpa [atPoint,Y,i,sub_eq_add_neg,add_comm] using sub_ne_zero.mpr hy
    · refine ⟨i c (X - C q.val.1), Ideal.subset_span (by simp), ?_⟩
      simpa [atPoint,i] using sub_ne_zero.mpr hx

theorem partner (p : Aff c) (q r s : Points c)
    (h : abel c (some p) + abel c q + abel c r + abel c s = 0) :
    some (conjugate c p) = q ∨ some (conjugate c p) = r ∨ some (conjugate c p) = s := by
  obtain ⟨z,hz⟩ := principalFour c _ _ _ _ h
  have im := polyFour c _ _ _ _ z hz
  have hz0 : z ∈ I c (some p) := by
    have e : z ∈ I c (some p) * I c q * I c r * I c s := by
      rw [hz]
      exact Ideal.subset_span (by simp)
    exact Ideal.mul_le_left (Ideal.mul_le_left (Ideal.mul_le_left e))
  have ev : atPoint c p z = 0 := RingHom.mem_ker.mp (vanishes c p hz0)
  have div : X - C p.val.1 ∣ z.re := dvd_iff_isRoot.mpr (by simpa [IsRoot,atPoint,im] using ev)
  have le : I c (some p) * (I c q * I c r * I c s) ≤
      I c (some p) * I c (bar c (some p)) := by
    rw [pair_prod, ← mul_assoc, ← mul_assoc, hz]
    apply (Ideal.span_singleton_le_iff_mem _).mpr
    apply Ideal.mem_span_singleton.mpr
    exact (algebraMap_dvd_iff).mpr ⟨div,by rw [im]; exact dvd_zero _⟩
  have cancel : I c q * I c r * I c s ≤ I c (bar c (some p)) := by
    apply (Ideal.span_singleton_mul_left_mono (xne c p.val.1)).mp
    change _ * Ideal.span {i c (base c (some p))} ≤ _ * Ideal.span {i c (base c (some p))}
    rw [← pair_prod]
    rw [mul_comm (I c q * _ * _), mul_comm (I c (bar c (some p))) (I c (some p) * _),
        mul_right_comm]
    exact mul_le_mul_left le _
  by_contra! hn
  obtain ⟨u,hu,eu⟩ := separates c _ _ hn.1
  obtain ⟨v,hv,ev'⟩ := separates c _ _ hn.2.1
  obtain ⟨w,hw,ew⟩ := separates c _ _ hn.2.2
  have hh := cancel (Ideal.mul_mem_mul (Ideal.mul_mem_mul hu hv) hw)
  have bad : atPoint c (conjugate c p) (u*v*w) = 0 := RingHom.mem_ker.mp
    (vanishes c (conjugate c p) hh)
  rw [map_mul,map_mul] at bad
  exact mul_ne_zero (mul_ne_zero eu ev') ew bad

theorem neg_bar (p : Points c) : abel c (bar c p) = -abel c p := by
  cases p with
  | none => simp [bar,abel]
  | some p =>
    apply eq_neg_of_add_eq_zero_left
    rw [add_comm]
    exact vertical c p

theorem finiteMember (p q : Points c) (r : Aff c) (s : Points c)
    (hne : abel c p + abel c q ≠ 0)
    (e : abel c (some r) + abel c s = abel c p + abel c q) :
    some r = p ∨ some r = q := by
  have h : abel c (some r) + abel c s + abel c (bar c p) + abel c (bar c q) = 0 := by
    rw [e,neg_bar,neg_bar]
    abel
  have h' : bar c (some r) = s ∨ bar c (some r) = bar c p ∨ bar c (some r) = bar c q :=
    partner c _ _ _ _ h
  rcases h' with he|he|he
  · apply False.elim ∘ hne
    rw [← e, ← he,neg_bar,add_neg_cancel]
  · exact Or.inl ((Function.LeftInverse.injective (bar_bar c)) he)
  · exact Or.inr ((Function.LeftInverse.injective (bar_bar c)) he)

theorem zero_iff (p : Points c) : abel c p = 0 ↔ p = none := by
  cases p with
  | none => simp [abel]
  | some p => simp [finite_ne c p]

theorem uniquePair (p q r s : Points c) (hne : abel c p + abel c q ≠ 0)
    (e : abel c r + abel c s = abel c p + abel c q) : r = p ∨ r = q := by
  cases r with
  | some r => exact finiteMember c p q r s hne e
  | none =>
    cases s with
    | none => exact False.elim (hne (e.symm.trans (by simp [abel])))
    | some s =>
      rw [add_comm] at e
      rcases finiteMember c p q s none hne e with rfl|rfl
      · exact Or.inr ((zero_iff c q).mp ((add_left_cancel e).symm)).symm
      · rw [add_comm (abel c p)] at e
        exact Or.inl ((zero_iff c p).mp ((add_left_cancel e).symm)).symm

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.uniquePair
