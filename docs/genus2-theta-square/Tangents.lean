import Sections

/-!
The principal-parts test for two distinct points. This file concerns
rational functions on the curve. The link from a repeated intersection
on the surface is a separate input in ThetaSquare.Geometry.
-/

noncomputable section
namespace ThetaSquare.Quintic
open Polynomial QuadraticAlgebra

variable {K : Type} [Field K] (c : Model K)

/-- A nonconstant rational function (A + B Y)/u with poles bounded by
P + Q. Clearing the denominator forces vanishing at the conjugates.
A nonzero principal part means the numerator is not a constant times u. -/
def PrincipalPart (p q : Points c) : Prop :=
  ∃ A B : K[X], (⟨A,B⟩ : R c) ∈ I c (bar c p) * I c (bar c q) ∧
    fits (2 + weight c p q) A ∧ fits (2 + weight c p q - 5) B ∧
    ¬ (B = 0 ∧ ∃ k : K, A = C k * u c p q)

theorem bar_u (p q : Points c) : u c (bar c p) (bar c q) = u c p q := by
  cases p <;> cases q <;> rfl

variable [CharZero K]

theorem noPart (p q : Points c) (ne : p ≠ q) (red : Reduced c p q) :
    ¬ PrincipalPart c p q := by
  rintro ⟨A,B,h,ha,hb,hn⟩
  have bd := u_le c p q
  unfold fits weight at hb ha
  have hB : B = 0 := hb.resolve_right (by omega)
  subst B
  obtain ⟨v,_,hv⟩ := short c _ _ (reduced_bar c p q red)
  rw [idealBasis c _ _ hv,bar_u,mul_zero,sub_zero] at h
  obtain ⟨D,hd⟩ := h
  apply hn
  refine ⟨rfl,?_⟩
  by_cases hD : D = 0
  · exact ⟨0,by simp [hd,hD]⟩
  have pos : 0 < (u c p q).natDegree := by
    by_contra! hz
    have e : p = none ∧ q = none := by
      rw [u,natDegree_mul (base_ne c p) (base_ne c q)] at hz
      cases p <;> cases q <;> simp [base] at hz ⊢
    obtain ⟨rfl,rfl⟩ := e
    exact ne rfl
  rw [hd,natDegree_mul (u_ne c p q) hD] at ha
  have d0 : D.natDegree = 0 := by
    rcases ha with hh|hh
    · exact False.elim (mul_ne_zero (u_ne c p q) hD hh)
    · omega
  exact ⟨D.coeff 0,by rw [hd,← eq_C_of_natDegree_eq_zero d0,mul_comm]⟩

theorem part_iff (p q : Points c) (ne : p ≠ q) :
    PrincipalPart c p q ↔ bar c p = q := by
  constructor
  · intro h
    by_contra hn
    exact noPart c p q ne (Or.inr (Or.inr hn)) h
  · rintro rfl
    cases p with
    | none => exact False.elim (ne rfl)
    | some p =>
      let a := X - C p.val.1
      have da : a.natDegree = 1 := natDegree_X_sub_C _
      have hu : u c (some p) (bar c (some p)) = a*a := rfl
      have du : (a*a).natDegree = 2 := by
        rw [natDegree_mul (X_sub_C_ne_zero _) (X_sub_C_ne_zero _),da]
      refine ⟨a,0,?_,?_,Or.inl rfl,?_⟩
      · rw [bar_bar,mul_comm,pair_prod]
        exact Ideal.subset_span (Set.mem_singleton _)
      · unfold weight
        rw [hu,du]
        right
        rw [da]
        norm_num
      · rintro ⟨_,k,hk⟩
        by_cases h : k = 0
        · exact X_sub_C_ne_zero p.val.1 (by simpa [h] using hk)
        have d := congrArg natDegree hk
        rw [da,hu,natDegree_mul (Polynomial.C_ne_zero.mpr h)
          (mul_ne_zero (X_sub_C_ne_zero _) (X_sub_C_ne_zero _)),du,natDegree_C] at d
        omega

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.part_iff
