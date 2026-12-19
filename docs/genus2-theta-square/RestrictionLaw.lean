import PairRestriction
import OrdinaryExtension

/-! The Abel restriction of a translated theta divisor, including the self-intersection. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra
open Scheme.Modules

theorem restrict_theta (a : Pic c) :
    abelPull c (thetaClass c a) = (-a,2) := by
  let f : Pic c →+ Pic c × ℤ :=
    ((abelPull c).comp (thetaDifference c)) + AddMonoidHom.inl _ _
  let k := abelPull c (thetaClass c 0) - (0,2)
  have eq (x : Pic c) :
      f x + k = abelPull c (thetaClass c x) - (-x,2) := by
    change abelPull c (thetaClass c x - thetaClass c 0) + (x,0) +
      (abelPull c (thetaClass c 0) - (0,2)) = _
    rw [map_sub,show (-x,(2:ℤ)) = (0,2) - (x,0) from Prod.ext (zero_sub _).symm (sub_zero _).symm]
    abel
  apply sub_eq_zero.mp
  rw [← eq]
  apply affine_extension c f k
  intro p q n o v
  rw [eq,ordinary_restriction c n o v,neg_neg,sub_self]

theorem restrict_line (a : Pic c) :
    Nonempty ((pullback (abelMap c)).obj (thetaLine c a) ≅ lineModule c (axis c a)) := by
  apply (lineClass_eq _ _ (Sections.rank_pullback (abelMap c)
    (cartierRank c (thetaData c a))) (lineRank c _)).mp
  apply (lineClasses c).injective
  exact (restrict_cartier c (abelMap c) _).symm.trans ((restrict_theta c a).trans
    ((axis_class c a).symm.trans (lineClasses_bundle c _).symm))

theorem degree_theta (a : Pic c) : degreeOn c (thetaClass c a) = 2 :=
  congrArg Prod.snd (restrict_theta c a)

theorem restrict_difference (a : Pic c) :
    abelPull c (thetaDifference c a) = (-a,0) := by
  change abelPull c (thetaClass c a - thetaClass c 0) = _
  rw [map_sub,restrict_theta,restrict_theta]
  simp

theorem theta_difference_injective : Function.Injective (thetaDifference c) := by
  intro x y e
  have k := congrArg (abelPull c) e
  rw [restrict_difference,restrict_difference] at k
  exact neg_injective (congrArg Prod.fst k)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.restrict_theta
#print axioms ThetaSquare.Quintic.restrict_line
#print axioms ThetaSquare.Quintic.degree_theta
#print axioms ThetaSquare.Quintic.restrict_difference
#print axioms ThetaSquare.Quintic.theta_difference_injective
