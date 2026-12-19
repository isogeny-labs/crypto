import OrdinaryGeneration
import TranslatedTheta

/-! The theorem of the square in the Cartier class group of the
irreducible two-dimensional point atlas. No surface hypotheses. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

theorem fixed_iff_square (x y : Pic c) :
    translateClass c y (thetaClass c x - thetaClass c 0) = thetaClass c x - thetaClass c 0 ↔
      thetaClass c x + thetaClass c y = thetaClass c (x+y) + thetaClass c 0 := by
  rw [map_sub,translate_theta,translate_theta,add_zero,add_comm y x,
    sub_eq_sub_iff_add_eq_add,eq_comm]

theorem generated_square {F : Set K} (h : F.Finite) (x : Pic c)
    (point : ∀ q : Aff c, q.val.1 ∉ F → q.val.2 ≠ 0 →
      thetaClass c x + thetaClass c (addr c q) = thetaClass c (x+addr c q) + thetaClass c 0)
    (y : Pic c) :
    thetaClass c x + thetaClass c y = thetaClass c (x+y) + thetaClass c 0 := by
  apply (fixed_iff_square c x y).mp
  refine ordinary_generation c h
    (fun b => translateClass c b (thetaClass c x - thetaClass c 0) = thetaClass c x - thetaClass c 0)
    ?_ (fun p u v => (fixed_iff_square c _ _).mpr (point p u v)) y
  intro a b u v
  rw [← translate_add,v,u]

theorem cartier_square (x y : Pic c) :
    thetaClass c x + thetaClass c y = thetaClass c (x+y) + thetaClass c 0 := by
  refine generated_square c Set.finite_empty x ?_ y
  intro p _ o
  rw [add_comm (thetaClass c x),add_comm x]
  refine generated_square c (Set.finite_singleton p.val.1) (addr c p) ?_ x
  exact fun q n w => ordinary_square c (Ne.symm n) o w

def thetaDifference : Pic c →+ PicJ c where
  toFun x := thetaClass c x - thetaClass c 0
  map_zero' := sub_self _
  map_add' x y := by
    rw [sub_add_sub_comm,cartier_square]
    abel

theorem translated_square (a x y : Pic c) :
    translateClass c x (thetaClass c a) + translateClass c y (thetaClass c a) =
      translateClass c (x+y) (thetaClass c a) + thetaClass c a := by
  have e := congrArg (translateClass c a) (cartier_square c x y)
  rw [map_add,map_add,translate_theta,translate_theta,translate_theta,translate_theta,add_zero,
    add_comm a x,add_comm a y,add_comm a (x+y)] at e
  simpa only [translate_theta] using e

theorem square_in_class (L : PicJ c) (a : Pic c) (theta : L = thetaClass c a) (x y : Pic c) :
    translateClass c x L + translateClass c y L =
      translateClass c (x+y) L + L := by
  rw [theta]
  exact translated_square c _ _ _

theorem tensor_two_fixed (L : PicJ c) (a : Pic c) (theta : L = thetaClass c a)
    (x : Pic c) (torsion : x+x = 0) : translateClass c x (L+L) = L+L := by
  rw [map_add,square_in_class c L a theta,torsion,translate_zero]

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.cartier_square
#print axioms ThetaSquare.Quintic.square_in_class
#print axioms ThetaSquare.Quintic.tensor_two_fixed
