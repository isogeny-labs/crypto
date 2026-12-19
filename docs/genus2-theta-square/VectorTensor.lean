import ModuleConstruction
import Bilinear
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite
namespace ThetaSquare.Functions
variable {X : TopCat} {F : Type} [Field F] (L : X → Subring F)

def closedRes (M : ∀ U : Opens X, Submodule (ringOn L U) (U → F)) : Prop :=
  ∀ {U V : Opens X} (i : V ≤ U) (s : M U),
      (fun p : V => s.val ⟨p.val,i p.property⟩) ∈ M V

def vectorPair (A B C : ∀ U : Opens X, Submodule (ringOn L U) (U → F))
    (a : closedRes L A) (b : closedRes L B) (d : closedRes L C)
    (h : ∀ U (s : A U) (t : B U), (fun p => s.val p * t.val p) ∈ C U) :
    ModuleData.Pairing (vectorData L A a) (vectorData L B b) (vectorData L C d) where
  app U s t := ⟨_,h U s t⟩
  addLeft _ s t v := Subtype.ext (funext fun p => add_mul (s.val p) (t.val p) (v.val p))
  addRight _ s t v := Subtype.ext (funext fun p => mul_add (s.val p) (t.val p) (v.val p))
  smulLeft _ r s t := Subtype.ext (funext fun p => mul_assoc (r.val p) (s.val p) (t.val p))
  smulRight _ r s t := Subtype.ext (funext fun p => mul_left_comm (s.val p) (r.val p) (t.val p))
  natural _ _ _ := rfl

end ThetaSquare.Functions
