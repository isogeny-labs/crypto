import Mathlib.Tactic.LinearCombination
import Mathlib.Algebra.QuadraticAlgebra.Basic
import Mathlib.Algebra.Polynomial.FieldDivision
import Mathlib.RingTheory.ClassGroup.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-!
Point ideals in K[X,Y]/(Y² − f). Odd degree gives a domain by parity
of norm degrees. Smoothness is used at a branch, where both ideals in
the product are the same and subtracting the ordinates gives zero.
-/

open Polynomial QuadraticAlgebra
open scoped nonZeroDivisors
noncomputable section
namespace ThetaSquare.Quintic

variable {K : Type} [Field K]

structure Model (K : Type) [Field K] where
  f : K[X]
  quintic : f.natDegree = 5
  simple : ∀ x : K, f.eval x = 0 → f.derivative.eval x ≠ 0

variable (c : Model K)
abbrev R := QuadraticAlgebra K[X] c.f 0
abbrev i : K[X] →+* R c := algebraMap _ _
abbrev Y : R c := QuadraticAlgebra.omega

theorem nonzero : c.f ≠ 0 := by
  intro h
  have e := c.quintic
  simp [h] at e

theorem norm_zero_iff (z : R c) : z.norm = 0 ↔ z = 0 := by
  constructor
  · intro h
    rw [norm_def, zero_mul, zero_mul, add_zero, sub_eq_zero] at h
    by_cases hi : z.im = 0
    · rw [hi, mul_zero] at h
      have hr := (mul_self_eq_zero.mp h)
      ext <;> simp [hi,hr]
    have hr : z.re ≠ 0 := by
      intro e
      rw [e,zero_mul] at h
      exact mul_ne_zero (mul_ne_zero (nonzero c) hi) hi h.symm
    have eq := congrArg natDegree h
    rw [natDegree_mul hr hr, natDegree_mul (mul_ne_zero (nonzero c) hi) hi,
        natDegree_mul (nonzero c) hi, c.quintic] at eq
    omega
  · rintro rfl
    simp

instance : IsDomain (R c) := by
  let _ : NoZeroDivisors (R c) := ⟨fun {x y} h => by
    have hn := (norm_zero_iff c _).mpr h
    rw [map_mul, mul_eq_zero, norm_zero_iff, norm_zero_iff] at hn
    exact hn⟩
  exact NoZeroDivisors.to_isDomain _

def pointIdeal (a b : K) : Ideal (R c) :=
  Ideal.span {i c (X - C a), Y c - i c (C b)}

theorem xne (a : K) : i c (X - C a) ≠ 0 := by
  intro h
  exact X_sub_C_ne_zero a (congrArg QuadraticAlgebra.re h)

private theorem scale {I : Ideal (R c)} {z : R c} {t : K} (ht : t ≠ 0)
    (h : z * i c (C t) ∈ I) : z ∈ I := by
  have m := I.mul_mem_left (i c (C t⁻¹)) h
  rw [mul_comm, mul_assoc, ← map_mul, ← map_mul, mul_inv_cancel₀ ht, map_one,
    map_one, mul_one] at m
  exact m

variable [CharZero K]

