import ChangeJacobian

/-! The square survives pullback by every group morphism. -/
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

theorem transported_square (a : Pic c) (L : A.left.Modules)
    (e : (pullback g.left).obj (thetaLine c a) ≅ L)
    (x y : Additive (FieldPoint A))
    (S : TensorObject ((moveLine x).obj L) ((moveLine y).obj L))
    (T : TensorObject ((moveLine (x+y)).obj L) L) :
    Nonempty (S.obj ≅ T.obj) := by
  let M := thetaLine c a
  let P (z : Additive (FieldPoint A)) := (pointPull c (transportPoint c g z)).obj M
  have m : RankOne M := thetaLine_rank c a
  have r (z : Additive (FieldPoint A)) : RankOne (P z) :=
    rank_pullback (byPoint c (z.toMul ≫ g)).left m
  let U := Sections.tensor (P x) (P y)
  let V := Sections.tensor (P (x+y)) M
  obtain ⟨i⟩ := pull_change g.left (r x) (r y) U S (move_iso c g x M L e) (move_iso c g y M L e)
  obtain ⟨j⟩ := pull_change g.left (r (x+y)) m V T (move_iso c g (x+y) M L e) e
  have k : Nonempty (U.obj ≅ V.obj) := by
    have s := square_on_group c (transportPoint c g x) (transportPoint c g y)
      a M m (surfaceClasses_bundle c _) U
    rw [← map_add] at s
    exact s V
  exact ⟨i.symm ≪≫ (pullback g.left).mapIso k.some ≪≫ j⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.transported_square
