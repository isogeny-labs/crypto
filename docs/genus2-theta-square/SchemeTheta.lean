import MoveModules
import CartierTensor
import CartierClass
import TensorChange

/-! The line of the reduced Abel divisor and its translates on the projective scheme. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open Opposite ThetaSquare.Functions
open Scheme.Modules

def thetaLine (a : Pic c) := cartierModule c (thetaData c a)

theorem thetaLine_rank (a : Pic c) : RankOne (thetaLine c a) :=
  cartierRank c _

def tPull (x : Pic c) := pullback (translation c x).hom

def theta_translate (x a : Pic c) :
    (tPull c x).obj (thetaLine c a) ≅ thetaLine c (x+a) :=
  (move_regular c x).pullIso c (thetaData c a) ≪≫
    cartierIso c _ (thetaData c (x+a)) (translate_theta c x a)

def theta_inversion :
    (pullback (inversion c).hom).obj (thetaLine c 0) ≅ thetaLine c 0 :=
  (reflect_regular c).pullIso c (thetaData c 0) ≪≫
    cartierIso c _ (thetaData c 0) (theta_symmetric c)

def tensorCartier (D E : Cartier c) :
    TensorObject (cartierModule c D) (cartierModule c E) :=
  ⟨cartierModule c (D*E),cartierPair c D E,cartierTensor c D E⟩

def thetaProduct (a b : Pic c) : TensorObject (thetaLine c a) (thetaLine c b) :=
  tensorCartier c (thetaData c a) (thetaData c b)

def thetaDouble (a : Pic c) := (thetaProduct c a a).obj

theorem thetaDouble_rank (a : Pic c) : RankOne (thetaDouble c a) :=
  cartierRank c (thetaData c a * thetaData c a)

def thetaDouble_fixed (a x : Pic c) (torsion : x+x = 0) :
    (tPull c x).obj (thetaDouble c a) ≅ thetaDouble c a := by
  let D := thetaData c a * thetaData c a
  refine (move_regular c x).pullIso c D ≪≫ cartierIso c _ D ?_
  change translateClass c x (divisorClass c D) = divisorClass c D
  unfold D
  rw [class_mul]
  exact tensor_two_fixed c (thetaClass c a) a rfl x torsion

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.theta_translate
#print axioms ThetaSquare.Quintic.theta_inversion
#print axioms ThetaSquare.Quintic.thetaDouble_fixed
