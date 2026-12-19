import SurfaceSpace

/-! All translates are affine opens of the same scheme. The stalks
at nonclosed points are compared inside the common field. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

theorem surface_chart_mem (b : Pic c) (P : PrimeSpectrum (datumRing c)) (r : Mer c) :
    r ∈ surfaceRing c (surfaceChart c b P) ↔
      ∃ d ∈ locusOf (datumRing c) P.asIdeal, JGood c (chart c b d) r := by
  exact ZPoint.push_touch (chart_open c b).continuous (good_open c r)
    (primeHomeo (datumRing c) (datum_points c) P)

theorem surface_fraction (b : Pic c) (P : PrimeSpectrum (datumRing c)) (r : Mer c) :
    r ∈ surfaceRing c (surfaceChart c b P) ↔
      ∃ a d : datumRing c, d ∉ P.asIdeal ∧ r = embedAt c b a / embedAt c b d := by
  rw [surface_chart_mem]
  constructor
  · rintro ⟨x,e,h⟩
    obtain ⟨d,a,n,w⟩ := chart_denominator c h
    have m : d ∉ P.asIdeal := fun g => n (e d g)
    have v := (unit_embed c b x d).mpr n
    exact ⟨a,d,m,(eq_div_iff v.1).mpr ((mul_comm _ _).trans w)⟩
  rintro ⟨a,d,m,rfl⟩
  obtain ⟨x,e,n⟩ := locus_avoid (datumRing c) (datum_points c) P m
  have v := (unit_embed c b x d).mpr n
  rw [div_eq_mul_inv]
  exact ⟨x,e,((rep_embed c b x a).good c).mul c v.2.2⟩

theorem surface_chart_ring (b : Pic c) (P : PrimeSpectrum (datumRing c)) :
    letI := chartAlgebra c b
    letI := chart_fraction_field c b
    surfaceRing c (surfaceChart c b P) = Chart.localRing (Mer c) P := by
  let := chartAlgebra c b
  have := chart_fraction_field c b
  ext r
  exact (surface_fraction c b P r).trans (Chart.regular_iff (Mer c) P r).symm

theorem affine_surface : AffineCover (surfaceSpace c) := by
  intro p
  obtain ⟨b,h⟩ := surface_cover c p
  let := chartAlgebra c b
  have := chart_fraction_field c b
  obtain ⟨U,w⟩ := Functions.affine_open (surfaceRing c) (genericJ c) (surfaceChart c b)
    (surface_embedding c b) (surface_chart_ring c b) p h
  exact ⟨U,CommRingCat.of (datumRing c),w⟩

def jacScheme : Scheme := asScheme (surfaceSpace c) (affine_surface c)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.surface_chart_ring
#print axioms ThetaSquare.Quintic.jacScheme
