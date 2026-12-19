import DirectImageOpen

/-! A generator test by maps to arbitrary modules extended from one open. -/
noncomputable section
open AlgebraicGeometry CategoryTheory TopologicalSpace Opposite
namespace ThetaSquare
namespace Sections
variable {X Y : Scheme.{0}} {M N P Q : X.Modules} {U V W : X.Opens}

def Tests (M : X.Modules) (U : X.Opens) (s : Sec M U) : Prop :=
  ∀ (P : X.Modules), FromOpen P U → Function.Bijective fun g : M ⟶ P => evalHom g U s

variable {s : Sec M U} (h : Tests M U s)
include h

theorem Tests.determine (a d : On M N U) (e : a.app U le_rfl s = d.app U le_rfl s)
    (i : V ≤ U) (t : Sec M V) : a.app V i t = d.app V i t := by
  let l := On.ofHom (extMap N U) U
  have v := ext_from N U
  have g : v.extend (l.comp a) = v.extend (l.comp d) := by
    apply (h _ v).injective
    exact (v.extend_app (l.comp a) le_rfl s).trans
      ((congrArg (l.app U le_rfl) e).trans (v.extend_app (l.comp d) le_rfl s).symm)
  apply (ext_bijective N i).injective
  exact (v.extend_app (l.comp a) i t).symm.trans
    ((congrArg (fun f => evalHom f V t) g).trans (v.extend_app (l.comp d) i t))

theorem Tests.retract :
    ∃ a : On M (trivial X) U, a.app U le_rfl s = (1 : Ring U) := by
  let O := trivial X
  obtain ⟨f,e⟩ := (h _ (ext_from O U)).surjective
    (evalHom (extMap O U) U (1 : Ring U))
  refine ⟨(On.ofIso (LocalIso.adj O U).symm).comp (On.ofHom f U),?_⟩
  exact ((LocalIso.adj O U).app U le_rfl).symm_apply_eq.mpr e

theorem Tests.basis : Basis M U s := by
  obtain ⟨a,e⟩ := h.retract
  have r : (times s).app U le_rfl (1 : Ring U) = s := by
    change (1 : Ring U) • res _ le_rfl s = s
    rw [res_id,one_smul]
  have m {V : X.Opens} := h.determine (V := V) ((times s).comp a) (On.ofHom (𝟙 M) U)
    ((congrArg ((times s).app U le_rfl) e).trans r)
  have n := On.by_basis (a.comp (times s)) (On.ofHom (𝟙 (trivial X)) U) (unit_basis U)
    ((congrArg (a.app U le_rfl) r).trans e)
  intro V i
  exact (show Ring V ≃ Sec M V from ⟨_,fun t => a.app V i t,n V i,m i⟩).bijective

end Sections
end ThetaSquare
#print axioms ThetaSquare.Sections.Tests.basis
