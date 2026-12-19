import GenericMaps

/-! A homeomorphism acts on all irreducible loci. -/
noncomputable section
open Topology Set
namespace ThetaSquare.ZPoint
variable {X : Type} [TopologicalSpace X]

theorem undo (t : X ≃ₜ X) (s : ZPoint X) :
    push t.symm.continuous (push t.continuous s) = s := by
  rw [push_comp]
  apply ZPoint.ext
  change closure ((t.symm ∘ t) '' s.locus) = s.locus
  rw [t.symm_comp_self,image_id,s.closed.closure_eq]

def move (t : X ≃ₜ X) : ZPoint X ≃ₜ ZPoint X where
  toFun := push t.continuous
  invFun := push t.symm.continuous
  left_inv := undo t
  right_inv := undo t.symm
  continuous_toFun := push_continuous _
  continuous_invFun := push_continuous _

theorem move_point (t : X ≃ₜ X) (p : X) : move t (point p) = point (t p) :=
  push_point t.continuous p

theorem closed_is_point {s : ZPoint X} (h : IsClosed ({s} : Set (ZPoint X))) :
    ∃ z : X, point z = s := by
  obtain ⟨z,a⟩ := s.irr.nonempty
  refine ⟨z,?_⟩
  by_contra n
  obtain ⟨U,k,e⟩ := open_iff.mp h.isOpen_compl
  have m : point z ∈ touch U := by rw [e]; exact n
  have b : s ∈ touch U := ⟨z,a,(point_touch k z).mp m⟩
  rw [e] at b
  exact b rfl

end ThetaSquare.ZPoint
