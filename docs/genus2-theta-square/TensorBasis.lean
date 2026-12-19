import ExtendPairing
import TensorChange

/-! Every representing object of the bilinear functor has the expected basis. -/
noncomputable section
open AlgebraicGeometry CategoryTheory TopologicalSpace Opposite
namespace ThetaSquare
namespace Sections
variable {X Y : Scheme.{0}} {M N P Q : X.Modules} {U V W : X.Opens}

def postPair (T : TensorObject M N) (a : T.obj ⟶ P) : Bilinear M N P := {
      app := fun V x y => evalHom a V (T.pair.app V x y)
      addLeft := fun V x y z => (congrArg (evalHom a V) (T.pair.addLeft V x y z)).trans
        (map_add _ _ _)
      addRight := fun V x y z => (congrArg (evalHom a V) (T.pair.addRight V x y z)).trans
        (map_add _ _ _)
      smulLeft := fun V r x y => (congrArg (evalHom a V) (T.pair.smulLeft V r x y)).trans
        (map_smul _ _ _)
      smulRight := fun V r x y => (congrArg (evalHom a V) (T.pair.smulRight V r x y)).trans
        (map_smul _ _ _)
      natural := fun i x y => (res_map i a _).trans
        (congrArg (evalHom a _) (T.pair.natural i x y)) }

variable {s : Sec M U} {t : Sec N U} (m : Basis M U s) (n : Basis N U t)
include m n

theorem bilinear_test (h : FromOpen P U) (a d : Bilinear M N P)
    (e : a.app U s t = d.app U s t) (V : X.Opens) (v : Sec M V) (w : Sec N V) :
    a.app V v w = d.app V v w := by
  apply (h V).injective
  refine (a.natural (show V ⊓ U ≤ V from inf_le_left) v w).trans
    (Eq.trans ?_ (d.natural _ v w).symm)
  obtain ⟨x,hx⟩ := (m (V ⊓ U) inf_le_right).surjective (res M inf_le_left v)
  obtain ⟨y,hy⟩ := (n (V ⊓ U) inf_le_right).surjective (res N inf_le_left w)
  have q := ((a.natural (show V ⊓ U ≤ U from inf_le_right) s t).symm.trans
    (congrArg (res P inf_le_right) e)).trans (d.natural _ s t)
  change a.app _ (res M inf_le_left v) (res N inf_le_left w) =
    d.app _ (res M inf_le_left v) (res N inf_le_left w)
  erw [← hx,← hy,a.smulLeft,d.smulLeft,a.smulRight,d.smulRight,q]
  rfl

theorem basis_tensor (T : TensorObject M N) : Basis T.obj U (T.pair.app U s t) := by
  apply Tests.basis
  intro P h
  constructor
  · intro a d e
    apply (T.universal P (postPair T a)).unique (fun _ _ _ => rfl)
    exact bilinear_test m n h (postPair T d) (postPair T a) (Eq.symm e)
  intro u
  let j := m.send (N := trivial X) (1 : Ring U)
  obtain ⟨g,eg⟩ := (T.universal P (h.pair j (n.send u))).exists
  have eq : scalarAt j U le_rfl s = 1 := m.send_applied (N := trivial X) _
  refine ⟨g,(eg U s t).trans ((h.pair_here j (n.send u) s t).trans ?_)⟩
  rw [eq,n.send_applied,one_smul]

end Sections
end ThetaSquare
#print axioms ThetaSquare.Sections.basis_tensor
