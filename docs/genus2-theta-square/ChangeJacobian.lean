import JacobianUnique
import GroupSquare
import SheafTensor
import FamilyPull

/-! Change of the group carrying the theta line. -/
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

variable (g : A ⟶ JObj c) [IsMonHom g]

def translateOver (x : FieldPoint A) : A ⟶ A := (𝟙 A) * (toUnit _ ≫ x)

def transportPoint : Additive (FieldPoint A) →+ KPoints c where
  toFun x := Additive.ofMul (x.toMul ≫ g)
  map_zero' := MonObj.one_comp g
  map_add' _ _ := MonObj.mul_comp _ _ g

theorem move_compatible (x : FieldPoint A) :
    translateOver x ≫ g = g ≫ byPoint c (x ≫ g) := by
  change (𝟙 _ * (toUnit _ ≫ x)) ≫ g = g ≫ (𝟙 _ * (toUnit _ ≫ x ≫ g))
  rw [MonObj.mul_comp,MonObj.comp_mul,Category.id_comp,Category.comp_id,
    comp_toUnit_assoc,Category.assoc]

abbrev moveLine (x : Additive (FieldPoint A)) := pullback (translateOver x.toMul).left

def move_iso (x : Additive (FieldPoint A)) (M : (jacScheme c).Modules)
    (L : A.left.Modules) (e : (pullback g.left).obj M ≅ L) :
    (pullback g.left).obj ((pointPull c (transportPoint c g x)).obj M) ≅
      (moveLine x).obj L :=
  (via g.left (byPoint c (x.toMul ≫ g)).left ((translateOver x.toMul).left ≫ g.left)
    (congrArg Over.Hom.left (move_compatible c g x.toMul).symm) M) ≪≫
  ((pullbackComp (translateOver x.toMul).left g.left).app M).symm ≪≫
  (moveLine x).mapIso e

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.move_compatible
#print axioms ThetaSquare.Quintic.move_iso
