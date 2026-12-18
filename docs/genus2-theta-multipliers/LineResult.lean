import LineGraph

/-! Only the addition law is needed for the forward pullback identities.
    Cancel seven on the argument of the polarization using surjectivity. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic ThetaSections
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k) (H : Closed k)

variable (a : AdditionLaw h H)
  (r : SevenFactor (exchange (phi h))) (yes : r.RationalSeven)

theorem ordinaryGraph :
    ∃ r : SevenFactor (exchange (phi h)), ∃ yes : r.RationalSeven,
      r.P = Axes.proj ∧ r.V = backExchange h H ∧
      Regular (productSpace h) (productSpace h) (r.U yes) ∧
      Regular (productSpace h) (productSpace h) (r.pair yes).lam ∧
      Function.Injective (SevenFactor.Image.a : SevenFactor.Image r → Axes (Points h)) ∧
      Regular (productSpace h) (SevenFactor.Image.space r (actualSquare h H))
        (SevenFactor.Image.sectionMap r yes) := by
  obtain ⟨s,hp,w,t⟩ := actualFactor h H
  exact ⟨s,w,hp,t,componentReg h H s w hp,generatorReg h H s w,SevenFactor.Image.injFirst s w,
    SevenFactor.Image.sectionRegular s w (actualSquare h H) (swapReg h) (actualCover h H)⟩

include a

theorem generatorMatch (hv : r.V = backExchange h H) :
    Matches h H (r.pair yes).lam (fun x => (3:Int) • x - (r.pair yes).lam x) := by
  have f : Matches h H (exchange (phi h)) r.V := by rw [hv]; exact swapMatch h H
  have t := matchSum h H a (matchComp h H f f) (matchNatural h H a (matchId h H) 1638609512)
  apply matchSeven h H a (generatorReg h H r yes)
  have e : (fun x => (7:Int) • (r.pair yes).lam x) = SevenFactor.num (exchange (phi h)) := by
    funext x
    rw [← mapCoeff (r.pair yes).lamAdd,SevenFactor.Image.graphPoint]
  have w : (fun x => (3:Int) • ((7:Int) • x) - (r.pair yes).lam ((7:Int) • x)) =
      fun x => r.V (r.V x) + (p+9) • x := by
    funext x
    rw [SevenFactor.Image.graphPoint,SevenFactor.num,← IntModule.mul_zsmul]
    have m := squareTrace h H r x
    unfold p at *
    grind
  rw [e,w]
  exact t

theorem componentMatch (hp : r.P = Axes.proj) (hv : r.V = backExchange h H) :
    Matches h H (r.U yes) (r.W yes) := by
  rw [onAxis,onOther,hp]
  exact matchComp h H (generatorMatch h H a r yes hv) (projMatch h H)

theorem polarizedGraph :
    ∃ r : SevenFactor (exchange (phi h)), ∃ yes : r.RationalSeven,
      r.P = Axes.proj ∧ r.V = backExchange h H ∧ Matches h H (r.U yes) (r.W yes) ∧
      Matches h H (r.pair yes).lam (fun x => (3:Int) • x - (r.pair yes).lam x) ∧
      Function.Injective (SevenFactor.Image.a : SevenFactor.Image r → Axes (Points h)) ∧
      Regular (productSpace h) (SevenFactor.Image.space r (actualSquare h H))
        (SevenFactor.Image.sectionMap r yes) := by
  obtain ⟨s,hp,w,t⟩ := actualFactor h H
  exact ⟨s,w,hp,t,componentMatch h H a s w hp t,generatorMatch h H a s w t,
    SevenFactor.Image.injFirst s w,
    SevenFactor.Image.sectionRegular s w (actualSquare h H) (swapReg h) (actualCover h H)⟩

#print axioms ordinaryGraph
#print axioms generatorMatch
#print axioms componentMatch
#print axioms polarizedGraph
end
end ThetaWitness.OrdinaryModel.Example.Geometric
