import AbelianSurface
import SurfaceClasses

/-! The square for translations defined by the multiplication of the group scheme. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open Scheme.Modules

abbrev KPoints := Additive (FieldPoint (JObj c))

def pointPull (p : KPoints c) : (jacScheme c).Modules ⥤ (jacScheme c).Modules :=
  pullback (byPoint c p.toMul).left

theorem pointPull_eq (p : KPoints c) :
    pointPull c p = tPull c ((pointGroup c).symm p) := by
  unfold pointPull
  rw [byPoint_eq]
  rfl

theorem square_on_group (x y : KPoints c) (a : Pic c)
    (L : (jacScheme c).Modules) (h : RankOne L)
    (theta : surfaceClasses c (lineClass L h) = thetaClass c a)
    (A : TensorObject ((pointPull c x).obj L) ((pointPull c y).obj L))
    (B : TensorObject ((pointPull c (x+y)).obj L) L) :
    Nonempty (A.obj ≅ B.obj) := by
  have e : Nonempty (L ≅ cartierModule c (thetaData c a)) := by
    apply (lineClass_eq _ _ h (cartierRank c _)).mp
    apply (surfaceClasses c).injective
    exact theta.trans (surfaceClasses_bundle c (thetaData c a)).symm
  have u : pointPull c (x+y) = tPull c ((pointGroup c).symm x + (pointGroup c).symm y) := by
    rw [pointPull_eq,map_add]
  revert A B
  rw [u,pointPull_eq,pointPull_eq]
  exact square_for_divisor c a _ _ (thetaData c a) rfl L e

theorem group_square (x y : KPoints c)
    (A : TensorObject ((pointPull c x).obj (thetaLine c 0))
      ((pointPull c y).obj (thetaLine c 0)))
    (B : TensorObject ((pointPull c (x+y)).obj (thetaLine c 0)) (thetaLine c 0)) :
    Nonempty (A.obj ≅ B.obj) :=
  square_on_group c x y 0 (thetaLine c 0) (thetaLine_rank c 0)
    (surfaceClasses_bundle c _) A B

theorem group_symmetric :
    Nonempty ((pullback (GrpObj.inv (X := JObj c)).left).obj (thetaLine c 0) ≅ thetaLine c 0) :=
  ⟨theta_inversion c⟩

theorem group_two_fixed (x : KPoints c) (hx : x+x = 0) :
    Nonempty ((pointPull c x).obj (thetaDouble c 0) ≅ thetaDouble c 0) := by
  rw [pointPull_eq]
  exact ⟨thetaDouble_fixed c _ _ (by rw [← map_add,hx,map_zero])⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.square_on_group
#print axioms ThetaSquare.Quintic.group_square
#print axioms ThetaSquare.Quintic.group_symmetric
#print axioms ThetaSquare.Quintic.group_two_fixed
