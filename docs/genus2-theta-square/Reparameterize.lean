import DegreeConstant

/-! Pullback along a map of parameters. -/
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
variable {Y Z : OverK K}

def reparam (S : OverK K) (f : T ⟶ Y) : S ⊗ T ⟶ S ⊗ Y :=
  lift (fst _ _) (snd _ _ ≫ f)

omit [CharZero K] [IsAlgClosed K] in
theorem slice_reparam (S : OverK K) (f : T ⟶ Y) (t : FieldPoint T) :
    sliceAt t ≫ reparam S f = sliceAt (t ≫ f) := by
  rw [sliceAt,sliceAt,reparam,comp_lift,lift_fst,lift_snd_assoc,Category.assoc]

theorem fiber_reparam (f : T ⟶ Y) (t : FieldPoint T) (a : Classes (CObj c ⊗ Y)) :
    fiberIndex c t (along (reparam _ f) a) = fiberIndex c (t ≫ f) a := by
  change curveIndex c (along (sliceAt t) _) = curveIndex c (along (sliceAt (t ≫ f)) a)
  rw [along_comp,slice_reparam]

def poincareClass := Fiber.cls (S := CObj c ⊗ JObj c) (curve_family_rank c)

theorem poincare_index (p : FieldPoint (JObj c)) :
    fiberIndex c p (poincareClass c) = (jClass c p,0) := by
  obtain ⟨x,rfl⟩ : ∃ x, namedPoint c x = p := ⟨_,named_jClass c p⟩
  rw [jClass_named]
  change curveIndex c (along (curveSlice c x) (poincareClass c)) = _
  have e : Fiber.cls (S := CObj c) (curve_fiber_rank c x) =
      along (curveSlice c x) (poincareClass c) :=
    Fiber.class_pull (S := CObj c ⊗ JObj c) (curve_family_rank c) (curveSlice c x)
  rw [← e,index_curve]
  exact curve_family_class c x

def classMap (a : Classes (CObj c ⊗ T)) (t : FieldPoint T) :=
  namedPoint c (fiberIndex c t a).1

theorem read_classMap (a : Classes (CObj c ⊗ T)) (t : FieldPoint T) :
    jClass c (classMap c a t) = (fiberIndex c t a).1 := jClass_named c _

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.poincare_index
