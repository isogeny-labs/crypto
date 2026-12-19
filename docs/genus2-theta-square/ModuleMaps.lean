import ModuleData
noncomputable section
open CategoryTheory TopologicalSpace Opposite
namespace ThetaSquare.ModuleData

variable {X : TopCat} {O : TopCat.Presheaf RingCat X} (M N : ModuleData O)

/-- An isomorphism in terms of coordinates on opens, before bundling. -/
structure Change where
  app : ∀ U, (M.obj U : Type) ≃ (N.obj U : Type)
  add : ∀ U s t, app U (s+t) = app U s + app U t
  smul : ∀ U (r : O.obj (op U)) s, app U (r • s) = r • app U s
  natural : ∀ {U V} (i : V ≤ U) s, app V (M.res i s) = N.res i (app U s)

variable {M N}

def Change.linear (e : Change M N) (U : Opens X) :
    (M.obj U : Type) ≃ₗ[O.obj (op U)] (N.obj U : Type) where
  toEquiv := e.app U
  map_add' := e.add U
  map_smul' := e.smul U

def Change.iso (e : Change M N) : M.toPresheaf ≅ N.toPresheaf :=
  PresheafOfModules.isoMk (fun U => (e.linear U.unop).toModuleIso) (by
    intro U V f
    apply ModuleCat.hom_ext
    apply LinearMap.ext
    exact e.natural f.unop.le)

def fromIso (e : M.toPresheaf ≅ N.toPresheaf) : Change M N where
  app U := {
    toFun := (e.hom.app (op U)).hom
    invFun := (e.inv.app (op U)).hom
    left_inv := by
      intro s
      have h := congrArg (fun f => (PresheafOfModules.Hom.app f (op U)).hom s) e.hom_inv_id
      exact h
    right_inv := by
      intro s
      have h := congrArg (fun f => (PresheafOfModules.Hom.app f (op U)).hom s) e.inv_hom_id
      exact h }
  add U := map_add (e.hom.app (op U)).hom
  smul U := map_smul (e.hom.app (op U)).hom
  natural i s := PresheafOfModules.naturality_apply e.hom (homOfLE i).op s

end ThetaSquare.ModuleData
