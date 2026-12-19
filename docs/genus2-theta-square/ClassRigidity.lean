import RigidNeighborhood

/-! Rigidity of the index of a family on C × (Y × T). -/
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

theorem class_rigidity (t : FieldPoint T)
    (zero : ∀ x : FieldPoint Y, fiberIndex c (lift x t) D = 0)
    (s : FieldPoint T) (x y : FieldPoint Y) :
    fiberIndex c (lift x s) D = fiberIndex c (lift y s) D := by
  have := base_integral T
  let f (v : FieldPoint Y) := reparam (CObj c) (sliceLeft (T := T) v)
  let B := along (f x) D - along (f y) D
  have e (r : FieldPoint T) : fiberIndex c r B = 0 ↔
      fiberIndex c (lift x r) D = fiberIndex c (lift y r) D := by
    have w (v : FieldPoint Y) : fiberIndex c r (along (f v) D) = fiberIndex c (lift v r) D :=
      (fiber_reparam c _ r D).trans (congrArg (fun z => fiberIndex c z D) (at_left v r))
    exact (congrArg (· = 0) (map_sub (fiberIndex c r) (along (f x) D) (along (f y) D))).to_iff.trans
      (sub_eq_zero.trans (congrArg₂ (· = ·) (w x) (w y)).to_iff)
  apply (e s).mp
  by_contra h
  have n := (zero_locus c B).isOpen_compl.eventually_mem (show s ∈ _ from h)
  obtain ⟨r,i,j⟩ := ((n.filter_mono (KPoints.gen_le s)).and
    ((rigid_near c D t zero).filter_mono (KPoints.gen_le t))).exists
  exact i ((e r).mpr (j x y))

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.class_rigidity
