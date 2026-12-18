import LineTransport

/-! The exchange, generator and both components on a single surface,
    using translations of one and the same line. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic ThetaSections
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k) (H : Closed k)

open ThetaSections.Line (times back backTimes backComp)
variable {L M N : SurfacePic h} {u v w : Axes (Points h) → Axes (Points h)}

omit [IsCharP k FrobField.primeSize] in
theorem lamShift (r : Conjugates (exchange (phi h))) (x : Axes (Points h)) :
    r.lam (r.H x) = r.H (r.lam x) := by
  rw [Conjugates.H,Conjugates.H,r.lamAdd,mapCoeff r.lamAdd,r.lamReal]

theorem changed :
    ∃ r : SevenFactor (exchange (phi h)), ∃ yes : r.RationalSeven, ∃ L : SurfacePic h,
      let c := r.pair yes
      r.P = Axes.proj ∧ r.V = backExchange h H ∧
      Induces h H L c.H ∧
      Function.Injective (fun z => back (localMap h (plusFixed h H z)) L) ∧
      (∀ M, (∃ z, back (localMap h (plusFixed h H z)) L = times M L) ↔ ∃ d, external h H d = M) ∧
      relativeTo h H L (exchange (phi h)) r.V ∧
      relativeTo h H L c.lam (fun x => (3:Int) • x - c.lam x) ∧
      relativeTo h H L (fun x => (3:Int) • x - c.lam x) c.lam ∧
      relativeTo h H L (r.U yes) (c.Hinv ∘ r.W yes ∘ c.H) ∧
      relativeTo h H L (r.W yes) (c.Hinv ∘ r.U yes ∘ c.H) := by
  obtain ⟨r,yes,p,e,u,w,f,g,_,_⟩ := bothMatches h H
  let c := r.pair yes
  obtain ⟨L,l⟩ := hasLine h H c e
  have s : Matches h H (exchange (phi h)) r.V := by rw [e]; exact swapMatch h H
  exact ⟨r,yes,L,p,e,l,changedInj h H c l,changedImage h H c l,
    (transportIff h H c l s).mpr c.vH,
    (transportIff h H c l f).mpr c.barH,
    (transportIff h H c l g).mpr (lamShift h c),
    (partner h H c l u).mpr rfl,(partner h H c l w).mpr rfl⟩

#print axioms lamShift
#print axioms changed
end
end ThetaWitness.OrdinaryModel.Example.Geometric
