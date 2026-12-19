import OpenExtension

/-! Sections of the direct image of a module on an open immersion are recovered
on intersections with the open. -/
noncomputable section
open AlgebraicGeometry CategoryTheory TopologicalSpace Opposite
namespace ThetaSquare
namespace Sections
variable {X Y : Scheme.{0}} {M N P Q : X.Modules} {U V W : X.Opens}
open Scheme.Modules

theorem res_bijective (N : X.Modules) (i : V ≤ U) (e : V = U) :
    Function.Bijective (res N i) := LocalIso.id_bijective N U V i e

theorem from_immersion (U : X.Opens) (N : U.toScheme.Modules) :
    FromOpen ((pushforward U.ι).obj N) U := by
  intro V
  have i : U.ι ⁻¹ᵁ (V ⊓ U) ≤ U.ι ⁻¹ᵁ V := fun _ h => h.1
  have e : U.ι ⁻¹ᵁ (V ⊓ U) = U.ι ⁻¹ᵁ V :=
    le_antisymm i (fun x h => ⟨h,x.property⟩)
  exact res_bijective N i e

variable (f : X ⟶ Y) {A : Y.Modules} {T : Y.Opens}

theorem from_preimage (h : FromOpen N (f ⁻¹ᵁ T)) : FromOpen ((pushforward f).obj N) T :=
  fun V => h (f ⁻¹ᵁ V)

def Ext (N : X.Modules) (W : X.Opens) : X.Modules :=
  (pushforward W.ι).obj (N.restrict W.ι)

theorem ext_from (N : X.Modules) (W : X.Opens) : FromOpen (Ext N W) W :=
  from_immersion W _

def extMap (N : X.Modules) (W : X.Opens) : N ⟶ Ext N W :=
  (restrictAdjunction W.ι).unit.app N

theorem ext_bijective (N : X.Modules) (i : V ≤ W) :
    Function.Bijective (evalHom (extMap N W) V) :=
  ((LocalIso.adj N W).app V i).bijective

theorem test_one {s : Sec M U} (b : Basis M U s) (h : FromOpen N U) :
    Function.Bijective fun g : M ⟶ N => evalHom g U s := by
  constructor
  · intro a d e
    exact h.unique a d ((On.ofHom a U).by_basis (On.ofHom d U) b e)
  intro t
  exact ⟨h.extend (b.send t),(h.extend_app (b.send t) le_rfl s).trans (b.send_applied t)⟩

end Sections
end ThetaSquare
#print axioms ThetaSquare.Sections.test_one
