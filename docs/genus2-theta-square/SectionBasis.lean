import TensorIso

/-! A basis section on an open trivializes the module on every smaller open. -/
noncomputable section
open AlgebraicGeometry CategoryTheory TopologicalSpace Opposite
namespace ThetaSquare
namespace Sections
variable {X Y : Scheme.{0}} {M N P Q : X.Modules} {U V W : X.Opens}

abbrev Sec (M : X.Modules) (U : X.Opens) := ↥(M.val.obj (op U))
abbrev Ring (U : X.Opens) := ↥(X.ringCatSheaf.obj.obj (op U))

def res (M : X.Modules) (i : V ≤ U) (s : Sec M U) : Sec M V :=
  M.val.map (homOfLE i).op s

theorem res_id (s : Sec M U) : res M le_rfl s = s :=
  (ModuleData.ofPresheaf M.val).identity U s

theorem res_res (i : V ≤ U) (j : W ≤ V) (s : Sec M U) :
    res M j (res M i s) = res M (j.trans i) s :=
  ((ModuleData.ofPresheaf M.val).comp i j s).symm

theorem res_add (i : V ≤ U) (s t : Sec M U) :
    res M i (s+t) = res M i s + res M i t := (ModuleData.ofPresheaf M.val).add _ _ _

def remap (i : V ≤ U) : Ring U →+* Ring V :=
  (X.ringCatSheaf.obj.map (homOfLE i).op).hom

theorem res_smul (i : V ≤ U) (r : Ring U) (s : Sec M U) :
    res M i (r • s) = remap i r • res M i s :=
  (ModuleData.ofPresheaf M.val).smul _ _ _

theorem res_map (i : V ≤ U) (f : M ⟶ N) (s : Sec M U) :
    res N i (evalHom f U s) = evalHom f V (res M i s) :=
  (PresheafOfModules.naturality_apply f.val (homOfLE i).op s).symm

theorem map_ext (f g : M ⟶ N)
    (h : ∀ U (s : Sec M U), evalHom f U s = evalHom g U s) : f = g := by
  apply SheafOfModules.Hom.ext
  apply PresheafOfModules.Hom.ext
  funext U
  apply ModuleCat.hom_ext
  apply LinearMap.ext
  exact h U.unop

def Basis (M : X.Modules) (U : X.Opens) (s : Sec M U) : Prop :=
  ∀ V (i : V ≤ U), Function.Bijective fun r : Ring V => r • res M i s

theorem Basis.restrict {s : Sec M U} (h : Basis M U s) (i : V ≤ U) :
    Basis M V (res M i s) := by
  intro W j
  simp_rw [res_res]
  exact h W _

theorem Basis.here {s : Sec M U} (h : Basis M U s) :
    Function.Bijective fun r : Ring U => r • s := by simpa only [res_id] using h U le_rfl

theorem unit_basis (U : X.Opens) : Basis (trivial X) U (1 : Ring U) := by
  intro V i
  change Function.Bijective fun r : Ring V => r * remap i 1
  simp only [map_one,mul_one]
  exact Function.bijective_id

theorem basis_local (e : LocalIso M N U) {s : Sec M U} (h : Basis M U s) :
    Basis N U (e.app U le_rfl s) := by
  intro V i
  have t : res N i (e.app U le_rfl s) = e.app V i (res M i s) :=
    (e.natural i le_rfl s).symm
  simp_rw [t,← map_smul]
  exact (e.app V i).bijective.comp (h V i)

end Sections
end ThetaSquare
