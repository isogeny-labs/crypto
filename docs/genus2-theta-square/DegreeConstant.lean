import CurveVariation

/-! The degree is constant, and the locus of any given fiber class is closed. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open KPoints
attribute [local instance] fieldTopology
attribute [local instance] jo_proper jo_integral
attribute [local instance] co_smooth co_proper co_integral co_geo smooth_product
  integral_product proper_prod
open KPoints.PLine
attribute [local instance] jo_geo jo_smooth
variable {T : OverK K}
variable [Smooth T.hom] [IsProper T.hom] [GeometricallyIntegral T.hom]

omit [CharZero K] [IsAlgClosed K] [Smooth T.hom] [IsProper T.hom] in
theorem base_integral (T : OverK K) [GeometricallyIntegral T.hom] :
    AlgebraicGeometry.IsIntegral T.left :=
  GeometricallyIntegral.isIntegral_of_subsingleton T.hom

theorem degree_same (a : Classes (CObj c ⊗ T)) (p q : FieldPoint T) :
    (fiberIndex c p a).2 = (fiberIndex c q a).2 := by
  have := base_integral T
  have loc (z : FieldPoint T) :
      ∀ᶠ t in gen T, (fiberIndex c t a).2 = (fiberIndex c z a).2 := by
    apply Eventually.filter_mono (KPoints.gen_le z)
    filter_upwards [degree_upper c a z,degree_upper c (-a) z] with t h i
    erw [map_neg (fiberIndex c t) a,map_neg (fiberIndex c z) a,Prod.snd_neg,Prod.snd_neg,neg_le_neg_iff] at i
    exact le_antisymm h i
  obtain ⟨_,r,s⟩ := ((loc p).and (loc q)).exists
  exact r.symm.trans s

theorem zero_locus (a : Classes (CObj c ⊗ T)) :
    IsClosed {p : FieldPoint T | fiberIndex c p a = 0} := by
  apply isClosed_iff_frequently.mpr
  intro p h
  obtain ⟨L,rfl⟩ := PLine.all_classes a
  obtain ⟨q,z,b⟩ := (h.and_eventually
    (section_upper L (curve_generation c) (curve_sections_finite c) p)).exists
  change fiberIndex c q L.cl = 0 at z
  have j : (curveIndex c (fiberLine L q).cl).2 = 0 := congrArg Prod.snd z
  have w : 1 ≤ hZero c (fiberLine L q) :=
    (hZero_zero c (fiberLine L q) j).mpr ((curveIndex c).injective (z.trans (map_zero (curveIndex c)).symm))
  have e : (curveIndex c (fiberLine L p).cl).2 = 0 := (degree_same c L.cl p q).trans j
  have k := (hZero_zero c (fiberLine L p) e).mp (w.trans b)
  change curveIndex c (fiberLine L p).cl = 0
  exact (congrArg (curveIndex c) k).trans (map_zero _)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.degree_same
#print axioms ThetaSquare.Quintic.zero_locus