theorem verticalIdeal (a b : K) (h : b^2 = c.f.eval a) :
    pointIdeal c a b * pointIdeal c a (-b) = Ideal.span {i c (X - C a)} := by
  obtain ⟨q,hq⟩ := (dvd_iff_isRoot.mpr
    (show IsRoot (c.f - C (b^2)) a by simp [IsRoot,h]))
  let x := i c (X - C a)
  let y := Y c - i c (C b)
  let v := Y c - i c (C (-b))
  have prod : y*v = x*i c q := by
    have yy : Y c * Y c = i c c.f := by
      simp [Y, omega_mul_omega_eq_algebraMap, i]
    unfold y v x
    rw [← map_mul, ← hq, map_sub, map_pow, map_pow, map_neg, map_neg]
    linear_combination yy
  unfold pointIdeal
  rw [Ideal.span_pair_mul_span_pair]
  let I : Ideal (R c) := Ideal.span {x*x, x*v, y*x, y*v}
  change I = Ideal.span {x}
  apply le_antisymm
  · apply Ideal.span_le.mpr
    intro z hz
    change z ∈ ({x*x, x*v, y*x, y*v} : Set (R c)) at hz
    apply Ideal.mem_span_singleton.mpr
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hz
    rcases hz with rfl | rfl | rfl | rfl
    · exact dvd_mul_right _ _
    · exact dvd_mul_right _ _
    · exact dvd_mul_left _ _
    · exact ⟨_,prod⟩
  apply (Ideal.span_singleton_le_iff_mem _).mpr
  have xx : x*x ∈ I := Ideal.subset_span (by simp)
  have xv : x*v ∈ I := Ideal.subset_span (by simp)
  have yx : y*x ∈ I := Ideal.subset_span (by simp)
  have yv : y*v ∈ I := Ideal.subset_span (by simp)
  by_cases hb : b = 0
  · subst b
    simp at hq
    have hn : q.eval a ≠ 0 := by
      have d := c.simple a (by rw [hq]; simp)
      rw [hq, derivative_mul] at d
      simpa using d
    obtain ⟨r,hr⟩ := dvd_iff_isRoot.mpr
      (show IsRoot (q - C (q.eval a)) a by simp [IsRoot])
    apply scale c hn
    rw [prod] at yv
    have he : i c q - i c (C (q.eval a)) = x*i c r := by
      rw [← map_sub, hr, map_mul]
    have t := I.sub_mem yv (I.mul_mem_left (i c r) xx)
    convert t using 1
    linear_combination -x * he
  · apply scale c (show b+b ≠ 0 by rw [← two_mul]; exact mul_ne_zero (by norm_num) hb)
    convert I.sub_mem xv yx using 1
    unfold v y
    rw [map_add, map_add, map_neg, map_neg]
    ring
open FractionalIdeal

