import PullBasis

/-! Restriction of functions followed by the adjunction between pullback and direct image. -/
noncomputable section
open AlgebraicGeometry CategoryTheory TopologicalSpace Opposite
namespace ThetaSquare
namespace Sections
variable {X Y : Scheme.{0}} {M N P Q : X.Modules} {U V W : X.Opens}
open Scheme.Modules
variable (f : X ⟶ Y) {A B C : Y.Modules} {T : Y.Opens}

def functionsMap : trivial Y ⟶ (pushforward f).obj (trivial X) where
  val := {
    app U := ModuleCat.ofHom (X := (trivial Y).val.obj U) (Y := ((pushforward f).obj (trivial X)).val.obj U) {
      toFun := f.app U.unop
      map_add' := map_add (f.app U.unop).hom
      map_smul' := fun r s => map_mul (f.app U.unop).hom r s }
    naturality {U V} i := by
      apply ModuleCat.hom_ext
      apply LinearMap.ext
      intro s
      exact ConcreteCategory.congr_hom (f.naturality i) s }

def pulledMap (j : A ⟶ trivial Y) : (pullback f).obj A ⟶ trivial X :=
  ((pullbackPushforwardAdjunction f).homEquiv _ _).symm (j ≫ functionsMap f)

theorem pulled_value (j : A ⟶ trivial Y) (T : Y.Opens) (s : Sec A T) :
    evalHom (pulledMap f j) (f ⁻¹ᵁ T) (pullSection f A T s) = f.app T (evalHom j T s) := by
  rw [← adjoint_value,pulledMap,Equiv.apply_symm_apply]
  rfl

end Sections
end ThetaSquare
#print axioms ThetaSquare.Sections.pulled_value
