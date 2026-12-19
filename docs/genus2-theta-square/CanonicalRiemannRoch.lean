import CanonicalClass
import SheafTensor
import SectionResidue

/-! Riemann–Roch with the complementary line defined by its tensor
product with the original line. -/
noncomputable section
open Polynomial AlgebraicGeometry TopologicalSpace CategoryTheory Opposite ThetaSquare.Functions
namespace ThetaSquare.Quintic
open ThetaSquare.Sections
variable {K : Type} [Field K] (c : Model K)
attribute [local instance] placeTopology secondAlgebra
open ThetaSquare.Geometric
variable [CharZero K] [IsAlgClosed K]

theorem relative_forms :
    ∃ d : RelativeD (scalar (baseMap c)) (forms c), d.Universal := by
  have e : scalar (baseMap c) = scalars c := scalar_pull (X := scheme c) (scalars c)
  rw [e]
  exact ⟨differential c,canonical_universal c⟩

variable (M N : (scheme c).Modules) (m : RankOne M) (n : RankOne N)

theorem canonical_tensor (T : TensorObject M N) :
    Nonempty (T.obj ≅ forms c) ↔ invariant c M m + invariant c N n = (0,2) := by
  have t := tensor_rank m n T
  rw [← invariant_iso c _ _ t (forms_rank c),canonical_class]
  exact (congrArg (· = (0,2)) (class_tensor c _ _ _ m n t T.pair T.universal)).to_iff

include n in
theorem sheaf_riemann_roch (T : TensorObject M N) (h : Nonempty (T.obj ≅ forms c)) :
    (Module.finrank K (Hzero c M) : ℤ) - Module.finrank K (Hzero c N) =
      (invariant c M m).2 - 1 :=
  globalRiemannRoch c _ m _ n ((canonical_tensor c _ _ m n T).mp h)

include m in
theorem complementary_line :
    ∃ N : (scheme c).Modules, RankOne N ∧
      Nonempty ((tensor M N).obj ≅ forms c) ∧
      ∀ P : (scheme c).Modules, RankOne P → Nonempty ((tensor M P).obj ≅ forms c) →
        Nonempty (P ≅ N) := by
  obtain ⟨x,h⟩ := classify_surjective c ((0,2) - invariant c M m)
  let N := lineModule c x
  have n : RankOne N := lineRank c x
  have e : invariant c M m + invariant c N n = (0,2) := by
    rw [show invariant c N n = _ from (lineClasses_bundle c x).trans h]
    abel
  refine ⟨N,n,(canonical_tensor c M N m n _).mpr e,fun P p a => ?_⟩
  apply (invariant_iso c _ _ p n).mp
  exact add_left_cancel (((canonical_tensor c M P m p _).mp a).trans e.symm)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.relative_forms
#print axioms ThetaSquare.Quintic.sheaf_riemann_roch
#print axioms ThetaSquare.Quintic.complementary_line
