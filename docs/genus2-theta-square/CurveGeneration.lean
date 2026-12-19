import CurveCoordinates

/-! The two standard affine charts are nonvanishing loci of sections. -/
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

omit [CharZero K] [IsAlgClosed K] in
theorem curve_chart_section (U V : (scheme c).Opens) (e : U ⊔ V = ⊤)
    (f : FF c) (n : f ≠ 0) (t : ∀ p, p ∈ V ↔ f ∈ stalkRing c p)
    (r : ∀ p, p ∈ U ↔ f⁻¹ ∈ stalkRing c p) :
    ∃ L : PLine (CObj c), ∃ v ∈ L.globals,
      ∀ p, v p ≠ 0 ↔ KPoints.atPoint p ∈ U := by
  let s : Γ(scheme c, V) := ⟨fun _ => f,fun _ _ => rfl,fun p => (t _).mp p.property⟩
  obtain ⟨a,b,h⟩ := scalar_local (S := CObj c) (U := V) s
  apply chart_section (S := CObj c) (U := U) (V := V) e a b
  intro q i
  exact (congrArg (· ≠ 0) (h q i)).to_iff.trans (values_nonzero c U V f n s (fun _ => rfl) r (toPoint _ q) i)

omit [CharZero K] [IsAlgClosed K] in
theorem curve_generation : AffineSections (CObj c) := by
  intro p
  have i : KPoints.atPoint p ∈ firstOpen c ⊔ secondOpen c := by
    rw [chart_union]; exact True.intro
  rcases (show KPoints.atPoint p ∈ firstOpen c ∨ KPoints.atPoint p ∈ secondOpen c from i)
    with m|m
  · obtain ⟨L,v,h,r⟩ := curve_chart_section c _ _ (chart_union c) (recip c) (recip_ne c)
      (domain_back c) (by simpa only [recip,inv_inv] using domain_front c)
    have a : IsAffineOpen (firstOpen c) := by
      rw [show firstOpen c = (enterFirst c).opensRange from rfl]
      exact isAffineOpen_opensRange _
    exact ⟨firstOpen c,a,L,v,h,(r _).mpr m,fun q => (r q).mp⟩
  obtain ⟨L,v,h,r⟩ := curve_chart_section c (secondOpen c) (firstOpen c)
    ((sup_comm _ _).trans (chart_union c)) (xcoord c) (xcoord_ne c)
    (domain_front c) (domain_back c)
  have a : IsAffineOpen (secondOpen c) := by
    rw [show secondOpen c = (enterSecond c).opensRange from rfl]
    exact isAffineOpen_opensRange _
  exact ⟨secondOpen c,a,L,v,h,(r _).mpr m,fun q => (r q).mp⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.curve_generation
