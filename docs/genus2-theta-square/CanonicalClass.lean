import UniversalForms
import UniqueForms
import RiemannRoch
import RestrictionLaw

/-! The canonical class, the geometric genus, and the restriction of
the actual theta bundle along the Abel embedding. -/
noncomputable section
open Polynomial AlgebraicGeometry TopologicalSpace CategoryTheory Opposite ThetaSquare.Functions
namespace ThetaSquare.Quintic
open ThetaSquare.Sections
variable {K : Type} [Field K] (c : Model K)
attribute [local instance] placeTopology secondAlgebra
variable [CharZero K] [IsAlgClosed K]

omit [CharZero K] [IsAlgClosed K] in
theorem forms_rank : RankOne (forms c) := lineRank c (canonicalPatch c)

theorem canonical_class : invariant c (forms c) (forms_rank c) = (0,2) := by
  refine (lineClasses_bundle c (canonicalPatch c)).trans ?_
  change (Additive.ofMul (ClassGroup.mk (FF c) 1), (2:ℤ) - finiteDegree c 1) = (0, 2)
  have e := degree_mul c 1 1
  rw [one_mul] at e
  rw [map_one]
  exact Prod.ext rfl (by change (2:ℤ) - finiteDegree c 1 = 2; omega)

theorem genus_two : Module.finrank K (Hzero c (forms c)) = 2 := by
  have h := globalDimension c (forms c) (forms_rank c) none none (Or.inl rfl) 2
    (by simpa [abel] using canonical_class c)
  rw [h]
  norm_num [weight,u,base,bound]

theorem canonical_comparison (M : (scheme c).Modules) (d : RelativeD (scalars c) M)
    (u : d.Universal) : Nonempty (M ≅ forms c) := by
  obtain ⟨e,_,_⟩ := RelativeD.unique u (canonical_universal c)
  exact ⟨e⟩

theorem canonical_genus (M : (scheme c).Modules) (d : RelativeD (scalars c) M)
    (u : d.Universal) : Module.finrank K (Hzero c M) = 2 := by
  obtain ⟨e⟩ := canonical_comparison c M d u
  exact (isoK (scalars c) e).toLinearEquiv.finrank_eq.trans (genus_two c)

open Scheme.Modules

theorem canonical_restriction :
    Nonempty ((pullback (abelMap c)).obj (thetaLine c 0) ≅ forms c) := by
  obtain ⟨e⟩ := restrict_line c 0
  have k : invariant c (lineModule c (axis c 0)) (lineRank c _) =
      invariant c (forms c) (forms_rank c) := by
    rw [canonical_class]
    exact (lineClasses_bundle c _).trans ((axis_class c _).trans (by rw [neg_zero]))
  obtain ⟨f⟩ := (invariant_iso c _ _ _ _).mp k
  exact ⟨e ≪≫ f⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.canonical_class
#print axioms ThetaSquare.Quintic.canonical_genus
#print axioms ThetaSquare.Quintic.canonical_restriction
