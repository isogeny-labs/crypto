import Sections
import Mathlib.RingTheory.Valuation.ExtendToLocalization
import Mathlib.RingTheory.Valuation.ValuationSubring

/-!
The fifth degree term forces opposite parity in the two terms of the norm.
Its degree therefore detects the unique pole filtration at infinity.
-/

noncomputable section
open Polynomial QuadraticAlgebra WithZero
open scoped nonZeroDivisors
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

theorem normBound (z : R c) (n : ℤ) :
    (z = 0 ∨ (z.norm.natDegree : ℤ) ≤ n) ↔ fits n z.re ∧ fits (n-5) z.im := by
  unfold fits
  rw [norm_def,zero_mul,zero_mul,add_zero]
  by_cases hi : z.im = 0
  · by_cases hr : z.re = 0
    · have e : z = 0 := by ext <;> simp [hi,hr]
      simp [e]
    have hn : z ≠ 0 := fun h => hr (by rw [h]; rfl)
    simp [hn,hr,hi,natDegree_mul hr hr]
    omega
  have hn : z ≠ 0 := fun h => hi (by rw [h]; rfl)
  have hd : (c.f*z.im*z.im).natDegree = 5 + z.im.natDegree + z.im.natDegree := by
    rw [natDegree_mul (mul_ne_zero (nonzero c) hi) hi,natDegree_mul (nonzero c) hi,c.quintic]
  by_cases hr : z.re = 0
  · simp [hn,hr,hi,hd]
    omega
  have e := natDegree_mul hr hr
  have ne : (z.re*z.re).natDegree ≠ (c.f*z.im*z.im).natDegree := by omega
  simp only [hn,hr,hi,false_or]
  rcases lt_or_gt_of_ne ne with lt|lt
  · rw [natDegree_sub_eq_right_of_natDegree_lt lt, hd]; omega
  · rw [natDegree_sub_eq_left_of_natDegree_lt lt, e]; omega

open scoped Classical in
def size (z : R c) : ℤᵐ⁰ :=
  if z = 0 then 0 else exp (z.norm.natDegree : ℤ)

theorem size_bound (z : R c) (n : ℤ) :
    size c z ≤ exp n ↔ fits n z.re ∧ fits (n-5) z.im := by
  rw [← normBound, size]
  split
  · simp_all
  · simp_all

theorem fits_add {a b : K[X]} {n : ℤ} (h : fits n a) (k : fits n b) :
    fits n (a+b) :=
  (fits_iff _ _).mpr ((degreeLT K (bound n)).add_mem
    ((fits_iff _ _).mp h) ((fits_iff _ _).mp k))

def pole : Valuation (R c) ℤᵐ⁰ where
  toFun := size c
  map_zero' := by simp [size]
  map_one' := by simp [size]
  map_mul' := by
    intro z w
    by_cases hz : z = 0
    · simp [size,hz]
    by_cases hw : w = 0
    · simp [size,hw]
    have nz : z.norm ≠ 0 := mt (norm_zero_iff c z).mp hz
    have nw : w.norm ≠ 0 := mt (norm_zero_iff c w).mp hw
    simp [size,hz,hw,map_mul,natDegree_mul nz nw, exp_add]
  map_add_le_max' := by
    intro z w
    by_cases hz : z = 0
    · simp [hz]
    by_cases hw : w = 0
    · simp [hw]
    have m : ∃ n : ℤ, max (size c z) (size c w) = exp n := by
      rcases le_total (size c z) (size c w) with h|h
      · rw [max_eq_right h,size,ite_eq_right hw]; exact ⟨_,rfl⟩
      · rw [max_eq_left h,size,ite_eq_right hz]; exact ⟨_,rfl⟩
    obtain ⟨n,hn⟩ := m
    have a := (size_bound c z n).mp (hn ▸ le_max_left (size c z) (size c w))
    have b := (size_bound c w n).mp (hn ▸ le_max_right (size c z) (size c w))
    rw [hn,size_bound]
    exact ⟨fits_add a.1 b.1,fits_add a.2 b.2⟩

abbrev FF := FractionRing (R c)
abbrev inc : R c →+* FF c := algebraMap _ _

theorem poleSupport : (R c)⁰ ≤ (pole c).supp.primeCompl := by
  intro z hz
  change size c z ≠ 0
  rw [size,ite_eq_right (mem_nonZeroDivisors_iff_ne_zero.mp hz)]
  exact exp_ne_zero

def atInfinity : Valuation (FF c) ℤᵐ⁰ :=
  (pole c).extendToLocalization (poleSupport c) (FF c)

theorem atInfinity_inc (z : R c) : atInfinity c (inc c z) = size c z :=
  Valuation.extendToLocalization_apply_map_apply _ _ _ _

theorem pole_comparison (z : R c) (n : ℤ) :
    atInfinity c (inc c z) ≤ exp n ↔ fits n z.re ∧ fits (n-5) z.im := by
  rw [atInfinity_inc,size_bound]

theorem x_size : atInfinity c (inc c (i c X)) = exp (2:ℤ) := by
  have h : i c X ≠ 0 := fun h => X_ne_zero (congrArg QuadraticAlgebra.re h)
  rw [atInfinity_inc,size,ite_eq_right h,i,norm_algebraMap,natDegree_pow,natDegree_X]
  norm_num

theorem y_size : atInfinity c (inc c (Y c)) = exp (5:ℤ) := by
  have h : Y c ≠ 0 := by
    intro e
    have t := congrArg QuadraticAlgebra.im e
    simp [Y] at t
  rw [atInfinity_inc,size,ite_eq_right h,norm_def]
  simp [Y,c.quintic]

def parameter : FF c := inc c (i c X)^2 / inc c (Y c)

theorem parameter_size : atInfinity c (parameter c) = exp (-1:ℤ) := by
  rw [parameter,Valuation.map_div,pow_two,map_mul,x_size,y_size,← exp_add,← exp_sub]
  rfl

theorem parameter_ne : parameter c ≠ 0 := by
  intro h
  have e := parameter_size c
  rw [h,map_zero] at e
  exact exp_ne_zero e.symm

theorem extendsAtW (z : R c) (n : ℤ) :
    parameter c ^ n * inc c z ∈ (atInfinity c).valuationSubring ↔
    fits n z.re ∧ fits (n-5) z.im := by
  rw [Valuation.mem_valuationSubring_iff, map_mul, map_zpow₀, parameter_size,
    ← pole_comparison]
  have e : exp (-1:ℤ) ^ n = (exp n)⁻¹ := by
    simp
  rw [e,inv_mul_le_iff₀ (show 0 < exp n from pos_of_ne_zero exp_ne_zero),mul_one]

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.extendsAtW