abbrev Aff := {p : K × K // p.2 ^ 2 = c.f.eval p.1}
abbrev Points := Option (Aff c)

def unitIdeal (p : Aff c) : (FractionalIdeal (R c)⁰ (FractionRing (R c)))ˣ :=
  Units.mkOfMulEqOne (pointIdeal c p.val.1 p.val.2)
    ((pointIdeal c p.val.1 (-p.val.2) : FractionalIdeal (R c)⁰ (FractionRing (R c))) *
      (Ideal.span {i c (X - C p.val.1)} : FractionalIdeal (R c)⁰ (FractionRing (R c)))⁻¹)
    (by
      rw [← mul_assoc, ← coeIdeal_mul, verticalIdeal c _ _ p.property]
      exact coe_ideal_span_singleton_mul_inv _ (xne c _))

abbrev Pic := Additive (ClassGroup (R c))

-- An ideal represents O(-P). Use the negative class for O(P-W).
def abel : Points c → Pic c
  | none => 0
  | some p => -Additive.ofMul (ClassGroup.mk (FractionRing (R c)) (unitIdeal c p))

def conjugate (p : Aff c) : Aff c :=
  ⟨(p.val.1,-p.val.2), by simp [p.property]⟩

theorem vertical (p : Aff c) :
    abel c (some p) + abel c (some (conjugate c p)) = 0 := by
  simp only [abel, ← neg_add, neg_eq_zero]
  change ClassGroup.mk (FractionRing (R c)) (unitIdeal c p) *
    ClassGroup.mk (FractionRing (R c)) (unitIdeal c (conjugate c p)) = 1
  rw [← map_mul]
  have he : ↑(unitIdeal c p * unitIdeal c (conjugate c p)) =
      (↑(pointIdeal c p.val.1 p.val.2 * pointIdeal c p.val.1 (-p.val.2)) :
        FractionalIdeal (R c)⁰ (FractionRing (R c))) := by
    rw [coeIdeal_mul]
    rfl
  exact (ClassGroup.mk_eq_one_of_coe_ideal he).mpr
    ⟨_,xne c _,verticalIdeal c _ _ p.property⟩

omit [CharZero K] in
theorem lowPole (z : R c) (h : z.norm.natDegree ≤ 4) : z.im = 0 := by
  by_contra hi
  have hm := mul_ne_zero (nonzero c) hi
  have hd : (c.f * z.im * z.im).natDegree = 5 + z.im.natDegree + z.im.natDegree := by
    rw [natDegree_mul hm hi, natDegree_mul (nonzero c) hi, c.quintic]
  rw [norm_def,zero_mul,zero_mul,add_zero] at h
  by_cases hr : z.re = 0
  · rw [hr,zero_mul,zero_sub,natDegree_neg] at h
    omega
  have he := natDegree_mul hr hr
  have hn : (z.re*z.re).natDegree ≠ (c.f*z.im*z.im).natDegree := by omega
  rcases lt_or_gt_of_ne hn with l | l
  · rw [natDegree_sub_eq_right_of_natDegree_lt l] at h
    omega
  · rw [natDegree_sub_eq_left_of_natDegree_lt l] at h
    omega

omit [CharZero K] in
def atPoint (p : Aff c) : R c →+* K where
  toFun z := z.re.eval p.val.1 + z.im.eval p.val.1 * p.val.2
  map_zero' := by simp
  map_one' := by simp
  map_add' := by intros; simp; ring
  map_mul' := by
    intros
    simp [← p.property]
    ring

omit [CharZero K] in
theorem vanishes (p : Aff c) :
    pointIdeal c p.val.1 p.val.2 ≤ RingHom.ker (atPoint c p) := by
  apply Ideal.span_le.mpr
  intro z hz
  simp only [Set.mem_insert_iff,Set.mem_singleton_iff] at hz
  rcases hz with rfl | rfl <;> apply RingHom.mem_ker.mpr <;> simp [atPoint,i,Y]

theorem finite_ne (p : Aff c) : abel c (some p) ≠ 0 := by
  intro h
  rw [abel, neg_eq_zero] at h
  change ClassGroup.mk (FractionRing (R c)) (unitIdeal c p) = 1 at h
  obtain ⟨z,_,hz⟩ := (ClassGroup.mk_eq_one_of_coe_ideal
    (show (unitIdeal c p).val = ↑(pointIdeal c p.val.1 p.val.2) from rfl)).mp h
  have dv : z ∣ i c (X - C p.val.1) := by
    apply Ideal.mem_span_singleton.mp
    rw [← hz]
    exact Ideal.subset_span (by simp)
  have dn := map_dvd (QuadraticAlgebra.norm (a := c.f) (b := 0)) dv
  rw [i,norm_algebraMap] at dn
  have low := natDegree_le_of_dvd dn (pow_ne_zero _ (X_sub_C_ne_zero _))
  rw [natDegree_pow,natDegree_X_sub_C] at low
  have im := lowPole c z (by omega)
  have hr : z = i c z.re := by ext <;> simp [i,im]
  have dy : z ∣ Y c - i c (C p.val.2) := by
    apply Ideal.mem_span_singleton.mp
    rw [← hz]
    exact Ideal.subset_span (by simp)
  rw [hr,i,algebraMap_dvd_iff] at dy
  have one : z.re ∣ 1 := by simpa [Y] using dy.2
  have ev := vanishes c p
  rw [hz] at ev
  have unit : (1 : R c) ∈ Ideal.span {z} := by
    rw [Ideal.mem_span_singleton,hr,i,algebraMap_dvd_iff]
    simp [one]
  exact one_ne_zero (by simpa only [map_one] using RingHom.mem_ker.mp (ev unit))

end ThetaSquare.Quintic

#print axioms ThetaSquare.Quintic.verticalIdeal
#print axioms ThetaSquare.Quintic.vertical
#print axioms ThetaSquare.Quintic.finite_ne
