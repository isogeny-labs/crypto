import SymmetricDescent

/-! A nowhere vanishing global section pulled back along the Abel sum
is symmetric. Its swap quotient is constant along each curve and one
on the diagonal. -/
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
variable (L : PLine (JObj c)) (v : FieldPoint (pairSpace c) → K)
  (h : v ∈ (pull (pairCover c) L).globals) (n : ∀ q, v q ≠ 0)

include h n in
theorem symmetric_frame (p : FieldPoint (pairSpace c)) : v (p ≫ pairSwap c) = v p := by
  let a (q : FieldPoint (pairSpace c)) := v (q ≫ pairSwap c) / v q
  have r (q : FieldPoint (pairSpace c)) : ScalarAt a q := by
    have j := (h (q ≫ pairSwap c)).comp (pairSwap c)
    rw [pull_comp,pair_exchange] at j
    exact j.ratio (h q) (n q)
  let t := p ≫ snd (CObj c) (CObj c)
  let x := p ≫ fst (CObj c) (CObj c)
  have d := constant_on_curve c (fun y => a (y ≫ sliceAt t))
    (fun y => (r _).comp (sliceAt t)) x t
  have b : x ≫ sliceAt t = p := (at_right x t).trans (pair_id p)
  have e : lift t t ≫ pairSwap c = lift t t := by rw [pairSwap,comp_lift,lift_snd,lift_fst]
  simp only [b,at_right,a,e,div_self (n _)] at d
  exact (div_eq_one_iff_eq (n p)).mp d

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.symmetric_frame
