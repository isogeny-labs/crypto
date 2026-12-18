import Diagram

/-! Transport of the product of the ordinary and two elliptic factors.
    This construction only uses geometric point groups. -/
namespace ThetaCover.Diagram
open Lean.Grind

variable (s t : Diagram)

def transit (a : s.A → t.A) (b : s.D → t.D) (z : s.Z) : t.Z :=
  t.theta (a (s.back z).1,b (s.back z).2.1,b (s.back z).2.2)

theorem backAdd (x y : s.Z) :
    s.back (x+y) =
      ((s.back x).1 + (s.back y).1, (s.back x).2.1 + (s.back y).2.1,
        (s.back x).2.2 + (s.back y).2.2) := by
  simp only [back,adjoint,s.uAdd,s.vAdd,s.deckAdd,Prod.mk.injEq]
  grind

theorem transitAdd {a : s.A → t.A} {b : s.D → t.D}
    (ha : ∀ x y, a (x+y) = a x + a y) (hb : ∀ x y, b (x+y) = b x + b y)
    (x y : s.Z) :
    s.transit t a b (x+y) = s.transit t a b x + s.transit t a b y := by
  simp only [transit,s.backAdd,ha,hb,t.thetaAdd]

/-- The middle back-theta and the outer theta-back each contribute three.
    The trace is required only on the side on which the composite acts. -/
theorem transitTwice (tr : s.ReflectionTrace)
    {a : s.A → t.A} {b : s.D → t.D} {c : t.A → s.A} {d : t.D → s.D}
    (hc : ∀ x y, c (x+y) = c x + c y) (hd : ∀ x y, d (x+y) = d x + d y)
    (ca : ∀ x, c (a x) = x) (db : ∀ x, d (b x) = x) (z : s.Z) :
    t.transit s c d (s.transit t a b z) = (9:Int) • z := by
  simp only [transit,t.backTheta,hc,hd,ca,db]
  rw [s.thetaTriple]
  have e : s.theta ((s.back z).1,(s.back z).2.1,(s.back z).2.2) = z+z+z :=
    s.thetaBack tr z
  rw [e]
  grind

#print axioms backAdd
#print axioms transitAdd
#print axioms transitTwice

end ThetaCover.Diagram
