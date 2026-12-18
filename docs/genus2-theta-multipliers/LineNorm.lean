import LineChanged

/-! Use F(1+S) = F + F² + p to obtain a regular map without
    assuming regularity of V. Its norm operator is 2p times H. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic ThetaSections
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k) (H : Closed k)

open ThetaSections.Line (times back backTimes backComp)
variable {L M N : SurfacePic h} {u v w : Axes (Points h) → Axes (Points h)}

variable (r : Conjugates (exchange (phi h)))

def clearing (x : Axes (Points h)) := exchange (phi h) (x + r.real x)
def returning (x : Axes (Points h)) := r.V (x + r.real x)

theorem clearMatch (e : r.V = backExchange h H) :
    Matches h H (clearing h r) (returning h r) := by
  have m : Matches h H (exchange (phi h)) r.V := by rw [e]; exact swapMatch h H
  have n := matchSum h H (addition h H) m (matchComp h H m m)
  have t := matchSum h H (addition h H) n (matchNatural h H (addition h H) (matchId h H) 1638609503)
  have f : clearing h r = fun x => exchange (phi h) x + exchange (phi h) (exchange (phi h) x) +
      p • x := by
    funext x
    rw [clearing,Conjugates.real,r.fAdd,r.fAdd,r.fv,AddCommMonoid.add_assoc]
  have v : returning h r = fun x => r.V x + r.V (r.V x) + p • x := by
    funext x
    rw [returning,Conjugates.real,r.vAdd,r.vAdd,r.vf]
    grind
  rw [f,v]
  exact t

omit [IsCharP k FrobField.primeSize] in
theorem clearAdd (x y : Axes (Points h)) :
    clearing h r (x+y) = clearing h r x + clearing h r y := by
  unfold clearing
  rw [r.realAdd,← r.fAdd]
  congr 1
  grind

omit [IsCharP k FrobField.primeSize] in
theorem clearNorm (x : Axes (Points h)) :
    returning h r (clearing h r x) = (2*p) • r.H x := by
  rw [returning,clearing,← r.realCommute,← r.fAdd,r.vf,r.realAdd,r.realSquare,
    Conjugates.H,IntModule.zsmul_add,IntModule.zsmul_add,IntModule.zsmul_add]
  unfold p
  grind

theorem normLine (e : r.V = backExchange h H) :
    Induces h H (back (localMap h (clearMatch h H r e).choose) (originLine h H))
      (fun x => (2*p) • r.H x) := by
  have t := inducesPull h H (clearMatch h H r e) (clearAdd h r)
  rw [show returning h r ∘ clearing h r = _ from funext (clearNorm h r)] at t
  exact t

#print axioms clearMatch
#print axioms clearAdd
#print axioms clearNorm
#print axioms normLine
end
end ThetaWitness.OrdinaryModel.Example.Geometric
