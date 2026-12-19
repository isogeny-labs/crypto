import ClassConstant

/-! If one entire fiber has class zero, nearby fibers are constant
in the same direction. -/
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
variable {Y : OverK K} [Smooth Y.hom] [IsProper Y.hom] [GeometricallyIntegral Y.hom]
variable (D : Classes (CObj c ⊗ (Y ⊗ T)))
attribute [local instance] geo_prod

theorem rigid_near (t : FieldPoint T)
    (zero : ∀ x : FieldPoint Y, fiberIndex c (lift x t) D = 0) :
    ∀ᶠ s in 𝓝 t, ∀ x y : FieldPoint Y,
      fiberIndex c (lift x s) D = fiberIndex c (lift y s) D := by
  have := proper_snd Y T
  obtain ⟨U,u,m⟩ := affine_neighborhood (namedPoint c 0)
  have e (p : FieldPoint (Y ⊗ T)) (j : p ≫ snd _ _ = t) :
      ∀ᶠ q in 𝓝 p, KPoints.atPoint (classMap c D q) ∈ U := by
    have i : p = lift (p ≫ fst _ _) t := by rw [← j,pair_id]
    have l : classMap c D p = namedPoint c 0 := by
      rw [i,classMap,zero]
      rfl
    exact (classMap_continuous c D).continuousAt.eventually
      (mem_near (show KPoints.atPoint (classMap c D p) ∈ U by rw [l]; exact m))
  filter_upwards [tube (snd Y T) t e] with s k x y
  let B := along (reparam (CObj c) (sliceAt (S := Y) s)) D
  have a (p : FieldPoint Y) : fiberIndex c p B = fiberIndex c (lift p s) D := by
    unfold B
    rw [fiber_reparam,at_right]
  have b (p : FieldPoint Y) : KPoints.atPoint (classMap c B p) ∈ U := by
    rw [classMap,a]
    exact k (lift p s) (lift_snd _ _)
  rw [← a,← a]
  exact Prod.ext (by rw [← read_classMap,← read_classMap,class_constant c B u b x y])
    (degree_same c B x y)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.rigid_near
