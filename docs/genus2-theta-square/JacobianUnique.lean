import JacobianProperty

/-! Characterization up to a unique pointed isomorphism over the base. -/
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

/-- Universal among pointed morphisms into abelian varieties over K. -/
def BasedUniversal (i : CObj c ⟶ A) : Prop :=
  nameC c none ≫ i = MonObj.one ∧
    ∀ (B : OverK K) [GrpObj B] [Smooth B.hom] [IsProper B.hom]
      [GeometricallyIntegral B.hom] (h : CObj c ⟶ B),
      nameC c none ≫ h = MonObj.one →
        ∃! g : A ⟶ B, IsMonHom g ∧ i ≫ g = h

theorem abel_universal : BasedUniversal c (abelOver c) := jacobian_universal c

theorem unique_jacobian [Smooth A.hom] [IsProper A.hom] [GeometricallyIntegral A.hom]
    (i : CObj c ⟶ A) (u : BasedUniversal c i) :
    ∃! e : JObj c ≅ A, IsMonHom e.hom ∧ IsMonHom e.inv ∧ abelOver c ≫ e.hom = i := by
  obtain ⟨g,⟨mg,eg⟩,ug⟩ := (jacobian_universal c).2 A i u.1
  obtain ⟨h,⟨mh,eh⟩,_⟩ := u.2 (JObj c) (abelOver c) (jacobian_universal c).1
  have r : g ≫ h = 𝟙 _ := by
    apply extensions_equal c
    rw [← Category.assoc,eg,eh,Category.comp_id]
  have l : h ≫ g = 𝟙 _ := by
    apply (u.2 A i u.1).unique
    · exact ⟨inferInstance,by rw [← Category.assoc,eh,eg]⟩
    · exact ⟨inferInstance,Category.comp_id _⟩
  refine ⟨⟨g,h,r,l⟩,⟨mg,mh,eg⟩,?_⟩
  rintro k ⟨mk,_,ek⟩
  exact Iso.ext (ug k.hom ⟨mk,ek⟩)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.abel_universal
#print axioms ThetaSquare.Quintic.unique_jacobian
