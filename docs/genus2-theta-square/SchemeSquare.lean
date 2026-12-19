import SchemeTheta
import RationalPoints

/-! The theorem of the square for actual scheme pullbacks and tensor products.
The class parameter allows every translate of the reduced Abel divisor. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open Opposite ThetaSquare.Functions

def squareLeft (a x y : Pic c) :
    TensorObject ((tPull c x).obj (thetaLine c a)) ((tPull c y).obj (thetaLine c a)) :=
  (thetaProduct c (x+a) (y+a)).change (theta_translate c x a) (theta_translate c y a)

def squareRight (a x y : Pic c) :
    TensorObject ((tPull c (x+y)).obj (thetaLine c a)) (thetaLine c a) :=
  (thetaProduct c (x+y+a) a).change (theta_translate c (x+y) a) (Iso.refl _)

def schemeSquare (a x y : Pic c) :
    (squareLeft c a x y).obj ≅ (squareRight c a x y).obj := by
  refine cartierIso c (thetaData c (x+a) * thetaData c (y+a))
    (thetaData c (x+y+a) * thetaData c a) ?_
  rw [class_mul,class_mul]
  have w := translated_square c a x y
  rw [translate_theta,translate_theta,translate_theta] at w
  exact w

theorem square_for_divisor (a x y : Pic c) (D : Cartier c)
    (class_eq : divisorClass c D = thetaClass c a)
    (L : (jacScheme c).Modules) (identification : Nonempty (L ≅ cartierModule c D))
    (A : TensorObject ((tPull c x).obj L) ((tPull c y).obj L))
    (B : TensorObject ((tPull c (x+y)).obj L) L) : Nonempty (A.obj ≅ B.obj) := by
  obtain ⟨e⟩ := identification
  let u : L ≅ thetaLine c a := e ≪≫ cartierIso c _ (thetaData c a) class_eq
  exact ⟨tensorIso A.universal (squareLeft c a x y).universal
    ((tPull c x).mapIso u) ((tPull c y).mapIso u) ≪≫ schemeSquare c a x y ≪≫
    tensorIso (squareRight c a x y).universal B.universal
      ((tPull c (x+y)).mapIso u.symm) u.symm⟩

theorem scheme_square (x y : Pic c)
    (A : TensorObject ((tPull c x).obj (thetaLine c 0)) ((tPull c y).obj (thetaLine c 0)))
    (B : TensorObject ((tPull c (x+y)).obj (thetaLine c 0)) (thetaLine c 0)) :
    Nonempty (A.obj ≅ B.obj) :=
  square_for_divisor c 0 x y (thetaData c 0) rfl (thetaLine c 0) ⟨Iso.refl _⟩ A B

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.schemeSquare
#print axioms ThetaSquare.Quintic.square_for_divisor
#print axioms ThetaSquare.Quintic.scheme_square
