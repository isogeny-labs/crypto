import PicardPullback

/-! Frobenius pullback on the degree-zero classes of the explicit
    cubic. Keep the origin-divisor sign convention visible. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k)
    (H : Cubic.Closed k)

abbrev Classes (h : FieldData k) := PicZero (h.read curve.A) (h.read curve.B)

include H

theorem uniquePreimage (P Q : Points h) :
    (action h H.perfect).inverse P = Q ↔ P = phi h Q := by
  constructor
  · intro e
    rw [← e,(action h H.perfect).right]
  intro e
  rw [e,(action h H.perfect).left]

def pullClass (h : FieldData k) (H : Cubic.Closed k) : Classes h → Classes h :=
  picPull (raisesQ (geometry h).2.1 (geometry h).2.2.1) (action h H.perfect).inverse (uniquePreimage h H)

theorem classOrder (P : Points h) (i : Int) :
    OrderAt P (substitute size (param (phi h P))) i ↔ i = p*p := by
  rw [show p*p = (size:Int) by decide]
  exact ramification (raisesQ (geometry h).2.1 (geometry h).2.2.1) H (data h) P i

theorem pullCoeff (D : DivZero (h.read curve.A) (h.read curve.B)) (P : Points h) :
    (inverseImage (action h H.perfect).inverse size D).coeff P = p*p*D.coeff (phi h P) := by
  rw [show p*p = (size:Int) by decide]
  exact imageCoeff _ _ (uniquePreimage h H) P D

theorem pullPoint (P : Points h) :
    sumClass H (data h) (pullClass h H (abel P)) = (action h H.perfect).dual P := by
  have z : (action h H.perfect).inverse .origin = .origin :=
    (uniquePreimage h H _ _).mpr rfl
  have e := imageSingle (action h H.perfect).inverse size z (data h) P
  change (inverseImage _ _ _).total _ = (p*p) • (action h H.perfect).inverse P
  rw [e,show p*p = (size:Int) by decide]
  rfl

theorem pullAbel (P : Points h) :
    pullClass h H (abel P) = abel ((action h H.perfect).dual P) := by
  rw [← pullPoint h H P,abelSum]

theorem pullAll (D : Classes h) :
    sumClass H (data h) (pullClass h H D) =
      (action h H.perfect).dual (sumClass H (data h) D) := by
  have e := pullPoint h H (sumClass H (data h) D)
  rw [abelSum] at e
  exact e

/-- The class of [−P]−[O], i.e. the origin translated back by P. -/
def originClass (h : FieldData k) (P : Points h) := abel (-P)

theorem pullOrigin (P : Points h) :
    pullClass h H (originClass h P) = originClass h ((action h H.perfect).dual P) := by
  rw [originClass,pullAbel,originClass,ThetaCover.Diagram.mapNeg (action h H.perfect).plus]

theorem pullNorm (P : Points h) :
    pullClass h H (originClass h (phi h P)) = originClass h ((p*p) • P) := by
  rw [pullOrigin,(action h H.perfect).norm]

theorem onlyAdjoint (v : Points h → Points h)
    (e : ∀ P, pullClass h H (originClass h P) = originClass h (v P)) :
    v = (action h H.perfect).dual := by
  funext P
  have t := congrArg (sumClass H (data h)) (e P)
  rw [pullOrigin,originClass,originClass,sumAbel,sumAbel] at t
  change -(action h H.perfect).dual P = -v P at t
  grind

#print axioms uniquePreimage
#print axioms classOrder
#print axioms pullCoeff
#print axioms pullPoint
#print axioms pullAbel
#print axioms pullAll
#print axioms pullOrigin
#print axioms pullNorm
#print axioms onlyAdjoint
end
end ThetaWitness.OrdinaryModel.Example.Geometric
