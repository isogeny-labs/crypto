import PullTensor

/-! Transport of a tensor product across a morphism with specified composites. -/
noncomputable section
open AlgebraicGeometry CategoryTheory
namespace ThetaSquare.Sections
open Scheme.Modules
variable {X Y Z : Scheme.{0}}

def via (f : X ⟶ Y) (g : Y ⟶ Z) (h : X ⟶ Z) (e : f ≫ g = h) (A : Z.Modules) :
    (pullback f).obj ((pullback g).obj A) ≅ (pullback h).obj A :=
  (pullbackComp f g).app A ≪≫ (pullbackCongr e).app A

def returns (f : X ⟶ Y) (g : Y ⟶ X) (e : f ≫ g = 𝟙 X) (A : X.Modules) :
    (pullback f).obj ((pullback g).obj A) ≅ A :=
  via f g _ e A ≪≫ (pullbackId X).app A

theorem pull_change (f : X ⟶ Y) {M N : Y.Modules} {A B : X.Modules}
    (m : RankOne M) (n : RankOne N) (T : TensorObject M N) (S : TensorObject A B)
    (e : (pullback f).obj M ≅ A) (d : (pullback f).obj N ≅ B) :
    Nonempty ((pullback f).obj T.obj ≅ S.obj) :=
  pull_tensor f m n T (S.change e d)

end ThetaSquare.Sections
#print axioms ThetaSquare.Sections.pull_change
