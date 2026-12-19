import PairTrivial
import SlopeFunction

/-! A symmetric scalar rule is single-valued away from the exceptional fiber. -/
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

def selectPair (z : Pic c) := (pair_surjective c z).choose

theorem select_project (z : Pic c) :
    project c (pairCover c) (selectPair c z) = z :=
  (pair_surjective c z).choose_spec

theorem select_sum (p : FieldPoint (JObj c)) :
    selectPair c (jClass c p) ≫ pairCover c = p :=
  jClass_injective c (select_project c _)

theorem swap_pair (p q : Points c) :
    pairPoint c p q ≫ pairSwap c = pairPoint c q p := by
  rw [pairPoint,pairSwap,comp_lift,lift_snd,lift_fst]
  rfl

theorem selected_value (a : FieldPoint (pairSpace c) → K)
    (h : ∀ q, a (q ≫ pairSwap c) = a q) (q : FieldPoint (pairSpace c))
    (n : project c (pairCover c) q ≠ 0) :
    a (selectPair c (project c (pairCover c) q)) = a q := by
  obtain ⟨p,r,rfl⟩ := pair_cases c q
  rw [pair_project_named] at n ⊢
  obtain ⟨s,t,e⟩ := pair_cases c (selectPair c (abel c p + abel c r))
  have j := select_project c (abel c p + abel c r)
  rw [← e,pair_project_named] at j
  rw [← e]
  rcases unique_order c n j with ⟨rfl,rfl⟩|⟨rfl,rfl⟩
  · rfl
  rw [← swap_pair,h]

theorem pair_nonzero :
    ∀ᶠ q in gen (pairSpace c), project c (pairCover c) q ≠ 0 := by
  filter_upwards [(project_general c _ (pair_surjective c)).eventually (gen_base c)] with q h
  exact fun i => h ⟨none,i.symm⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.selected_value
