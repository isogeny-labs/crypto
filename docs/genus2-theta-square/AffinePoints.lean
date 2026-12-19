import LocalMap
import Mathlib.RingTheory.Nullstellensatz

/-! Nullstellensatz for a finitely generated algebra of functions whose
geometric points are exhausted by evaluation. -/
noncomputable section
open Filter
namespace ThetaSquare.Affine
variable {K T ι : Type} [Field K]

def atPoint (A : Coord K T) (x : T) : A →ₐ[K] K :=
  (Pi.evalAlgHom K (fun _ : T => K) x).comp A.val

def EnoughPoints (A : Coord K T) : Prop :=
  ∀ φ : A →ₐ[K] K, ∃ x, atPoint A x = φ

theorem determined (v : ι → T → K) {φ ψ : generated v →ₐ[K] K}
    (h : ∀ i, φ ⟨_,coord_mem v i⟩ = ψ ⟨_,coord_mem v i⟩) : φ = ψ := by
  apply AlgHom.ext
  rintro ⟨f,hf⟩
  unfold generated at hf
  induction hf using Algebra.adjoin_induction with
  | mem f t =>
    obtain ⟨i,rfl⟩ := t
    exact h i
  | algebraMap r =>
    exact (φ.commutes r).trans (ψ.commutes r).symm
  | add x y hx hy a b =>
    exact (map_add φ ⟨x,hx⟩ ⟨y,hy⟩).trans
      ((congrArg₂ (· + ·) a b).trans (map_add ψ ⟨x,hx⟩ ⟨y,hy⟩).symm)
  | mul x y hx hy a b =>
    exact (map_mul φ ⟨x,hx⟩ ⟨y,hy⟩).trans
      ((congrArg₂ (· * ·) a b).trans (map_mul ψ ⟨x,hx⟩ ⟨y,hy⟩).symm)

variable [IsAlgClosed K] {A : Coord K T} [Algebra.FiniteType K A]

theorem EnoughPoints.maximal (h : EnoughPoints A) (I : Ideal A) [I.IsMaximal] :
    ∃ x : T, ∀ f : A, f ∈ I ↔ f.val x = 0 := by
  let := Ideal.Quotient.field I
  have := finite_of_finite_type_of_isJacobsonRing K (A ⧸ I)
  let j := IsAlgClosed.lift (R := K) (S := A ⧸ I) (M := K)
  obtain ⟨x,e⟩ := h (j.comp (Ideal.Quotient.mkₐ K I))
  refine ⟨x,fun f => ?_⟩
  change _ ↔ atPoint A x f = 0
  rw [e,AlgHom.comp_apply,map_eq_zero_iff j j.injective]
  exact Ideal.Quotient.eq_zero_iff_mem.symm

theorem EnoughPoints.power (h : EnoughPoints A) (I : Ideal A) (f : A)
    (u : ∀ x, (∀ g ∈ I, g.val x = 0) → f.val x = 0) :
    ∃ n : ℕ, f^n ∈ I := by
  have := isJacobsonRing_of_finiteType (A := K) (B := A)
  change f ∈ I.radical
  rw [Ideal.radical_eq_jacobson]
  apply Ideal.mem_sInf.mpr
  rintro J ⟨i,hj⟩
  obtain ⟨x,e⟩ := h.maximal J
  exact (e f).mpr (u x fun g hg => (e g).mp (i hg))

end ThetaSquare.Affine
