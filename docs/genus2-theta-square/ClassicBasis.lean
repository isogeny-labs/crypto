import ScalarSections

/-! A section with no zero is a basis on every smaller open. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}
open ThetaSquare.Sections Opposite TopCat
namespace PLine
variable (L : PLine S) {U V : S.left.Opens}
attribute [local instance] action
variable [IsAlgClosed K] [LocallyOfFiniteType S.hom] [AlgebraicGeometry.IsReduced S.left]

def realize (v : FieldPoint S → K) (h : ∀ q, atPoint q ∈ U → L.RegularAt v q) :
    L.spaceOf U :=
  ⟨fun q => v q.val,fun p i => ⟨v,h p i,Eventually.of_forall fun _ _ => rfl⟩⟩

theorem basis (s : L.spaceOf U) (n : ∀ q, s.val q ≠ 0) :
    Basis L.toModule U s := by
  intro V i
  constructor
  · intro r t e
    apply openValue_ext S.hom
    intro p hp
    obtain ⟨q,rfl⟩ := (toPoint S).surjective p
    have a : r • L.narrower i s = t • L.narrower i s := e
    exact mul_right_cancel₀ (n ⟨q,i hp⟩)
      (congrArg (fun z : L.spaceOf V => z.val ⟨q,hp⟩) a)
  intro b
  let t : L.spaceOf V := b
  let a := L.extendByZero t
  let w := L.extendByZero s
  have h (q : FieldPoint S) (j : atPoint q ∈ V) : ScalarAt (fun x => a x / w x) q :=
    (L.extend_regular t j).ratio (L.extend_regular s (i j))
      ((L.extend_eq s q (i j)).trans_ne (n _))
  obtain ⟨r,d⟩ := scalar_section _ h
  refine ⟨r,?_⟩
  change (show Sections.Ring V from r) • L.narrower i s = t
  apply Subtype.ext
  funext q
  change openValue S.hom (toPoint S q.val) q.property r * s.val ⟨q.val,i q.property⟩ = t.val q
  have e : openValue S.hom (toPoint S q.val) q.property r =
      t.val q / s.val ⟨q.val,i q.property⟩ :=
    (d q.val q.property).trans (congrArg₂ (· / ·) (L.extend_eq t _ _) (L.extend_eq s _ _))
  exact (congrArg (· * _) e).trans (div_mul_cancel₀ _ (n _))

theorem rank : RankOne L.toModule := by
  choose V i h using fun q => near_iff.mp (L.regular_frame q)
  have cov : (⊤ : S.left.Opens) ≤ iSup V :=
    Fiber.cover_classical fun q _ => (le_iSup V q : V q ≤ _) (i q)
  apply rankOne_of_local
  intro x
  obtain ⟨q,j⟩ := Opens.mem_iSup.mp (cov (show x ∈ ⊤ from True.intro))
  exact ⟨V q,j,⟨(L.basis (L.realize _ (h q)) (fun _ => L.frame_ne _ _)).iso.symm⟩⟩

end PLine
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.PLine.rank
