import CurveSeeSaw

/-! Both restrictions of the Abel sum and its invariance under exchange. -/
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

def pairSwap : pairSpace c ⟶ pairSpace c := lift (snd _ _) (fst _ _)

theorem pair_exchange : pairSwap c ≫ pairCover c = pairCover c := by
  apply jmap_ext c
  intro p
  have e := pair_id p
  rw [← Category.assoc]
  generalize p ≫ fst (CObj c) (CObj c) = x at e
  generalize p ≫ snd (CObj c) (CObj c) = y at e
  rw [← e,pairSwap,comp_lift,lift_snd,lift_fst]
  exact (pair_project c y x).trans ((add_comm _ _).trans (pair_project c x y).symm)

theorem slice_sum (t : FieldPoint (CObj c)) :
    sliceAt t ≫ pairCover c = curveAt c (t ≫ abelOver c) := by
  unfold sliceAt pairCover curveAt byPoint
  simp only [comp_lift_assoc,lift_fst_assoc,lift_snd_assoc,Category.assoc,Category.id_comp,
    Category.comp_id,comp_toUnit_assoc]
  rfl

theorem left_sum (t : FieldPoint (CObj c)) :
    sliceLeft t ≫ pairCover c = curveAt c (t ≫ abelOver c) := by
  rw [← slice_sum,← pair_exchange c]
  have a : sliceLeft (T := CObj c) t ≫ pairSwap c = sliceAt t := by
    rw [pairSwap,sliceLeft,sliceAt,comp_lift,lift_snd,lift_fst]
  rw [← Category.assoc,a,pair_exchange]

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.pair_exchange
#print axioms ThetaSquare.Quintic.slice_sum
