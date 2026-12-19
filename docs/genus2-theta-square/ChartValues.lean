import RationalPoints
import SpecValues

/-! The spectrum chart and the divisor-class parametrization agree on all K-points. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric

omit [CharZero K] [IsAlgClosed K] in
theorem datum_prime (d : Datum c) :
    (show PrimeSpectrum (datumRing c) from place _ (evaluated (datumRing c) d)).asIdeal =
      vanish (datumRing c) {d} := by
  ext a
  change a.val d ∈ IsLocalRing.maximalIdeal K ↔ ∀ t ∈ ({d} : Set _), a.val t = 0
  rw [IsLocalRing.maximalIdeal_eq_bot,Ideal.mem_bot,Set.forall_mem_singleton]

theorem datum_locus (d : Datum c) :
    primeHomeo (datumRing c) (datum_points c) (place _ (evaluated (datumRing c) d)) =
      ZPoint.point d := by
  have := closed_points c
  have := (chart_open c 0).isEmbedding.t1Space
  apply ZPoint.ext
  rw [ZPoint.point_locus]
  change locusOf _ (show PrimeSpectrum (datumRing c) from
    place _ (evaluated (datumRing c) d)).asIdeal = {d}
  rw [datum_prime]
  exact locus_vanish _ isClosed_singleton

theorem chart_field_point (b : Pic c) (d : Datum c) :
    (evaluated (datumRing c) d).val ≫ enterJac c b =
      (rationalPoint c (chart c b d)).val := by
  have := surface_finiteType c
  apply ext_of_apply_closedPoint_eq (jacBase c) _ (rationalPoint c _).property
  · refine Eq.trans ?_ (rational_apply c (chart c b d)).symm
    change ZPoint.push (chart_open c b).continuous
      (primeHomeo (datumRing c) (datum_points c) (place _ (evaluated (datumRing c) d))) = _
    rw [datum_locus,ZPoint.push_point]
    rfl
  rw [Category.assoc,enterJac_over]
  exact (evaluated (datumRing c) d).property

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.chart_field_point
