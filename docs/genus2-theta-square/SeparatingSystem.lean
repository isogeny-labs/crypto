import SeparateCharts
import RowRings

/-! Recover the seven generators on each distinguished open of the larger system. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Projective MvPolynomial
attribute [local instance] MvPolynomial.gradedAlgebra

omit [CharZero K] [IsAlgClosed K] in
theorem generator_onto {R : Type} [CommRing R] (f : R →+* datumRing c)
    (a : ∀ x, algebraMap K (datumRing c) x ∈ f.range)
    (b : ∀ k, generator c k ∈ f.range) : Function.Surjective f := by
  rintro ⟨t,ht⟩
  change (⟨t,ht⟩ : datumRing c) ∈ f.range
  induction ht using Algebra.adjoin_induction with
  | mem u e =>
    obtain ⟨i,rfl⟩ := e
    exact b i
  | algebraMap k => exact a k
  | add _ _ _ _ m n => exact f.range.add_mem m n
  | mul _ _ _ _ m n => exact f.range.mul_mem m n

variable (B : BranchPair c) {n : ℕ} (hn : 0 < n) (h : ClearsRows c B n)

def highForm (n : ℕ) (t : SurfaceIndex) := fourMer c B t.1 ^ n * lifted c B t

theorem highForm_base (n : ℕ) (i : Fin 4) :
    highForm c B n (i,none) = fourMer c B i ^ n := by
  change _ * embedAt c _ 1 = _
  rw [map_one,mul_one]

def separatingRows (hn : 0 < n) (h : ClearsRows c B n) : SurfaceRows c B SurfaceIndex where
  index i := (i,none)
  form := highForm c B n
  ne i := by rw [highForm_base]; exact pow_ne_zero n (fourMer_ne c B i)
  row i t := (h i t).choose
  formula i t := by
    rw [highForm_base]
    exact (h i t).choose_spec
  domain i j d := by
    rw [h.base c B,Subalgebra.coe_pow,Pi.pow_apply,pow_ne_zero_iff hn.ne']
    exact ratio_open c B i j d

theorem separating_onto (i : Fin 4) :
    Function.Surjective ((separatingRows c B hn h).coordinateRing c i) := by
  let D := separatingRows c B hn h
  apply generator_onto c _ (D.containsBase c i)
  intro k
  exact (h.self c B i k) ▸ D.contains c i (i,some k)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.separating_onto
