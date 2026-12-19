import JacobianSquare

/-! Symmetry of the Abel theta and the corrected two-torsion conclusion. -/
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
open Scheme.Modules Sections
variable [Smooth A.hom] [IsProper A.hom] [GeometricallyIntegral A.hom]
  (i : CObj c ⟶ A) (u : BasedUniversal c i)

theorem jacobian_symmetric (L : A.left.Modules) (r : RankOne L)
    (d : jacobianClass c i u L r = thetaClass c 0) :
    Nonempty ((pullback (GrpObj.inv (X := A)).left).obj L ≅ L) := by
  let g := (jacobianIso c i u).inv
  have mg : IsMonHom g := (jacobianIso_spec c i u).2.1
  let a := (GrpObj.inv (X := A)).left
  let b := (GrpObj.inv (X := JObj c)).left
  obtain ⟨e⟩ := jacobian_theta c i u L r 0 d
  exact ⟨(pullback a).mapIso e.symm ≪≫
    via a g.left (g.left ≫ b) (congrArg Over.Hom.left (GrpObj.inv_hom g)) (thetaLine c 0) ≪≫
    ((pullbackComp g.left b).app _).symm ≪≫
    (pullback g.left).mapIso (group_symmetric c).some ≪≫ e⟩

omit [CharZero K] [IsAlgClosed K] [Smooth A.hom] [IsProper A.hom]
  [GeometricallyIntegral A.hom] in
theorem move_zero (x : Additive (FieldPoint A)) (z : x = 0) (L : A.left.Modules) :
    Nonempty ((moveLine x).obj L ≅ L) := by
  subst x
  have e : translateOver (1 : FieldPoint A) = 𝟙 _ := by
    rw [translateOver,MonObj.comp_one,mul_one]
  exact ⟨(pullbackCongr (congrArg Over.Hom.left e)).app L ≪≫ (pullbackId _).app L⟩

theorem jacobian_two_fixed (L : A.left.Modules) (r : RankOne L) (a : Pic c)
    (d : jacobianClass c i u L r = thetaClass c a)
    (x : Additive (FieldPoint A)) (hx : x+x = 0) (T : TensorObject L L) :
    Nonempty ((moveLine x).obj T.obj ≅ T.obj) := by
  let S := Sections.tensor ((moveLine x).obj L) ((moveLine x).obj L)
  obtain ⟨e⟩ := pull_tensor (translateOver x.toMul).left r r T S
  obtain ⟨j⟩ := jacobian_square c i u L r a d x x S
    (T.change (move_zero _ hx L).some (Iso.refl _))
  exact ⟨e ≪≫ j⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.jacobian_symmetric
#print axioms ThetaSquare.Quintic.jacobian_two_fixed
