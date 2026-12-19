import ImageFrame
import RiemannRoch
import Support
import Mathlib.LinearAlgebra.FiniteDimensional.Basic

/-! The unique effective divisor in a noncanonical class of degree two. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite ThetaSquare.Functions
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)
attribute [local instance] placeTopology
open ThetaSquare.Sections
variable [CharZero K] [IsAlgClosed K]

theorem degree_two_dimension (L : (scheme c).Modules) (h : RankOne L)
    (d : (invariant c L h).2 = 2) (a : (invariant c L h).1 ≠ 0) :
    Module.finrank K (Hzero c L) = 1 := by
  obtain ⟨p,q,r,t⟩ := normalized c (invariant c L h).1
  rw [globalDimension c L h p q r 2 (Prod.ext t.symm d)]
  have m : weight c p q = 1 ∨ weight c p q = 2 := by
    unfold weight u
    rw [Polynomial.natDegree_mul (base_ne c p) (base_ne c q)]
    cases p <;> cases q
    · exact (a (by rw [← t]; simp [abel])).elim
    all_goals simp [base]
  rcases m with m|m <;> rw [m] <;> decide

theorem pair_sections (p q : Points c) (n : abel c p + abel c q ≠ 0)
    (r : FF c) (g : ∀ P, germ c (pairLine c p q) P r) :
    ∃ t : K, ground c t = r := by
  let x := pairLine c p q
  let L := lineModule c x
  have h : invariant c L (lineRank c x) = (abel c p + abel c q,2) :=
    (lineClasses_bundle c x).trans (pair_class c p q)
  have d := degree_two_dimension c L (lineRank c x) (by rw [h]) (by rw [h]; exact n)
  let a : Hzero c L := constantOn c x 1 ⊤ (fun P _ => regularOne c p q P)
  let b : Hzero c L := constantOn c x r ⊤ (fun P _ => g P)
  let ev : Hzero c L → FF c := fun s => readLine c x ⊤ s ⟨none,True.intro⟩
  have m : a ≠ 0 := fun e => one_ne_zero (α := FF c) (congrArg ev e)
  obtain ⟨t,w⟩ := (finrank_eq_one_iff_of_nonzero' a m).mp d b
  have u : ground c t * 1 = r := congrArg ev w
  exact ⟨t,by rwa [mul_one] at u⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.pair_sections
