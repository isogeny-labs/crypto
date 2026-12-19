import GroupLaws

/-! The projective group surface and the additive equivalence on K-points. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
attribute [local instance] jo_smooth jo_proper jo_geo jo_integral smooth_product integral_product

instance jacGroup : GrpObj (JObj c) where
  one := namedPoint c 0
  mul := jointAddition c
  inv := negative c
  one_mul := sum_zero_left c
  mul_one := sum_zero_right c
  mul_assoc := sum_assoc c
  left_inv := sum_neg_left c
  right_inv := sum_neg_right c

instance jacCommutative : IsCommMonObj (JObj c) :=
  isCommMonObj_of_isProper_of_geometricallyIntegral (JObj c)

theorem jClass_mul (p q : FieldPoint (JObj c)) :
    jClass c (p * q) = jClass c p + jClass c q := by
  change jClass c (lift p q ≫ jointAddition c) = _
  rw [sum_point,lift_fst,lift_snd]

def pointGroup : Pic c ≃+ Additive (FieldPoint (JObj c)) where
  toFun x := Additive.ofMul (namedPoint c x)
  invFun p := jClass c p.toMul
  left_inv := jClass_named c
  right_inv p := congrArg Additive.ofMul (named_jClass c p.toMul)
  map_add' x y := by
    apply Additive.toMul.injective
    apply jClass_injective c
    change jClass c (namedPoint c (x+y)) = jClass c (namedPoint c x * namedPoint c y)
    rw [jClass_mul,jClass_named,jClass_named,jClass_named]

def byPoint (p : FieldPoint (JObj c)) : JObj c ⟶ JObj c :=
  lift (𝟙 _) (toUnit _ ≫ p) ≫ MonObj.mul

theorem byPoint_eq (p : FieldPoint (JObj c)) : byPoint c p = shiftJ c (jClass c p) := by
  rw [← sum_translate]
  rw [named_jClass]
  rfl

theorem abelianSurface :
    Smooth (JObj c).hom ∧ GeometricallyIntegral (JObj c).hom ∧
    topologicalKrullDim (JObj c).left = 2 ∧ IsProper (JObj c).hom ∧
    IsCommMonObj (JObj c) ∧
    ∃ j : (JObj c).left ⟶ Projective.projectiveSpace SurfaceIndex K, IsClosedImmersion j ∧
      j ≫ Projective.projectiveBase SurfaceIndex K = (JObj c).hom :=
  ⟨jo_smooth c,jo_geo c,jac_dimension c,jo_proper c,jacCommutative c,
    (surfaceProjective c).2.2.2⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.jacGroup
#print axioms ThetaSquare.Quintic.pointGroup
#print axioms ThetaSquare.Quintic.byPoint_eq
#print axioms ThetaSquare.Quintic.abelianSurface
