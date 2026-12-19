import TransportSquare

/-! The square for any pointed Jacobian of the specified smooth curve. -/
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

/-- The unique group isomorphism carrying Abel to the prescribed map. -/
def jacobianIso (u : BasedUniversal c i) : JObj c ≅ A :=
  (unique_jacobian c i u).exists.choose

theorem jacobianIso_spec (u : BasedUniversal c i) :
    IsMonHom (jacobianIso c i u).hom ∧ IsMonHom (jacobianIso c i u).inv ∧
      abelOver c ≫ (jacobianIso c i u).hom = i :=
  (unique_jacobian c i u).exists.choose_spec

/-- The class is computed in the reduced-divisor coordinates by pulling
back along the unique pointed isomorphism. Symmetry is unnecessary. -/
def jacobianClass (u : BasedUniversal c i) (L : A.left.Modules) (r : RankOne L) : PicJ c :=
  surfaceClasses c (lineClass _ (rank_pullback (jacobianIso c i u).hom.left r))

theorem jacobian_theta (L : A.left.Modules) (r : RankOne L) (a : Pic c)
    (d : jacobianClass c i u L r = thetaClass c a) :
    Nonempty ((pullback (jacobianIso c i u).inv.left).obj (thetaLine c a) ≅ L) := by
  let j := jacobianIso c i u
  have e : Nonempty ((pullback j.hom.left).obj L ≅ thetaLine c a) := by
    apply (lineClass_eq _ _ (rank_pullback j.hom.left r) (thetaLine_rank c a)).mp
    apply (surfaceClasses c).injective
    exact d.trans (surfaceClasses_bundle c (thetaData c a)).symm
  exact ⟨(pullback j.inv.left).mapIso e.some.symm ≪≫
    returns j.inv.left j.hom.left (congrArg Over.Hom.left j.inv_hom_id) L⟩

theorem jacobian_square (L : A.left.Modules) (r : RankOne L) (a : Pic c)
    (d : jacobianClass c i u L r = thetaClass c a)
    (x y : Additive (FieldPoint A))
    (S : TensorObject ((moveLine x).obj L) ((moveLine y).obj L))
    (T : TensorObject ((moveLine (x+y)).obj L) L) :
    Nonempty (S.obj ≅ T.obj) := by
  have := (jacobianIso_spec c i u).2.1
  exact transported_square c (jacobianIso c i u).inv a L
    (jacobian_theta c i u L r a d).some x y S T

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.jacobianIso_spec
#print axioms ThetaSquare.Quintic.jacobian_theta
#print axioms ThetaSquare.Quintic.jacobian_square
