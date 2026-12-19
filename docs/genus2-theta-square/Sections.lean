import Pairs
import Mathlib.RingTheory.Polynomial.Basic
import Mathlib.LinearAlgebra.Dimension.Constructions

/-!
Sections for the divisor (d+m)W − E, where E consists of m finite
points of a reduced pair. A polynomial function A+BY vanishes along E
exactly when it belongs to the product of the point ideals. The bounds
on A and B use pole weights two and five at infinity.
-/

noncomputable section
open Polynomial QuadraticAlgebra
namespace ThetaSquare.Quintic

variable {K : Type} [Field K] (c : Model K)

def Reduced (p q : Points c) := p = none ∨ q = none ∨ bar c p ≠ q

def u (p q : Points c) := base c p * base c q

theorem u_ne (p q : Points c) : u c p q ≠ 0 :=
  mul_ne_zero (base_ne c p) (base_ne c q)

theorem u_le (p q : Points c) : (u c p q).natDegree ≤ 2 := by
  rw [u,natDegree_mul (base_ne c p) (base_ne c q)]
  exact Nat.add_le_add (base_deg c p) (base_deg c q)

theorem base_mem (p : Points c) : i c (base c p) ∈ I c p := by
  cases p with
  | none => simp [I]
  | some p => exact Ideal.subset_span (by simp [base])

theorem u_mem (p q : Points c) : i c (u c p q) ∈ I c p * I c q := by
  rw [u,map_mul]
  exact Ideal.mul_mem_mul (base_mem c p) (base_mem c q)

theorem im_one (p q : Points c) (red : Reduced c p q) :
    ∃ z ∈ I c p * I c q, z.im = 1 := by
  have one (s : Points c) : ∃ z ∈ I c s, z.im = 1 := by
    cases s with
    | none => exact ⟨Y c, by simp [I],rfl⟩
    | some r =>
      exact ⟨Y c - i c (C r.val.2), Ideal.subset_span (by simp),by simp [Y,i]⟩
  cases p with
  | none => simpa only [I,one_mul] using one q
  | some p =>
    cases q with
    | none => simpa only [I,mul_one] using one (some p)
    | some q =>
      let M := I c (some p) * I c (some q)
      have normIm (z : R c) (hz : z ∈ M) (a : K) (ha : a ≠ 0) (he : z.im = C a) :
          ∃ w ∈ M, w.im = 1 := by
        refine ⟨_,M.mul_mem_left (i c (C a⁻¹)) hz, ?_⟩
        simp [i,he,← Polynomial.C_mul,ha]
      have hp : Y c - i c (C p.val.2) ∈ I c (some p) := Ideal.subset_span (by simp)
      have hq : Y c - i c (C q.val.2) ∈ I c (some q) := Ideal.subset_span (by simp)
      by_cases hx : p.val.1 = q.val.1
      · have hy : -q.val.2 - p.val.2 ≠ 0 := by
          intro bad
          have hneg : -p.val.2 = q.val.2 := by rw [← sub_eq_zero.mp bad,neg_neg]
          exact red.elim (by simp) (fun t => t.elim (by simp)
            (fun h => h (congrArg some (Subtype.ext (Prod.ext hx hneg)))))
        apply normIm _ (Ideal.mul_mem_mul hp hq) _ hy
        simp [Y,i,sub_eq_add_neg,add_comm]
      · apply normIm _ (M.sub_mem (Ideal.mul_mem_mul hp (base_mem c (some q)))
          (Ideal.mul_mem_mul (base_mem c (some p)) hq)) _ (sub_ne_zero.mpr hx)
        simp [Y,i,base]

theorem short (p q : Points c) (red : Reduced c p q) :
    ∃ v : K[X], v.natDegree ≤ 2 ∧ (⟨v,1⟩ : R c) ∈ I c p * I c q := by
  obtain ⟨z,hz,hi⟩ := im_one c p q red
  refine ⟨z.re % u c p q, ?_, ?_⟩
  · have h := (degree_mod_lt z.re (u_ne c p q)).le.trans degree_le_natDegree
    exact (natDegree_le_of_degree_le h).trans (u_le c p q)
  · have h := (I c p * I c q).sub_mem hz
      ((I c p * I c q).mul_mem_left (i c (z.re / u c p q)) (u_mem c p q))
    convert h using 1
    ext1
    · simp [i]
      exact eq_sub_of_add_eq (by rw [mul_comm]; exact EuclideanDomain.mod_add_div z.re (u c p q))
    · simp [i,hi]

