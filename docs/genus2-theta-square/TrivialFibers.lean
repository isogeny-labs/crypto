import ExtendSections

/-! If every restriction to a fiber is trivial, a single section generates
over the inverse image of a neighborhood of any chosen parameter. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}
open PLine
variable [IsAlgClosed K] [IsProper S.hom] [IsProper T.hom]
  [AlgebraicGeometry.IsReduced (S ⊗ T).left]
attribute [local instance] proper_prod
variable (L : PLine (S ⊗ T)) {V : T.left.Opens}
variable (aff : AffineSections S) (fin : ∀ M : PLine S, Module.Finite K M.globals)
  (t : FieldPoint T)

include aff fin in
theorem trivial_near (h : ∀ y : FieldPoint T, (fiberLine L y).cl = 0) :
    ∃ g : FieldPoint (S ⊗ T) → K, ∀ᶠ y in 𝓝 t,
      ∀ q : FieldPoint (S ⊗ T), q ≫ snd S T = y → L.RegularAt g q ∧ g q ≠ 0 := by
  obtain ⟨v,r,n⟩ := class_zero.mp (h t)
  have d (y : FieldPoint T) : sectionDim L y = sectionDim L t :=
    (globalsIso ((h t).trans (h y).symm)).finrank_eq
  obtain ⟨g,w,u⟩ := extend_sections L aff fin t (Eventually.of_forall d) ⟨v,r⟩
  have := proper_snd S T
  refine ⟨g,tube (snd S T) t (fun p e => ?_)⟩
  have a := u.self_of_nhds p e
  have m : g p ≠ 0 := by
    have b : p = lift (p ≫ fst _ _) t := by rw [← e,pair_id]
    rw [b,w]
    exact n _
  exact a.near.and (a.ne m)

end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.trivial_near
