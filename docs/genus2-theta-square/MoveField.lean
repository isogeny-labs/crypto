import MovePoints
import SurfaceSpace

/-! Biregular transformations of the classical atlas preserve all the local rings. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

namespace BiRegular
variable {t : Pic c ≃ₜ Pic c} (h : BiRegular c t)

theorem reverse (h : BiRegular c t) : BiRegular c t.symm :=
  ⟨h.backward,h.forward⟩

theorem pull_reverse (h : BiRegular c t) (r : Mer c) :
    h.pull c ((h.reverse c).pull c r) = r := by
  obtain ⟨f,z,g,rfl⟩ := rep_rat c r
  apply Subtype.ext
  change jGerm c (fun y => f (t.symm (t y))) = jGerm c f
  simp only [t.symm_apply_apply]

def field (h : BiRegular c t) : Mer c ≃+* Mer c :=
  RingEquiv.ofRingHom (h.pull c) ((h.reverse c).pull c)
    (RingHom.ext (h.pull_reverse c)) (RingHom.ext ((h.reverse c).pull_reverse c))

theorem field_act (h : BiRegular c t) (r : Mer c) : h.field c r = h.pull c r := rfl

theorem preserves (h : BiRegular c t) (p : Surface c) (r : Mer c)
    (m : r ∈ surfaceRing c (ZPoint.move t p)) : h.pull c r ∈ surfaceRing c p := by
  obtain ⟨z,l,k⟩ := (ZPoint.push_touch t.continuous (good_open c r) p).mp m
  exact ⟨z,l,JGood.pull c h k⟩

theorem local_iff (h : BiRegular c t) (p : Surface c) (r : Mer c) :
    r ∈ surfaceRing c (ZPoint.move t p) ↔ h.field c r ∈ surfaceRing c p := by
  refine ⟨h.preserves c p r,fun m => ?_⟩
  have v := (h.reverse c).preserves c (ZPoint.move t p) (h.pull c r) (by
    change h.field c r ∈ surfaceRing c ((ZPoint.move t).symm (ZPoint.move t p))
    rwa [Homeomorph.symm_apply_apply])
  exact ((h.reverse c).pull_reverse c r) ▸ v

end BiRegular
end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.BiRegular.local_iff
