import Mathlib.Topology.NoetherianSpace

/-! On a suitable smaller open a nonempty closed locus is supported
on one irreducible closed set. -/
noncomputable section
open TopologicalSpace Filter Topology Set
namespace ThetaSquare
variable {X : Type} [TopologicalSpace X] [NoetherianSpace X]

theorem local_component {S U : Set X} (s : IsClosed S) (u : IsOpen U)
    (h : (S ∩ U).Nonempty) :
    ∃ x ∈ S ∩ U, ∃ T : Set X, T ⊆ S ∧ IsClosed T ∧ IsIrreducible T ∧
      ∀ᶠ y in 𝓝 x, y ∈ S → y ∈ T := by
  let F : Set (Closeds X) := {C | ∃ V : Set X, IsOpen V ∧ V ⊆ U ∧
    (S ∩ V).Nonempty ∧ Closeds.closure (S ∩ V) = C}
  obtain ⟨T,⟨V,v,i,⟨x,a,b⟩,rfl⟩,m⟩ := wellFounded_lt.has_min F
    ⟨_,U,u,Set.Subset.rfl,h,rfl⟩
  refine ⟨x,⟨a,i b⟩,closure (S ∩ V),closure_minimal inter_subset_left s,
    isClosed_closure,?_,(v.eventually_mem b).mono fun _ w e => subset_closure ⟨e,w⟩⟩
  apply IsIrreducible.closure
  refine ⟨⟨x,a,b⟩,?_⟩
  rintro P Q p q ⟨y,hy,t⟩ ⟨z,hz,r⟩
  have g : Closeds.closure (S ∩ (V ∩ P)) ∈ F :=
    ⟨_,v.inter p,inter_subset_left.trans i,⟨y,hy.1,hy.2,t⟩,rfl⟩
  have e : Closeds.closure (S ∩ (V ∩ P)) = Closeds.closure (S ∩ V) :=
    eq_of_le_of_not_lt (Closeds.closure_le.mpr fun _ l => subset_closure ⟨l.1,l.2.1⟩) (m _ g)
  have j : z ∈ closure (S ∩ (V ∩ P)) := by
    change z ∈ (Closeds.closure (S ∩ (V ∩ P)) : Set X)
    rw [e]
    exact subset_closure hz
  obtain ⟨w,l,d,k,o⟩ := mem_closure_iff.mp j Q q r
  exact ⟨w,⟨d,k⟩,o,l⟩

end ThetaSquare
#print axioms ThetaSquare.local_component
