import RealizeAffine
import ClearOpens

/-! Finite affine coordinates can be realized simultaneously after shrinking. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
namespace ThetaSquare.Geometric
variable {K : Type} [Field K] {X Y Z : Scheme.{0}}
variable (k : X ⟶ Spec (CommRingCat.of K)) (l : Y ⟶ Spec (CommRingCat.of K))
open ThetaSquare.Affine
variable {T ι : Type} (v : ι → T → K)

theorem generated_global (F : Point k → T)
    (w : ∀ i, (fun q => v i (F q)) ∈ functions k) (a : generated v) :
    (fun q => a.val (F q)) ∈ functions k := by
  obtain ⟨g,m⟩ := a
  change (fun q => g (F q)) ∈ functions k
  induction m using Algebra.adjoin_induction with
  | mem _ h =>
    obtain ⟨i,rfl⟩ := h
    exact w i
  | algebraMap r => exact (functions k).algebraMap_mem r
  | add _ _ _ _ s t => exact (functions k).add_mem s t
  | mul _ _ _ _ s t => exact (functions k).mul_mem s t

theorem shrink_affine [Finite ι] [IsAlgClosed K] [LocallyOfFiniteType k]
    [AlgebraicGeometry.IsReduced X] {p : Point k} {F : Point k → T}
    (h : Affine.RegularAt (functions k) (generated v) F p)
    {P : Point k → Prop} (a : ∀ᶠ q in around (functions k) p, P q) :
    ∃ U : X.Opens, place k p ∈ U ∧ (∀ q, P (includePoint k U.ι q)) ∧
      Regular (U.ι ≫ k) (toField K (generated v))
        (evaluated (generated v) ∘ (F ∘ includePoint k U.ι)) := by
  obtain ⟨V,m,w⟩ := eventually_open k a
  choose W n e using fun i => loc_open k ((regular_iff v).mp h i)
  let U := V ⊓ iInf W
  have t : place k p ∈ iInf W := by
    change place k p ∈ (↑(iInf W) : Set X)
    rw [Opens.coe_iInf]
    exact Set.mem_iInter.mpr n
  refine ⟨U,⟨m,t⟩,fun q => w _ (place_inside k U q).1,
    realize_affine (U.ι ≫ k) _ _ (generated_global _ _ _ ?_)⟩
  exact fun i => e i U (inf_le_right.trans (iInf_le W i))

end ThetaSquare.Geometric
#print axioms ThetaSquare.Geometric.shrink_affine
