import ProjectedChains
import Mathlib.RingTheory.KrullDimension.Polynomial
import Mathlib.RingTheory.KrullDimension.Field
import Mathlib.Topology.KrullDimension

noncomputable section
open TopologicalSpace Order ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

theorem plane_dimension : ringKrullDim (planeRing c) ≤ 2 := by
  unfold planeRing generated
  rw [Algebra.adjoin_range_eq_range_aeval]
  apply le_trans (ringKrullDim_le_of_surjective
    (MvPolynomial.aeval (horizontal c)).rangeRestrict.toRingHom
    (MvPolynomial.aeval (horizontal c)).rangeRestrict_surjective)
  rw [MvPolynomial.ringKrullDim_of_isNoetherianRing_of_finite,ringKrullDim_eq_zero_of_field]
  simp

variable [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

theorem distinct_chart (z : Pic c) : ∃ b d, chart c b d = z ∧ disc c d ≠ 0 := by
  obtain ⟨b,d,_,n,e⟩ := regular_pair_chart c (regular_constant c (finiteRing c)
    (affine_at c 0).choose z)
  exact ⟨b,_,by rw [chart,center e,add_sub_cancel_right],n⟩

theorem projected_series (P : LTSeries (IrreducibleCloseds (Pic c))) :
    ∃ Q : LTSeries (PrimeSpectrum (planeRing c)), Q.length = P.length := by
  obtain ⟨z,hz⟩ := P.head.isIrreducible.nonempty
  obtain ⟨b,d,rfl,ne⟩ := distinct_chart c z
  have hd (i) : chart c b d ∈ P i := P.head_le i hz
  let r (i) := (chart c b) ⁻¹' (P i : Set (Pic c))
  have k (i) : IsIrreducible (r i) :=
    (P i).isIrreducible.preimage (chart_open c b) ⟨_,hd i,d,rfl⟩
  let f : Fin (P.length+1) → PrimeSpectrum (planeRing c) := fun i =>
    ⟨projectedIdeal c (r i.rev),by have := vanish_prime (datumRing c) (k i.rev); exact Ideal.comap_isPrime _ _⟩
  have mono : StrictMono f := by
    intro i j h
    exact chart_strict c (P.strictMono (Fin.rev_lt_rev.mpr h)) b (hd _) ne
  exact ⟨LTSeries.mk P.length f mono,rfl⟩

theorem upper_dimension : topologicalKrullDim (Pic c) ≤ 2 := by
  apply iSup_le
  intro P
  obtain ⟨Q,h⟩ := projected_series c P
  rw [← h]
  exact (LTSeries.length_le_krullDim Q).trans (plane_dimension c)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.upper_dimension
