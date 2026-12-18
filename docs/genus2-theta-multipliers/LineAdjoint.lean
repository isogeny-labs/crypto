import LinePolar

/-! Compare translated origin lines directly. No abstract adjoint is
    used to determine the exchange or the projection. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic ThetaSections
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k) (H : Closed k)

variable {u v w : Axes (Points h) → Axes (Points h)}

def Matches (u v : Axes (Points h) → Axes (Points h)) : Prop :=
  ∃ m : Regular (productSpace h) (productSpace h) u, ∀ z,
    Line.times (Line.back (localMap h m) (movedLine h H z)) (originLine h H) =
    Line.times (movedLine h H (v z)) (Line.back (localMap h m) (originLine h H))

theorem matchesIff (m : Regular (productSpace h) (productSpace h) u) :
    Matches h H u v ↔ ∀ z, Line.back (localMap h m) (polarized h H z) = polarized h H (v z) := by
  constructor
  · rintro ⟨_,t⟩ z
    have d := t z
    rw [moved,moved,Line.backTimes,Line.assoc,Line.assoc,Line.flip (originLine h H)] at d
    exact Line.cancel _ _ _ d
  intro t
  refine ⟨m,fun z => ?_⟩
  rw [moved,moved,Line.backTimes,t,Line.assoc,Line.assoc,Line.flip (originLine h H)]

theorem matchUnique (p : Matches h H u v) (q : Matches h H u w) : v = w := by
  have m := p.choose
  funext z
  apply polarInj h H
  exact ((matchesIff h H m).mp p z).symm.trans ((matchesIff h H m).mp q z)

theorem matchAdd (p : Matches h H u v) (x y : Axes (Points h)) : v (x+y) = v x + v y := by
  have m := p.choose
  have t := (matchesIff h H m).mp p
  apply polarInj h H
  rw [← t,polarAdd,Line.backTimes,t,t,polarAdd]

theorem matchComp {r : Axes (Points h) → Axes (Points h)} (a : Matches h H u v)
    (b : Matches h H w r) : Matches h H (w ∘ u) (v ∘ r) := by
  have m := a.choose
  have n := b.choose
  apply (matchesIff h H (n.after m)).mpr
  intro z
  change Line.back ((localMap h m).comp (localMap h n)) (polarized h H z) = _
  rw [← Line.backComp (localMap h m) (localMap h n),
    (matchesIff h H n).mp b,(matchesIff h H m).mp a]
  rfl

def Preserves (u : Axes (Points h) → Axes (Points h)) : Prop :=
  ∃ m : Regular (productSpace h) (productSpace h) u, ∀ d, ∃ e,
    Line.back (localMap h m) (external h H d) = external h H e

theorem matchExists : (∃ v, Matches h H u v) ↔ Preserves h H u := by
  constructor
  · rintro ⟨v,a⟩
    refine ⟨a.choose,fun d => ?_⟩
    obtain ⟨z,rfl⟩ := pairedOnto h H d
    exact ⟨paired h (v z),(matchesIff h H a.choose).mp a z⟩
  rintro ⟨m,p⟩
  have e (z) : ∃ w, polarized h H w = Line.back (localMap h m) (polarized h H z) := by
    apply (polarImage h H _).mpr
    obtain ⟨d,t⟩ := p (paired h z)
    exact ⟨d,t.symm⟩
  exact ⟨fun z => (e z).choose,(matchesIff h H m).mpr fun z => (e z).choose_spec.symm⟩

theorem swapMatch : Matches h H (exchange (phi h)) (backExchange h H) := by
  apply (matchesIff h H (swapReg h)).mpr
  intro z
  rw [polarized,swapExternal,swapAdjoint]
  rfl

theorem projMatch : Matches h H Axes.proj Axes.proj := by
  apply (matchesIff h H (projReg h)).mpr
  intro z
  rw [polarized,projExternal,projAdjoint]
  rfl

#print axioms matchesIff
#print axioms matchUnique
#print axioms matchAdd
#print axioms matchComp
#print axioms matchExists
#print axioms swapMatch
#print axioms projMatch
end
end ThetaWitness.OrdinaryModel.Example.Geometric
