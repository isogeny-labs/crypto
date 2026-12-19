import TensorChange
import Mathlib.Algebra.Category.ModuleCat.Presheaf.Monoidal

/-! The sectionwise tensor product of modules and its universal property
before sheafification. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite
open scoped TensorProduct
namespace ThetaSquare.Sections
variable {X : Scheme.{0}} (M N : X.Modules)
open ModuleData

abbrev overComm (P : X.Modules) : PresheafOfModulesOfCommRing X.presheaf := P.val

def sectionTensor : X.PresheafOfModules :=
  PresheafOfModulesOfCommRing.Monoidal.tensorObj (overComm M) (overComm N)

def tensorPair : Pairing (ofPresheaf M.val) (ofPresheaf N.val)
    (ofPresheaf (sectionTensor M N)) where
  app V x y := x ⊗ₜ[Γ(X, V)] y
  addLeft _ _ _ _ := TensorProduct.add_tmul _ _ _
  addRight _ _ _ _ := TensorProduct.tmul_add _ _ _
  smulLeft V r x y := (TensorProduct.smul_tmul' (R := Γ(X, V)) (R' := Γ(X, V))
    (M := (overComm M).obj (op V)) (N := (overComm N).obj (op V)) r x y).symm
  smulRight V r x y := TensorProduct.tmul_smul (R := Γ(X, V)) (R' := Γ(X, V))
    (M := (overComm M).obj (op V)) (N := (overComm N).obj (op V)) r x y
  natural _ _ _ := rfl

variable {M N} {P : X.Modules}

def bilinearLinear (g : Bilinear M N P) (V : X.Opens) :
    (overComm M).obj (op V) →ₗ[Γ(X, V)]
    (overComm N).obj (op V) →ₗ[Γ(X, V)] (overComm P).obj (op V) where
  toFun x := {
    toFun := g.app V x
    map_add' := g.addRight V x
    map_smul' := fun r y => g.smulRight V r x y }
  map_add' x y := LinearMap.ext (g.addLeft V x y)
  map_smul' r x := LinearMap.ext (g.smulLeft V r x)

def liftPresheaf (g : Bilinear M N P) : sectionTensor M N ⟶ P.val where
  app V := ModuleCat.ofHom (R := Γ(X, V.unop)) (Y := (overComm P).obj V)
    (X := TensorProduct Γ(X, V.unop) ((overComm M).obj V) ((overComm N).obj V))
    (TensorProduct.lift (R := Γ(X, V.unop)) (R₂ := Γ(X, V.unop))
    (M := (overComm M).obj V) (N := (overComm N).obj V) (P₂ := (overComm P).obj V)
    (bilinearLinear g V.unop))
  naturality i := by
    apply ModuleCat.MonoidalCategory.tensor_ext
    intro x y
    exact (g.natural i.unop.le x y).symm

theorem tensor_lift_agree (g : Bilinear M N P) (U : X.Opens)
    (s : M.val.obj (op U)) (t : N.val.obj (op U)) :
    ((liftPresheaf g).app (op U)).hom ((tensorPair M N).app U s t) = g.app U s t := rfl

theorem tensor_map_ext {L : X.PresheafOfModules} (a b : sectionTensor M N ⟶ L)
    (h : ∀ U x y, (a.app (op U)).hom ((tensorPair M N).app U x y) =
      (b.app (op U)).hom ((tensorPair M N).app U x y)) : a = b := by
  apply PresheafOfModules.Hom.ext
  funext V
  apply ModuleCat.MonoidalCategory.tensor_ext
  exact h V.unop

end ThetaSquare.Sections
#print axioms ThetaSquare.Sections.liftPresheaf
