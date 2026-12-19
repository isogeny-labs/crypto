import Mathlib.AlgebraicGeometry.Modules.Sheaf

/-! Assemble presheaves of modules from section maps. -/
noncomputable section
open CategoryTheory Opposite TopologicalSpace AlgebraicGeometry
namespace ThetaSquare

variable {X : TopCat} (O : TopCat.Presheaf RingCat X)

structure ModuleData where
  obj : ∀ U : Opens X, ModuleCat.{0} (O.obj (op U))
  res : ∀ {U V : Opens X}, V ≤ U → obj U → obj V
  add : ∀ {U V} (h : V ≤ U) (s t : obj U), res h (s+t) = res h s + res h t
  smul : ∀ {U V} (h : V ≤ U) (r : O.obj (op U)) (s : obj U),
    res h (r • s) = O.map (homOfLE h).op r • res h s
  identity : ∀ U (s : obj U), res le_rfl s = s
  comp : ∀ {U V W} (i : V ≤ U) (j : W ≤ V) (s : obj U), res (j.trans i) s = res j (res i s)

namespace ModuleData
variable {O} (M : ModuleData O)

def toPresheaf : PresheafOfModules O where
  obj U := M.obj U.unop
  map {U V} i := ModuleCat.ofHom
    (Y := (ModuleCat.restrictScalars (O.map i).hom).obj (M.obj V.unop)) {
    toFun := M.res i.unop.le
    map_add' := M.add i.unop.le
    map_smul' := M.smul i.unop.le }
  map_id U := by
    apply ModuleCat.hom_ext
    apply LinearMap.ext
    exact M.identity U.unop
  map_comp i j := by
    apply ModuleCat.hom_ext
    apply LinearMap.ext
    exact M.comp i.unop.le j.unop.le

end ModuleData
end ThetaSquare
