import CurveSeeSaw

/-! A family with constant class on the first factor is an external sum. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}
namespace PLine

theorem along_unit (f : FieldPoint T) (a : Classes T) :
    along (toUnit S ≫ f) a = 0 := by
  obtain ⟨N,rfl⟩ := all_classes a
  rw [← cl_pull]
  apply class_zero.mpr
  refine ⟨fun _ => 1,fun q => ?_,fun _ => one_ne_zero⟩
  change ScalarAt (fun p : FieldPoint S =>
    1 / N.frame (q ≫ toUnit S ≫ f) (p ≫ toUnit S ≫ f)) q
  simp only [comp_toUnit_assoc,toUnit_unit,Category.id_comp]
  exact scalar_const _

end PLine
end ThetaSquare.Quintic.KPoints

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

theorem external_sum (a : Classes (CObj c ⊗ T)) (p : FieldPoint (CObj c))
    (b : Classes (CObj c)) (h : ∀ t : FieldPoint T, along (sliceAt t) a = b) :
    a = along (fst (CObj c) T) b + along (snd (CObj c) T) (along (sliceLeft p) a) := by
  let d := a - along (fst (CObj c) T) b
  have i (t : FieldPoint T) : fiberIndex c t d = 0 := by
    change curveIndex c (along (sliceAt t) d) = 0
    unfold d
    erw [map_sub (along (sliceAt t)),h,along_comp,sliceAt,lift_fst,along_id,sub_self b,map_zero (curveIndex c)]
  have e := curve_see_saw c d p i
  unfold d at e
  have m : along (sliceLeft p) (a - along (fst (CObj c) T) b) = along (sliceLeft p) a := by
    refine (map_sub (along (sliceLeft p)) a (along (fst (CObj c) T) b)).trans ?_
    rw [along_comp,sliceLeft,lift_fst,along_unit]
    exact sub_zero (along (sliceLeft p) a)
  rw [m] at e
  exact (sub_eq_iff_eq_add' (a := a)).mp e

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.external_sum
