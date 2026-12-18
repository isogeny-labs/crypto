import LineFiber

/-! Compare actual bundles up to a translation-invariant residual class.
    No identification of that subgroup with Picard zero is assumed. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic ThetaSections
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k) (H : Closed k)

open ThetaSections.Line (times back backTimes backComp)
variable {L M N : SurfacePic h} {u v w : Axes (Points h) → Axes (Points h)}

def tensorPower (L : SurfacePic h) : Nat → SurfacePic h
  | 0 => Line.neutral (productHere h)
  | n+1 => times (tensorPower L n) L

theorem inducesPow (l : Induces h H L u) (n : Nat) :
    Induces h H (tensorPower h L n) (fun x => (n:Int) • u x) := by
  induction n with
  | zero =>
    exact inducesCancel h H l l (Line.flatLeft (productHere h) _)
      (fun z => by simp only [Int.ofNat_zero,IntModule.zero_zsmul,AddCommMonoid.zero_add])
  | succ n ih =>
    simp only [Int.natCast_succ,IntModule.add_zsmul,IntModule.one_zsmul]
    exact inducesSum h H ih l

theorem sameAction (l : Induces h H L u) (m : Induces h H M u) :
    ∃ N, times N M = L ∧ ∀ z, back (localMap h (plusFixed h H z)) N = N := by
  obtain ⟨N,e⟩ := Line.difference (productHere h) L M
  refine ⟨N,e,fun z => ?_⟩
  subst L
  have g := l z
  rw [backTimes,m z,Line.flip (polarized h H (u z)) (times N M),Line.assoc,
    Line.flip M] at g
  exact Line.cancel _ _ _ g

theorem powerLaw (r : Conjugates (exchange (phi h))) (e : r.V = backExchange h H)
    (l : Induces h H L r.H) (n : Nat) (d : (n:Int) = 2*p) :
    ∃ m : Regular (productSpace h) (productSpace h) (clearing h r),
      (∀ x, ∃ y, clearing h r y = x) ∧
      (∃ i : {z // clearing h r z = 0} → Fin 4, Function.Injective i) ∧
      ∃ N, times N (tensorPower h L n) = back (localMap h m) (originLine h H) ∧
        ∀ z, back (localMap h (plusFixed h H z)) N = N := by
  have t := inducesPow h H l n
  rw [d] at t
  exact ⟨(clearMatch h H r e).choose,clearOnto h H r,clearCap h H r e,
    sameAction h H (normLine h H r e) t⟩

#print axioms inducesPow
#print axioms sameAction
#print axioms powerLaw
end
end ThetaWitness.OrdinaryModel.Example.Geometric
