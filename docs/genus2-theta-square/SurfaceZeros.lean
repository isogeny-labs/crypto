import RestrictionLaw
import Mathlib.Algebra.BigOperators.Group.Multiset.Basic

/-! Restriction, self-intersection and the complete zero pair as a multiset. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra

def normalizedRestriction : PicJ c →+ Pic c := (AddMonoidHom.fst _ _).comp (abelPull c)

theorem theta_restriction (x : Pic c) :
    normalizedRestriction c (translateClass c x (thetaClass c 0)) = -x := by
  rw [translate_theta,add_zero]
  exact congrArg Prod.fst (restrict_theta c x)

theorem theta_degree (x : Pic c) : degreeOn c (translateClass c x (thetaClass c 0)) = 2 := by
  rw [translate_theta,add_zero,degree_theta]

theorem theta_zeros (x : Pic c)
    (h : ∃ r, ¬ ∃ s, abel c r + x = abel c s) :
    ∃ E : Multiset (Points c), (E.card : ℤ) = degreeOn c (translateClass c x (thetaClass c 0)) ∧
      normalizedRestriction c (translateClass c x (thetaClass c 0)) = (E.map (abel c)).sum ∧
      (∀ r, r ∈ E ↔ ∃ s, abel c r + x = abel c s) ∧
      (¬ E.Nodup → ∃ r s, abel c r + x = abel c s ∧ PrincipalPart c r s) := by
  have n : x ≠ 0 := by
    obtain ⟨r,v⟩ := h
    rintro rfl
    exact v ⟨r,add_zero _⟩
  obtain ⟨p,q,e⟩ := covers c (-x)
  have t := incidence c _ n p q e
  refine ⟨p ::ₘ q ::ₘ 0,?_,?_,?_,?_⟩
  · simp [theta_degree]
  · simpa [theta_restriction] using e.symm
  · exact fun r => by simpa using t.1 r
  intro d
  exact ⟨p,t.2 (by by_contra z; exact d (by simp [z]))⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.theta_zeros
