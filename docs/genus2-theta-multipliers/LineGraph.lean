import LineSum

/-! Recover the graph and both regular maps without product duality. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic ThetaSections
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k) (H : Closed k)

variable (r : SevenFactor (exchange (phi h))) (yes : r.RationalSeven)

include H in
theorem actualFactor :
    ∃ r : SevenFactor (exchange (phi h)), r.P = Axes.proj ∧ r.RationalSeven ∧
      r.V = backExchange h H := by
  have t := (H.square (h.read curve.D)).choose_spec
  have d := Inputs.complete h H.perfect t (inputs h H (shifts h H))
  obtain ⟨s,hp,w,n,_⟩ := tested h (lines h) d t (cap7 h)
  refine ⟨s,hp,w,?_⟩
  funext z
  obtain ⟨x,rfl⟩ := s.onto z
  exact (n x).trans (backNorm h H x).symm

omit [IsCharP k FrobField.primeSize] in
theorem onAxis : r.U yes = r.P ∘ (r.pair yes).lam := by
  funext z
  obtain ⟨x,rfl⟩ := r.sevenths z
  rw [Function.comp_apply,SevenFactor.Image.graphPoint,r.uSeven,SevenFactor.num,r.pAdd,
    mapCoeff r.pAdd]
  rfl

omit [IsCharP k FrobField.primeSize] in
theorem onOther : r.W yes = (fun z => (3:Int) • z - (r.pair yes).lam z) ∘ r.P := by
  funext z
  obtain ⟨x,rfl⟩ := r.sevenths z
  rw [Function.comp_apply,mapCoeff r.pAdd,SevenFactor.Image.graphPoint,SevenFactor.num,
    SevenFactor.W,r.uSeven,SevenFactor.top,r.project,mapCoeff r.pAdd]

include H

theorem generatorReg : Regular (productSpace h) (productSpace h) (r.pair yes).lam :=
  SevenFactor.Image.generatorRegular r yes (actualSquare h H) (swapReg h) (actualCover h H)

theorem componentReg (hp : r.P = Axes.proj) :
    Regular (productSpace h) (productSpace h) (r.U yes) := by
  rw [onAxis,hp]
  exact (projReg h).after (generatorReg h H r yes)

theorem squareTrace (x : Axes (Points h)) :
    exchange (phi h) (exchange (phi h) x) + r.V (r.V x) = (3-2*p) • x := by
  obtain ⟨z,rfl⟩ := r.onto x
  obtain ⟨y,rfl⟩ := r.onto z
  rw [r.vf,mapCoeff r.vAdd,r.vf,← IntModule.mul_zsmul]
  have t (u : Points h) : phi h (phi h u) + (p*p) • u = (3-2*p) • phi h u := by
    have e := curveTrace h H (phi h u)
    rw [(action h H.perfect).norm] at e
    exact e
  exact Axes.ext (t y.x) (t y.y)

#print axioms actualFactor
#print axioms onAxis
#print axioms onOther
#print axioms generatorReg
#print axioms componentReg
#print axioms squareTrace
end
end ThetaWitness.OrdinaryModel.Example.Geometric