variable [CharZero K]

theorem idealBasis (p q : Points c) {v : K[X]}
    (hv : (⟨v,1⟩ : R c) ∈ I c p * I c q) (A B : K[X]) :
    (⟨A,B⟩ : R c) ∈ I c p * I c q ↔ u c p q ∣ A - v*B := by
  constructor
  · intro hz
    have hh := Ideal.mul_mem_mul hz (Ideal.mem_map_of_mem (sigma c) hv)
    rw [Ideal.map_mul, map_I, map_I, mul_mul_mul_comm, pair_prod, pair_prod,
      Ideal.span_singleton_mul_span_singleton, ← map_mul, Ideal.mem_span_singleton,
      i, algebraMap_dvd_iff] at hh
    have hi := hh.2
    change _ ∣ ((⟨A,B⟩ : R c) * star (⟨v,1⟩ : R c)).im at hi
    simp [mul_comm] at hi
    rw [← dvd_neg,neg_sub,sub_eq_add_neg]
    simpa [u,mul_comm,add_comm] using hi
  · rintro ⟨D,hD⟩
    have h := (I c p * I c q).add_mem
      ((I c p * I c q).mul_mem_left (i c D) (u_mem c p q))
      ((I c p * I c q).mul_mem_left (i c B) hv)
    convert h using 1
    ext1 <;> simp [i,mul_comm]
    linear_combination hD

def bound (n : ℤ) := (n/2 + 1).toNat

def fits (n : ℤ) (A : K[X]) := A = 0 ∨ 2*(A.natDegree : ℤ) ≤ n

omit [CharZero K] in
theorem fits_iff (n : ℤ) (A : K[X]) : fits n A ↔ A ∈ degreeLT K (bound n) := by
  by_cases h : A = 0
  · simp [fits,h]
  rw [mem_degreeLT,← natDegree_lt_iff_degree_lt h]
  simp only [fits,h,false_or,bound]
  omega

omit [CharZero K] in
theorem fits_sub (n : ℤ) (A B v : K[X]) (hv : v.natDegree ≤ 2)
    (hb : fits (n-5) B) : fits n A ↔ fits n (A - v*B) := by
  have h : fits n (v*B) := by
    have := natDegree_mul_le (p := v) (q := B)
    rcases hb with rfl | hb
    · simp [fits]
    · exact Or.inr (by omega)
  rw [fits_iff] at h ⊢
  rw [fits_iff]
  exact (Submodule.sub_mem_iff_left _ h).symm

omit [CharZero K] in
theorem fits_mul (n : ℤ) (p q : Points c) (A : K[X]) :
    fits n (u c p q * A) ↔ fits (n - 2*(u c p q).natDegree) A := by
  by_cases h : A = 0
  · simp [h,fits]
  simp only [fits,mul_eq_zero,u_ne c p q,h,false_or,natDegree_mul (u_ne c p q) h]
  omega

def weight (p q : Points c) : ℤ := (u c p q).natDegree

abbrev Coeffs (p q : Points c) (d : ℤ) :=
  degreeLT K (bound (d - weight c p q)) × degreeLT K (bound (d + weight c p q - 5))

def realize (p q : Points c) (d : ℤ) (v : K[X]) :
    Coeffs c p q d →ₗ[K] (K[X] × K[X]) where
  toFun z := (u c p q * z.1.val + v * z.2.val,z.2.val)
  map_add' := by intros; ext1 <;> simp [mul_add,add_add_add_comm]
  map_smul' := by intros; ext1 <;> simp [smul_add]

