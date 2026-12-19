import Ringed
import ModuleData
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite
namespace ThetaSquare.Functions
variable {X : TopCat} {F : Type} [Field F] (L : X → Subring F)

def vectorData (M : ∀ U : Opens X, Submodule (ringOn L U) (U → F))
    (res : ∀ {U V : Opens X} (i : V ≤ U) (s : M U),
      (fun p : V => s.val ⟨p.val,i p.property⟩) ∈ M V) :
    ModuleData (presheaf L ⋙ forget₂ CommRingCat RingCat) where
  obj U := @ModuleCat.of (ringOn L U) _ (M U) (M U).addCommGroup (M U).module
  res i s := ⟨_,res i s⟩
  add _ _ _ := rfl
  smul _ _ _ := rfl
  identity _ _ := rfl
  comp _ _ _ := rfl

end ThetaSquare.Functions
