import LineResult
import LineReduction
import LineRegular

/-! The opposite identity follows by tensor cancellation on the same
    surface, since each pair adds to a self-adjoint map. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic ThetaSections
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k) (H : Closed k)

variable (a : AdditionLaw h H)
  {u v t : Axes (Points h) → Axes (Points h)}
include a in
theorem reverseMatch (p : Matches h H u v) (q : Matches h H t t)
    (e : ∀ x, t x = v x + u x) : Matches h H v u := by
  have m := p.choose
  have n := q.choose
  have r : Regular (productSpace h) (productSpace h) v := by
    have d : v = fun x => t x + -u x := by
      funext x; rw [e]; grind
    rw [d]
    exact (addReg h H).after (pairReg h n ((negReg h).after m))
  have b := (matchesIff h H m).mp p
  have c := (matchesIff h H n).mp q
  have l : Line.Map (productAt h) (fourAt h) (fun x => (v x,u x)) :=
    fun x => (localMap h r x).pair (localMap h m x)
  apply (matchesIff h H r).mpr
  intro z
  have w := pullEq (localMap h n) (l.comp (sumMap h H)) e (polarized h H z)
  rw [c,← Line.backComp l (sumMap h H),a z,Line.backTimes,Line.backComp,Line.backComp] at w
  change polarized h H (t z) = Line.times (Line.back (localMap h r) (polarized h H z))
    (Line.back (localMap h m) (polarized h H z)) at w
  rw [b,e,polarAdd,Line.flip (polarized h H (v z))] at w
  exact Line.cancel _ _ _ w.symm

theorem addition : AdditionLaw h H :=
  addSlices h H (Line.allSlices H (data h)) (Line.allSlices H (relativeData rfl rfl H (data h)))

theorem bothMatches :
    ∃ r : SevenFactor (exchange (phi h)), ∃ yes : r.RationalSeven,
      r.P = Axes.proj ∧ r.V = backExchange h H ∧
      Matches h H (r.U yes) (r.W yes) ∧ Matches h H (r.W yes) (r.U yes) ∧
      Matches h H (r.pair yes).lam (fun x => (3:Int) • x - (r.pair yes).lam x) ∧
      Matches h H (fun x => (3:Int) • x - (r.pair yes).lam x) (r.pair yes).lam ∧
      Function.Injective (SevenFactor.Image.a : SevenFactor.Image r → Axes (Points h)) ∧
      Regular (productSpace h) (SevenFactor.Image.space r (actualSquare h H))
        (SevenFactor.Image.sectionMap r yes) := by
  have a := addition h H
  obtain ⟨s,w,hp,hv,p,q,i,j⟩ := polarizedGraph h H a
  refine ⟨s,w,hp,hv,p,?_,q,?_,i,j⟩
  · apply reverseMatch h H a p (matchNatural h H a (projMatch h H) 3)
    intro x
    rw [SevenFactor.W,hp]
    change (3:Int) • Axes.proj x = _
    grind
  apply reverseMatch h H a q (matchNatural h H a (matchId h H) 3)
  intro x
  change (3:Int) • x = _
  grind

#print axioms reverseMatch
#print axioms addition
#print axioms bothMatches
end
end ThetaWitness.OrdinaryModel.Example.Geometric
