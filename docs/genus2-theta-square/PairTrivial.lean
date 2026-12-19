import PairSlices

/-! Vanishing along every translated Abel curve implies triviality
after pullback to the entire product of two curves. -/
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

theorem pair_trivial (a : Classes (JObj c))
    (h : ∀ z, abelPull c (translateClass c z (jacIndex c a)) = 0) :
    along (pairCover c) a = 0 := by
  have e (t : FieldPoint (CObj c)) :
      along (curveAt c (t ≫ abelOver c)) a = 0 :=
    (curveIndex c).injective ((index_at c _ a).trans ((h _).trans (map_zero (curveIndex c)).symm))
  have v (t : FieldPoint (CObj c)) :
      fiberIndex c t (along (pairCover c) a) = 0 := by
    change curveIndex c (along (sliceAt t) (along (pairCover c) a)) = 0
    rw [along_comp,slice_sum,e,map_zero]
  rw [curve_see_saw c _ (nameC c none) v,along_comp (sliceLeft (nameC c none)) (pairCover c),left_sum,e,map_zero]

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.pair_trivial
