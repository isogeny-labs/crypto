import LineAction

/-! Produce the line with operator 2+F+V directly, by pulling back
    along 1+F and subtracting p-1 copies of the product origin line.
    This computes its translation map, without an ampleness assertion. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic ThetaSections
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k) (H : Closed k)

open ThetaSections.Line (times back backTimes backComp)
variable {L M N : SurfacePic h} {u v w : Axes (Points h) → Axes (Points h)}

variable (r : Conjugates (exchange (phi h)))

omit [IsCharP k FrobField.primeSize] in
theorem normShift (n : Nat) (e : (n:Int)+1 = p) (z : Axes (Points h)) :
    (z + exchange (phi h) z) + r.V (z + exchange (phi h) z) =
      r.H z + (n:Int) • z := by
  rw [r.vAdd,r.vf,Conjugates.H,Conjugates.real,← e,IntModule.add_zsmul]
  grind

theorem shiftMatch (e : r.V = backExchange h H) :
    Matches h H (fun z => z + exchange (phi h) z) (fun z => z + r.V z) := by
  rw [e]
  exact matchSum h H (addition h H) (matchId h H) (swapMatch h H)

theorem changeLine (e : r.V = backExchange h H) (n : Nat) (d : (n:Int)+1 = p) :
    ∃ L, times L (copies h H n) =
      back (localMap h (shiftMatch h H r e).choose) (originLine h H) ∧ Induces h H L r.H := by
  have t := shiftMatch h H r e
  have a := inducesPull h H t fun x y => by rw [r.fAdd]; grind
  obtain ⟨L,g⟩ := Line.difference (productHere h)
    (back (localMap h t.choose) (originLine h H)) (copies h H n)
  exact ⟨L,g,inducesCancel h H a (inducesNat h H n) g (normShift h r n d)⟩

theorem hasLine (e : r.V = backExchange h H) : ∃ L, Induces h H L r.H := by
  obtain ⟨n,d⟩ : ∃ n : Nat, (n:Int)+1 = p := ⟨1638609502,by decide⟩
  obtain ⟨L,_,t⟩ := changeLine h H r e n d
  exact ⟨L,t⟩

#print axioms normShift
#print axioms shiftMatch
#print axioms changeLine
#print axioms hasLine
end
end ThetaWitness.OrdinaryModel.Example.Geometric
