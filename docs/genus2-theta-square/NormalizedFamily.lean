import MovingFamily

/-! Subtract one fiber, pulled back from the first factor. -/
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

def basedFamily {S : OverK K} (a : Classes (S ⊗ T)) (y : FieldPoint T) :=
  a - along (fst S T) (along (sliceAt y) a)

omit [CharZero K] [IsAlgClosed K] in
theorem based_slice {S : OverK K} (a : Classes (S ⊗ T)) (x y : FieldPoint T) :
    along (sliceAt x) (basedFamily a y) = along (sliceAt x) a - along (sliceAt y) a := by
  unfold basedFamily
  refine (map_sub (along (sliceAt x)) a _).trans ?_
  rw [along_comp,sliceAt,lift_fst,along_id]

omit [CharZero K] [IsAlgClosed K] in
theorem based_origin {S : OverK K} (a : Classes (S ⊗ T)) (y : FieldPoint T) :
    along (sliceAt y) (basedFamily a y) = 0 := (based_slice a y y).trans (sub_self (along (sliceAt y) a))

variable [Smooth T.hom] [IsProper T.hom] [GeometricallyIntegral T.hom]

theorem invariant_restriction (a : Classes (JObj c ⊗ T)) (x y : FieldPoint T) (z : Pic c) :
    let D := jacIndex c (along (sliceAt x) (basedFamily a y))
    abelPull c (translateClass c z D) = abelPull c D := by
  let B := movingFamily c (basedFamily a y)
  have h (p : FieldPoint (JObj c)) : fiberIndex c (lift p y) B = 0 := by
    unfold B
    rw [moving_index,based_origin,map_zero,map_zero,map_zero]
  have e := class_rigidity c B y h x (namedPoint c z) (namedPoint c 0)
  unfold B at e
  rw [moving_index,moving_index,jClass_named,jClass_named,translate_zero] at e
  exact e

theorem invariant_degree (a : Classes (JObj c ⊗ T)) (x y : FieldPoint T) :
    degreeOn c (jacIndex c (along (sliceAt x) (basedFamily a y))) = 0 := by
  let B : Classes (CObj c ⊗ T) := along (lift (fst _ _ ≫ abelOver c) (snd _ _)) a
  have e (t : FieldPoint T) :
      fiberIndex c t B = abelPull c (jacIndex c (along (sliceAt t) a)) := by
    change curveIndex c (along (sliceAt t) B) = _
    have m : sliceAt t ≫ lift (fst _ _ ≫ abelOver c) (snd _ _) =
        abelOver c ≫ sliceAt t := by
      simp only [sliceAt,comp_lift,lift_fst_assoc,lift_snd,Category.id_comp,Category.comp_id,
        comp_toUnit_assoc]
    unfold B
    rw [along_comp,m,← along_comp,index_restriction]
    rfl
  have d := degree_same c B x y
  rw [e,e] at d
  erw [based_slice,map_sub (jacIndex c),map_sub (degreeOn c),sub_eq_zero]
  exact d

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.invariant_restriction
#print axioms ThetaSquare.Quintic.invariant_degree
