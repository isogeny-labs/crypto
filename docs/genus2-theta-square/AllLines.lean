import AllTranslations
import GroupSquare

/-! Translation by actual group points. No choice of a divisor or symmetry
is needed for the square on an arbitrary invertible module. -/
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
open Scheme.Modules

theorem line_square (L : (jacScheme c).Modules) (h : RankOne L) (x y : Pic c)
    (A : TensorObject ((tPull c x).obj L) ((tPull c y).obj L))
    (B : TensorObject ((tPull c (x+y)).obj L) L) : Nonempty (A.obj ≅ B.obj) := by
  obtain ⟨a,r⟩ := pull_law c L h (move_regular c x)
  obtain ⟨b,s⟩ := pull_law c L h (move_regular c y)
  obtain ⟨d,t⟩ := pull_law c L h (move_regular c (x+y))
  obtain ⟨m,p⟩ := tensor_law c _ _ a b A
  obtain ⟨n,q⟩ := tensor_law c _ _ d h B
  apply (lineClass_eq _ _ m n).mp
  apply (surfaceClasses c).injective
  rw [p,q,r,s,t]
  exact all_square c _ x y

theorem square_for_every_line (L : (jacScheme c).Modules) (h : RankOne L) (x y : KPoints c)
    (A : TensorObject ((pointPull c x).obj L) ((pointPull c y).obj L))
    (B : TensorObject ((pointPull c (x+y)).obj L) L) : Nonempty (A.obj ≅ B.obj) := by
  revert A B
  rw [pointPull_eq,pointPull_eq,pointPull_eq,map_add]
  exact line_square c L h _ _

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.square_for_every_line
