import BasisMaps

/-! Extend a map on U when sections of the target are determined on intersections with U. -/
noncomputable section
open AlgebraicGeometry CategoryTheory TopologicalSpace Opposite
namespace ThetaSquare
namespace Sections
variable {X Y : Scheme.{0}} {M N P Q : X.Modules} {U V W : X.Opens}

def FromOpen (N : X.Modules) (U : X.Opens) : Prop :=
  ∀ V : X.Opens, Function.Bijective (res N (show V ⊓ U ≤ V from inf_le_left))

variable (h : FromOpen N U) (a : On M N U)
include h

theorem FromOpen.unique (f g : M ⟶ N)
    (e : ∀ V, ∀ _ : V ≤ U, ∀ s : Sec M V, evalHom f V s = evalHom g V s) : f = g := by
  apply map_ext
  intro V s
  apply (h V).injective
  rw [res_map,res_map]
  exact e _ inf_le_right _

def FromOpen.fill (V : X.Opens) (s : Sec M V) : Sec N V :=
  ((h V).surjective (a.app _ inf_le_right (res M inf_le_left s))).choose

theorem FromOpen.fill_res (V : X.Opens) (s : Sec M V) :
    res N (show V ⊓ U ≤ V from inf_le_left) (h.fill a V s) =
      a.app _ inf_le_right (res M inf_le_left s) :=
  ((h V).surjective _).choose_spec

theorem FromOpen.fill_smaller (i : W ≤ V) (j : W ≤ U) (s : Sec M V) :
    res N i (h.fill a V s) = a.app W j (res M i s) := by
  have r := congrArg (res N (le_inf i j)) (h.fill_res a V s)
  rw [res_res,a.natural,res_res] at r
  exact r

theorem FromOpen.natural (i : W ≤ V) (s : Sec M V) :
    h.fill a W (res M i s) = res N i (h.fill a V s) := by
  apply (h W).injective
  rw [h.fill_res,res_res,res_res,h.fill_smaller a _ inf_le_right]

def FromOpen.extend : M ⟶ N where
  val := {
    app V := ModuleCat.ofHom {
      toFun := h.fill a V.unop
      map_add' := by
        intro s t
        apply (h V.unop).injective
        rw [h.fill_res,res_add,map_add,res_add,h.fill_res,h.fill_res]
      map_smul' := by
        intro r s
        apply (h V.unop).injective
        change res _ _ (h.fill a V.unop (r • s)) = res N _ (r • h.fill a V.unop s)
        rw [h.fill_res,res_smul,map_smul,res_smul,h.fill_res] }
    naturality i := by
      apply ModuleCat.hom_ext
      apply LinearMap.ext
      exact h.natural a i.unop.le }

theorem FromOpen.extend_app (i : V ≤ U) (s : Sec M V) :
    evalHom (h.extend a) V s = a.app V i s := by
  have t := h.fill_smaller a le_rfl i s
  rw [res_id,res_id] at t
  exact t

end Sections
end ThetaSquare
#print axioms ThetaSquare.Sections.FromOpen.extend