omit [CharZero K] in
theorem realize_injective (p q : Points c) (d : ℤ) (v : K[X]) :
    Function.Injective (realize c p q d v) := by
  rintro ⟨a,b⟩ ⟨e,f⟩ h
  have h2 : b = f := Subtype.ext (congrArg Prod.snd h)
  subst f
  have h1 : u c p q * a.val + v * b.val = u c p q * e.val + v * b.val :=
    congrArg Prod.fst h
  exact Prod.ext (Subtype.ext (mul_left_cancel₀ (u_ne c p q) (add_right_cancel h1))) rfl

/-- Polynomial functions vanishing at a reduced pair, with infinity
pole bounded by d + m, where m is the number of finite points. -/
def sections (p q : Points c) (red : Reduced c p q) (d : ℤ) :
    Submodule K (K[X] × K[X]) :=
  LinearMap.range (realize c p q d (short c p q red).choose)

theorem mem_sections (p q : Points c) (red : Reduced c p q) (d : ℤ) (A B : K[X]) :
    (A,B) ∈ sections c p q red d ↔
      (⟨A,B⟩ : R c) ∈ I c p * I c q ∧
      fits (d + weight c p q) A ∧ fits (d + weight c p q - 5) B := by
  let v := (short c p q red).choose
  have hv : v.natDegree ≤ 2 ∧ (⟨v,1⟩ : R c) ∈ I c p * I c q :=
    (short c p q red).choose_spec
  rw [idealBasis c p q hv.2]
  have step (D : K[X]) : fits (d + weight c p q) (u c p q * D) ↔
      fits (d - weight c p q) D := by
    rw [fits_mul]
    unfold weight
    ring_nf
  constructor
  · rintro ⟨⟨a,b⟩,h⟩
    change (u c p q * a.val + v * b.val,b.val) = (A,B) at h
    cases h
    have hb := (fits_iff _ _).mpr b.property
    refine ⟨⟨a.val,add_sub_cancel_right _ _⟩,?_,hb⟩
    rw [fits_sub _ _ _ v hv.1 hb, add_sub_cancel_right,step,fits_iff]
    exact a.property
  · rintro ⟨⟨D,hD⟩,ha,hb⟩
    rw [fits_sub _ _ _ v hv.1 hb,hD,step,fits_iff] at ha
    exact ⟨(⟨D,ha⟩,⟨B,(fits_iff _ _).mp hb⟩),Prod.ext (eq_add_of_sub_eq hD).symm rfl⟩

omit [CharZero K] in
theorem dimension (p q : Points c) (red : Reduced c p q) (d : ℤ) :
    Module.finrank K (sections c p q red d) =
      bound (d - weight c p q) + bound (d + weight c p q - 5) := by
  let _ (n : ℕ) : Module.Finite K (degreeLT K n) :=
    Module.Finite.equiv (degreeLTEquiv K n).symm
  have dim (n : ℕ) : Module.finrank K (degreeLT K n) = n := by
    rw [(degreeLTEquiv K n).finrank_eq,Module.finrank_pi]
    simp
  unfold sections
  rw [LinearMap.finrank_range_of_inj (realize_injective c p q d _)]
  unfold Coeffs
  rw [Module.finrank_prod,dim,dim]

omit [CharZero K] in
theorem reduced_bar (p q : Points c) (red : Reduced c p q) :
    Reduced c (bar c p) (bar c q) := by
  rcases red with rfl|rfl|hne
  · exact Or.inl rfl
  · exact Or.inr (.inl rfl)
  · exact Or.inr (.inr (fun e => hne ((Function.LeftInverse.injective (bar_bar c)) e)))

omit [CharZero K] in
theorem riemannRoch (p q : Points c) (red : Reduced c p q) (d : ℤ) :
    (Module.finrank K (sections c p q red d) : ℤ) -
    Module.finrank K (sections c (bar c p) (bar c q) (reduced_bar c p q red) (2-d)) =
    d - 1 := by
  have hb (r : Points c) : base c (bar c r) = base c r := by cases r <;> rfl
  rw [dimension, dimension]
  unfold weight u bound
  rw [hb,hb]
  omega

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.mem_sections
#print axioms ThetaSquare.Quintic.riemannRoch
