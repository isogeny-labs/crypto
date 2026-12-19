import PointedExtension

/-! The pointed mapping property of the Jacobian. We work over the
specified algebraically closed field of characteristic zero. The base
point W is the unique point at infinity of the smooth quintic. -/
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
attribute [local instance] jo_smooth jo_geo
variable {A : OverK K} [GrpObj A]

theorem extensions_equal [LocallyOfFiniteType A.hom] [IsSeparated A.hom]
    (g k : JObj c ⟶ A) [IsMonHom g] [IsMonHom k]
    (e : abelOver c ≫ g = abelOver c ≫ k) : g = k := by
  have a (p : Points c) : namedPoint c (abel c p) ≫ g = namedPoint c (abel c p) ≫ k := by
    rw [← abel_named,Category.assoc,e,Category.assoc]
  apply kext
  intro p
  obtain ⟨x,y,b⟩ := covers c (jClass c p)
  have t : p = namedPoint c (abel c x) * namedPoint c (abel c y) := by
    rw [← named_add,b,named_jClass]
  rw [t,MonObj.mul_comp,MonObj.mul_comp,a,a]

theorem pointed_universal [LocallyOfFiniteType A.hom] [IsSeparated A.hom]
    [IsCommMonObj A] (h : CObj c ⟶ A) (w : nameC c none ≫ h = MonObj.one) :
    ∃! g : JObj c ⟶ A, IsMonHom g ∧ abelOver c ≫ g = h := by
  obtain ⟨g,u,e⟩ := exists_extension c h (w.trans (MonObj.one_eq_one A))
  refine ⟨g,⟨u,e⟩,?_⟩
  rintro k ⟨v,j⟩
  exact extensions_equal c k g (j.trans e.symm)

/-- The Abel map takes W to the group identity and is universal among
based morphisms into arbitrary abelian varieties over K. -/
theorem jacobian_universal :
    nameC c none ≫ abelOver c = MonObj.one ∧
      ∀ (B : OverK K) [GrpObj B] [Smooth B.hom] [IsProper B.hom]
        [GeometricallyIntegral B.hom] (h : CObj c ⟶ B),
        nameC c none ≫ h = MonObj.one →
          ∃! g : JObj c ⟶ B, IsMonHom g ∧ abelOver c ≫ g = h := by
  refine ⟨abel_named c none,?_⟩
  intro B _ _ _ _ h w
  have : IsCommMonObj B := isCommMonObj_of_isProper_of_geometricallyIntegral B
  exact pointed_universal c h w

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.extensions_equal
#print axioms ThetaSquare.Quintic.pointed_universal
#print axioms ThetaSquare.Quintic.jacobian_universal
