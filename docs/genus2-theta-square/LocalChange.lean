import ModuleSections
noncomputable section
open CategoryTheory TopologicalSpace Opposite AlgebraicGeometry
namespace ThetaSquare.ModuleData
variable {X : TopCat} {O : TopCat.Presheaf RingCat X}

structure LocalChange (M N : ModuleData O) (W : Opens X) where
  app : ∀ U, U ≤ W → (M.obj U : Type) ≃ (N.obj U : Type)
  add : ∀ U i s t, app U i (s+t) = app U i s + app U i t
  smul : ∀ U i (r : O.obj (op U)) s, app U i (r • s) = r • app U i s
  natural : ∀ {U V} (i : V ≤ U) (h : U ≤ W) s,
    app V (i.trans h) (M.res i s) = N.res i (app U h s)

def asLocal {Y : Scheme.{0}} (M N : Y.Modules) {W : Y.Opens}
    (e : LocalChange (ofPresheaf M.val) (ofPresheaf N.val) W) :
    LocalIso M N W where
  app U i := {
    toEquiv := e.app U i
    map_add' := e.add U i
    map_smul' := e.smul U i }
  natural := e.natural

end ThetaSquare.ModuleData
