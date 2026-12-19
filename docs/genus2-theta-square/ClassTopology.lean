import ClosedClassGraph

/-! Closed projections give continuity and closedness for the curve-class map. -/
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
variable (a : Classes (CObj c ⊗ T))

theorem classMap_continuous : Continuous (classMap c a) := by
  have : IsProper (fst T (JObj c)).left := by rw [Over.fst_left]; infer_instance
  apply continuous_iff_isClosed.mpr
  intro D h
  let E := classGraph c a ∩ (fun q => q ≫ snd T (JObj c)) ⁻¹' D
  have r := closed_map (fst T (JObj c)) E
    ((graph_closed c a).inter (h.preimage (KPoints.continuous _)))
  have e : (fun q => q ≫ fst T (JObj c)) '' E = (classMap c a) ⁻¹' D := by
    ext t
    constructor
    · rintro ⟨q,⟨i,j⟩,rfl⟩
      change classMap c a (q ≫ fst _ _) ∈ D
      exact (show classMap c a (q ≫ fst _ _) = q ≫ snd _ _ from i).symm ▸
        (show q ≫ snd _ _ ∈ D from j)
    intro i
    refine ⟨lift t (classMap c a t),⟨?_,?_⟩,lift_fst _ _⟩
    · change classMap c a (lift t _ ≫ fst _ _) = lift t (classMap c a t) ≫ snd _ _
      rw [lift_fst,lift_snd]
    · change lift t _ ≫ snd _ _ ∈ D
      rwa [lift_snd]
  exact e ▸ r

theorem classMap_closed : IsClosedMap (classMap c a) := by
  have := proper_snd T (JObj c)
  intro D h
  let E := classGraph c a ∩ (fun q => q ≫ fst T (JObj c)) ⁻¹' D
  have r := closed_map (snd T (JObj c)) E
    ((graph_closed c a).inter (h.preimage (KPoints.continuous _)))
  have e : (fun q => q ≫ snd T (JObj c)) '' E = (classMap c a) '' D := by
    ext z
    constructor
    · rintro ⟨q,⟨i,j⟩,rfl⟩
      exact ⟨_,j,i⟩
    rintro ⟨t,i,rfl⟩
    refine ⟨lift t (classMap c a t),⟨?_,?_⟩,lift_snd _ _⟩
    · change classMap c a (lift t _ ≫ fst _ _) = lift t (classMap c a t) ≫ snd _ _
      rw [lift_fst,lift_snd]
    · change lift t _ ≫ fst _ _ ∈ D
      rwa [lift_fst]
  exact e ▸ r

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.classMap_continuous
#print axioms ThetaSquare.Quintic.classMap_closed
